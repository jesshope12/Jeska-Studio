//
//  RegionQualityOverlay.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import SwiftUI

/// Optional Studio overlay that tints the paint-by-number preview by region quality.
///
/// When `showHeatmap` is false, the stock preview is shown unchanged.
struct RegionQualityOverlay: View {
    let stockImage: CGImage?
    let labelMap: RegionLabelMap?
    let report: RegionQualityReport?
    let showHeatmap: Bool

    @State private var heatmapImage: CGImage?
    @State private var renderGeneration = 0

    private var displayedImage: CGImage? {
        if showHeatmap {
            heatmapImage ?? stockImage
        } else {
            stockImage
        }
    }

    var body: some View {
        Group {
            if let displayedImage {
                Image(decorative: displayedImage, scale: 1, orientation: .up)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else {
                Color.clear
            }
        }
        .onChange(of: showHeatmap) { _, _ in
            scheduleRender()
        }
        .onChange(of: stockImage.map(ObjectIdentifier.init)) { _, _ in
            heatmapImage = nil
            scheduleRender()
        }
        .onChange(of: report?.totalRegions) { _, _ in
            scheduleRender()
        }
        .onAppear {
            scheduleRender()
        }
    }

    private func scheduleRender() {
        guard showHeatmap,
              let stockImage,
              let labelMap,
              let report
        else {
            heatmapImage = nil
            return
        }

        renderGeneration += 1
        let generation = renderGeneration

        Task.detached(priority: .userInitiated) {
            let image = try? RegionQualityOverlayRenderer.render(
                stockPreview: stockImage,
                labelMap: labelMap,
                report: report
            )
            await MainActor.run {
                guard generation == renderGeneration else { return }
                heatmapImage = image
            }
        }
    }
}
