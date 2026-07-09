//
//  RegionPreviewRenderer.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Renders a false-colour preview image from a region label map.
nonisolated enum RegionPreviewRenderer {
    static func render(labelMap: RegionLabelMap) throws -> CGImage {
        guard labelMap.labels.count == labelMap.width * labelMap.height else {
            throw SmartSegmentationError.dimensionMismatch
        }

        var pixels = [PixelBuffer.RGBPixel]()
        pixels.reserveCapacity(labelMap.labels.count)

        for label in labelMap.labels {
            pixels.append(colour(for: label))
        }

        return try PixelBuffer.makeImage(
            from: pixels,
            width: labelMap.width,
            height: labelMap.height
        )
    }

    private static func colour(for regionID: UInt32) -> PixelBuffer.RGBPixel {
        guard regionID > 0 else {
            return PixelBuffer.RGBPixel(0, 0, 0)
        }

        let hue = (Double(regionID) * 0.618033988749895).truncatingRemainder(dividingBy: 1.0)
        let saturation = 0.55 + (Double(regionID % 5) * 0.06)
        let brightness = 0.72 + (Double(regionID % 3) * 0.08)
        let rgb = hsbToRGB(hue: hue, saturation: min(saturation, 0.85), brightness: min(brightness, 0.9))

        return PixelBuffer.RGBPixel(rgb.x, rgb.y, rgb.z)
    }

    private static func hsbToRGB(hue: Double, saturation: Double, brightness: Double) -> PixelBuffer.RGBPixel {
        let chroma = brightness * saturation
        let huePrime = hue * 6
        let x = chroma * (1 - abs(huePrime.truncatingRemainder(dividingBy: 2) - 1))
        let match = brightness - chroma

        let rgb: (Double, Double, Double)

        switch huePrime {
        case 0..<1:
            rgb = (chroma, x, 0)
        case 1..<2:
            rgb = (x, chroma, 0)
        case 2..<3:
            rgb = (0, chroma, x)
        case 3..<4:
            rgb = (0, x, chroma)
        case 4..<5:
            rgb = (x, 0, chroma)
        default:
            rgb = (chroma, 0, x)
        }

        return PixelBuffer.RGBPixel(
            Float(rgb.0 + match),
            Float(rgb.1 + match),
            Float(rgb.2 + match)
        )
    }
}
