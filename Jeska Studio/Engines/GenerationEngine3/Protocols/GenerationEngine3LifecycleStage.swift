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
///
/// ## Publication vs Export (E3.59 R3)
///
/// These concepts are distinct and must not be conflated:
///
/// - Domain readiness `GenerationEngine3PublicationState.publicationReady` —
///   Publication Assembly completed an authoritative Publication representation
///   eligible for downstream Export to begin.
/// - CAM facet `publicationReadiness` — owned solely by `.publication` (E3.59 R2);
///   finished publication-readiness presence on the Canonical Artwork Model.
/// - Lifecycle stage `.published` — downstream Export package projection has
///   completed for this run’s authored meaning. It is **not** Publication domain
///   readiness and is **not** established merely by `publicationReady`.
///
/// Export implementation remains outside Generation Engine 3 domains. Advancing
/// to `.published` is a later downstream concern and is not performed by
/// Publication Assembly.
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

    /// Downstream Export package projection completed for this authored run.
    ///
    /// Marks that Export has projected the publication-ready representation into
    /// package / export artefacts (for example a `.jeska` package). Does **not**
    /// mean Publication domain `publicationReady`, does not replace CAM
    /// `publicationReadiness`, and does not mean commercial / store publication.
    /// Publication Assembly must not claim this stage solely by producing
    /// `publicationReady`. Export eligibility begins at `publicationReady`;
    /// this stage follows actual Export projection.
    case published

    /// Jeska application loads the Export projection for painting (outside Generation Engine 3).
    case consumed
}
