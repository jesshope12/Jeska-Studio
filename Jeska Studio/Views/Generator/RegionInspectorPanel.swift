//
//  RegionInspectorPanel.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import SwiftUI

/// Development-only panel showing metadata for the selected paint-by-number region.
struct RegionInspectorPanel: View {
    let snapshot: RegionInspectorSnapshot?
    @Binding var options: RegionInspectorDisplayOptions

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Region Inspector")
                .font(Typography.sectionTitle)

            toggles

            Divider()

            if let snapshot {
                regionDetails(snapshot)
            } else {
                Text("Click a region in the paint-by-number preview.")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: Theme.Layout.inspectorWidth, alignment: .leading)
        .background(Theme.Colors.panelBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
    }

    private var toggles: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Display")
                .font(Typography.captionMedium)
                .foregroundStyle(Theme.Colors.subtleText)

            Toggle("Show outlines", isOn: $options.showOutlines)
            Toggle("Show numbers", isOn: $options.showNumbers)
            Toggle("Show filled colours", isOn: $options.showFilledColours)
            Toggle("Highlight selected region only", isOn: $options.highlightSelectedOnly)
        }
        .toggleStyle(.checkbox)
        .font(Typography.caption)
        .padding(.vertical, 2)
    }

    private func regionDetails(_ snapshot: RegionInspectorSnapshot) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            section("Region") {
                row("Region ID", "\(snapshot.regionID)")
                row("Palette index", "\(snapshot.paletteIndex)")
                row("Paint number", "\(snapshot.paintNumber)")
                colourRow(snapshot)
                row("Pixel count", "\(snapshot.pixelCount)")
            }

            section("Geometry") {
                row(
                    "Bounding box",
                    String(
                        format: "x %.0f y %.0f · %.0f × %.0f",
                        snapshot.boundingBox.origin.x,
                        snapshot.boundingBox.origin.y,
                        snapshot.boundingBox.width,
                        snapshot.boundingBox.height
                    )
                )
                row(
                    "Centroid",
                    String(format: "%.1f, %.1f", snapshot.centroid.x, snapshot.centroid.y)
                )
            }

            section("Number") {
                row("Number placed", snapshot.numberWasPlaced ? "Yes" : "No")
                if let position = snapshot.numberPosition {
                    row(
                        "Number position",
                        String(format: "%.1f, %.1f", position.x, position.y)
                    )
                }
            }

            if snapshot.visualImportance != nil {
                section("Visual Importance") {
                    row(
                        "Overall score",
                        formatComponent(snapshot.visualImportance)
                    )
                    row("Edge strength", formatComponent(snapshot.edgeStrength))
                    row("Colour contrast", formatComponent(snapshot.colourContrast))
                    row("Region size", formatComponent(snapshot.regionSizeScore))
                    row("Shape stability", formatComponent(snapshot.shapeStability))
                    row(
                        "Neighbour consistency",
                        formatComponent(snapshot.neighbourConsistency)
                    )
                }
            }

            if snapshot.removedByNoiseRemoval
                || snapshot.noiseRemovalMergeTargetID != nil
                || !snapshot.absorbedNoiseRegionIDs.isEmpty
            {
                section("Noise Removal") {
                    if snapshot.removedByNoiseRemoval {
                        row("Status", "Removed by Noise Removal")
                    }
                    if let target = snapshot.noiseRemovalMergeTargetID {
                        row("Merge target", "#\(target)")
                    }
                    if let reason = snapshot.noiseRemovalReason {
                        row("Reason", reason)
                    }
                    if let compatibility = snapshot.noiseRemovalColourCompatibility {
                        row(
                            "Colour compatibility",
                            String(format: "%.4f", compatibility)
                        )
                    }
                    if let importance = snapshot.noiseRemovalVisualImportance {
                        row(
                            "Visual importance",
                            String(format: "%.3f", importance)
                        )
                    }
                    if !snapshot.absorbedNoiseRegionIDs.isEmpty {
                        row(
                            "Absorbed noise",
                            snapshot.absorbedNoiseRegionIDs.map(String.init).joined(separator: ", ")
                        )
                    }
                }
            }

            if snapshot.recoveredByShapeRecovery
                || snapshot.shapeRecoveryMergeTargetID != nil
                || !snapshot.absorbedShapeRecoveryRegionIDs.isEmpty
            {
                section("Shape Recovery") {
                    if snapshot.recoveredByShapeRecovery {
                        row("Status", "Recovered by Shape Recovery")
                    }
                    if let target = snapshot.shapeRecoveryMergeTargetID {
                        row("Merge target", "#\(target)")
                    }
                    if let reason = snapshot.shapeRecoveryReason {
                        row("Recovery reason", reason)
                    }
                    if let compatibility = snapshot.shapeRecoveryColourCompatibility {
                        row(
                            "Compatibility",
                            String(format: "%.4f", compatibility)
                        )
                    }
                    if let importance = snapshot.shapeRecoveryVisualImportance {
                        row(
                            "Importance",
                            String(format: "%.3f", importance)
                        )
                    }
                    if !snapshot.absorbedShapeRecoveryRegionIDs.isEmpty {
                        row(
                            "Absorbed fragments",
                            snapshot.absorbedShapeRecoveryRegionIDs.map(String.init).joined(separator: ", ")
                        )
                    }
                }
            }

            if snapshot.textureSimplified
                || snapshot.textureSimplificationMergeTargetID != nil
                || !snapshot.absorbedTextureRegionIDs.isEmpty
            {
                section("Texture Simplification") {
                    if snapshot.textureSimplified {
                        row("Status", "Texture Simplified")
                    }
                    if let target = snapshot.textureSimplificationMergeTargetID {
                        row("Target Region", "#\(target)")
                    }
                    if let compatibility = snapshot.textureSimplificationColourCompatibility {
                        row(
                            "Compatibility",
                            String(format: "%.4f", compatibility)
                        )
                    }
                    if let importance = snapshot.textureSimplificationVisualImportance {
                        row(
                            "Importance",
                            String(format: "%.3f", importance)
                        )
                    }
                    if let reason = snapshot.textureSimplificationReason {
                        row("Reason", reason)
                    }
                    if !snapshot.absorbedTextureRegionIDs.isEmpty {
                        row(
                            "Absorbed texture",
                            snapshot.absorbedTextureRegionIDs.map(String.init).joined(separator: ", ")
                        )
                    }
                }
            }

            if snapshot.groupedByPaintability
                || snapshot.paintabilityGroupingMergeTargetID != nil
                || !snapshot.absorbedPaintabilityGroupedRegionIDs.isEmpty
            {
                section("Paintability Grouping") {
                    if snapshot.groupedByPaintability {
                        row("Status", "Grouped by Paintability")
                    }
                    if let target = snapshot.paintabilityGroupingMergeTargetID {
                        row("Target Region", "#\(target)")
                    }
                    if let compatibility = snapshot.paintabilityGroupingColourCompatibility {
                        row(
                            "Compatibility",
                            String(format: "%.4f", compatibility)
                        )
                    }
                    if let importance = snapshot.paintabilityGroupingVisualImportance {
                        row(
                            "Importance",
                            String(format: "%.3f", importance)
                        )
                    }
                    if let reason = snapshot.paintabilityGroupingReason {
                        row("Reason", reason)
                    }
                    if !snapshot.absorbedPaintabilityGroupedRegionIDs.isEmpty {
                        row(
                            "Absorbed groups",
                            snapshot.absorbedPaintabilityGroupedRegionIDs
                                .map(String.init)
                                .joined(separator: ", ")
                        )
                    }
                }
            }

            if snapshot.mergePass != nil
                || snapshot.mergeScore != nil
                || snapshot.parentRegionID != nil
                || !snapshot.absorbedRegionIDs.isEmpty
            {
                section("Merge") {
                    if let pass = snapshot.mergePass {
                        row("Merge pass", "\(pass)")
                    }
                    if let score = snapshot.mergeScore {
                        row("Merge score", String(format: "%.3f", score))
                    }
                    if let parent = snapshot.parentRegionID {
                        row("Parent region", "\(parent)")
                    }
                    if !snapshot.absorbedRegionIDs.isEmpty {
                        row(
                            "Absorbed",
                            snapshot.absorbedRegionIDs.map(String.init).joined(separator: ", ")
                        )
                    }
                }
            }

            if !snapshot.mergeCandidates.isEmpty {
                section("Merge Candidates") {
                    row("Candidates", "\(snapshot.mergeCandidates.count)")
                    ForEach(snapshot.mergeCandidates) { candidate in
                        VStack(alignment: .leading, spacing: 1) {
                            row(
                                "Neighbour #\(candidate.neighbourRegionID)",
                                candidate.accepted ? "Accepted" : "Rejected"
                            )
                            row(
                                "Final score",
                                String(format: "%.4f", candidate.finalScore)
                            )
                            if let compatibility = candidate.normalisedCompatibility {
                                row(
                                    "Colour compatibility",
                                    String(format: "%.4f", compatibility)
                                )
                            }
                            if let redA = candidate.redA,
                               let greenA = candidate.greenA,
                               let blueA = candidate.blueA,
                               let redB = candidate.redB,
                               let greenB = candidate.greenB,
                               let blueB = candidate.blueB
                            {
                                colourPairRow(
                                    label: "Colour A",
                                    red: redA,
                                    green: greenA,
                                    blue: blueA,
                                    paletteIndex: candidate.paletteIndexA
                                )
                                colourPairRow(
                                    label: "Colour B",
                                    red: redB,
                                    green: greenB,
                                    blue: blueB,
                                    paletteIndex: candidate.paletteIndexB
                                )
                            }
                            if let distance = candidate.rgbDistance {
                                row("RGB distance", "\(distance)")
                            }
                            if let hue = candidate.hueDifference {
                                row("Hue Δ", String(format: "%.1f°", hue))
                            }
                            if let saturation = candidate.saturationDifference {
                                row("Saturation Δ", String(format: "%.3f", saturation))
                            }
                            if let brightness = candidate.brightnessDifference {
                                row("Brightness Δ", String(format: "%.3f", brightness))
                            }
                            row(
                                "Importance penalty",
                                String(format: "%.4f", candidate.importancePenalty)
                            )
                            if let reason = candidate.primaryRejectionReason {
                                row("Rejection", reason.displayName)
                            }
                            row("Pass", "\(candidate.passIndex)")
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
    }

    private func colourPairRow(
        label: String,
        red: UInt8,
        green: UInt8,
        blue: UInt8,
        paletteIndex: Int?
    ) -> some View {
        HStack(alignment: .center, spacing: Theme.Spacing.xs) {
            Text(label)
                .font(Typography.caption)
                .foregroundStyle(Theme.Colors.subtleText)
            Spacer(minLength: Theme.Spacing.sm)
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(
                    red: Double(red) / 255,
                    green: Double(green) / 255,
                    blue: Double(blue) / 255
                ))
                .frame(width: 14, height: 14)
                .overlay(
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(Theme.Colors.panelBorder, lineWidth: 1)
                )
            let indexText = paletteIndex.map { "#\($0) · " } ?? ""
            Text("\(indexText)\(red), \(green), \(blue)")
                .font(Typography.caption)
                .monospacedDigit()
        }
    }

    private func formatComponent(_ value: Double?) -> String {
        guard let value else { return "—" }
        return String(format: "%.3f", value)
    }

    private func colourRow(_ snapshot: RegionInspectorSnapshot) -> some View {
        HStack(alignment: .center, spacing: Theme.Spacing.xs) {
            Text("RGB colour")
                .font(Typography.caption)
                .foregroundStyle(Theme.Colors.subtleText)
            Spacer(minLength: Theme.Spacing.sm)
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(
                    red: Double(snapshot.red) / 255,
                    green: Double(snapshot.green) / 255,
                    blue: Double(snapshot.blue) / 255
                ))
                .frame(width: 14, height: 14)
                .overlay(
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(Theme.Colors.panelBorder, lineWidth: 1)
                )
            Text("\(snapshot.red), \(snapshot.green), \(snapshot.blue)")
                .font(Typography.caption)
                .monospacedDigit()
        }
    }

    private func section(
        _ title: String,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(Typography.captionMedium)
                .foregroundStyle(Theme.Colors.subtleText)
            content()
        }
        .padding(.vertical, 2)
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .font(Typography.caption)
                .foregroundStyle(Theme.Colors.subtleText)
            Spacer(minLength: Theme.Spacing.sm)
            Text(value)
                .font(Typography.caption)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
        }
    }
}

#Preview {
    RegionInspectorPanel(
        snapshot: RegionInspectorSnapshot(
            regionID: 42,
            paletteIndex: 3,
            paintNumber: 7,
            red: 220,
            green: 80,
            blue: 60,
            pixelCount: 1840,
            boundingBox: CGRect(x: 120, y: 80, width: 64, height: 48),
            centroid: CGPoint(x: 148.2, y: 102.5),
            numberWasPlaced: true,
            numberPosition: CGPoint(x: 147, y: 101),
            mergePass: 2,
            mergeScore: 0.812,
            parentRegionID: nil,
            absorbedRegionIDs: [18, 21],
            visualImportance: 0.784,
            edgeStrength: 0.612,
            colourContrast: 0.705,
            regionSizeScore: 0.938,
            shapeStability: 0.721,
            neighbourConsistency: 0.668,
            mergeCandidates: [
                RegionMergeCandidateInspection(
                    neighbourRegionID: 41,
                    finalScore: 0.412,
                    accepted: false,
                    primaryRejectionReason: .colourCompatibilityFailed,
                    importancePenalty: 0.092,
                    passIndex: 1,
                    candidateID: "p1:41-42",
                    paletteIndexA: 3,
                    paletteIndexB: 7,
                    redA: 220,
                    greenA: 80,
                    blueA: 60,
                    redB: 40,
                    greenB: 120,
                    blueB: 200,
                    rgbDistance: 198,
                    hueDifference: 142.5,
                    saturationDifference: 0.12,
                    brightnessDifference: 0.08,
                    normalisedCompatibility: 0.0
                ),
                RegionMergeCandidateInspection(
                    neighbourRegionID: 55,
                    finalScore: 0.781,
                    accepted: true,
                    primaryRejectionReason: nil,
                    importancePenalty: 0.031,
                    passIndex: 2,
                    candidateID: "p2:42-55",
                    paletteIndexA: 3,
                    paletteIndexB: 3,
                    redA: 220,
                    greenA: 80,
                    blueA: 60,
                    redB: 220,
                    greenB: 80,
                    blueB: 60,
                    rgbDistance: 0,
                    hueDifference: 0,
                    saturationDifference: 0,
                    brightnessDifference: 0,
                    normalisedCompatibility: 1.0
                ),
            ],
            removedByNoiseRemoval: false,
            noiseRemovalMergeTargetID: nil,
            noiseRemovalReason: nil,
            noiseRemovalColourCompatibility: nil,
            noiseRemovalVisualImportance: 0.784,
            absorbedNoiseRegionIDs: [91, 94],
            recoveredByShapeRecovery: true,
            shapeRecoveryMergeTargetID: 12,
            shapeRecoveryReason: "Enclosed interior fragment",
            shapeRecoveryColourCompatibility: 0.864,
            shapeRecoveryVisualImportance: 0.214,
            absorbedShapeRecoveryRegionIDs: [],
            textureSimplified: false,
            textureSimplificationMergeTargetID: nil,
            textureSimplificationReason: nil,
            textureSimplificationColourCompatibility: nil,
            textureSimplificationVisualImportance: nil,
            absorbedTextureRegionIDs: [201, 204],
            groupedByPaintability: true,
            paintabilityGroupingMergeTargetID: 12,
            paintabilityGroupingReason: "Weak tonal variation",
            paintabilityGroupingColourCompatibility: 0.834,
            paintabilityGroupingVisualImportance: 0.198,
            absorbedPaintabilityGroupedRegionIDs: []
        ),
        options: .constant(.default)
    )
    .padding()
}
