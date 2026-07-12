//
//  RegionInspectorPanel.swift
//  Huely Studio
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
            neighbourConsistency: 0.668
        ),
        options: .constant(.default)
    )
    .padding()
}
