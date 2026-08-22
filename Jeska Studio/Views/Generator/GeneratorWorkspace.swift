//
//  GeneratorWorkspace.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import SwiftUI
import UniformTypeIdentifiers

/// The primary generator workspace for Jeska Studio.
///
/// When opened from the Artwork Library or Collection Manager, generation
/// persists the `.artwork` package through `ArtworkRepository` and returns
/// via `onGenerationCompleted`. Standalone `.jeska` export is not available —
/// only Collection Publish produces `.jeska` packages.
struct GeneratorWorkspace: View {
    /// Optional library session — seeds an existing artwork for generation.
    let session: ArtworkGeneratorSession?
    /// Called after successful generation once the `.artwork` package is saved.
    let onGenerationCompleted: ((Artwork) -> Void)?
    let onCancel: (() -> Void)?

    @State private var viewModel = GeneratorViewModel()
    @State private var isShowingImporter = false
    @State private var selectedRegionID: UInt32?
    @State private var regionInspectorOptions = RegionInspectorDisplayOptions.default
    @State private var showRegionQualityHeatmap = false
    @State private var didSeedSession = false

    private var isLibrarySession: Bool { session != nil }

    init(
        session: ArtworkGeneratorSession? = nil,
        onGenerationCompleted: ((Artwork) -> Void)? = nil,
        onCancel: (() -> Void)? = nil
    ) {
        self.session = session
        self.onGenerationCompleted = onGenerationCompleted
        self.onCancel = onCancel
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                header

                HStack(spacing: Theme.Spacing.md) {
                    if isLibrarySession {
                        if let onCancel {
                            Button("Close", action: onCancel)
                        }
                    } else {
                        Button("Import Artwork") {
                            isShowingImporter = true
                        }
                    }

                    if viewModel.isGenerating {
                        ProgressView()
                            .controlSize(.small)
                        Text("Generating…")
                            .font(Typography.caption)
                            .foregroundStyle(Theme.Colors.subtleText)
                    }
                }

                if viewModel.isEngine3Generation {
                    engine3GenerationInfo
                } else {
                    colourCountControls
                    difficultyControls

                    if PipelineProfiling.isEnabled {
                        colourCompatibilityStrategyControls
                    }
                }

                if PipelineProfiling.isEnabled {
                    GenerationDiagnosticsPanel(
                        diagnostics: viewModel.generationDiagnostics,
                        history: viewModel.generationDiagnosticsHistory,
                        onClearHistory: {
                            viewModel.clearGenerationDiagnosticsHistory()
                        }
                    )
                }

                if BenchmarkSuite.isEnabled {
                    BenchmarkPanel(
                        report: viewModel.benchmarkReport,
                        mergeQualitySummary: viewModel.mergeQualityBenchmarkSummary,
                        numberPlacementSummary: viewModel.numberPlacementBenchmarkSummary,
                        difficultySummary: viewModel.difficultyBenchmarkSummary
                    )
                }

                ArtworkPreviewPair(
                    original: viewModel.workspace.importedImage?.cgImage,
                    quantised: viewModel.quantisationResult?.quantisedImage,
                    paintByNumber: viewModel.paintByNumberPreviewImage,
                    isQuantising: viewModel.isQuantising,
                    isGeneratingPreview: viewModel.isSegmenting
                        || viewModel.isOptimising
                        || viewModel.isPlacingNumbers
                        || viewModel.isAssigningPalette
                        || viewModel.isExporting,
                    palette: viewModel.exportResult?.package.palette
                        ?? viewModel.engine3DisplayPalette,
                    coloursUsed: viewModel.exportResult?.package.metadata.paletteSize
                        ?? viewModel.engine3PhysicalColourCount,
                    regionCount: viewModel.exportResult?.package.metadata.regionCount
                        ?? viewModel.engine3PhysicalRegionCount,
                    regionsBefore: viewModel.optimisationResult?.optimisationReport.regionsBefore
                        ?? viewModel.segmentationResult?.regionCount,
                    passesCompleted: viewModel.optimisationResult?.optimisationReport.passesCompleted,
                    generationDuration: viewModel.lastGenerationDuration,
                    exportVersion: viewModel.exportResult?.package.exportVersion,
                    engineVersion: viewModel.exportResult?.package.engineVersion,
                    regionInspector: RegionInspector.isEnabled
                        ? RegionInspectorContext(
                            exportResult: viewModel.exportResult,
                            optimisationReport: viewModel.optimisationResult?.optimisationReport,
                            importanceCache: viewModel.simplificationResult?.cache,
                            segmentationPipeline: viewModel.segmentationResult?.paintabilitySegmentationPipeline,
                            selectedRegionID: $selectedRegionID,
                            options: $regionInspectorOptions
                        )
                        : nil,
                    regionQualityReport: viewModel.regionQualityReport,
                    regionQualityLabelMap: viewModel.optimisationResult?.labelMap
                        ?? viewModel.exportResult?.paletteAssignment.labelMap,
                    showRegionQualityHeatmap: $showRegionQualityHeatmap
                )
            }
            .padding(Theme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.workspaceBackground)
        .onAppear {
            seedSessionIfNeeded()
        }
        .onChange(of: viewModel.exportResult?.package.timestamp) { _, _ in
            selectedRegionID = nil
        }
        .onChange(of: viewModel.completedGenerationArtwork?.id) { _, newID in
            guard newID != nil,
                  let artwork = viewModel.completedGenerationArtwork
            else { return }
            viewModel.acknowledgeGenerationCompletion()
            onGenerationCompleted?(artwork)
        }
        .fileImporter(
            isPresented: $isShowingImporter,
            allowedContentTypes: ImageImportService.supportedContentTypes,
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                viewModel.importArtwork(from: url)
            }
        }
        .alert(
            "Unable to Import Image",
            isPresented: importErrorIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissImportError()
            }
        } message: {
            Text(viewModel.importErrorMessage ?? "")
        }
        .alert(
            viewModel.isEngine3Generation ? "Generation Failed" : "Quantisation Failed",
            isPresented: quantisationErrorIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissQuantisationError()
            }
        } message: {
            Text(viewModel.quantisationErrorMessage ?? "")
        }
        .alert(
            "Segmentation Failed",
            isPresented: segmentationErrorIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissSegmentationError()
            }
        } message: {
            Text(viewModel.segmentationErrorMessage ?? "")
        }
        .alert(
            "Optimisation Failed",
            isPresented: optimisationErrorIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissOptimisationError()
            }
        } message: {
            Text(viewModel.optimisationErrorMessage ?? "")
        }
        .alert(
            "Number Placement Failed",
            isPresented: numberPlacementErrorIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissNumberPlacementError()
            }
        } message: {
            Text(viewModel.numberPlacementErrorMessage ?? "")
        }
        .alert(
            "Palette Assignment Failed",
            isPresented: paletteAssignmentErrorIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissPaletteAssignmentError()
            }
        } message: {
            Text(viewModel.paletteAssignmentErrorMessage ?? "")
        }
        .alert(
            "Save Failed",
            isPresented: exportErrorIsPresented
        ) {
            Button("OK", role: .cancel) {
                viewModel.dismissExportError()
            }
        } message: {
            Text(viewModel.exportErrorMessage ?? "")
        }
    }

    private func seedSessionIfNeeded() {
        guard !didSeedSession, let session else { return }
        didSeedSession = true
        viewModel.loadExistingArtwork(
            session.artwork,
            importedImage: session.importedImage,
            autoGenerate: true
        )
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(isLibrarySession ? session?.artwork.name ?? "Generate Artwork" : "Jeska Studio")
                .font(Typography.heroTitle)

            Text(
                isLibrarySession
                    ? "Generate paint-by-number artwork. Results save to the Artwork Library automatically."
                    : viewModel.isEngine3Generation
                        ? "Generation Engine 3 — physical paint-by-number pipeline"
                        : "Engines 1–6 — Full paint-by-number pipeline"
            )
                .font(Typography.heroSubtitle)
                .foregroundStyle(Theme.Colors.subtleText)
        }
    }

    private var engine3GenerationInfo: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Generation Engine 3")
                .font(Typography.body)

            Text(
                "Colour count, Difficulty, and colour compatibility are Engine 1/2 settings and are not inputs to Engine 3."
            )
            .font(Typography.caption)
            .foregroundStyle(Theme.Colors.subtleText)

            if let colourCount = viewModel.engine3PhysicalColourCount {
                Text("Physical colours: \(colourCount)")
                    .font(Typography.body)
            } else {
                Text("Physical colour count is produced by generation, not selected beforehand.")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
            }
        }
        .frame(maxWidth: 420, alignment: .leading)
    }

    private var colourCountControls: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Colours: \(viewModel.colourCount)")
                .font(Typography.body)

            Slider(
                value: Binding(
                    get: {
                        Double(viewModel.colourCount)
                    },
                    set: { newValue in
                        viewModel.colourCount = Int(newValue.rounded())
                    }
                ),
                in: Double(ColourQuantisationInput.minimumColourCount)...Double(ColourQuantisationInput.maximumColourCount),
                step: 1
            )
            .disabled(viewModel.workspace.importedImage == nil)
        }
        .frame(maxWidth: 360, alignment: .leading)
    }

    private var difficultyControls: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Difficulty")
                .font(Typography.body)

            Picker("Difficulty", selection: $viewModel.difficulty) {
                ForEach(Difficulty.allCases) { difficulty in
                    Text(difficulty.displayName).tag(difficulty)
                }
            }
            .pickerStyle(.segmented)
            .disabled(viewModel.workspace.importedImage == nil)
            .frame(maxWidth: 360, alignment: .leading)

            Text(viewModel.difficulty.detail)
                .font(Typography.caption)
                .foregroundStyle(Theme.Colors.subtleText)
        }
    }

    private var colourCompatibilityStrategyControls: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Colour Compatibility (A/B)")
                .font(Typography.body)

            Picker(
                "Colour Compatibility",
                selection: $viewModel.colourCompatibilityStrategy
            ) {
                ForEach(ColourCompatibilityStrategy.allCases) { strategy in
                    Text(strategy.displayName).tag(strategy)
                }
            }
            .pickerStyle(.segmented)
            .disabled(viewModel.workspace.importedImage == nil)
            .frame(maxWidth: 420, alignment: .leading)

            Text(viewModel.colourCompatibilityStrategy.shortDescription)
                .font(Typography.caption)
                .foregroundStyle(Theme.Colors.subtleText)
        }
    }

    private var importErrorIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.importErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissImportError()
                }
            }
        )
    }

    private var quantisationErrorIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.quantisationErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissQuantisationError()
                }
            }
        )
    }

    private var segmentationErrorIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.segmentationErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissSegmentationError()
                }
            }
        )
    }

    private var optimisationErrorIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.optimisationErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissOptimisationError()
                }
            }
        )
    }

    private var numberPlacementErrorIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.numberPlacementErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissNumberPlacementError()
                }
            }
        )
    }

    private var paletteAssignmentErrorIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.paletteAssignmentErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissPaletteAssignmentError()
                }
            }
        )
    }

    private var exportErrorIsPresented: Binding<Bool> {
        Binding(
            get: { viewModel.exportErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissExportError()
                }
            }
        )
    }
}

#Preview {
    GeneratorWorkspace()
        .frame(
            width: Theme.Window.defaultWidth,
            height: Theme.Window.defaultHeight
        )
}
