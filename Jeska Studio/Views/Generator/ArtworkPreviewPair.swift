//
//  ArtworkPreviewPair.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import SwiftUI

/// Displays the original, quantised, and paint-by-number previews.
struct ArtworkPreviewPair: View {
    let original: CGImage?
    let quantised: CGImage?
    let paintByNumber: CGImage?
    let isQuantising: Bool
    let isGeneratingPreview: Bool
    let palette: [ExportedPaletteColour]
    let coloursUsed: Int?
    let regionCount: Int?
    let regionsBefore: Int?
    let passesCompleted: Int?
    let generationDuration: TimeInterval?
    let exportVersion: String?
    let engineVersion: String?

    /// When non-nil, the paint-by-number column becomes an interactive Region Inspector target.
    var regionInspector: RegionInspectorContext?
    /// Optional region quality analysis for the heatmap overlay and panel.
    var regionQualityReport: RegionQualityReport?
    /// Label map used when rendering the heatmap without the Region Inspector.
    var regionQualityLabelMap: RegionLabelMap?
    @Binding var showRegionQualityHeatmap: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            HStack(alignment: .top, spacing: Theme.Spacing.lg) {
                previewColumn(title: "Original", image: original)

                previewColumn(
                    title: isQuantising ? "Quantised (processing…)" : "Quantised",
                    image: quantised
                )

                paintByNumberColumn
            }

            HStack(alignment: .top, spacing: Theme.Spacing.lg) {
                if let regionInspector, RegionInspector.isEnabled {
                    RegionInspectorPanel(
                        snapshot: regionInspector.snapshot,
                        options: regionInspector.options
                    )
                }

                RegionQualityPanel(
                    report: regionQualityReport,
                    showHeatmap: $showRegionQualityHeatmap
                )
            }

            if !palette.isEmpty || generationSummary != nil {
                HStack(alignment: .top, spacing: Theme.Spacing.lg) {
                    if !palette.isEmpty {
                        palettePanel
                    }

                    if let generationSummary {
                        generationSummaryPanel(generationSummary)
                    }
                }
            }
        }
    }

    private var paintByNumberColumn: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(paintByNumberTitle)
                .font(Typography.sectionTitle)

            Group {
                if let regionInspector, RegionInspector.isEnabled, paintByNumber != nil {
                    InteractivePaintByNumberPreview(
                        stockImage: paintByNumber,
                        exportResult: regionInspector.exportResult,
                        regionQualityReport: regionQualityReport,
                        showQualityHeatmap: showRegionQualityHeatmap,
                        selectedRegionID: regionInspector.selectedRegionID,
                        options: regionInspector.options
                    )
                    .frame(maxHeight: 320)
                } else if let paintByNumber {
                    RegionQualityOverlay(
                        stockImage: paintByNumber,
                        labelMap: regionQualityLabelMap,
                        report: regionQualityReport,
                        showHeatmap: showRegionQualityHeatmap
                    )
                    .frame(maxHeight: 320)
                } else {
                    ContentUnavailableView(
                        paintByNumberPlaceholderTitle,
                        systemImage: "paintpalette",
                        description: Text(paintByNumberPlaceholderDescription)
                    )
                }
            }
            .frame(maxWidth: .infinity, minHeight: 320, maxHeight: 360)
            .background(Theme.Colors.panelBackground)
            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
        }
        .frame(maxWidth: .infinity)
    }

    private var palettePanel: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Palette")
                .font(Typography.sectionTitle)

            LazyVGrid(
                columns: [
                    GridItem(.adaptive(minimum: 140), spacing: Theme.Spacing.sm)
                ],
                alignment: .leading,
                spacing: Theme.Spacing.sm
            ) {
                ForEach(palette, id: \.paintNumber) { entry in
                    HStack(spacing: Theme.Spacing.sm) {
                        RoundedRectangle(cornerRadius: Theme.CornerRadius.sm)
                            .fill(Color(
                                red: Double(entry.red) / 255,
                                green: Double(entry.green) / 255,
                                blue: Double(entry.blue) / 255
                            ))
                            .frame(width: 28, height: 28)
                            .overlay(
                                RoundedRectangle(cornerRadius: Theme.CornerRadius.sm)
                                    .stroke(Theme.Colors.panelBorder, lineWidth: Theme.Layout.panelBorderWidth)
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Paint \(entry.paintNumber)")
                                .font(Typography.panelLabel)

                            Text("RGB \(entry.red), \(entry.green), \(entry.blue)")
                                .font(Typography.caption)
                                .foregroundStyle(Theme.Colors.subtleText)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.Colors.panelBackground)
            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func generationSummaryPanel(_ summary: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Generation Summary")
                .font(Typography.sectionTitle)

            Text(summary)
                .font(Typography.caption)
                .foregroundStyle(Theme.Colors.subtleText)
                .padding(Theme.Spacing.md)
                .frame(maxWidth: 320, alignment: .leading)
                .background(Theme.Colors.panelBackground)
                .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
        }
    }

    private var paintByNumberTitle: String {
        if isGeneratingPreview {
            "Paint by Number (processing…)"
        } else {
            "Paint by Number"
        }
    }

    private var paintByNumberPlaceholderTitle: String {
        if isQuantising || isGeneratingPreview {
            "Processing"
        } else {
            "No Preview"
        }
    }

    private var paintByNumberPlaceholderDescription: String {
        if isQuantising {
            "Quantising artwork…"
        } else if isGeneratingPreview {
            "Running Engines 2–6…"
        } else {
            "Import artwork to begin."
        }
    }

    private var generationSummary: String? {
        guard coloursUsed != nil || regionCount != nil || exportVersion != nil else {
            return nil
        }

        var lines: [String] = []

        if let coloursUsed {
            lines.append("Colours used: \(coloursUsed)")
        }

        if let regionCount {
            if let regionsBefore, regionsBefore != regionCount {
                lines.append("Regions: \(regionsBefore) → \(regionCount)")
            } else {
                lines.append("Regions: \(regionCount)")
            }
        }

        if let passesCompleted {
            lines.append("Optimisation passes: \(passesCompleted)")
        }

        if let generationDuration {
            lines.append(String(format: "Generation time: %.2fs", generationDuration))
        }

        if let exportVersion {
            if let engineVersion {
                lines.append("Export \(exportVersion) · Engine \(engineVersion)")
            } else {
                lines.append("Export package version: \(exportVersion)")
            }
        }

        return lines.joined(separator: "\n")
    }

    private func previewColumn(title: String, image: CGImage?) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Typography.sectionTitle)

            Group {
                if let image {
                    Image(decorative: image, scale: 1, orientation: .up)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 320)
                } else {
                    ContentUnavailableView(
                        "No Preview",
                        systemImage: "photo",
                        description: Text("Import artwork to begin.")
                    )
                }
            }
            .frame(maxWidth: .infinity, minHeight: 320, maxHeight: 360)
            .background(Theme.Colors.panelBackground)
            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
        }
        .frame(maxWidth: .infinity)
    }
}

/// Bindings and data for the development-only Region Inspector.
struct RegionInspectorContext {
    let exportResult: ExportResult?
    let optimisationReport: OptimisationReport?
    let importanceCache: ImportanceCache?
    let segmentationPipeline: PaintabilitySegmentationPipelineReport?
    var selectedRegionID: Binding<UInt32?>
    var options: Binding<RegionInspectorDisplayOptions>

    var snapshot: RegionInspectorSnapshot? {
        guard let selectedRegionID = selectedRegionID.wrappedValue,
              let exportResult
        else {
            return nil
        }

        return RegionInspectorSnapshotBuilder.snapshot(
            regionID: selectedRegionID,
            paletteAssignment: exportResult.paletteAssignment,
            optimisationReport: optimisationReport,
            importanceCache: importanceCache,
            segmentationPipeline: segmentationPipeline
        )
    }
}

#Preview {
    ArtworkPreviewPair(
        original: nil,
        quantised: nil,
        paintByNumber: nil,
        isQuantising: false,
        isGeneratingPreview: false,
        palette: [
            ExportedPaletteColour(paintNumber: 1, red: 220, green: 80, blue: 60),
            ExportedPaletteColour(paintNumber: 2, red: 40, green: 120, blue: 200)
        ],
        coloursUsed: 2,
        regionCount: 84,
        regionsBefore: 120,
        passesCompleted: 3,
        generationDuration: 1.25,
        exportVersion: "1.0",
        engineVersion: "6.0.0",
        showRegionQualityHeatmap: .constant(false)
    )
    .frame(width: 1200, height: 600)
    .padding()
}
