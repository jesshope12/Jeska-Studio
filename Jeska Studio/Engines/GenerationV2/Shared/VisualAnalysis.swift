//
//  VisualAnalysis.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Shared Generation v2 model for image-structure analysis.
///
/// Produced by Visual Analysis and consumed by Paintability Planner, Region Builder,
/// and Region Refinement. Aggregates descriptive maps only — never regions, labels,
/// merges, or colouring scores.
///
/// `edgeMap` / `gradientMap` / `textureMap` / `colourContinuityMap` may contain
/// real values from their analyzers; remaining maps may still be placeholders
/// until their algorithms land.
nonisolated struct VisualAnalysis: Sendable, Equatable {
    /// Width of the analysed quantised image, in pixels.
    let width: Int
    /// Height of the analysed quantised image, in pixels.
    let height: Int

    /// Edge / contour structure.
    let edgeMap: EdgeMap
    /// Local gradient magnitude and direction cues.
    let gradientMap: GradientMap
    /// Texture / detail density estimates.
    let textureMap: TextureMap
    /// Speckle and noise likelihood cues.
    let noiseMap: NoiseMap
    /// Colour continuity / soft-boundary cues.
    let colourContinuityMap: ColourContinuityMap
    /// Relative visual importance for protecting salient structure.
    let saliencyMap: SaliencyMap

    /// Fully populated analysis whose maps are sized placeholders (no real samples yet).
    static func placeholder(width: Int, height: Int) -> VisualAnalysis {
        VisualAnalysis(
            width: width,
            height: height,
            edgeMap: .placeholder(width: width, height: height),
            gradientMap: .placeholder(width: width, height: height),
            textureMap: .placeholder(width: width, height: height),
            noiseMap: .placeholder(width: width, height: height),
            colourContinuityMap: .placeholder(width: width, height: height),
            saliencyMap: .placeholder(width: width, height: height)
        )
    }
}
