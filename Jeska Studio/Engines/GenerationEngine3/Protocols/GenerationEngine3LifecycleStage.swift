//
//  GenerationEngine3LifecycleStage.swift
//  Jeska Studio
//
//  Generation Engine 3 — artwork lifecycle stages from the master architecture.
//

import Foundation

/// Lifecycle completeness markers for a Generation Engine 3 authoring run.
///
/// A stage is complete only when its facet is present and coherent in the
/// Canonical Artwork Model.
///
/// CaseIterable order matches `GenerationEngine3LifecycleTransitionPolicy.orderedStages`.
/// Late-stage order: refined → evaluated → validated → labelled → published → consumed.
nonisolated enum GenerationEngine3LifecycleStage: String, Sendable, CaseIterable, Hashable, Codable {
    /// Source material exists but is not yet admitted.
    case sourced

    /// Import succeeded; source identity exists.
    case admitted

    /// Scene understanding is available.
    case understood

    /// Artistic intent is recorded.
    case interpreted

    /// Artwork plan (and palette strategy) exists.
    case planned

    /// Regions and initial geometry exist.
    case constructed

    /// Geometry refined under intent/plan constraints.
    case refined

    /// Paintability findings exist.
    case evaluated

    /// Quality record exists; Annotation & Label Planning readiness decided.
    case validated

    /// Label plan exists.
    case labelled

    /// `.jeska` package produced.
    case published

    /// Jeska application loads package for painting (outside Generation Engine 3).
    case consumed
}
