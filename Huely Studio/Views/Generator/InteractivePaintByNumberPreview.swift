//
//  InteractivePaintByNumberPreview.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import SwiftUI

/// Clickable paint-by-number preview used by the development Region Inspector.
struct InteractivePaintByNumberPreview: View {
    let stockImage: CGImage?
    let exportResult: ExportResult?
    @Binding var selectedRegionID: UInt32?
    @Binding var options: RegionInspectorDisplayOptions

    @State private var inspectorImage: CGImage?
    @State private var renderGeneration = 0

    private var displayedImage: CGImage? {
        if needsInspectorRender {
            inspectorImage ?? stockImage
        } else {
            stockImage
        }
    }

    private var needsInspectorRender: Bool {
        guard exportResult != nil else { return false }
        return selectedRegionID != nil || !options.matchesStockPreview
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
            scheduleInspectorRender()
        }
        .onChange(of: options) { _, _ in
            scheduleInspectorRender()
        }
        .onChange(of: stockImage.map(ObjectIdentifier.init)) { _, _ in
            selectedRegionID = nil
            inspectorImage = nil
            scheduleInspectorRender()
        }
        .onAppear {
            scheduleInspectorRender()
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

    private func scheduleInspectorRender() {
        guard needsInspectorRender,
              let exportResult
        else {
            inspectorImage = nil
            return
        }

        renderGeneration += 1
        let generation = renderGeneration
        let package = exportResult.package
        let labelMap = exportResult.paletteAssignment.labelMap
        let regions = exportResult.paletteAssignment.regions
        let options = options
        let selectedRegionID = selectedRegionID
        let stockImage = stockImage
        let selectedBounds = selectedRegionID.flatMap { id in
            regions.first(where: { $0.id == id })?.boundingBox
        }

        Task.detached(priority: .userInitiated) {
            let image: CGImage?
            if options.matchesStockPreview,
               let selectedRegionID,
               let stockImage
            {
                image = try? PaintByNumberPreviewRenderer.overlaySelection(
                    on: stockImage,
                    labelMap: labelMap,
                    selectedRegionID: selectedRegionID,
                    selectedBoundingBox: selectedBounds
                )
            } else {
                image = try? PaintByNumberPreviewRenderer.render(
                    package: package,
                    labelMap: labelMap,
                    options: options,
                    selectedRegionID: selectedRegionID,
                    selectedBoundingBox: selectedBounds
                )
            }

            await MainActor.run {
                guard generation == renderGeneration else { return }
                inspectorImage = image
            }
        }
    }
}
