//
//  GenerationEngine3PaintabilityEvaluationDecisionContext.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Representation Framework lineage context.
//
//  Binds Paintability Evaluation Decisions to Canonical Artwork Model identity
//  relationships and Refined Geometry lineage. Does not write facets,
//  perform evaluation, or produce quality / publication.
//

import Foundation

/// Lineage context shared by Paintability Evaluation Decisions within one evaluation pass.
///
/// Integrates with the Canonical Artwork Model through existing identity
/// values (artwork, run, source, configuration). Preserves Region Construction
/// and Geometry Refinement pass lineage so Paintability Evaluation remains
/// traceable to the Refined Geometry it evaluates.
nonisolated struct GenerationEngine3PaintabilityEvaluationDecisionContext: Sendable, Hashable, Codable {
    /// Domain that owns Paintability Evaluation Decisions / Paintability Evaluation.
    static let owningDomain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Artwork being authored.
    let artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Generation Run that owns the Canonical Artwork Model evolution.
    let runIdentity: GenerationEngine3RunIdentity

    /// Admitted Source Identity providing provenance for Paintability Evaluation.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Configuration posture participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Region Construction pass whose Region Model grounded the refined geometry being evaluated.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry this evaluation judges.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Evaluation pass that owns this Paintability Evaluation body.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Creates a Paintability Evaluation Decision context from explicit identity linkage.
    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity
    ) {
        self.artworkIdentity = artworkIdentity
        self.runIdentity = runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
    }

    /// Creates a Paintability Evaluation Decision context from Canonical Artwork Model core identity.
    ///
    /// Requires admitted Source Identity. Does not mutate the model.
    init(
        coreIdentity: GenerationEngine3CoreArtworkIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity
    ) throws {
        guard let sourceIdentity = coreIdentity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .missingRequiredFacet,
                detail: "Paintability Evaluation Decision context requires admitted Source Identity."
            )
        }

        self.artworkIdentity = coreIdentity.artworkIdentity
        self.runIdentity = coreIdentity.runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
    }

    /// Creates a Paintability Evaluation Decision context from Geometry Refinement context.
    ///
    /// Reuses CAM identity and Region Construction / Geometry Refinement pass lineage.
    /// Does not copy Geometry Refinement Decisions, Refined Geometry content, or perform evaluation.
    init(
        refinementContext: GenerationEngine3GeometryRefinementDecisionContext,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity
    ) {
        self.artworkIdentity = refinementContext.artworkIdentity
        self.runIdentity = refinementContext.runIdentity
        self.sourceIdentity = refinementContext.sourceIdentity
        self.configurationIdentity = refinementContext.configurationIdentity
        self.constructionPassIdentity = refinementContext.constructionPassIdentity
        self.refinementPassIdentity = refinementContext.refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
    }

    /// Whether this context is owned by the given Generation Run.
    func isOwnedBy(runIdentity candidate: GenerationEngine3RunIdentity) -> Bool {
        runIdentity == candidate
    }

    /// Whether this context is linked to the given admitted source.
    func isLinked(to candidate: GenerationEngine3SourceIdentity) -> Bool {
        sourceIdentity == candidate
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

    /// Whether this context belongs to the given evaluation pass.
    func belongs(to candidate: GenerationEngine3PaintabilityEvaluationPassIdentity) -> Bool {
        evaluationPassIdentity == candidate
    }
}
