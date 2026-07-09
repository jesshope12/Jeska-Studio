//
//  ArtworkPreviewPair.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import SwiftUI

/// Displays the original, quantised, and segmented artwork previews.
struct ArtworkPreviewPair: View {
    let original: CGImage?
    let quantised: CGImage?
    let segmented: CGImage?
    let isQuantising: Bool
    let isSegmenting: Bool
    let regionCount: Int?

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.lg) {
            previewColumn(title: "Original", image: original)

            previewColumn(
                title: isQuantising ? "Quantised (processing…)" : "Quantised",
                image: quantised
            )

            segmentedColumn
        }
    }

    private var segmentedColumn: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(segmentedTitle)
                .font(Typography.sectionTitle)

            Group {
                if let segmented {
                    Image(decorative: segmented, scale: 1, orientation: .up)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 320)
                } else {
                    ContentUnavailableView(
                        segmentedPlaceholderTitle,
                        systemImage: "square.grid.3x3",
                        description: Text(segmentedPlaceholderDescription)
                    )
                }
            }
            .frame(maxWidth: .infinity, minHeight: 320, maxHeight: 360)
            .background(Theme.Colors.panelBackground)
            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))

            if let regionCount {
                Text("\(regionCount) regions detected")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var segmentedTitle: String {
        if isSegmenting {
            "Regions (segmenting…)"
        } else {
            "Regions"
        }
    }

    private var segmentedPlaceholderTitle: String {
        if isQuantising || isSegmenting {
            "Processing"
        } else {
            "No Preview"
        }
    }

    private var segmentedPlaceholderDescription: String {
        if isQuantising {
            "Quantising artwork…"
        } else if isSegmenting {
            "Detecting connected regions…"
        } else {
            "Import artwork to begin."
        }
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

#Preview {
    ArtworkPreviewPair(
        original: nil,
        quantised: nil,
        segmented: nil,
        isQuantising: false,
        isSegmenting: false,
        regionCount: nil
    )
    .frame(width: 1200, height: 400)
    .padding()
}
