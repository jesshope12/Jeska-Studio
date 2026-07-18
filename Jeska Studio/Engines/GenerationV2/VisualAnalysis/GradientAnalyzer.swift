//
//  GradientAnalyzer.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import CoreGraphics
import Foundation

/// Deterministic gradient analysis for Generation v2 Visual Analysis.
///
/// # What the GradientMap measures
///
/// Local **tonal flow** on the Engine 1 quantised image:
/// - `magnitudes` — how fast luminance changes at each pixel (`0...1`)
/// - `directions` — orientation of that change (`atan2`, radians)
/// - `smoothnesses` — whether the change is a *gradual* ramp rather than an
///   abrupt colour cut (`0...1`)
///
/// Complements `EdgeMap`:
/// - Strong edges → meaningful object boundaries to protect.
/// - Strong gradient smoothness → smooth continuous surfaces / soft ramps
///   that should not be hard-cut into many tiny regions.
///
/// # Algorithm
///
/// **Central-difference luminance gradient with colour-distance abruptness.**
///
/// 1. Read RGB from the quantised image via `PixelBuffer`.
/// 2. Convert each pixel to luminance
///    `L = 0.299R + 0.587G + 0.114B` (deterministic Rec. 601 weights).
/// 3. At each pixel, compute central differences
///    `gx = L(x+1,y) − L(x−1,y)`, `gy = L(x,y+1) − L(x,y−1)`
///    (clamp to image borders — no wrap-around).
/// 4. `magnitude = hypot(gx, gy) / √2` so values stay in `0...1`.
/// 5. `direction = atan2(gy, gx)` when magnitude is above a tiny epsilon;
///    otherwise `0` (undefined orientation on flats).
/// 6. Measure **abruptness** as the maximum Euclidean RGB distance to any
///    4-connected neighbour, normalised by `√3` (max RGB distance in `0...1`).
///    Small neighbour distances (adjacent palette steps in a soft ramp) stay
///    low; large jumps (object silhouettes) approach `1`.
/// 7. `smoothness = magnitude × (1 − abruptness)`.
///
/// Soft shading that survives quantisation as short palette steps keeps moderate
/// magnitude and low abruptness → high smoothness. Hard outlines have high
/// abruptness → smoothness near zero even when magnitude is large. Flat
/// interiors have near-zero magnitude → smoothness near zero.
///
/// Binary palette inequality is intentionally *not* used for abruptness: after
/// quantisation every colour change is a palette change, so key inequality
/// cannot separate soft ramps from hard edges. Continuous RGB distance can.
///
/// # Why gradients matter for paint-by-number
///
/// Soft shading should remain a pleasant, continuous paint area. If soft ramps
/// are treated like outlines, Region Builder would over-fragment them into
/// tiny, fiddly regions. Gradient smoothness tells the planner where tonal
/// continuity is worth protecting.
///
/// # Who consumes this
///
/// **Paintability Planner** (v2 Engine 3) is the primary consumer when choosing
/// region budgets and protected structure. Region Builder may use it later when
/// placing initial boundaries. Visual Analysis itself never creates regions.
///
/// Deterministic only — no ML / AI. Descriptive only — no merge, split, or
/// segmentation.
///
/// Sprint G4.2: magnitudes and neighbour colour distances are interpreted with
/// `DifficultyProfile.colourSensitivity` so Relax treats small colour steps as
/// less important while Masterpiece preserves subtle transitions. Classic is
/// an identity transform.
nonisolated enum GradientAnalyzer {
    /// Below this normalised magnitude, direction is treated as undefined (`0`).
    private static let directionEpsilon: Float = 1e-5
    /// Soft-floor ceiling for weak tonal / colour signals (active only below Classic).
    private static let maxColourFloor: Float = 0.12

    /// Analyses `quantisedImage` and returns a `GradientMap` of matching dimensions.
    ///
    /// - Parameter profile: Difficulty intent; only `colourSensitivity` is read.
    static func analyze(
        quantisedImage: CGImage,
        profile: DifficultyProfile = DifficultyEngine.classic
    ) throws -> GradientMap {
        let (pixels, width, height) = try PixelBuffer.extractRGB(from: quantisedImage)
        precondition(pixels.count == width * height)

        var luminance = [Float](repeating: 0, count: pixels.count)
        for index in pixels.indices {
            let pixel = pixels[index]
            luminance[index] = (0.299 * pixel.x) + (0.587 * pixel.y) + (0.114 * pixel.z)
        }

        var magnitudes = [Float](repeating: 0, count: pixels.count)
        var directions = [Float](repeating: 0, count: pixels.count)
        var smoothnesses = [Float](repeating: 0, count: pixels.count)

        let magnitudeScale = Float(2).squareRoot()
        let abruptnessScale = Float(3).squareRoot()
        let colourSensitivity = profile.colourSensitivity

        for y in 0..<height {
            for x in 0..<width {
                let index = (y * width) + x

                let left = luminance[(y * width) + max(x - 1, 0)]
                let right = luminance[(y * width) + min(x + 1, width - 1)]
                let up = luminance[(max(y - 1, 0) * width) + x]
                let down = luminance[(min(y + 1, height - 1) * width) + x]

                let gx = right - left
                let gy = down - up
                let rawMagnitude = min(hypot(gx, gy) / magnitudeScale, 1)
                let magnitude = VisualAnalysisDifficultyScaling.interpretSignal(
                    rawMagnitude,
                    sensitivity: colourSensitivity,
                    maxFloor: maxColourFloor
                )

                magnitudes[index] = magnitude
                directions[index] = magnitude > directionEpsilon ? atan2(gy, gx) : 0

                let abruptness = neighbourAbruptness(
                    pixels: pixels,
                    width: width,
                    height: height,
                    x: x,
                    y: y,
                    scale: abruptnessScale,
                    colourSensitivity: colourSensitivity
                )
                smoothnesses[index] = magnitude * (1 - abruptness)
            }
        }

        return GradientMap(
            width: width,
            height: height,
            magnitudes: magnitudes,
            directions: directions,
            smoothnesses: smoothnesses
        )
    }

    /// Maximum normalised RGB distance to any available 4-neighbour, interpreted
    /// with `colourSensitivity` so small palette steps can be collapsed (Relax).
    private static func neighbourAbruptness(
        pixels: [PixelBuffer.RGBPixel],
        width: Int,
        height: Int,
        x: Int,
        y: Int,
        scale: Float,
        colourSensitivity: Double
    ) -> Float {
        let centre = pixels[(y * width) + x]
        var maxDistance: Float = 0

        if y > 0 {
            maxDistance = max(maxDistance, rgbDistance(centre, pixels[((y - 1) * width) + x]))
        }
        if x + 1 < width {
            maxDistance = max(maxDistance, rgbDistance(centre, pixels[(y * width) + (x + 1)]))
        }
        if y + 1 < height {
            maxDistance = max(maxDistance, rgbDistance(centre, pixels[((y + 1) * width) + x]))
        }
        if x > 0 {
            maxDistance = max(maxDistance, rgbDistance(centre, pixels[(y * width) + (x - 1)]))
        }

        let normalised = min(maxDistance / scale, 1)
        return VisualAnalysisDifficultyScaling.interpretColourDistance(
            normalised,
            colourSensitivity: colourSensitivity,
            maxFloor: maxColourFloor
        )
    }

    private static func rgbDistance(_ lhs: PixelBuffer.RGBPixel, _ rhs: PixelBuffer.RGBPixel) -> Float {
        let dr = lhs.x - rhs.x
        let dg = lhs.y - rhs.y
        let db = lhs.z - rhs.z
        return hypot(hypot(dr, dg), db)
    }
}
