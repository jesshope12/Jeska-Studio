//
//  GenerationEngine3PrimaryPaintabilityEvaluation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Paintability Evaluation record.
//
//  Durable intermediate result of transforming Paintability Evaluation Strategy
//  and Refined Geometry into Primary Paintability Evaluation Decisions. Does not
//  perform secondary evaluation, assemble final Paintability Evaluation, validate
//  quality, or perform generation behaviour.
//

import Foundation

/// Durable intermediate record of successful Primary Paintability Evaluation for one evaluation pass.
///
/// Answers only primary paintability judgement of authoritative Refined Geometry.
/// Preserves Refined Geometry lineage through Paintability Evaluation Decision
/// source-refinement identifiers, and Paintability Evaluation Strategy lineage
/// through source strategy decision identifiers.
///
/// This is the initial authoritative primary-evaluation result for the pass.
/// Completion, consolidation, and validation-ready publication are owned by
/// Paintability Evaluation Assembly.
nonisolated struct GenerationEngine3PrimaryPaintabilityEvaluation: Sendable, Hashable, Codable {
    /// Domain that owns Primary Paintability Evaluation.
    static let owningDomain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Admitted Source Identity providing provenance for the primary decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Region Construction pass whose Region Model grounded the refined geometry.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry was evaluated.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Evaluation pass that owns the produced Primary Paintability Evaluation Decisions.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this evaluation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Geometry Refinement Confidence that grounded this Primary Paintability Evaluation.
    let refinementConfidence: GenerationEngine3GeometryRefinementConfidence

    /// Geometry Refinement State that grounded this Primary Paintability Evaluation.
    let refinementState: GenerationEngine3GeometryRefinementState

    /// Aggregate Paintability Evaluation Confidence produced by Primary evaluation.
    ///
    /// Derived from Primary Paintability Evaluation Decisions. Never upgrades
    /// Geometry Refinement Confidence and never represents Quality Validation confidence.
    let evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence

    /// Primary Paintability Evaluation Decisions produced in deterministic order.
    let primaryDecisions: [GenerationEngine3PrimaryPaintabilityEvaluationDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        refinementConfidence: GenerationEngine3GeometryRefinementConfidence,
        refinementState: GenerationEngine3GeometryRefinementState,
        evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence,
        primaryDecisions: [GenerationEngine3PrimaryPaintabilityEvaluationDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.refinementConfidence = refinementConfidence
        self.refinementState = refinementState
        self.evaluationConfidence = evaluationConfidence
        self.primaryDecisions = primaryDecisions
    }

    /// Underlying Paintability Evaluation Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3PaintabilityEvaluationDecision] {
        primaryDecisions.map(\.decision)
    }

    /// Number of primary paintability evaluation decisions produced.
    var count: Int { primaryDecisions.count }

    /// Whether no primary paintability evaluation decisions were produced.
    var isEmpty: Bool { primaryDecisions.isEmpty }

    /// Primary Paintability Evaluation kinds present, in production order.
    var kinds: [GenerationEngine3PrimaryPaintabilityEvaluationKind] {
        primaryDecisions.map(\.kind)
    }
}
