//
//  GenerationEngine3LateStageCompactPassLineage.swift
//  Jeska Studio
//
//  Generation Engine 3 — late-stage compact authority pass lineage
//  (E3.59 R5-T Phase 1). Preserved pass identities only. Does not validate
//  against retained Assemblies (Phase 2).
//

import Foundation

/// Immutable preserved pass chain for late-stage compact authority.
///
/// Carries authoring → construction → refinement → evaluation and, when
/// applicable, validation and planning passes. Does not replace DecisionContext
/// types on completed domains.
nonisolated struct GenerationEngine3LateStageCompactPassLineage: Sendable, Hashable, Codable {
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity?
    let planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity?

    /// Creates a pass lineage for a PE → QV compact surface.
    init(
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity
    ) {
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.validationPassIdentity = nil
        self.planningPassIdentity = nil
    }

    /// Creates a pass lineage for a QV → Annotation compact surface.
    init(
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity
    ) {
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.validationPassIdentity = validationPassIdentity
        self.planningPassIdentity = nil
    }

    /// Creates a pass lineage for an Annotation → Publication compact surface.
    init(
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity,
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    ) {
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.validationPassIdentity = validationPassIdentity
        self.planningPassIdentity = planningPassIdentity
    }
}

/// Shared identity binding for late-stage compact authority envelopes.
nonisolated struct GenerationEngine3LateStageCompactIdentityBinding: Sendable, Hashable, Codable {
    let artworkIdentity: GenerationEngine3ArtworkIdentity
    let runIdentity: GenerationEngine3RunIdentity
    let sourceIdentity: GenerationEngine3SourceIdentity
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity
    ) {
        self.artworkIdentity = artworkIdentity
        self.runIdentity = runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
    }
}
