//
//  EdgeAnalyzer.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import CoreGraphics
import Foundation

/// Deterministic edge analysis for Generation v2 Visual Analysis.
///
/// # Algorithm
///
/// **Quantised colour-boundary detection** (4-connected palette discontinuities).
///
/// 1. Read RGB pixels from the Engine 1 quantised image via `PixelBuffer`.
/// 2. Pack each pixel to an 8-bit RGB key so neighbour comparisons are exact
///    and free of float noise.
/// 3. For every pixel, inspect its 4-connected neighbours (N, E, S, W).
/// 4. Count how many neighbours have a different colour key.
/// 5. Store `strength = differingNeighbours / neighbourCount` in `0...1`.
///
/// Interior pixels of a flat palette colour yield `0`. Pixels on an object
/// outline yield a positive strength; junctions and corners tend toward `1`.
///
/// # Why this approach
///
/// After colour quantisation, meaningful object boundaries coincide with abrupt
/// changes between adjacent palette colours. Soft photographic gradients have
/// already been collapsed, so classical Sobel/Canny adds little signal and can
/// amplify dithering. Exact neighbour inequality is stable, fully deterministic,
/// and aligned with how later engines will reason about paintable areas —
/// without creating, merging, or labelling regions here.
///
/// Descriptive only: produces an `EdgeMap`. Does not segment or mutate pixels.
///
/// Sprint G4.2: raw boundary fractions are interpreted with
/// `DifficultyProfile.edgeSensitivity` (weak edges suppressed for Relax,
/// preserved for Masterpiece). Classic (`0.5`) is an identity transform.
nonisolated enum EdgeAnalyzer {
    /// Soft-floor ceiling for weak-edge gating (active only below Classic).
    private static let maxStrengthFloor: Float = 0.28

    /// Analyses `quantisedImage` and returns an `EdgeMap` of matching dimensions.
    ///
    /// - Parameter profile: Difficulty intent; only `edgeSensitivity` is read.
    static func analyze(
        quantisedImage: CGImage,
        profile: DifficultyProfile = DifficultyEngine.classic
    ) throws -> EdgeMap {
        let (pixels, width, height) = try PixelBuffer.extractRGB(from: quantisedImage)
        precondition(pixels.count == width * height)

        var keys = [UInt32](repeating: 0, count: pixels.count)
        for index in pixels.indices {
            keys[index] = rgbKey(pixels[index])
        }

        var strengths = [Float](repeating: 0, count: pixels.count)
        let edgeSensitivity = profile.edgeSensitivity

        for y in 0..<height {
            for x in 0..<width {
                let index = (y * width) + x
                let centre = keys[index]
                var differing = 0
                var neighbours = 0

                if y > 0 {
                    neighbours += 1
                    if keys[((y - 1) * width) + x] != centre { differing += 1 }
                }
                if x + 1 < width {
                    neighbours += 1
                    if keys[(y * width) + (x + 1)] != centre { differing += 1 }
                }
                if y + 1 < height {
                    neighbours += 1
                    if keys[((y + 1) * width) + x] != centre { differing += 1 }
                }
                if x > 0 {
                    neighbours += 1
                    if keys[(y * width) + (x - 1)] != centre { differing += 1 }
                }

                let raw = neighbours == 0
                    ? Float(0)
                    : Float(differing) / Float(neighbours)
                strengths[index] = VisualAnalysisDifficultyScaling.interpretSignal(
                    raw,
                    sensitivity: edgeSensitivity,
                    maxFloor: maxStrengthFloor
                )
            }
        }

        return EdgeMap(width: width, height: height, strengths: strengths)
    }

    /// Packs normalised RGB into a comparable 24-bit key.
    private static func rgbKey(_ pixel: PixelBuffer.RGBPixel) -> UInt32 {
        let red = UInt32(clamping: Int((pixel.x * 255).rounded()))
        let green = UInt32(clamping: Int((pixel.y * 255).rounded()))
        let blue = UInt32(clamping: Int((pixel.z * 255).rounded()))
        return (red << 16) | (green << 8) | blue
    }
}
