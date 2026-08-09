//
//  GenerationEngine3SecondaryPaintabilityEvaluation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Paintability Evaluation record.
//
//  Durable intermediate result of complementary paintability evaluation around
//  Primary Paintability Evaluation. Does not assemble final Paintability
//  Evaluation, validate quality, or perform generation behaviour.
//

import Foundation

/// Durable intermediate record of successful Secondary Paintability Evaluation for one evaluation pass.
///
/// Answers only complementary paintability judgement around Primary. Preserves
/// Refined Geometry, Strategy, and Primary lineage. Primary remains authoritative
/// for everything it already evaluated; Assembly consolidates later.
nonisolated struct GenerationEngine3SecondaryPaintabilityEvaluation: Sendable, Hashable, Codable {
    /// Domain that owns Secondary Paintability Evaluation.
    static let owningDomain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Admitted Source Identity providing provenance for the secondary decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Region Construction pass whose Region Model grounded the refined geometry.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry was evaluated.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Evaluation pass that owns the produced Secondary Paintability Evaluation Decisions.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this evaluation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Geometry Refinement Confidence that grounded this Secondary Paintability Evaluation.
    let refinementConfidence: GenerationEngine3GeometryRefinementConfidence

    /// Geometry Refinement State that grounded this Secondary Paintability Evaluation.
    let refinementState: GenerationEngine3GeometryRefinementState

    /// Primary Paintability Evaluation Confidence preserved from the Primary input.
    ///
    /// Never overwritten by Secondary. Assembly consolidates later.
    let primaryEvaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence

    /// Aggregate Paintability Evaluation Confidence produced by Secondary evaluation only.
    ///
    /// Derived from Secondary decisions. Never upgrades Geometry Refinement Confidence
    /// and never represents Quality Validation confidence.
    let evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence

    /// Secondary Paintability Evaluation Decisions produced in deterministic order.
    let secondaryDecisions: [GenerationEngine3SecondaryPaintabilityEvaluationDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        refinementConfidence: GenerationEngine3GeometryRefinementConfidence,
        refinementState: GenerationEngine3GeometryRefinementState,
        primaryEvaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence,
        evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence,
        secondaryDecisions: [GenerationEngine3SecondaryPaintabilityEvaluationDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.refinementConfidence = refinementConfidence
        self.refinementState = refinementState
        self.primaryEvaluationConfidence = primaryEvaluationConfidence
        self.evaluationConfidence = evaluationConfidence
        self.secondaryDecisions = secondaryDecisions
    }

    /// Underlying Paintability Evaluation Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3PaintabilityEvaluationDecision] {
        secondaryDecisions.map(\.decision)
    }

    /// Number of secondary paintability evaluation decisions produced.
    var count: Int { secondaryDecisions.count }

    /// Whether no secondary paintability evaluation decisions were produced.
    var isEmpty: Bool { secondaryDecisions.isEmpty }

    /// Secondary Paintability Evaluation kinds present, in production order.
    var kinds: [GenerationEngine3SecondaryPaintabilityEvaluationKind] {
        secondaryDecisions.map(\.kind)
    }
}
