//
//  GenerationEngine3PaintabilityEvaluationStrategy.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Strategy record.
//
//  Durable result of transforming Refined Geometry into Paintability Evaluation
//  Strategy Decisions. Does not perform primary/secondary evaluation, assemble
//  Paintability Evaluation, or perform generation behaviour.
//

import Foundation

/// Durable record of successful Paintability Evaluation Strategy for one evaluation pass.
///
/// Answers only how Refined Geometry should be executed to produce Paintability
/// Evaluation. Preserves Refined Geometry lineage through Paintability Evaluation
/// Decision source-refinement identifiers and evaluation-pass context.
nonisolated struct GenerationEngine3PaintabilityEvaluationStrategy: Sendable, Hashable, Codable {
    /// Domain that owns Paintability Evaluation Strategy.
    static let owningDomain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Admitted Source Identity providing provenance for the strategy decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Region Construction pass whose Region Model grounded the refined geometry.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry grounded these decisions.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Evaluation pass that owns the produced Paintability Evaluation Strategy Decisions.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this evaluation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Geometry Refinement Confidence that grounded this Paintability Evaluation Strategy.
    let refinementConfidence: GenerationEngine3GeometryRefinementConfidence

    /// Geometry Refinement State that grounded this Paintability Evaluation Strategy.
    let refinementState: GenerationEngine3GeometryRefinementState

    /// Paintability Evaluation Strategy Decisions produced in deterministic order.
    let strategyDecisions: [GenerationEngine3PaintabilityEvaluationStrategyDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        refinementConfidence: GenerationEngine3GeometryRefinementConfidence,
        refinementState: GenerationEngine3GeometryRefinementState,
        strategyDecisions: [GenerationEngine3PaintabilityEvaluationStrategyDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.refinementConfidence = refinementConfidence
        self.refinementState = refinementState
        self.strategyDecisions = strategyDecisions
    }

    /// Underlying Paintability Evaluation Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3PaintabilityEvaluationDecision] {
        strategyDecisions.map(\.decision)
    }

    /// Number of paintability evaluation strategy decisions produced.
    var count: Int { strategyDecisions.count }

    /// Whether no paintability evaluation strategy decisions were produced.
    var isEmpty: Bool { strategyDecisions.isEmpty }

    /// Paintability Evaluation Strategy kinds present, in production order.
    var kinds: [GenerationEngine3PaintabilityEvaluationStrategyKind] {
        strategyDecisions.map(\.kind)
    }
}
