//
//  GenerationEngine3AnnotationAndLabelPlanningDecisionContext.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Representation Framework lineage context.
//
//  Binds Annotation & Label Planning Decisions to Canonical Artwork Model identity
//  relationships and admitted completed-generation lineage through Quality Validation.
//  Does not write facets, perform planning, place labels, or produce publication.
//

import Foundation

/// Lineage context shared by Annotation & Label Planning Decisions within one planning pass.
///
/// Integrates with the Canonical Artwork Model through existing identity
/// values (artwork, run, source, configuration). Preserves Artwork Authoring,
/// Region Construction, Geometry Refinement, Paintability Evaluation, and
/// Quality Validation pass lineage so Annotation & Label Planning remains
/// traceable to the completed generation authorities it consumes.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningDecisionContext: Sendable, Hashable, Codable {
    /// Domain that owns Annotation & Label Planning Decisions / Annotation & Label Planning.
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    /// Artwork being authored.
    let artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Generation Run that owns the Canonical Artwork Model evolution.
    let runIdentity: GenerationEngine3RunIdentity

    /// Admitted Source Identity providing provenance for Annotation & Label Planning.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Configuration posture participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Artwork Authoring pass whose Artwork Representation participates in planning lineage.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Region Construction pass whose Region Model participates in planning lineage.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry participates in planning lineage.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Paintability Evaluation pass whose evaluation participates in planning lineage.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Quality Validation pass whose validation this planning consumes.
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity

    /// Annotation & Label Planning pass that owns this planning body.
    let planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity

    /// Creates an Annotation & Label Planning Decision context from explicit identity linkage.
    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity,
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    ) {
        self.artworkIdentity = artworkIdentity
        self.runIdentity = runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.validationPassIdentity = validationPassIdentity
        self.planningPassIdentity = planningPassIdentity
    }

    /// Creates an Annotation & Label Planning Decision context from Canonical Artwork Model core identity.
    ///
    /// Requires admitted Source Identity. Does not mutate the model.
    init(
        coreIdentity: GenerationEngine3CoreArtworkIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity,
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    ) throws {
        guard let sourceIdentity = coreIdentity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Annotation & Label Planning Decision context requires admitted Source Identity."
            )
        }

        self.artworkIdentity = coreIdentity.artworkIdentity
        self.runIdentity = coreIdentity.runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.validationPassIdentity = validationPassIdentity
        self.planningPassIdentity = planningPassIdentity
    }

    /// Creates an Annotation & Label Planning Decision context from Quality Validation context.
    ///
    /// Reuses CAM identity and completed-generation pass lineage through Quality Validation.
    /// Does not copy Quality Validation Decisions, plan annotations, or publish.
    init(
        validationContext: GenerationEngine3QualityValidationDecisionContext,
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    ) {
        self.artworkIdentity = validationContext.artworkIdentity
        self.runIdentity = validationContext.runIdentity
        self.sourceIdentity = validationContext.sourceIdentity
        self.configurationIdentity = validationContext.configurationIdentity
        self.authoringPassIdentity = validationContext.authoringPassIdentity
        self.constructionPassIdentity = validationContext.constructionPassIdentity
        self.refinementPassIdentity = validationContext.refinementPassIdentity
        self.evaluationPassIdentity = validationContext.evaluationPassIdentity
        self.validationPassIdentity = validationContext.validationPassIdentity
        self.planningPassIdentity = planningPassIdentity
    }

    /// Whether this context is owned by the given Generation Run.
    func isOwnedBy(runIdentity candidate: GenerationEngine3RunIdentity) -> Bool {
        runIdentity == candidate
    }

    /// Whether this context is linked to the given admitted source.
    func isLinked(to candidate: GenerationEngine3SourceIdentity) -> Bool {
        sourceIdentity == candidate
    }

    /// Whether this context preserves lineage to the given Artwork Authoring pass.
    func preservesArtworkRepresentationLineage(
        of candidate: GenerationEngine3ArtworkAuthoringPassIdentity
    ) -> Bool {
        authoringPassIdentity == candidate
    }

    /// Whether this context preserves lineage to the given Region Construction pass.
    func preservesRegionModelLineage(
        of candidate: GenerationEngine3RegionConstructionPassIdentity
    ) -> Bool {
        constructionPassIdentity == candidate
    }

    /// Whether this context preserves lineage to the given Geometry Refinement pass.
    func preservesRefinedGeometryLineage(
        of candidate: GenerationEngine3GeometryRefinementPassIdentity
    ) -> Bool {
        refinementPassIdentity == candidate
    }

    /// Whether this context preserves lineage to the given Paintability Evaluation pass.
    func preservesPaintabilityEvaluationLineage(
        of candidate: GenerationEngine3PaintabilityEvaluationPassIdentity
    ) -> Bool {
        evaluationPassIdentity == candidate
    }

    /// Whether this context preserves lineage to the given Quality Validation pass.
    func preservesQualityValidationLineage(
        of candidate: GenerationEngine3QualityValidationPassIdentity
    ) -> Bool {
        validationPassIdentity == candidate
    }

    /// Whether this context belongs to the given Annotation & Label Planning pass.
    func belongs(to candidate: GenerationEngine3AnnotationAndLabelPlanningPassIdentity) -> Bool {
        planningPassIdentity == candidate
    }
}
