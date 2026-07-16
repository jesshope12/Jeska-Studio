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

/// Local tonal-gradient cues across the quantised image.
///
/// # What this measures
///
/// Per-pixel **magnitude** (how fast colour/luminance changes), **direction**
/// (orientation of steepest ascent), and **smoothness** (how gradual that
/// change is versus an abrupt palette boundary).
///
/// Complements `EdgeMap`:
/// - Strong edges → meaningful object boundaries to protect.
/// - Strong gradient smoothness → smooth continuous surfaces / soft ramps
///   that should not be hard-cut into many tiny regions.
///
/// # Why this matters for paint-by-number
///
/// Smooth shading should stay readable as continuous paint areas. Treating
/// soft ramps like hard outlines produces over-fragmented, unsatisfying
/// colouring. Gradient cues let later engines preserve tonal flow.
///
/// # Primary consumer
///
/// **Paintability Planner** (Generation v2 Engine 3) uses this when deciding
/// region budgets and which structure to protect or simplify. Region Builder
/// may also consult it when placing initial boundaries.
///
/// Descriptive only — does not create, merge, split, or score regions.
///
/// Arrays are row-major and empty while `isPlaceholder` is `true`.
nonisolated struct GradientMap: Sendable, Equatable {
    let width: Int
    let height: Int
    /// Local luminance-gradient magnitude in `0...1`.
    let magnitudes: [Float]
    /// Direction of steepest ascent in radians (`-π...π`). `0` where magnitude is negligible.
    let directions: [Float]
    /// Gradual-transition score in `0...1` (high ⇒ smooth ramp; low ⇒ flat or abrupt edge).
    let smoothnesses: [Float]
    /// `true` while gradient fields have not been computed by a real analysis pass.
    let isPlaceholder: Bool

    /// Placeholder map sized to the source image; no gradient values yet.
    static func placeholder(width: Int, height: Int) -> GradientMap {
        GradientMap(
            width: width,
            height: height,
            magnitudes: [],
            directions: [],
            smoothnesses: [],
            isPlaceholder: true
        )
    }

    /// Real analysis map. All arrays must equal `width * height`.
    init(width: Int, height: Int, magnitudes: [Float], directions: [Float], smoothnesses: [Float]) {
        precondition(magnitudes.count == width * height, "GradientMap magnitudes must match dimensions")
        precondition(directions.count == width * height, "GradientMap directions must match dimensions")
        precondition(smoothnesses.count == width * height, "GradientMap smoothnesses must match dimensions")
        self.width = width
        self.height = height
        self.magnitudes = magnitudes
        self.directions = directions
        self.smoothnesses = smoothnesses
        self.isPlaceholder = false
    }

    func magnitude(atX x: Int, y: Int) -> Float {
        guard !isPlaceholder, x >= 0, y >= 0, x < width, y < height else { return 0 }
        return magnitudes[(y * width) + x]
    }

    func direction(atX x: Int, y: Int) -> Float {
        guard !isPlaceholder, x >= 0, y >= 0, x < width, y < height else { return 0 }
        return directions[(y * width) + x]
    }

    func smoothness(atX x: Int, y: Int) -> Float {
        guard !isPlaceholder, x >= 0, y >= 0, x < width, y < height else { return 0 }
        return smoothnesses[(y * width) + x]
    }

    private init(
        width: Int,
        height: Int,
        magnitudes: [Float],
        directions: [Float],
        smoothnesses: [Float],
        isPlaceholder: Bool
    ) {
        self.width = width
        self.height = height
        self.magnitudes = magnitudes
        self.directions = directions
        self.smoothnesses = smoothnesses
        self.isPlaceholder = isPlaceholder
    }
}

// MARK: - TextureMap

/// Local detail-density estimates across the quantised image.
///
/// # What this measures
///
/// Per-pixel **texture density** (`0...1`): how much repeated fine visual
/// complexity exists in a local neighbourhood, independent of which colours
/// are present. High values mark busy detail; low values mark smooth paint.
///
/// Complements sibling maps:
/// - `EdgeMap` — where boundaries exist.
/// - `GradientMap` — where smooth tonal transitions exist.
/// - `TextureMap` — where repeated fine detail exists.
///
/// # Why this matters for paint-by-number
///
/// Highly textured areas (fur, foliage, fabric weave) explode into countless
/// tiny regions if every fleck becomes its own paint cell. Density cues let
/// later engines simplify busy zones while keeping smooth surfaces readable.
///
/// # Primary consumer
///
/// **Paintability Planner** (Generation v2 Engine 3) uses this when setting
/// region budgets and simplification intent. **Region Refinement** (Engine 5)
/// may also consult it when cleaning over-detailed areas.
///
/// Descriptive only — does not create, merge, split, or score regions.
///
/// When `isPlaceholder` is `false`, `densities` holds one value per pixel in
/// row-major order.
nonisolated struct TextureMap: Sendable, Equatable {
    let width: Int
    let height: Int
    /// Per-pixel detail density in `0...1`, row-major. Empty while placeholder.
    let densities: [Float]
    /// `true` while texture densities have not been computed by a real analysis pass.
    let isPlaceholder: Bool

    /// Placeholder map sized to the source image; no texture values yet.
    static func placeholder(width: Int, height: Int) -> TextureMap {
        TextureMap(width: width, height: height, densities: [], isPlaceholder: true)
    }

    /// Real analysis map. `densities.count` must equal `width * height`.
    init(width: Int, height: Int, densities: [Float]) {
        precondition(densities.count == width * height, "TextureMap densities must match dimensions")
        self.width = width
        self.height = height
        self.densities = densities
        self.isPlaceholder = false
    }

    /// Detail density at `(x, y)`, or `0` when this map is still a placeholder.
    func density(atX x: Int, y: Int) -> Float {
        guard !isPlaceholder, x >= 0, y >= 0, x < width, y < height else { return 0 }
        return densities[(y * width) + x]
    }

    private init(width: Int, height: Int, densities: [Float], isPlaceholder: Bool) {
        self.width = width
        self.height = height
        self.densities = densities
        self.isPlaceholder = isPlaceholder
    }
}

// MARK: - NoiseMap

/// Likelihood that local variation is insignificant image noise.
///
/// # What this measures
///
/// Per-pixel **noise likelihood** (`0...1`): whether local visual variation looks
/// like an isolated palette speckle, compression fleck, or other insignificant
/// inconsistency — rather than meaningful structure (edges, soft ramps, or
/// intentional texture).
///
/// Derived from the quantised image plus `EdgeMap`, `GradientMap`, `TextureMap`,
/// and `ColourContinuityMap`:
/// - Isolated / rare local palette keys raise likelihood.
/// - Strong edges and soft gradient ramps suppress it (meaningful structure).
/// - Speckles on otherwise continuous surfaces score higher.
///
/// # Why this matters for paint-by-number
///
/// Noise becomes tiny, unpaintable regions that clutter the page. Detecting it
/// early lets later engines plan cleanup instead of asking painters to fill
/// single-pixel islands.
///
/// # Primary consumer
///
/// **Region Refinement** (Generation v2 Engine 5) uses this when cleaning
/// insignificant speckles. **Paintability Planner** (Engine 3) may also consult
/// it when setting simplification / cleanup intent.
///
/// Descriptive only — does not remove, merge, or delete regions.
///
/// When `isPlaceholder` is `false`, `likelihoods` holds one value per pixel in
/// row-major order.
nonisolated struct NoiseMap: Sendable, Equatable {
    let width: Int
    let height: Int
    /// Per-pixel noise likelihood in `0...1`, row-major. Empty while placeholder.
    let likelihoods: [Float]
    /// `true` while noise estimates have not been computed by a real analysis pass.
    let isPlaceholder: Bool

    /// Placeholder map sized to the source image; no noise values yet.
    static func placeholder(width: Int, height: Int) -> NoiseMap {
        NoiseMap(width: width, height: height, likelihoods: [], isPlaceholder: true)
    }

    /// Real analysis map. `likelihoods.count` must equal `width * height`.
    init(width: Int, height: Int, likelihoods: [Float]) {
        precondition(likelihoods.count == width * height, "NoiseMap likelihoods must match dimensions")
        self.width = width
        self.height = height
        self.likelihoods = likelihoods
        self.isPlaceholder = false
    }

    /// Noise likelihood at `(x, y)`, or `0` when this map is still a placeholder.
    func likelihood(atX x: Int, y: Int) -> Float {
        guard !isPlaceholder, x >= 0, y >= 0, x < width, y < height else { return 0 }
        return likelihoods[(y * width) + x]
    }

    private init(width: Int, height: Int, likelihoods: [Float], isPlaceholder: Bool) {
        self.width = width
        self.height = height
        self.likelihoods = likelihoods
        self.isPlaceholder = isPlaceholder
    }
}

// MARK: - ColourContinuityMap

/// Likelihood that neighbouring pixels belong to the same continuous painted surface.
///
/// # What this measures
///
/// Per-pixel **continuity** (`0...1`): how strongly the local neighbourhood reads
/// as one coherent paint surface — including gradual colour changes — versus
/// being cut by an object boundary or broken into busy detail.
///
/// Derived from `EdgeMap`, `GradientMap`, and `TextureMap`:
/// - Strong edges reduce continuity (hard object cuts).
/// - High gradient smoothness raises continuity (soft tonal ramps still one surface).
/// - High texture density reduces continuity (flecks are not one smooth surface).
///
/// # Why this matters for paint-by-number
///
/// Painters expect a cheek, sky, or wall to feel like one area even when the
/// palette steps through several shades. Continuity tells later engines where
/// neighbouring colours should stay grouped, and where a silhouette must remain
/// a hard break.
///
/// # Primary consumer
///
/// **Paintability Planner** (Generation v2 Engine 3) uses this when deciding
/// merge/split intent and protected boundaries. **Region Builder** (Engine 4)
/// may also consult it when growing initial regions across soft colour steps.
///
/// Descriptive only — does not assign palette membership or region IDs.
///
/// When `isPlaceholder` is `false`, `continuities` holds one value per pixel in
/// row-major order.
nonisolated struct ColourContinuityMap: Sendable, Equatable {
    let width: Int
    let height: Int
    /// Per-pixel continuity in `0...1`, row-major. Empty while placeholder.
    let continuities: [Float]
    /// `true` while continuity values have not been computed by a real analysis pass.
    let isPlaceholder: Bool

    /// Placeholder map sized to the source image; no continuity values yet.
    static func placeholder(width: Int, height: Int) -> ColourContinuityMap {
        ColourContinuityMap(width: width, height: height, continuities: [], isPlaceholder: true)
    }

    /// Real analysis map. `continuities.count` must equal `width * height`.
    init(width: Int, height: Int, continuities: [Float]) {
        precondition(continuities.count == width * height, "ColourContinuityMap continuities must match dimensions")
        self.width = width
        self.height = height
        self.continuities = continuities
        self.isPlaceholder = false
    }

    /// Continuity at `(x, y)`, or `0` when this map is still a placeholder.
    func continuity(atX x: Int, y: Int) -> Float {
        guard !isPlaceholder, x >= 0, y >= 0, x < width, y < height else { return 0 }
        return continuities[(y * width) + x]
    }

    private init(width: Int, height: Int, continuities: [Float], isPlaceholder: Bool) {
        self.width = width
        self.height = height
        self.continuities = continuities
        self.isPlaceholder = isPlaceholder
    }
}

// MARK: - SaliencyMap

/// Relative visual importance across the quantised image.
///
/// # What this measures
///
/// Per-pixel **saliency** (`0...1`): how visually important a location is and
/// therefore how strongly it deserves preservation during paintability planning.
/// High values mark prominent structure (silhouettes, distinctive colours,
/// coherent subject surfaces); low values mark noise and uninformative flats.
///
/// Derived from the quantised image plus all sibling analysis maps:
/// - Strong edges and soft coherent structure raise importance.
/// - Local contrast and colour distinctiveness raise importance.
/// - High noise likelihood suppresses importance (do not protect speckles).
///
/// # Why this matters for paint-by-number
///
/// Region budgets are finite. Salient faces, outlines, and distinctive colours
/// must survive simplification; background noise and low-value flecks should not
/// consume the painter’s attention. Importance guides what to protect first.
///
/// # Primary consumer
///
/// **Paintability Planner** (Generation v2 Engine 3) uses this when allocating
/// region budgets and protected structure. Region Builder / Refinement may also
/// consult it when choosing what to keep.
///
/// Descriptive only — does not create, merge, split, or score regions.
///
/// When `isPlaceholder` is `false`, `scores` holds one value per pixel in
/// row-major order.
nonisolated struct SaliencyMap: Sendable, Equatable {
    let width: Int
    let height: Int
    /// Per-pixel visual importance in `0...1`, row-major. Empty while placeholder.
    let scores: [Float]
    /// `true` while saliency values have not been computed by a real analysis pass.
    let isPlaceholder: Bool

    /// Placeholder map sized to the source image; no saliency values yet.
    static func placeholder(width: Int, height: Int) -> SaliencyMap {
        SaliencyMap(width: width, height: height, scores: [], isPlaceholder: true)
    }

    /// Real analysis map. `scores.count` must equal `width * height`.
    init(width: Int, height: Int, scores: [Float]) {
        precondition(scores.count == width * height, "SaliencyMap scores must match dimensions")
        self.width = width
        self.height = height
        self.scores = scores
        self.isPlaceholder = false
    }

    /// Saliency at `(x, y)`, or `0` when this map is still a placeholder.
    func score(atX x: Int, y: Int) -> Float {
        guard !isPlaceholder, x >= 0, y >= 0, x < width, y < height else { return 0 }
        return scores[(y * width) + x]
    }

    private init(width: Int, height: Int, scores: [Float], isPlaceholder: Bool) {
        self.width = width
        self.height = height
        self.scores = scores
        self.isPlaceholder = isPlaceholder
    }
}
