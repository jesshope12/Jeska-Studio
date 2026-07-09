//
//  GeneratorViewModel.swift
//  Huely Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import CoreGraphics
import Foundation
import Observation

/// Manages artwork import, colour quantisation, and smart segmentation preview.
@Observable
@MainActor
final class GeneratorViewModel {
    private(set) var artwork: ImportedImage?
    private(set) var quantisationResult: ColourQuantisationResult?
    private(set) var segmentationResult: SmartSegmentationResult?
    private(set) var regionPreviewImage: CGImage?
    private(set) var importErrorMessage: String?
    private(set) var quantisationErrorMessage: String?
    private(set) var segmentationErrorMessage: String?
    private(set) var isQuantising = false
    private(set) var isSegmenting = false

    var colourCount = 16 {
        didSet {
            scheduleQuantisation()
        }
    }

    private let imageImportService = ImageImportService()
    private let colourQuantisationEngine = KMeansColourQuantisationEngine()
    private let smartSegmentationEngine = ConnectedComponentSmartSegmentationEngine()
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

    private func scheduleQuantisation() {
        quantisationTask?.cancel()

        guard let artwork else {
            quantisationResult = nil
            segmentationResult = nil
            regionPreviewImage = nil
            isQuantising = false
            isSegmenting = false
            return
        }

        let colourCount = colourCount
        let image = artwork.cgImage
        let quantisationEngine = colourQuantisationEngine
        let segmentationEngine = smartSegmentationEngine

        quantisationTask = Task {
            isQuantising = true
            isSegmenting = false
            quantisationErrorMessage = nil
            segmentationErrorMessage = nil
            segmentationResult = nil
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

                let previewImage = try await Task.detached(priority: .userInitiated) {
                    try RegionPreviewRenderer.render(labelMap: segmentation.labelMap)
                }.value

                guard !Task.isCancelled else { return }

                segmentationResult = segmentation
                regionPreviewImage = previewImage
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }

                if quantisationResult == nil {
                    quantisationErrorMessage = error.localizedDescription
                } else {
                    segmentationErrorMessage = error.localizedDescription
                    segmentationResult = nil
                    regionPreviewImage = nil
                }
            }

            isQuantising = false
            isSegmenting = false
        }
    }

    #if DEBUG
    private static func runSegmentationVerificationIfNeeded() {
        do {
            try SmartSegmentationVerification.run()
            try ColouringOptimisationVerification.run()
        } catch {
            assertionFailure("Pipeline verification failed: \(error)")
        }
    }
    #endif
}
