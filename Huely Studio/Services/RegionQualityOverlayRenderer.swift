//
//  RegionQualityOverlayRenderer.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

/// Renders a semi-transparent region-quality heatmap over the stock preview.
///
/// Display-only. Does not alter generation, export, or engine output.
nonisolated enum RegionQualityOverlayRenderer {
    enum OverlayError: Error, LocalizedError {
        case dimensionMismatch
        case contextCreationFailed
        case imageCreationFailed

        var errorDescription: String? {
            switch self {
            case .dimensionMismatch:
                "Heatmap dimensions do not match the preview or label map."
            case .contextCreationFailed:
                "Unable to create a drawing context for the quality heatmap."
            case .imageCreationFailed:
                "Unable to create the quality heatmap image."
            }
        }
    }

    /// Heatmap fill opacity over the stock preview (outlines/numbers preserved).
    static let fillOpacity: CGFloat = 0.45

    /// Composites classification colours onto `stockPreview`, keeping dark
    /// outline/number pixels intact so boundaries remain visible.
    static func render(
        stockPreview: CGImage,
        labelMap: RegionLabelMap,
        report: RegionQualityReport
    ) throws -> CGImage {
        let width = labelMap.width
        let height = labelMap.height

        guard stockPreview.width == width,
              stockPreview.height == height,
              labelMap.labels.count == width * height
        else {
            throw OverlayError.dimensionMismatch
        }

        let bytesPerRow = width * 4
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue
            | CGImageAlphaInfo.premultipliedFirst.rawValue

        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ), let data = context.data else {
            throw OverlayError.contextCreationFailed
        }

        context.draw(
            stockPreview,
            in: CGRect(x: 0, y: 0, width: width, height: height)
        )

        let pointer = data.bindMemory(to: UInt8.self, capacity: height * bytesPerRow)
        let qualities = report.qualitiesByRegionID
        let alpha = fillOpacity

        for y in 0..<height {
            for x in 0..<width {
                let label = labelMap.labels[(y * width) + x]
                guard label > 0,
                      let quality = qualities[label]
                else {
                    continue
                }

                let offset = (y * bytesPerRow) + (x * 4)
                let b = pointer[offset]
                let g = pointer[offset + 1]
                let r = pointer[offset + 2]

                // Preserve black outlines and number glyphs.
                if isDarkInk(red: r, green: g, blue: b) {
                    continue
                }

                let tint = rgba(for: quality.classification)
                pointer[offset] = blend(b, tint.b, alpha: alpha)
                pointer[offset + 1] = blend(g, tint.g, alpha: alpha)
                pointer[offset + 2] = blend(r, tint.r, alpha: alpha)
                pointer[offset + 3] = 255
            }
        }

        guard let image = context.makeImage() else {
            throw OverlayError.imageCreationFailed
        }
        return image
    }

    // MARK: - Colours

    /// Suggested heatmap colours (BGRA channel values 0…255).
    static func rgba(
        for classification: RegionQualityClassification
    ) -> (b: UInt8, g: UInt8, r: UInt8, a: UInt8) {
        switch classification {
        case .healthy:
            // Green
            return (60, 180, 70, 255)
        case .small:
            // Yellow
            return (40, 210, 230, 255)
        case .thinSliver:
            // Orange
            return (30, 140, 255, 255)
        case .tiny:
            // Red
            return (50, 50, 220, 255)
        case .difficultNumberPlacement:
            // Purple
            return (200, 80, 160, 255)
        }
    }

    private static func isDarkInk(red: UInt8, green: UInt8, blue: UInt8) -> Bool {
        Int(red) + Int(green) + Int(blue) < 90
    }

    private static func blend(_ base: UInt8, _ tint: UInt8, alpha: CGFloat) -> UInt8 {
        let mixed = (CGFloat(base) * (1 - alpha)) + (CGFloat(tint) * alpha)
        return UInt8(clamping: Int(mixed.rounded()))
    }
}
