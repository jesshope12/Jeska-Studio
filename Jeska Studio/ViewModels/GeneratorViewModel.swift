//
//  GeneratorViewModel.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import CoreGraphics
import Foundation
import Observation

/// Manages artwork import and the full paint-by-number pipeline.
///
/// Engine path is selected by `GenerationEngineSelection.activeVersion`
/// (v1 Connected-Components, v2 paintability-first, or v3 Engine 3).
@Observable
@MainActor
final class GeneratorViewModel {
    /// Current editing session — Artwork identity plus session pixel data.
    private(set) var workspace = ArtworkWorkspace()
    private(set) var quantisationResult: ColourQuantisationResult?
    /// Immutable Engine 2 output (pre-optimisation).
    private(set) var segmentationResult: SmartSegmentationResult?
    /// Engine 3 output used for optimisation statistics.
    private(set) var optimisationResult: ColouringOptimisationResult?
    /// Phase 3.6 simplification analysis (feeds Engine 3 importance scoring).
    private(set) var simplificationResult: SimplificationResult?
    /// Engine 4 output (pass-through into Stage 9/10).
    private(set) var numberPlacementResult: NumberPlacementResult?
    /// Engine 5 output (pass-through into Stage 10).
    private(set) var paletteAssignmentResult: PaletteAssignmentResult?
    /// Engine 6 Stage 10 export package — source of truth for V1/V2 preview.
    /// Nil after Engine 3 generation; Engine 3 does not create `ExportResult`.
    private(set) var exportResult: ExportResult?
    /// Paint-by-number preview rendered from the export package or Engine 3 presentation.
    private(set) var paintByNumberPreviewImage: CGImage?
    /// Display palette projected from Engine 3 package contents. Nil on V1/V2.
    private(set) var engine3DisplayPalette: [ExportedPaletteColour] = []
    /// Physical palette colour count produced by Engine 3. Information only.
    private(set) var engine3PhysicalColourCount: Int?
    /// Physical region count produced by Engine 3. Information only.
    private(set) var engine3PhysicalRegionCount: Int?
    /// Set when generation finishes and the `.artwork` package has been persisted.
    /// The generator UI observes this to dismiss and return to the library.
    private(set) var completedGenerationArtwork: Artwork?
    /// Read-only region quality analysis for the last successful generation.
    private(set) var regionQualityReport: RegionQualityReport?
    /// Wall-clock duration of the last successful full pipeline run, in seconds.
    private(set) var lastGenerationDuration: TimeInterval?
    /// Development diagnostics for the last successful generation (nil when profiling is off).
    private(set) var generationDiagnostics: GenerationDiagnostics?
    /// Newest-first in-memory history of recent generation diagnostics (empty when profiling is off).
    private(set) var generationDiagnosticsHistory: [GenerationDiagnosticsHistoryEntry] = []
    /// Read-only Benchmark Artwork Suite validation (nil when the suite is disabled).
    private(set) var benchmarkReport: BenchmarkReport?
    /// Phase 3.3 merge-quality benchmark comparison summary (nil when disabled).
    private(set) var mergeQualityBenchmarkSummary: MergeQualityBenchmark.ComparisonSummary?
    /// Phase 3.4 number-placement benchmark comparison summary (nil when disabled).
    private(set) var numberPlacementBenchmarkSummary: NumberPlacementBenchmark.ComparisonSummary?
    /// Phase 3.5 difficulty-engine benchmark comparison summary (nil when disabled).
    private(set) var difficultyBenchmarkSummary: DifficultyBenchmark.ComparisonSummary?
    /// Duration of the most recent image import, if measured.
    private(set) var lastImageLoadDuration: TimeInterval?

    private(set) var importErrorMessage: String?
    private(set) var quantisationErrorMessage: String?
    private(set) var segmentationErrorMessage: String?
    private(set) var optimisationErrorMessage: String?
    private(set) var numberPlacementErrorMessage: String?
    private(set) var paletteAssignmentErrorMessage: String?
    private(set) var exportErrorMessage: String?

    private(set) var isQuantising = false
    private(set) var isSegmenting = false
    private(set) var isOptimising = false
    private(set) var isPlacingNumbers = false
    private(set) var isAssigningPalette = false
    private(set) var isExporting = false

    var colourCount = 16 {
        didSet {
            guard !isEngine3Generation else { return }
            scheduleQuantisation()
        }
    }

    /// Difficulty for the active session — stored on `workspace.generationSettings`.
    var difficulty: Difficulty {
        get { workspace.generationSettings.difficulty }
        set {
            var next = workspace
            next.generationSettings.difficulty = newValue
            workspace = next
            guard !isEngine3Generation else { return }
            scheduleQuantisation()
        }
    }

    /// Phase 3.6.D colour-compatibility model override (developer A/B).
    /// Defaults to legacy so Difficulty behaviour and prior benchmarks stay intact.
    var colourCompatibilityStrategy: ColourCompatibilityStrategy = .legacyLinear {
        didSet {
            guard !isEngine3Generation else { return }
            scheduleQuantisation()
        }
    }

    /// True when Studio is running Generation Engine 3 rather than V1/V2.
    var isEngine3Generation: Bool {
        GenerationEngineSelection.activeVersion == .v3
    }

    /// True while any pipeline stage is running.
    var isGenerating: Bool {
        isQuantising
            || isSegmenting
            || isOptimising
            || isPlacingNumbers
            || isAssigningPalette
            || isExporting
    }

    private let imageImportService = ImageImportService()
    private let colourQuantisationEngine = KMeansColourQuantisationEngine()
    private let smartSegmentationEngine = ConnectedComponentSmartSegmentationEngine()
    private let colouringOptimiserEngine = ColouringOptimiserEngine()
    private let simplificationEngine = SimplificationEngine()
    private let generationV2Pipeline = PlaceholderGenerationV2Pipeline()
    private let numberPlacementEngine = NumberPlacementEngine()
    private let paletteAssignmentEngine = PaletteAssignmentEngine()
    private let exportEngine = ExportEngine()
    private let artworkRepository: any ArtworkRepository
    private let engine3StudioService: any GenerationEngine3StudioGenerating
    private var quantisationTask: Task<Void, Never>?
    #if DEBUG
    /// True when init launched the V1/V2 ColouringOptimiser verification suite.
    private(set) var didLaunchLegacyPipelineVerification = false
    /// True when this session started HangTrace's V1/V2 stall watchdog.
    private(set) var didStartLegacyHangTraceWatchdog = false
    #endif

    init(
        artworkRepository: (any ArtworkRepository)? = nil,
        engine3StudioService: (any GenerationEngine3StudioGenerating)? = nil
    ) {
        self.artworkRepository = artworkRepository ?? StudioRepositories.makeArtworkRepository()
        self.engine3StudioService = engine3StudioService ?? GenerationEngine3StudioService()
        if BenchmarkSuite.isEnabled {
            benchmarkReport = BenchmarkManager.validateSuite()
            mergeQualityBenchmarkSummary = MergeQualityBenchmark.validate()
            numberPlacementBenchmarkSummary = NumberPlacementBenchmark.validate()
            difficultyBenchmarkSummary = DifficultyBenchmark.validate()
        }
        #if DEBUG
        // Never block MainActor with the full verification suite — Phase 4 made
        // ColouringOptimisationVerification (Paintability / Noise Removal) much heavier.
        // V3 does not use the V1/V2 ColouringOptimiser/Paintability pipeline, so
        // that verification must not run concurrently with Engine 3 generation.
        if Self.shouldLaunchLegacyPipelineVerification(
            engineVersion: GenerationEngineSelection.activeVersion
        ) {
            didLaunchLegacyPipelineVerification = true
            Task.detached(priority: .utility) {
                guard Self.shouldLaunchLegacyPipelineVerification(
                    engineVersion: GenerationEngineSelection.activeVersion
                ) else { return }
                Self.runSegmentationVerificationIfNeeded()
                SegmentationRegressionProbe.runIfRequested()
            }
        }
        #endif
    }

    /// Clears the in-memory Recent Generations list. No-op when profiling is disabled.
    func clearGenerationDiagnosticsHistory() {
        guard PipelineProfiling.isEnabled else { return }
        generationDiagnosticsHistory = []
    }

    /// Seeds the workspace with an existing Studio artwork and its source image.
    ///
    /// When `autoGenerate` is true, runs the active generation pipeline immediately.
    func loadExistingArtwork(
        _ artwork: Artwork,
        importedImage: ImportedImage,
        autoGenerate: Bool = true
    ) {
        clearErrorMessages()
        lastImageLoadDuration = nil

        workspace = ArtworkWorkspace(
            artwork: artwork,
            importedImage: importedImage,
            generationSettings: workspace.generationSettings
        )

        if autoGenerate {
            scheduleQuantisation()
        }
    }

    /// Marks the session artwork as generated and updates `modifiedDate`.
    ///
    /// Preserves `.assignedToCollection` / `.published` when already set.
    /// Does not regenerate or rewrite runtime painting assets — those are
    /// persisted immediately after successful generation.
    @discardableResult
    func markArtworkGenerated() -> Artwork? {
        guard var artwork = workspace.artwork else { return nil }
        artwork.modifiedDate = Date()
        switch artwork.status {
        case .draft, .generated:
            artwork.status = .generated
        case .assignedToCollection, .published:
            break
        }
        workspace.artwork = artwork
        return artwork
    }

    /// Clears the completion signal after the host UI has dismissed the generator.
    func acknowledgeGenerationCompletion() {
        completedGenerationArtwork = nil
    }

    func importArtwork(from url: URL) {
        clearErrorMessages()

        #if DEBUG
        print("[Import] File selected: \(url.lastPathComponent)")
        #endif

        do {
            let imported: ImportedImage
            if PipelineProfiling.isEnabled {
                let measured = try PipelineProfiler.measure {
                    try imageImportService.importImage(from: url)
                }
                imported = measured.value
                lastImageLoadDuration = measured.seconds
            } else {
                imported = try imageImportService.importImage(from: url)
                lastImageLoadDuration = nil
            }

            workspace = ArtworkWorkspace(
                artwork: Self.makeArtwork(from: imported),
                importedImage: imported,
                generationSettings: workspace.generationSettings
            )

            #if DEBUG
            print(
                "[Import] Image loaded: \(imported.cgImage.width)×\(imported.cgImage.height)"
            )
            // Intentionally do NOT call PipelineDiagnostics.trace here.
            // That DEBUG helper previously ran Engines 1–3 (including Phase 4
            // Paintability Pipeline / Noise Removal) synchronously on MainActor
            // during import, freezing the UI before generation could start.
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

    func dismissNumberPlacementError() {
        numberPlacementErrorMessage = nil
    }

    func dismissPaletteAssignmentError() {
        paletteAssignmentErrorMessage = nil
    }

    func dismissExportError() {
        exportErrorMessage = nil
    }

    private func clearErrorMessages() {
        importErrorMessage = nil
        quantisationErrorMessage = nil
        segmentationErrorMessage = nil
        optimisationErrorMessage = nil
        numberPlacementErrorMessage = nil
        paletteAssignmentErrorMessage = nil
        exportErrorMessage = nil
    }

    private func clearPipelineOutputs() {
        segmentationResult = nil
        simplificationResult = nil
        optimisationResult = nil
        numberPlacementResult = nil
        paletteAssignmentResult = nil
        exportResult = nil
        paintByNumberPreviewImage = nil
        engine3DisplayPalette = []
        engine3PhysicalColourCount = nil
        engine3PhysicalRegionCount = nil
        completedGenerationArtwork = nil
        regionQualityReport = nil
        lastGenerationDuration = nil
        generationDiagnostics = nil
    }

    private func resetLoadingFlags() {
        isQuantising = false
        isSegmenting = false
        isOptimising = false
        isPlacingNumbers = false
        isAssigningPalette = false
        isExporting = false
    }

    private func scheduleQuantisation() {
        quantisationTask?.cancel()

        guard let importedImage = workspace.importedImage else {
            quantisationResult = nil
            clearPipelineOutputs()
            resetLoadingFlags()
            return
        }

        let colourCount = colourCount
        let difficulty = workspace.generationSettings.difficulty
        let image = importedImage.cgImage
        let sourceURL = importedImage.sourceURL
        let artworkIdentifier = importedImage.id.uuidString
        let artworkTitle = Self.artworkTitle(for: importedImage)
        let imageLoadDuration = lastImageLoadDuration
        let profilingEnabled = PipelineProfiling.isEnabled
        let engineVersion = GenerationEngineSelection.activeVersion
        let quantisationEngine = colourQuantisationEngine
        let segmentationEngine = smartSegmentationEngine
        let simplifyingEngine = simplificationEngine
        let optimiserEngine = colouringOptimiserEngine
        let v2Pipeline = generationV2Pipeline
        let placementEngine = numberPlacementEngine
        let paletteEngine = paletteAssignmentEngine
        let exportEngine = exportEngine
        let engine3Service = engine3StudioService

        quantisationTask = Task {
            isQuantising = true
            isSegmenting = false
            isOptimising = false
            isPlacingNumbers = false
            isAssigningPalette = false
            isExporting = false
            clearErrorMessages()
            clearPipelineOutputs()

            do {
                try await Task.sleep(for: .milliseconds(150))
                // Wall-clock spans orchestration of Engines 1–6 + preview only.
                let pipelineWallStartedAt = PipelineProfiler.now()

                #if DEBUG
                print("[Import] Quantisation started")
                #endif
                // Engine 3 does not use HangTrace's V1/V2 stage breadcrumbs.
                // Start the legacy stall watchdog only after leaving the V3 path
                // so a stale ColouringOptimiser stage cannot be reported as a hang.
                if engineVersion == .v3 {
                    try await runGenerationEngine3(
                        sourceURL: sourceURL,
                        image: image,
                        artworkIdentifier: artworkIdentifier,
                        artworkTitle: artworkTitle,
                        imageLoadDuration: imageLoadDuration,
                        pipelineWallStartedAt: pipelineWallStartedAt,
                        engine3Service: engine3Service
                    )
                    resetLoadingFlags()
                    return
                }

                #if DEBUG
                HangTrace.resetRebuildCounters()
                let hangWatchdog = HangTrace.startWatchdog(stallSeconds: 15)
                didStartLegacyHangTraceWatchdog = true
                defer { hangWatchdog.cancel() }
                #endif

                let input = ColourQuantisationInput(image: image, colourCount: colourCount)
                let quantisationMeasured = try await PipelineProfiler.measureDetached {
                    try quantisationEngine.process(input)
                }
                let quantisation = quantisationMeasured.value
                let quantisationSeconds = quantisationMeasured.seconds

                guard !Task.isCancelled else { return }

                quantisationResult = quantisation
                isQuantising = false

                // Sprint G4.5 — temporary engine switch. v1 path below is unchanged.
                if engineVersion == .v2 {
                    try await runGenerationV2Pipeline(
                        quantisation: quantisation,
                        quantisationSeconds: quantisationSeconds,
                        image: image,
                        artworkIdentifier: artworkIdentifier,
                        artworkTitle: artworkTitle,
                        colourCount: colourCount,
                        difficulty: difficulty,
                        imageLoadDuration: imageLoadDuration,
                        pipelineWallStartedAt: pipelineWallStartedAt,
                        v2Pipeline: v2Pipeline,
                        placementEngine: placementEngine,
                        paletteEngine: paletteEngine,
                        exportEngine: exportEngine
                    )
                    resetLoadingFlags()
                    return
                }

                isSegmenting = true

                #if DEBUG
                print("[Import] Segmentation started")
                #endif
                let segmentationInput = SmartSegmentationInput(quantisationResult: quantisation)
                let segmentationMeasured = try await PipelineProfiler.measureDetached {
                    try segmentationEngine.process(segmentationInput)
                }
                let segmentation = segmentationMeasured.value
                let segmentationSeconds = segmentationMeasured.seconds

                guard !Task.isCancelled else { return }

                segmentationResult = segmentation
                isSegmenting = false
                isOptimising = true

                // Phase 3.6 — analysis feeds Engine 3 importance-aware scoring.
                let simplificationInput = SimplificationInput(segmentationResult: segmentation)
                let simplificationMeasured = try await PipelineProfiler.measureDetached {
                    try simplifyingEngine.process(simplificationInput)
                }
                let simplification = simplificationMeasured.value
                let simplificationSeconds = simplificationMeasured.seconds

                guard !Task.isCancelled else { return }

                simplificationResult = simplification

                // Difficulty Engine — single source of truth for Engines 3 & 4 behaviour.
                // Colour-compatibility strategy is an A/B overlay only (Phase 3.6.D).
                let difficultyProfile = DifficultyEngine.profile(for: difficulty)
                let optimisationParameters = difficultyProfile.optimisationParameters.with(
                    colourCompatibilityStrategy: colourCompatibilityStrategy
                )

                let optimisationInput = ColouringOptimisationInput(
                    segmentationResult: segmentation,
                    parameters: optimisationParameters,
                    importanceCache: simplification.cache
                )
                #if DEBUG
                print("[Import] Optimisation started")
                #endif
                let optimisationMeasured = try await PipelineProfiler.measureDetached {
                    try optimiserEngine.process(optimisationInput)
                }
                let optimisation = optimisationMeasured.value
                let optimisationSeconds = optimisationMeasured.seconds

                guard !Task.isCancelled else { return }

                optimisationResult = optimisation
                isOptimising = false
                isPlacingNumbers = true

                let placementInput = NumberPlacementInput(
                    optimisationResult: optimisation,
                    parameters: difficultyProfile.placementParameters
                )
                let placementMeasured = try await PipelineProfiler.measureDetached {
                    try placementEngine.process(placementInput)
                }
                let placement = placementMeasured.value
                let numberPlacementSeconds = placementMeasured.seconds

                guard !Task.isCancelled else { return }

                numberPlacementResult = placement
                isPlacingNumbers = false
                isAssigningPalette = true

                let paletteInput = PaletteAssignmentInput(numberPlacementResult: placement)
                let paletteMeasured = try await PipelineProfiler.measureDetached {
                    try paletteEngine.process(paletteInput)
                }
                let paletteAssignment = paletteMeasured.value
                let paletteAssignmentSeconds = paletteMeasured.seconds

                guard !Task.isCancelled else { return }

                paletteAssignmentResult = paletteAssignment
                isAssigningPalette = false
                isExporting = true

                let timestamp = ISO8601DateFormatter().string(from: Date())
                let exportInput = ExportInput(
                    paletteAssignmentResult: paletteAssignment,
                    artworkIdentifier: artworkIdentifier,
                    difficulty: difficulty,
                    requestedColourCount: colourCount,
                    timestamp: timestamp
                )
                let exportMeasured = try await PipelineProfiler.measureDetached {
                    try exportEngine.process(exportInput)
                }
                let export = exportMeasured.value
                let exportSeconds = exportMeasured.seconds

                guard !Task.isCancelled else { return }

                let previewMeasured = try await PipelineProfiler.measureDetached {
                    try PaintByNumberPreviewRenderer.render(
                        package: export.package,
                        labelMap: export.paletteAssignment.labelMap
                    )
                }
                let previewImage = previewMeasured.value
                let previewRenderSeconds = previewMeasured.seconds

                guard !Task.isCancelled else { return }

                try await persistGeneratedArtworkPackage(
                    export: export,
                    previewImage: previewImage,
                    artworkTitle: artworkTitle
                )

                guard !Task.isCancelled else { return }

                let pipelineWallSeconds = PipelineProfiler.elapsedSeconds(since: pipelineWallStartedAt)
                #if DEBUG
                HangTrace.reportRebuildSummary()
                HangTrace.progress(
                    "generation wall-clock complete | \(String(format: "%.3fs", pipelineWallSeconds))"
                )
                #endif
                let loadSeconds = imageLoadDuration ?? 0
                let sumOfStages = loadSeconds
                    + quantisationSeconds
                    + segmentationSeconds
                    + simplificationSeconds
                    + optimisationSeconds
                    + numberPlacementSeconds
                    + paletteAssignmentSeconds
                    + exportSeconds
                    + previewRenderSeconds
                // Compare sum against load + pipeline wall-clock (same scope).
                let wallClockTotalSeconds = loadSeconds + pipelineWallSeconds

                exportResult = export
                paintByNumberPreviewImage = previewImage
                lastGenerationDuration = sumOfStages

                // Analysis-only: never feeds back into engines or export.
                let preOptimisationQuality = try? RegionQualityAnalyzer.analyze(
                    labelMap: segmentation.labelMap,
                    regions: segmentation.regions
                )
                regionQualityReport = try? RegionQualityAnalyzer.analyze(
                    labelMap: optimisation.labelMap,
                    regions: optimisation.regions
                )

                if profilingEnabled {
                    let report = optimisation.optimisationReport
                    let candidatesEvaluated = report.passSummaries.reduce(0) { $0 + $1.candidateCount }
                    let reasons = report.reasonCounts
                    let rejections = report.rejectionSummary

                    let diagnostics = GenerationDiagnostics(
                        difficulty: difficultyProfile.difficulty,
                        difficultyPrimaryObjective: difficultyProfile.primaryObjective,
                        difficultyStrategySummary: difficultyProfile.strategySummary,
                        difficultyMinimumPaintablePixels: difficultyProfile.optimisationParameters.minimumPaintablePixels,
                        difficultyMinimumMergeScore: difficultyProfile.optimisationParameters.minimumMergeScore,
                        difficultyMaximumPaletteDistance: difficultyProfile.optimisationParameters.maximumPaletteDistance,
                        difficultyMaximumPasses: difficultyProfile.optimisationParameters.maximumPasses,
                        difficultyTargetOptimisationQuality: difficultyProfile.optimisationParameters.targetOptimisationQuality,
                        difficultyPlacementReadabilityWeight: difficultyProfile.placementParameters.readabilityWeight,
                        difficultyPlacementMinimumClearance: difficultyProfile.placementParameters.minimumPrimaryClearance,
                        imageWidth: image.width,
                        imageHeight: image.height,
                        imageLoadSeconds: imageLoadDuration,
                        quantisationSeconds: quantisationSeconds,
                        segmentationSeconds: segmentationSeconds,
                        simplificationSeconds: simplificationSeconds,
                        optimisationSeconds: optimisationSeconds,
                        numberPlacementSeconds: numberPlacementSeconds,
                        paletteAssignmentSeconds: paletteAssignmentSeconds,
                        exportSeconds: exportSeconds,
                        previewRenderSeconds: previewRenderSeconds,
                        sumOfStageSeconds: sumOfStages,
                        wallClockTotalSeconds: wallClockTotalSeconds,
                        initialRegionCount: report.regionsBefore,
                        finalRegionCount: report.regionsAfter,
                        optimisationPassCount: report.passesCompleted,
                        candidatesEvaluated: candidatesEvaluated,
                        candidatesMerged: report.numberOfMergesApplied,
                        mergeRejectedByColourGate: rejections.rejectedByColourGate,
                        mergeRejectedByScoreThreshold: rejections.rejectedByScoreThreshold,
                        mergeRejectedByFragmentationGate: rejections.rejectedByFragmentationGate,
                        mergeAcceptedReducedTiny: reasons.reducedTinyRegion,
                        mergeAcceptedImprovedCompactness: reasons.improvedCompactness,
                        mergeAcceptedBetterPlacement: reasons.betterNumberPlacement,
                        tinyRegionsBefore: preOptimisationQuality?.tinyCount ?? 0,
                        tinyRegionsAfter: regionQualityReport?.tinyCount ?? 0,
                        thinSliverRegionsBefore: preOptimisationQuality?.thinSliverCount ?? 0,
                        thinSliverRegionsAfter: regionQualityReport?.thinSliverCount ?? 0,
                        simplificationAverageImportance: simplification.averageImportance,
                        simplificationAverageCompactness: simplification.averageCompactness,
                        simplificationAverageNoiseProbability: simplification.averageNoiseProbability,
                        simplificationAverageEdgeStrength: simplification.averageEdgeStrength,
                        simplificationAverageColourContrast: simplification.averageColourContrast,
                        simplificationAverageShapeStability: simplification.averageShapeStability,
                        simplificationAverageNeighbourConsistency: simplification.averageNeighbourConsistency,
                        simplificationHighestImportanceRegionID: simplification.highestImportanceRegionID,
                        simplificationLowestImportanceRegionID: simplification.lowestImportanceRegionID,
                        simplificationHighestImportance: simplification.highestImportance,
                        simplificationLowestImportance: simplification.lowestImportance,
                        importanceAveragePenalty: report.importanceScoring.averageImportancePenalty,
                        importanceHighestPenalty: report.importanceScoring.highestImportancePenalty,
                        importanceLowestPenalty: report.importanceScoring.lowestImportancePenalty,
                        mergesRejectedDueToImportance: report.importanceScoring.mergesRejectedDueToImportance,
                        mergesAcceptedDespiteHighImportance: report.importanceScoring.mergesAcceptedDespiteHighImportance,
                        mergeDecisionCandidatesAnalysed: report.mergeDecisionStatistics.totalCandidates,
                        mergeDecisionAccepted: report.mergeDecisionStatistics.acceptedMerges,
                        mergeDecisionRejected: report.mergeDecisionStatistics.rejectedMerges,
                        mergeDecisionAcceptanceRate: report.mergeDecisionStatistics.acceptancePercentage,
                        mergeDecisionAverageScore: report.mergeDecisionStatistics.averageScore,
                        mergeDecisionAverageImportancePenalty: report.mergeDecisionStatistics.averageImportancePenalty,
                        mergeDecisionAverageColourCompatibility: report.mergeDecisionStatistics.averageColourCompatibility,
                        mergeDecisionAverageBoundaryScore: report.mergeDecisionStatistics.averageBoundaryScore,
                        mergeDecisionAverageSizeScore: report.mergeDecisionStatistics.averageSizeScore,
                        mergeDecisionRejectionBreakdown: report.mergeDecisionStatistics.rejectionBreakdown,
                        colourCompatibilityStrategy: report.colourCompatibilityCalibration.activeStrategy,
                        colourCompatibilityAverageRGBDistance: report.colourCompatibilityStatistics.averageRGBDistance,
                        colourCompatibilityMedianRGBDistance: report.colourCompatibilityStatistics.medianRGBDistance,
                        colourCompatibilityAverage: report.colourCompatibilityStatistics.averageCompatibility,
                        colourCompatibilityLowest: report.colourCompatibilityStatistics.lowestCompatibility,
                        colourCompatibilityHighest: report.colourCompatibilityStatistics.highestCompatibility,
                        colourCompatibilityAverageAccepted: report.colourCompatibilityStatistics.averageAcceptedCompatibility,
                        colourCompatibilityAverageRejected: report.colourCompatibilityStatistics.averageRejectedCompatibility,
                        colourCompatibilityHistogram: report.colourCompatibilityStatistics.histogram,
                        colourCompatibilityCategories: report.colourCompatibilityStatistics.categoryCounts,
                        colourCompatibilityCalibrationObservations: report.colourCompatibilityCalibration.observations,
                        colourCompatibilitySuggestedThresholdLower: report.colourCompatibilityCalibration.suggestedThresholdRangeLower,
                        colourCompatibilitySuggestedThresholdUpper: report.colourCompatibilityCalibration.suggestedThresholdRangeUpper,
                        colourCompatibilityClusteredNearZero: report.colourCompatibilityCalibration.clusteredNearZero,
                        colourCompatibilityNormalisationCorrect: report.colourCompatibilityCalibration.normalisationAppearsCorrect,
                        colourCompatibilityLegacyAverage: report.colourCompatibilityCalibration.legacySnapshot.averageCompatibility,
                        colourCompatibilityPerceptualAverage: report.colourCompatibilityCalibration.perceptualSnapshot.averageCompatibility,
                        colourCompatibilityLegacyAcceptedAverage: report.colourCompatibilityCalibration.legacySnapshot.averageAcceptedCompatibility,
                        colourCompatibilityPerceptualAcceptedAverage: report.colourCompatibilityCalibration.perceptualSnapshot.averageAcceptedCompatibility,
                        colourCompatibilityLegacyRejectedAverage: report.colourCompatibilityCalibration.legacySnapshot.averageRejectedCompatibility,
                        colourCompatibilityPerceptualRejectedAverage: report.colourCompatibilityCalibration.perceptualSnapshot.averageRejectedCompatibility,
                        colourCompatibilityLegacyCategories: report.colourCompatibilityCalibration.legacySnapshot.categoryCounts,
                        colourCompatibilityPerceptualCategories: report.colourCompatibilityCalibration.perceptualSnapshot.categoryCounts,
                        colourCompatibilityLegacyHistogram: report.colourCompatibilityCalibration.legacySnapshot.histogram,
                        colourCompatibilityPerceptualHistogram: report.colourCompatibilityCalibration.perceptualSnapshot.histogram,
                        segmentationTextureSimplificationExecuted: segmentation.paintabilitySegmentationPipeline.textureSimplification.executed,
                        segmentationTextureSimplificationSeconds: segmentation.paintabilitySegmentationPipeline.textureSimplification.seconds,
                        segmentationTextureCandidatesFound: segmentation.paintabilitySegmentationPipeline.textureSimplificationReport.candidatesFound,
                        segmentationTextureCandidatesMerged: segmentation.paintabilitySegmentationPipeline.textureSimplificationReport.candidatesMerged,
                        segmentationTextureAverageRemovedSize: segmentation.paintabilitySegmentationPipeline.textureSimplificationReport.averageRemovedSize,
                        segmentationTextureLargestRemovedSize: segmentation.paintabilitySegmentationPipeline.textureSimplificationReport.largestRemovedSize,
                        segmentationTextureSmallestRemovedSize: segmentation.paintabilitySegmentationPipeline.textureSimplificationReport.smallestRemovedSize,
                        segmentationTextureAverageCompatibility: segmentation.paintabilitySegmentationPipeline.textureSimplificationReport.averageCompatibility,
                        segmentationTextureAverageImportance: segmentation.paintabilitySegmentationPipeline.textureSimplificationReport.averageImportance,
                        segmentationPaintabilityGroupingExecuted: segmentation.paintabilitySegmentationPipeline.paintabilityGrouping.executed,
                        segmentationPaintabilityGroupingSeconds: segmentation.paintabilitySegmentationPipeline.paintabilityGrouping.seconds,
                        segmentationGroupingCandidatesFound: segmentation.paintabilitySegmentationPipeline.paintabilityGroupingReport.candidatesFound,
                        segmentationGroupingSuccessfulGroups: segmentation.paintabilitySegmentationPipeline.paintabilityGroupingReport.successfulGroups,
                        segmentationGroupingAverageGroupedSize: segmentation.paintabilitySegmentationPipeline.paintabilityGroupingReport.averageGroupedSize,
                        segmentationGroupingLargestGroupedArea: segmentation.paintabilitySegmentationPipeline.paintabilityGroupingReport.largestGroupedArea,
                        segmentationGroupingAverageCompatibility: segmentation.paintabilitySegmentationPipeline.paintabilityGroupingReport.averageCompatibility,
                        segmentationGroupingAverageImportance: segmentation.paintabilitySegmentationPipeline.paintabilityGroupingReport.averageImportance,
                        segmentationSilhouetteProtectionExecuted: segmentation.paintabilitySegmentationPipeline.silhouetteProtection.executed,
                        segmentationSilhouetteProtectionSeconds: segmentation.paintabilitySegmentationPipeline.silhouetteProtection.seconds,
                        segmentationPipelineTotalSeconds: segmentation.paintabilitySegmentationPipeline.totalSeconds,
                        paintabilityNoiseRemovalExecuted: report.paintabilityPipeline.noiseRemovalExecution.executed,
                        paintabilityNoiseRemovalSeconds: report.paintabilityPipeline.noiseRemovalExecution.seconds,
                        paintabilityNoiseCandidatesFound: report.paintabilityPipeline.noiseRemoval.candidatesFound,
                        paintabilityNoiseMergesPerformed: report.paintabilityPipeline.noiseRemoval.mergesPerformed,
                        paintabilityNoiseAverageRemovedSize: report.paintabilityPipeline.noiseRemoval.averageRemovedRegionSize,
                        paintabilityNoiseLargestRemoved: report.paintabilityPipeline.noiseRemoval.largestRemovedRegion,
                        paintabilityNoiseSmallestRemoved: report.paintabilityPipeline.noiseRemoval.smallestRemovedRegion,
                        paintabilityShapeRecoveryExecuted: report.paintabilityPipeline.shapeRecovery.executed,
                        paintabilityShapeRecoverySeconds: report.paintabilityPipeline.shapeRecovery.seconds,
                        paintabilityShapeCandidatesAnalysed: report.paintabilityPipeline.shapeRecoveryReport.candidatesAnalysed,
                        paintabilityShapeRegionsMerged: report.paintabilityPipeline.shapeRecoveryReport.regionsMerged,
                        paintabilityShapeAverageRecoveredSize: report.paintabilityPipeline.shapeRecoveryReport.averageRecoveredRegionSize,
                        paintabilityShapeInteriorFragmentsRemoved: report.paintabilityPipeline.shapeRecoveryReport.interiorFragmentsRemoved,
                        paintabilityShapeLargestRecovered: report.paintabilityPipeline.shapeRecoveryReport.largestRecoveredRegion,
                        paintabilityShapeAverageCompatibility: report.paintabilityPipeline.shapeRecoveryReport.averageCompatibility,
                        paintabilityShapeAverageImportancePenalty: report.paintabilityPipeline.shapeRecoveryReport.averageImportancePenalty,
                        paintabilityPassExecuted: report.paintabilityPipeline.paintability.executed,
                        paintabilityPassSeconds: report.paintabilityPipeline.paintability.seconds,
                        paintabilityDifficultyAdjustmentExecuted: report.paintabilityPipeline.difficultyAdjustment.executed,
                        paintabilityDifficultyAdjustmentSeconds: report.paintabilityPipeline.difficultyAdjustment.seconds,
                        paintabilityPipelineTotalSeconds: report.paintabilityPipeline.totalSeconds,
                        placementPrimaryCount: placement.placementReport.primaryCount,
                        placementFallbackCount: placement.placementReport.fallbackCount,
                        placementAverageQualityScore: placement.placementReport.averageQualityScore,
                        placementAverageClearance: placement.placementReport.averageClearance,
                        placementAverageCentreDistance: placement.placementReport.averageCentreDistance,
                        placementAverageReadabilityScore: placement.placementReport.averageReadabilityScore,
                        placementCandidatesEvaluated: placement.placementReport.candidatesEvaluated,
                        placementCandidatesPruned: placement.placementReport.candidatesPruned,
                        placementLowClearanceCount: placement.placementReport.regionsWithLowClearance,
                        finalPaletteSize: export.package.palette.count,
                        labelCount: export.package.regions.count,
                        exportPackageByteCount: export.jsonData.count
                    )
                    diagnostics.validateConsistency()
                    generationDiagnostics = diagnostics
                    generationDiagnosticsHistory.prependCapped(
                        GenerationDiagnosticsHistoryEntry(diagnostics: diagnostics)
                    )
                    print(Self.diagnosticsConsoleSummary(diagnostics))
                }
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                assignError(error)
            }

            resetLoadingFlags()
        }
    }

    /// Generation Engine 3 path: E3.64–E3.71 via `GenerationEngine3StudioService`.
    ///
    /// Does not run KMeans, Generation V2, Number Placement, Palette Assignment,
    /// or ExportEngine. Failures are reported; V2 is never used as a fallback.
    private func runGenerationEngine3(
        sourceURL: URL?,
        image: CGImage,
        artworkIdentifier: String,
        artworkTitle: String,
        imageLoadDuration: TimeInterval?,
        pipelineWallStartedAt: CFAbsoluteTime,
        engine3Service: any GenerationEngine3StudioGenerating
    ) async throws {
        guard let sourceURL else {
            throw GenerationEngine3StudioServiceError.missingSourceFile
        }

        #if DEBUG
        print("[GenerationEngine3] Studio generation started")
        #endif

        GenerationEngine3StudioStageLog.start()
        let generationMeasured = try await PipelineProfiler.measureDetached {
            try engine3Service.generate(
                sourceURL: sourceURL,
                artworkIdentifier: artworkIdentifier,
                artworkTitle: artworkTitle
            )
        }
        let generation = generationMeasured.value

        guard !Task.isCancelled else { return }

        isQuantising = false
        isExporting = true

        try await GenerationEngine3StudioStageLog.stageAsync("persistence") {
            try await persistGeneratedArtworkRuntimeAssets(assets: generation.runtimeAssets)
        }

        guard !Task.isCancelled else { return }

        let pipelineWallSeconds = PipelineProfiler.elapsedSeconds(since: pipelineWallStartedAt)
        let loadSeconds = imageLoadDuration ?? 0

        paintByNumberPreviewImage = generation.previewImage
        engine3DisplayPalette = generation.packageContents.palette.colours.map { colour in
            ExportedPaletteColour(
                paintNumber: colour.displayNumber,
                red: colour.red,
                green: colour.green,
                blue: colour.blue
            )
        }
        engine3PhysicalColourCount = generation.physicalColourCount
        engine3PhysicalRegionCount = generation.physicalRegionCount
        lastGenerationDuration = loadSeconds + generationMeasured.seconds

        #if DEBUG
        HangTrace.reportRebuildSummary()
        HangTrace.progress(
            "generation engine 3 wall-clock complete | \(String(format: "%.3fs", pipelineWallSeconds))"
        )
        print(
            """
            [GenerationEngine3] Summary
            Physical colours: \(generation.physicalColourCount)
            Physical regions: \(generation.physicalRegionCount)
            Wall-clock: \(String(format: "%.3fs", loadSeconds + pipelineWallSeconds))
            Image: \(image.width) × \(image.height)
            """
        )
        #endif
        GenerationEngine3StudioStageLog.complete()
    }

    /// Generation Engine v2 path: Visual Analysis → … → Refinement → shared tail.
    ///
    /// Does not run Smart Segmentation, Simplification, or Colouring Optimiser.
    private func runGenerationV2Pipeline(
        quantisation: ColourQuantisationResult,
        quantisationSeconds: TimeInterval,
        image: CGImage,
        artworkIdentifier: String,
        artworkTitle: String,
        colourCount: Int,
        difficulty: Difficulty,
        imageLoadDuration: TimeInterval?,
        pipelineWallStartedAt: CFAbsoluteTime,
        v2Pipeline: PlaceholderGenerationV2Pipeline,
        placementEngine: NumberPlacementEngine,
        paletteEngine: PaletteAssignmentEngine,
        exportEngine: ExportEngine
    ) async throws {
        isSegmenting = true
        isOptimising = false

        let difficultyProfile = DifficultyEngine.profile(for: difficulty)
        let v2Input = GenerationV2Input(
            quantisationResult: quantisation,
            difficultyProfile: difficultyProfile
        )
        let v2Measured = try await PipelineProfiler.measureDetached {
            try v2Pipeline.process(v2Input)
        }
        let generationV2 = v2Measured.value

        guard !Task.isCancelled else { return }

        isSegmenting = false
        isOptimising = true

        print(
            "[GenerationV2] TailAdapter starting | regions=\(generationV2.regionCount)"
        )
        let placementInputMeasured = try await PipelineProfiler.measureDetached {
            try GenerationV2TailAdapter.makeNumberPlacementInput(
                from: generationV2,
                parameters: difficultyProfile.placementParameters
            )
        }
        let placementInput = placementInputMeasured.value
        print(
            "[GenerationV2] TailAdapter finished | regions=\(placementInput.regionCount)"
        )

        guard !Task.isCancelled else { return }

        isOptimising = false
        isPlacingNumbers = true

        let placementMeasured = try await PipelineProfiler.measureDetached {
            try placementEngine.process(placementInput)
        }
        let placement = placementMeasured.value
        let numberPlacementSeconds = placementMeasured.seconds
        print("[GenerationV2] Number Placement complete")

        guard !Task.isCancelled else { return }

        numberPlacementResult = placement
        isPlacingNumbers = false
        isAssigningPalette = true

        let paletteInput = PaletteAssignmentInput(numberPlacementResult: placement)
        let paletteMeasured = try await PipelineProfiler.measureDetached {
            try paletteEngine.process(paletteInput)
        }
        let paletteAssignment = paletteMeasured.value

        guard !Task.isCancelled else { return }

        paletteAssignmentResult = paletteAssignment
        isAssigningPalette = false
        isExporting = true

        let timestamp = ISO8601DateFormatter().string(from: Date())
        let exportInput = ExportInput(
            paletteAssignmentResult: paletteAssignment,
            artworkIdentifier: artworkIdentifier,
            difficulty: difficulty,
            requestedColourCount: colourCount,
            timestamp: timestamp
        )
        let exportMeasured = try await PipelineProfiler.measureDetached {
            try exportEngine.process(exportInput)
        }
        let export = exportMeasured.value
        print("[GenerationV2] Export complete")

        guard !Task.isCancelled else { return }

        let previewMeasured = try await PipelineProfiler.measureDetached {
            try PaintByNumberPreviewRenderer.render(
                package: export.package,
                labelMap: export.paletteAssignment.labelMap
            )
        }
        let previewImage = previewMeasured.value

        guard !Task.isCancelled else { return }

        try await persistGeneratedArtworkPackage(
            export: export,
            previewImage: previewImage,
            artworkTitle: artworkTitle
        )

        guard !Task.isCancelled else { return }

        let pipelineWallSeconds = PipelineProfiler.elapsedSeconds(since: pipelineWallStartedAt)
        let loadSeconds = imageLoadDuration ?? 0
        let sumOfStages = loadSeconds
            + quantisationSeconds
            + v2Measured.seconds
            + placementInputMeasured.seconds
            + numberPlacementSeconds
            + paletteMeasured.seconds
            + exportMeasured.seconds
            + previewMeasured.seconds

        exportResult = export
        paintByNumberPreviewImage = previewImage
        lastGenerationDuration = sumOfStages
        regionQualityReport = try? RegionQualityAnalyzer.analyze(
            labelMap: placement.labelMap,
            regions: placement.regions
        )

        // Sprint G4.3a — diagnostics only (no behavioural impact).
        if PipelineProfiling.isEnabled {
            let performanceReport = GenerationV2PerformanceReport.make(
                difficultyDisplayName: difficulty.displayName,
                importMilliseconds: loadSeconds.milliseconds,
                quantisationMilliseconds: quantisationSeconds.milliseconds,
                middle: generationV2.middleStageTimings,
                tailAdapterMilliseconds: placementInputMeasured.seconds.milliseconds,
                numberPlacementMilliseconds: numberPlacementSeconds.milliseconds,
                exportMilliseconds: exportMeasured.seconds.milliseconds,
                wallClockMilliseconds: (loadSeconds + pipelineWallSeconds).milliseconds
            )
            print(performanceReport.consoleSummary)
        }

        #if DEBUG
        HangTrace.reportRebuildSummary()
        HangTrace.progress(
            "generation v2 wall-clock complete | \(String(format: "%.3fs", pipelineWallSeconds))"
        )
        print(
            """
            [GenerationV2] Summary
            Regions: \(generationV2.regionCount)
            Coverage: complete ownership handed to Number Placement
            Wall-clock: \(String(format: "%.3fs", loadSeconds + pipelineWallSeconds))
            Image: \(image.width) × \(image.height)
            """
        )
        #endif

    }

    /// Persists the generated artwork through `ArtworkRepository`.
    ///
    /// Creates a new `.artwork` package when needed, otherwise updates the
    /// existing one, then writes runtime painting assets. Never produces a
    /// standalone `.jeska` package — Collection Publish is the only `.jeska` path.
    private func persistGeneratedArtworkPackage(
        export: ExportResult,
        previewImage: CGImage,
        artworkTitle: String
    ) async throws {
        guard let artwork = markArtworkGenerated() else {
            #if DEBUG
            print("[ArtworkPersist] Skipping — no session artwork")
            #endif
            return
        }

        let assets = try await PipelineProfiler.measureDetached {
            try ArtworkRuntimeAssetEncoder.encode(
                exportResult: export,
                previewImage: previewImage,
                artworkTitle: artworkTitle
            )
        }.value

        if try artworkRepository.fetch(id: artwork.id) != nil {
            try artworkRepository.update(artwork)
        } else if let sourceURL = workspace.importedImage?.sourceURL {
            try artworkRepository.create(artwork, copyingSourceImageFrom: sourceURL)
        } else {
            try artworkRepository.create(artwork)
        }

        try artworkRepository.saveRuntimeAssets(assets, for: artwork.id)
        Task {
            await ThumbnailProvider.shared.invalidate(artworkID: artwork.id)
        }

        completedGenerationArtwork = artwork

        #if DEBUG
        print("[ArtworkPersist] Saved generated artwork \(artwork.id)")
        #endif
    }

    /// Persists Engine 3 runtime assets through `ArtworkRepository`.
    ///
    /// Maps already-produced `ArtworkRuntimeAssets`. Does not create
    /// `ExportResult` and does not call `ArtworkRuntimeAssetEncoder`.
    private func persistGeneratedArtworkRuntimeAssets(
        assets: ArtworkRuntimeAssets
    ) async throws {
        guard let artwork = markArtworkGenerated() else {
            #if DEBUG
            print("[ArtworkPersist] Skipping — no session artwork")
            #endif
            return
        }

        if try artworkRepository.fetch(id: artwork.id) != nil {
            try artworkRepository.update(artwork)
        } else if let sourceURL = workspace.importedImage?.sourceURL {
            try artworkRepository.create(artwork, copyingSourceImageFrom: sourceURL)
        } else {
            try artworkRepository.create(artwork)
        }

        try artworkRepository.saveRuntimeAssets(assets, for: artwork.id)
        Task {
            await ThumbnailProvider.shared.invalidate(artworkID: artwork.id)
        }

        completedGenerationArtwork = artwork

        #if DEBUG
        print("[ArtworkPersist] Saved Engine 3 generated artwork \(artwork.id)")
        #endif
    }

    /// Prefer the imported filename; fall back to the stable artwork identifier.
    private nonisolated static func artworkTitle(for artwork: ImportedImage) -> String {
        if let sourceURL = artwork.sourceURL {
            let name = sourceURL.deletingPathExtension().lastPathComponent
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !name.isEmpty {
                return name
            }
        }
        return artwork.id.uuidString
    }

    /// Builds a domain Artwork whose identity matches the session ImportedImage.
    private nonisolated static func makeArtwork(from imported: ImportedImage) -> Artwork {
        let originalFilename = imported.sourceURL?.lastPathComponent
        return Artwork(
            id: imported.id,
            name: artworkTitle(for: imported),
            asset: ArtworkAsset(
                originalFilename: originalFilename,
                sourceImageIdentifier: imported.id
            )
        )
    }

    private func assignError(_ error: Error) {
        let message = error.localizedDescription

        if quantisationResult == nil {
            quantisationErrorMessage = message
        } else if segmentationResult == nil {
            segmentationErrorMessage = message
            clearPipelineOutputs()
        } else if optimisationResult == nil {
            optimisationErrorMessage = message
            simplificationResult = nil
            optimisationResult = nil
            numberPlacementResult = nil
            paletteAssignmentResult = nil
            exportResult = nil
            paintByNumberPreviewImage = nil
            regionQualityReport = nil
            lastGenerationDuration = nil
            generationDiagnostics = nil
        } else if numberPlacementResult == nil {
            numberPlacementErrorMessage = message
            numberPlacementResult = nil
            paletteAssignmentResult = nil
            exportResult = nil
            paintByNumberPreviewImage = nil
            regionQualityReport = nil
            lastGenerationDuration = nil
            generationDiagnostics = nil
        } else if paletteAssignmentResult == nil {
            paletteAssignmentErrorMessage = message
            paletteAssignmentResult = nil
            exportResult = nil
            paintByNumberPreviewImage = nil
            regionQualityReport = nil
            lastGenerationDuration = nil
            generationDiagnostics = nil
        } else {
            exportErrorMessage = message
            exportResult = nil
            paintByNumberPreviewImage = nil
            regionQualityReport = nil
            lastGenerationDuration = nil
            generationDiagnostics = nil
        }
    }

    private static func diagnosticsConsoleSummary(_ diagnostics: GenerationDiagnostics) -> String {
        let mismatchLine = diagnostics.hasProfilingMismatch
            ? "⚠ Profiling mismatch detected"
            : "Profiling check: OK"

        let longest = diagnostics.longestStage.map {
            "\($0.name) · \(GenerationDiagnostics.formatSeconds($0.seconds))"
        } ?? "n/a"
        let shortest = diagnostics.shortestStage.map {
            "\($0.name) · \(GenerationDiagnostics.formatSeconds($0.seconds))"
        } ?? "n/a"
        let stagePercents = diagnostics.pipelineStageTimings
            .map { "\($0.name): \(GenerationDiagnostics.formatPercent($0.percentOfPipeline))" }
            .joined(separator: " · ")

        return """
        === Generation Diagnostics ===
        Difficulty: \(diagnostics.difficulty.displayName)
        Objective: \(diagnostics.difficultyPrimaryObjective)
        Strategy: \(diagnostics.difficultyStrategySummary)
        Merge: score ≥ \(String(format: "%.2f", diagnostics.difficultyMinimumMergeScore)) · tiny < \(diagnostics.difficultyMinimumPaintablePixels)px · passes ≤ \(diagnostics.difficultyMaximumPasses)
        Image: \(diagnostics.imageWidth) × \(diagnostics.imageHeight) (\(diagnostics.totalPixels) px)
        Load: \(diagnostics.imageLoadSeconds.map(GenerationDiagnostics.formatSeconds) ?? "n/a")
        Quantisation: \(GenerationDiagnostics.formatSeconds(diagnostics.quantisationSeconds))
        Segmentation: \(GenerationDiagnostics.formatSeconds(diagnostics.segmentationSeconds))
        Simplification: \(GenerationDiagnostics.formatSeconds(diagnostics.simplificationSeconds))
        Optimisation: \(GenerationDiagnostics.formatSeconds(diagnostics.optimisationSeconds))
        Number Placement: \(GenerationDiagnostics.formatSeconds(diagnostics.numberPlacementSeconds))
        Palette: \(GenerationDiagnostics.formatSeconds(diagnostics.paletteAssignmentSeconds))
        Export: \(GenerationDiagnostics.formatSeconds(diagnostics.exportSeconds))
        Preview: \(GenerationDiagnostics.formatSeconds(diagnostics.previewRenderSeconds))
        ────────────────────
        Performance: longest \(longest) · shortest \(shortest) · avg \(GenerationDiagnostics.formatSeconds(diagnostics.averagePipelineStageSeconds))
        \(stagePercents)
        ────────────────────
        Sum of stages: \(GenerationDiagnostics.formatSeconds(diagnostics.sumOfStageSeconds))
        Wall-clock total: \(GenerationDiagnostics.formatSeconds(diagnostics.wallClockTotalSeconds))
        Difference: \(GenerationDiagnostics.formatSeconds(diagnostics.timingDifferenceSeconds))
        \(mismatchLine)
        Regions: \(diagnostics.initialRegionCount) → \(diagnostics.finalRegionCount)
        Passes: \(diagnostics.optimisationPassCount) · Candidates: \(diagnostics.candidatesEvaluated) · Merged: \(diagnostics.candidatesMerged)
        Importance scoring: avg penalty \(String(format: "%.4f", diagnostics.importanceAveragePenalty)) · rejected \(diagnostics.mergesRejectedDueToImportance) · accepted high \(diagnostics.mergesAcceptedDespiteHighImportance)
        Merge Decision Audit: analysed \(diagnostics.mergeDecisionCandidatesAnalysed) · accepted \(diagnostics.mergeDecisionAccepted) · rejected \(diagnostics.mergeDecisionRejected) · rate \(String(format: "%.1f%%", diagnostics.mergeDecisionAcceptanceRate))
        Colour Compatibility: \(diagnostics.colourCompatibilityStrategy.displayName) · avg \(String(format: "%.3f", diagnostics.colourCompatibilityAverage)) · RGB Δ avg \(String(format: "%.1f", diagnostics.colourCompatibilityAverageRGBDistance)) · legacy avg \(String(format: "%.3f", diagnostics.colourCompatibilityLegacyAverage)) · perceptual avg \(String(format: "%.3f", diagnostics.colourCompatibilityPerceptualAverage))
        Segmentation Pipeline: texture \(diagnostics.segmentationTextureSimplificationExecuted ? "✓" : "–") \(GenerationDiagnostics.formatSeconds(diagnostics.segmentationTextureSimplificationSeconds)) · candidates \(diagnostics.segmentationTextureCandidatesFound) · merges \(diagnostics.segmentationTextureCandidatesMerged) · group \(diagnostics.segmentationPaintabilityGroupingExecuted ? "✓" : "–") \(GenerationDiagnostics.formatSeconds(diagnostics.segmentationPaintabilityGroupingSeconds)) · groups \(diagnostics.segmentationGroupingSuccessfulGroups)/\(diagnostics.segmentationGroupingCandidatesFound) · silhouette \(diagnostics.segmentationSilhouetteProtectionExecuted ? "✓" : "–") \(GenerationDiagnostics.formatSeconds(diagnostics.segmentationSilhouetteProtectionSeconds)) · total \(GenerationDiagnostics.formatSeconds(diagnostics.segmentationPipelineTotalSeconds))
        Paintability Pipeline: noise \(diagnostics.paintabilityNoiseRemovalExecuted ? "✓" : "–") \(GenerationDiagnostics.formatSeconds(diagnostics.paintabilityNoiseRemovalSeconds)) · candidates \(diagnostics.paintabilityNoiseCandidatesFound) · merges \(diagnostics.paintabilityNoiseMergesPerformed) · shape \(diagnostics.paintabilityShapeRecoveryExecuted ? "✓" : "–") \(GenerationDiagnostics.formatSeconds(diagnostics.paintabilityShapeRecoverySeconds)) · candidates \(diagnostics.paintabilityShapeCandidatesAnalysed) · merges \(diagnostics.paintabilityShapeRegionsMerged) · paint \(diagnostics.paintabilityPassExecuted ? "✓" : "–") \(GenerationDiagnostics.formatSeconds(diagnostics.paintabilityPassSeconds)) · difficulty \(diagnostics.paintabilityDifficultyAdjustmentExecuted ? "✓" : "–") \(GenerationDiagnostics.formatSeconds(diagnostics.paintabilityDifficultyAdjustmentSeconds)) · total \(GenerationDiagnostics.formatSeconds(diagnostics.paintabilityPipelineTotalSeconds))
        Palette: \(diagnostics.finalPaletteSize) · Labels: \(diagnostics.labelCount) · Export: \(GenerationDiagnostics.formatBytes(diagnostics.exportPackageByteCount))
        """
    }

    #if DEBUG
    /// Legacy ColouringOptimiser / Paintability verification is V1/V2-only.
    nonisolated static func shouldLaunchLegacyPipelineVerification(
        engineVersion: GenerationEngineVersion
    ) -> Bool {
        engineVersion != .v3
    }

    nonisolated private static func runSegmentationVerificationIfNeeded() {
        do {
            try SmartSegmentationVerification.run()
            try ColouringOptimisationVerification.run()
            try NumberPlacementVerification.run()
            try PaletteAssignmentVerification.run()
            try ExportVerification.run()
            try DifficultyVerification.run()
            try SimplificationVerification.run()
        } catch {
            assertionFailure("Pipeline verification failed: \(error)")
        }
    }
    #endif
}
