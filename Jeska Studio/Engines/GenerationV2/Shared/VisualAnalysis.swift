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
/// and Region Refinement. Captures cues for edges, texture, gradients, visual
/// importance, noise, and colour continuity. Properties are architectural
/// placeholders until analysis algorithms land.
nonisolated struct VisualAnalysis: Sendable, Equatable {
    /// Edge / contour structure across the quantised image.
    let edges: EdgeInformation
    /// Local gradient magnitude and direction cues.
    let gradients: GradientInformation
    /// Texture / detail density estimates.
    let texture: TextureInformation
    /// Speckle and noise likelihood cues.
    let noise: NoiseInformation
    /// Relative visual importance for protecting salient structure.
    let visualImportance: VisualImportanceInformation
    /// Colour continuity / soft-boundary cues between neighbouring areas.
    let colourContinuity: ColourContinuityInformation

    /// Empty analysis used by the Generation v2 architectural scaffold.
    static let empty = VisualAnalysis(
        edges: .placeholder,
        gradients: .placeholder,
        texture: .placeholder,
        noise: .placeholder,
        visualImportance: .placeholder,
        colourContinuity: .placeholder
    )
}

/// Placeholder for future edge-map and contour data.
nonisolated struct EdgeInformation: Sendable, Equatable {
    /// `true` while this field has not been populated by a real analysis pass.
    let isPlaceholder: Bool

    static let placeholder = EdgeInformation(isPlaceholder: true)
}

/// Placeholder for future gradient-field data.
nonisolated struct GradientInformation: Sendable, Equatable {
    let isPlaceholder: Bool

    static let placeholder = GradientInformation(isPlaceholder: true)
}

/// Placeholder for future texture / detail-density data.
nonisolated struct TextureInformation: Sendable, Equatable {
    let isPlaceholder: Bool

    static let placeholder = TextureInformation(isPlaceholder: true)
}

/// Placeholder for future noise / speckle estimates.
nonisolated struct NoiseInformation: Sendable, Equatable {
    let isPlaceholder: Bool

    static let placeholder = NoiseInformation(isPlaceholder: true)
}

/// Placeholder for future saliency / visual-importance maps.
nonisolated struct VisualImportanceInformation: Sendable, Equatable {
    let isPlaceholder: Bool

    static let placeholder = VisualImportanceInformation(isPlaceholder: true)
}

/// Placeholder for future colour-continuity / soft-boundary data.
nonisolated struct ColourContinuityInformation: Sendable, Equatable {
    let isPlaceholder: Bool

    static let placeholder = ColourContinuityInformation(isPlaceholder: true)
}
