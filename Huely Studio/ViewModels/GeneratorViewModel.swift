//
//  GeneratorViewModel.swift
//  Huely Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import CoreGraphics
import Foundation
import Observation

/// Manages artwork import, colour quantisation, smart segmentation, and optimisation preview.
@Observable
@MainActor
final class GeneratorViewModel {
    private(set) var artwork: ImportedImage?
    private(set) var quantisationResult: ColourQuantisationResult?
    /// Immutable Engine 2 output (pre-optimisation).
    private(set) var segmentationResult: SmartSegmentationResult?
    /// Engine 3 output used for preview rendering.
    private(set) var optimisationResult: ColouringOptimisationResult?
    private(set) var regionPreviewImage: CGImage?
    private(set) var importErrorMessage: String?
    private(set) var quantisationErrorMessage: String?
    private(set) var segmentationErrorMessage: String?
    private(set) var optimisationErrorMessage: String?
    private(set) var isQuantising = false
    private(set) var isSegmenting = false
    private(set) var isOptimising = false

    var colourCount = 16 {
        didSet {
            scheduleQuantisation()
        }
    }

    /// Controls Engine 3 merge aggressiveness via difficulty presets.
    var difficulty: Difficulty = .classic {
        didSet {
            scheduleQuantisation()
        }
    }

    private let imageImportService = ImageImportService()
    private let colourQuantisationEngine = KMeansColourQuantisationEngine()
    private let smartSegmentationEngine = ConnectedComponentSmartSegmentationEngine()
    private let colouringOptimiserEngine = ColouringOptimiserEngine()
    private var quantisationTask: Task<Void, Never>?

    init() {
        #if DEBUG
        Self.runSegmentationVerificationIfNeeded()
        #endif
    }

    func importArtwork(from url: URL) {
        importErrorMessage = nil
        quantisationErrorMessage = nil
        segmentationErrorMessage = nil
        optimisationErrorMessage = nil

        do {
            artwork = try imageImportService.importImage(from: url)
            #if DEBUG
            if let image = artwork?.cgImage {
                let report = PipelineDiagnostics.trace(cgImage: image, colourCount: colourCount)
                print(report.summary)
            }
            #endif
            scheduleQuantisation()
        } catch {
            importErrorMessage = error.localizedDescription
        }
    }

    func dismissImportError() {
        importErrorMessage = nil
    }

    func dismissQuantisationError() {
        quantisationErrorMessage = nil
    }

    func dismissSegmentationError() {
        segmentationErrorMessage = nil
    }

    func dismissOptimisationError() {
        optimisationErrorMessage = nil
    }

    private func scheduleQuantisation() {
        quantisationTask?.cancel()

        guard let artwork else {
            quantisationResult = nil
            segmentationResult = nil
            optimisationResult = nil
            regionPreviewImage = nil
            isQuantising = false
            isSegmenting = false
            isOptimising = false
            return
        }

        let colourCount = colourCount
        let difficulty = difficulty
        let image = artwork.cgImage
        let quantisationEngine = colourQuantisationEngine
        let segmentationEngine = smartSegmentationEngine
        let optimiserEngine = colouringOptimiserEngine

        quantisationTask = Task {
            isQuantising = true
            isSegmenting = false
            isOptimising = false
            quantisationErrorMessage = nil
            segmentationErrorMessage = nil
            optimisationErrorMessage = nil
            segmentationResult = nil
            optimisationResult = nil
            regionPreviewImage = nil

            do {
                try await Task.sleep(for: .milliseconds(150))

                let input = ColourQuantisationInput(image: image, colourCount: colourCount)
                let quantisation = try await Task.detached(priority: .userInitiated) {
                    try quantisationEngine.process(input)
                }.value

                guard !Task.isCancelled else { return }

                quantisationResult = quantisation
                isQuantising = false
                isSegmenting = true

                let segmentationInput = SmartSegmentationInput(quantisationResult: quantisation)
                let segmentation = try await Task.detached(priority: .userInitiated) {
                    try segmentationEngine.process(segmentationInput)
                }.value

                guard !Task.isCancelled else { return }

                // Keep Engine 2 output for debugging; preview uses optimised result.
                segmentationResult = segmentation
                isSegmenting = false
                isOptimising = true

                let optimisationInput = ColouringOptimisationInput(
                    segmentationResult: segmentation,
                    parameters: .preset(for: difficulty)
                )
                let optimisation = try await Task.detached(priority: .userInitiated) {
                    try optimiserEngine.process(optimisationInput)
                }.value

                guard !Task.isCancelled else { return }

                let previewImage = try await Task.detached(priority: .userInitiated) {
                    try RegionPreviewRenderer.render(labelMap: optimisation.labelMap)
                }.value

                guard !Task.isCancelled else { return }

                optimisationResult = optimisation
                regionPreviewImage = previewImage
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }

                if quantisationResult == nil {
                    quantisationErrorMessage = error.localizedDescription
                } else if segmentationResult == nil {
                    segmentationErrorMessage = error.localizedDescription
                    segmentationResult = nil
                    optimisationResult = nil
                    regionPreviewImage = nil
                } else {
                    optimisationErrorMessage = error.localizedDescription
                    optimisationResult = nil
                    regionPreviewImage = nil
                }
            }

            isQuantising = false
            isSegmenting = false
            isOptimising = false
        }
    }

    #if DEBUG
    private static func runSegmentationVerificationIfNeeded() {
        do {
            try SmartSegmentationVerification.run()
            try ColouringOptimisationVerification.run()
            try NumberPlacementVerification.run()
            try PaletteAssignmentVerification.run()
            try ExportVerification.run()
        } catch {
            assertionFailure("Pipeline verification failed: \(error)")
        }
    }
    #endif
}
