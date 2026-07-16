//
//  InteractivePaintByNumberPreview.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import SwiftUI

/// Clickable paint-by-number preview used by the development Region Inspector.
struct InteractivePaintByNumberPreview: View {
    let stockImage: CGImage?
    let exportResult: ExportResult?
    let regionQualityReport: RegionQualityReport?
    let showQualityHeatmap: Bool
    @Binding var selectedRegionID: UInt32?
    @Binding var options: RegionInspectorDisplayOptions

    @State private var baseImage: CGImage?
    @State private var displayImage: CGImage?
    @State private var renderGeneration = 0

    private var displayedImage: CGImage? {
        displayImage ?? baseImage ?? stockImage
    }

    var body: some View {
        Group {
            if let displayedImage {
                GeometryReader { geometry in
                    Image(decorative: displayedImage, scale: 1, orientation: .up)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(
                            width: geometry.size.width,
                            height: geometry.size.height
                        )
                        .contentShape(Rectangle())
                        .onTapGesture { location in
                            handleTap(at: location, containerSize: geometry.size)
                        }
                }
            } else {
                Color.clear
            }
        }
        .onChange(of: selectedRegionID) { _, _ in
            scheduleRender()
        }
        .onChange(of: options) { _, _ in
            scheduleRender()
        }
        .onChange(of: showQualityHeatmap) { _, _ in
            scheduleRender()
        }
        .onChange(of: stockImage.map(ObjectIdentifier.init)) { _, _ in
            selectedRegionID = nil
            baseImage = nil
            displayImage = nil
            scheduleRender()
        }
        .onChange(of: regionQualityReport?.totalRegions) { _, _ in
            scheduleRender()
        }
        .onAppear {
            scheduleRender()
        }
    }

    private func handleTap(at location: CGPoint, containerSize: CGSize) {
        guard let exportResult else {
            selectedRegionID = nil
            return
        }

        let package = exportResult.package
        let hit = RegionHitTesting.regionID(
            at: location,
            containerSize: containerSize,
            imageWidth: package.width,
            imageHeight: package.height,
            labelMap: exportResult.paletteAssignment.labelMap
        )
        selectedRegionID = hit
    }

    private func scheduleRender() {
        guard let exportResult, let stockImage else {
            baseImage = nil
            displayImage = nil
            return
        }

        renderGeneration += 1
        let generation = renderGeneration
        let package = exportResult.package
        let labelMap = exportResult.paletteAssignment.labelMap
        let regions = exportResult.paletteAssignment.regions
        let options = options
        let selectedRegionID = selectedRegionID
        let showQualityHeatmap = showQualityHeatmap
        let regionQualityReport = regionQualityReport
        let selectedBounds = selectedRegionID.flatMap { id in
            regions.first(where: { $0.id == id })?.boundingBox
        }

        let needsInspectorPass = selectedRegionID != nil || !options.matchesStockPreview
        let needsHeatmap = showQualityHeatmap && regionQualityReport != nil

        if !needsInspectorPass && !needsHeatmap {
            baseImage = stockImage
            displayImage = stockImage
            return
        }

        Task.detached(priority: .userInitiated) {
            var working = stockImage

            if needsHeatmap, let regionQualityReport {
                if let heatmap = try? RegionQualityOverlayRenderer.render(
                    stockPreview: stockImage,
                    labelMap: labelMap,
                    report: regionQualityReport
                ) {
                    working = heatmap
                }
            }

            let finalImage: CGImage?
            if needsInspectorPass {
                if options.matchesStockPreview,
                   let selectedRegionID
                {
                    finalImage = try? PaintByNumberPreviewRenderer.overlaySelection(
                        on: working,
                        labelMap: labelMap,
                        selectedRegionID: selectedRegionID,
                        selectedBoundingBox: selectedBounds
                    )
                } else {
                    // Rebuild from package with inspector options, then optionally
                    // re-apply heatmap so quality colours survive option changes.
                    let inspected = try? PaintByNumberPreviewRenderer.render(
                        package: package,
                        labelMap: labelMap,
                        options: options,
                        selectedRegionID: selectedRegionID,
                        selectedBoundingBox: selectedBounds
                    )
                    if needsHeatmap,
                       let inspected,
                       let regionQualityReport,
                       let heatmapped = try? RegionQualityOverlayRenderer.render(
                           stockPreview: inspected,
                           labelMap: labelMap,
                           report: regionQualityReport
                       )
                    {
                        finalImage = heatmapped
                    } else {
                        finalImage = inspected
                    }
                }
            } else {
                finalImage = working
            }

            await MainActor.run {
                guard generation == renderGeneration else { return }
                baseImage = working
                displayImage = finalImage ?? working
            }
        }
    }
}
