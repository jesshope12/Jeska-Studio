//
//  GenerationEngine3QualityValidationDecisionContext.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Representation Framework lineage context.
//
//  Binds Quality Validation Decisions to Canonical Artwork Model identity
//  relationships and admitted completed-generation lineage. Does not write
//  facets, perform validation, plan annotation, or produce publication.
//

import Foundation

/// Lineage context shared by Quality Validation Decisions within one validation pass.
///
/// Integrates with the Canonical Artwork Model through existing identity
/// values (artwork, run, source, configuration). Preserves Artwork Authoring,
/// Region Construction, Geometry Refinement, and Paintability Evaluation pass
/// lineage so Quality Validation remains traceable to the completed generation
/// authorities it validates.
nonisolated struct GenerationEngine3QualityValidationDecisionContext: Sendable, Hashable, Codable {
    /// Domain that owns Quality Validation Decisions / Quality Validation.
    static let owningDomain: GenerationEngine3Domain = .qualityValidation

    /// Artwork being authored.
    let artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Generation Run that owns the Canonical Artwork Model evolution.
    let runIdentity: GenerationEngine3RunIdentity

    /// Admitted Source Identity providing provenance for Quality Validation.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Configuration posture participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Artwork Authoring pass whose Artwork Representation participates in overall validation.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Region Construction pass whose Region Model participates in overall validation.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry participates in overall validation.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Paintability Evaluation pass whose evaluation this validation consumes.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Validation pass that owns this Quality Validation body.
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity

    /// Creates a Quality Validation Decision context from explicit identity linkage.
    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity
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
    }

    /// Creates a Quality Validation Decision context from Canonical Artwork Model core identity.
    ///
    /// Requires admitted Source Identity. Does not mutate the model.
    init(
        coreIdentity: GenerationEngine3CoreArtworkIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity
    ) throws {
        guard let sourceIdentity = coreIdentity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Quality Validation Decision context requires admitted Source Identity."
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
    }

    /// Creates a Quality Validation Decision context from Paintability Evaluation context.
    ///
    /// Reuses CAM identity and Region Construction / Geometry Refinement /
    /// Paintability Evaluation pass lineage. Requires explicit Artwork Authoring
    /// pass identity because Paintability Evaluation context does not carry it.
    /// Does not copy Paintability Evaluation Decisions, evaluate quality, or plan annotation.
    init(
        evaluationContext: GenerationEngine3PaintabilityEvaluationDecisionContext,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity
    ) {
        self.artworkIdentity = evaluationContext.artworkIdentity
        self.runIdentity = evaluationContext.runIdentity
        self.sourceIdentity = evaluationContext.sourceIdentity
        self.configurationIdentity = evaluationContext.configurationIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = evaluationContext.constructionPassIdentity
        self.refinementPassIdentity = evaluationContext.refinementPassIdentity
        self.evaluationPassIdentity = evaluationContext.evaluationPassIdentity
        self.validationPassIdentity = validationPassIdentity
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

    /// Whether this context belongs to the given validation pass.
    func belongs(to candidate: GenerationEngine3QualityValidationPassIdentity) -> Bool {
        validationPassIdentity == candidate
    }
}
