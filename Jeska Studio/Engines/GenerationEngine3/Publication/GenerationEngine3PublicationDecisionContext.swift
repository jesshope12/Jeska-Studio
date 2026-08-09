//
//  GenerationEngine3PublicationDecisionContext.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Representation Framework lineage context.
//
//  Binds Publication Decisions to Canonical Artwork Model identity relationships
//  and admitted completed-generation lineage through Annotation & Label Planning.
//  Does not write facets, perform publication, export, or render.
//

import Foundation

/// Lineage context shared by Publication Decisions within one publication pass.
///
/// Integrates with the Canonical Artwork Model through existing identity
/// values (artwork, run, source, configuration). Preserves Artwork Authoring,
/// Region Construction, Geometry Refinement, Paintability Evaluation, Quality
/// Validation, and Annotation & Label Planning pass lineage so Publication
/// remains traceable to the completed generation authorities it consumes.
nonisolated struct GenerationEngine3PublicationDecisionContext: Sendable, Hashable, Codable {
    /// Domain that owns Publication Decisions / Publication.
    static let owningDomain: GenerationEngine3Domain = .publication

    /// Artwork being published.
    let artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Generation Run that owns the Canonical Artwork Model evolution.
    let runIdentity: GenerationEngine3RunIdentity

    /// Admitted Source Identity providing provenance for Publication.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Configuration posture participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Artwork Authoring pass whose Artwork Representation participates in publication lineage.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Region Construction pass whose Region Model participates in publication lineage.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry participates in publication lineage.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Paintability Evaluation pass whose evaluation participates in publication lineage.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Quality Validation pass whose validation participates in publication lineage.
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity

    /// Annotation & Label Planning pass whose planning this publication consumes.
    let planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity

    /// Publication pass that owns this publication body.
    let publicationPassIdentity: GenerationEngine3PublicationPassIdentity

    /// Creates a Publication Decision context from explicit identity linkage.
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
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        publicationPassIdentity: GenerationEngine3PublicationPassIdentity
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
        self.publicationPassIdentity = publicationPassIdentity
    }

    /// Creates a Publication Decision context from Canonical Artwork Model core identity.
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
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        publicationPassIdentity: GenerationEngine3PublicationPassIdentity
    ) throws {
        guard let sourceIdentity = coreIdentity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Publication Decision context requires admitted Source Identity."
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
        self.publicationPassIdentity = publicationPassIdentity
    }

    /// Creates a Publication Decision context from Annotation & Label Planning context.
    ///
    /// Reuses CAM identity and completed-generation pass lineage through planning.
    /// Does not copy Annotation & Label Planning Decisions, publish, or export.
    init(
        planningContext: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        publicationPassIdentity: GenerationEngine3PublicationPassIdentity
    ) {
        self.artworkIdentity = planningContext.artworkIdentity
        self.runIdentity = planningContext.runIdentity
        self.sourceIdentity = planningContext.sourceIdentity
        self.configurationIdentity = planningContext.configurationIdentity
        self.authoringPassIdentity = planningContext.authoringPassIdentity
        self.constructionPassIdentity = planningContext.constructionPassIdentity
        self.refinementPassIdentity = planningContext.refinementPassIdentity
        self.evaluationPassIdentity = planningContext.evaluationPassIdentity
        self.validationPassIdentity = planningContext.validationPassIdentity
        self.planningPassIdentity = planningContext.planningPassIdentity
        self.publicationPassIdentity = publicationPassIdentity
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

    /// Whether this context preserves lineage to the given Annotation & Label Planning pass.
    func preservesAnnotationAndLabelPlanningLineage(
        of candidate: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    ) -> Bool {
        planningPassIdentity == candidate
    }

    /// Whether this context belongs to the given Publication pass.
    func belongs(to candidate: GenerationEngine3PublicationPassIdentity) -> Bool {
        publicationPassIdentity == candidate
    }
}
