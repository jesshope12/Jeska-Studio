//
//  AnalysisMaps.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

// MARK: - EdgeMap

/// Per-pixel edge / contour strength across the quantised image.
///
/// Responsibility: describe where hard boundaries and outlines exist so later
/// engines can protect structure when planning and building regions.
/// Descriptive only — does not label, merge, or split regions.
///
/// When `isPlaceholder` is `false`, `strengths` holds one value per pixel in
/// row-major order, each in `0...1` (higher ⇒ stronger boundary evidence).
nonisolated struct EdgeMap: Sendable, Equatable {
    let width: Int
    let height: Int
    /// Per-pixel edge strength in `0...1`, row-major. Empty while placeholder.
    let strengths: [Float]
    /// `true` while strengths have not been computed by a real analysis pass.
    let isPlaceholder: Bool

    /// Placeholder map sized to the source image; no edge values yet.
    static func placeholder(width: Int, height: Int) -> EdgeMap {
        EdgeMap(width: width, height: height, strengths: [], isPlaceholder: true)
    }

    /// Real analysis map. `strengths.count` must equal `width * height`.
    init(width: Int, height: Int, strengths: [Float]) {
        precondition(strengths.count == width * height, "EdgeMap strengths must match dimensions")
        self.width = width
        self.height = height
        self.strengths = strengths
        self.isPlaceholder = false
    }

    /// Edge strength at `(x, y)`, or `0` when this map is still a placeholder.
    func strength(atX x: Int, y: Int) -> Float {
        guard !isPlaceholder, x >= 0, y >= 0, x < width, y < height else { return 0 }
        return strengths[(y * width) + x]
    }

    private init(width: Int, height: Int, strengths: [Float], isPlaceholder: Bool) {
        self.width = width
        self.height = height
        self.strengths = strengths
        self.isPlaceholder = isPlaceholder
    }
}

// MARK: - GradientMap

/// Local gradient magnitude and direction cues across the quantised image.
///
/// Responsibility: describe shading transitions and soft structure that may
/// indicate paintable areas versus detail that should be simplified.
/// Descriptive only — does not create or score regions.
nonisolated struct GradientMap: Sendable, Equatable {
    let width: Int
    let height: Int
    /// `true` while gradient fields have not been computed by a real analysis pass.
    let isPlaceholder: Bool

    /// Placeholder map sized to the source image; no gradient values yet.
    static func placeholder(width: Int, height: Int) -> GradientMap {
        GradientMap(width: width, height: height, isPlaceholder: true)
    }
}

// MARK: - TextureMap

/// Local texture / detail-density estimates across the quantised image.
///
/// Responsibility: describe busy versus smooth areas so later engines can
/// avoid over-fragmenting textured regions when building paintable areas.
/// Descriptive only — does not create regions.
nonisolated struct TextureMap: Sendable, Equatable {
    let width: Int
    let height: Int
    /// `true` while texture densities have not been computed by a real analysis pass.
    let isPlaceholder: Bool

    /// Placeholder map sized to the source image; no texture values yet.
    static func placeholder(width: Int, height: Int) -> TextureMap {
        TextureMap(width: width, height: height, isPlaceholder: true)
    }
}

// MARK: - NoiseMap

/// Speckle and noise-likelihood cues across the quantised image.
///
/// Responsibility: describe where pixels look like insignificant noise so later
/// engines can plan cleanup without treating noise as meaningful structure.
/// Descriptive only — does not remove or merge regions.
nonisolated struct NoiseMap: Sendable, Equatable {
    let width: Int
    let height: Int
    /// `true` while noise estimates have not been computed by a real analysis pass.
    let isPlaceholder: Bool

    /// Placeholder map sized to the source image; no noise values yet.
    static func placeholder(width: Int, height: Int) -> NoiseMap {
        NoiseMap(width: width, height: height, isPlaceholder: true)
    }
}

// MARK: - ColourContinuityMap

/// Colour continuity / soft-boundary cues between neighbouring areas.
///
/// Responsibility: describe how smoothly colours transition so later engines
/// can distinguish hard cuts from soft blends when planning region boundaries.
/// Descriptive only — does not assign palette membership or region IDs.
nonisolated struct ColourContinuityMap: Sendable, Equatable {
    let width: Int
    let height: Int
    /// `true` while continuity values have not been computed by a real analysis pass.
    let isPlaceholder: Bool

    /// Placeholder map sized to the source image; no continuity values yet.
    static func placeholder(width: Int, height: Int) -> ColourContinuityMap {
        ColourContinuityMap(width: width, height: height, isPlaceholder: true)
    }
}

// MARK: - SaliencyMap

/// Relative visual importance (saliency) across the quantised image.
///
/// Responsibility: describe which areas are visually prominent so later engines
/// can protect salient structure when planning region budgets and boundaries.
/// Descriptive only — does not create, merge, split, or score regions.
nonisolated struct SaliencyMap: Sendable, Equatable {
    let width: Int
    let height: Int
    /// `true` while saliency values have not been computed by a real analysis pass.
    let isPlaceholder: Bool

    /// Placeholder map sized to the source image; no saliency values yet.
    static func placeholder(width: Int, height: Int) -> SaliencyMap {
        SaliencyMap(width: width, height: height, isPlaceholder: true)
    }
}
