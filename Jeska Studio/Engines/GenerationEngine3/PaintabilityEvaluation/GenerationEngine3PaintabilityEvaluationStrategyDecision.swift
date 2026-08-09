//
//  GenerationEngine3PaintabilityEvaluationStrategyDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Strategy decision record.
//
//  Evaluation decision about how Refined Geometry should be executed for
//  Paintability Evaluation. Does not perform primary/secondary evaluation,
//  assemble Paintability Evaluation, validate quality, or perform generation.
//

import Foundation

/// Paintability Evaluation Strategy kinds produced by Paintability Evaluation Strategy.
///
/// Kind identity for Paintability Evaluation Strategy Decisions only. Decisions
/// remain explainable judgements grounded in Refined Geometry — not primary
/// paintability evaluation, secondary paintability evaluation, or quality validation.
nonisolated enum GenerationEngine3PaintabilityEvaluationStrategyKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Evaluation sequencing across Refined Geometry groups.
    case evaluationSequencing

    /// Evaluation priorities among Refined Geometry–grounded evaluation commitments.
    case evaluationPriority

    /// Evaluation order derived from deterministic Refined Geometry group order.
    case evaluationOrder

    /// Paintability Evaluation readiness signalling for downstream Primary Evaluation.
    case paintabilityEvaluationReadiness

    /// Paintability Evaluation Confidence markers for evaluation certainty constraints.
    case evaluationConfidence
}

/// One immutable Paintability Evaluation Strategy Decision item.
///
/// Wraps a Paintability Evaluation Representation Framework Decision produced by
/// Paintability Evaluation Strategy. Answers only how Refined Geometry should be
/// executed — not how primary/secondary evaluation or quality validation should run.
nonisolated struct GenerationEngine3PaintabilityEvaluationStrategyDecision: Sendable, Hashable, Codable {
    /// Domain that owns Paintability Evaluation Strategy.
    static let owningDomain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Paintability Evaluation Strategy kind represented by this record.
    let kind: GenerationEngine3PaintabilityEvaluationStrategyKind

    /// Underlying Paintability Evaluation Representation Framework Decision.
    let decision: GenerationEngine3PaintabilityEvaluationDecision

    /// Creates a Paintability Evaluation Strategy Decision over a framework Decision record.
    ///
    /// Fail-closed when the Paintability Evaluation Decision category does not match
    /// the strategy kind, or when Refined Geometry lineage is absent.
    init(
        kind: GenerationEngine3PaintabilityEvaluationStrategyKind,
        decision: GenerationEngine3PaintabilityEvaluationDecision
    ) throws {
        let expectedCategory = Self.category(for: kind)
        guard decision.category == expectedCategory else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation Strategy Decision kind \(kind.rawValue) requires Paintability Evaluation Decision category \(expectedCategory.rawValue); found \(decision.category.rawValue)."
            )
        }

        guard decision.sourceGeometryRefinementDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation Strategy Decision requires Refined Geometry lineage via sourceGeometryRefinementDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
    }

    /// Paintability Evaluation Decision category owned by the given strategy kind.
    static func category(
        for kind: GenerationEngine3PaintabilityEvaluationStrategyKind
    ) -> GenerationEngine3PaintabilityEvaluationDecisionCategory {
        switch kind {
        case .evaluationSequencing, .evaluationPriority, .evaluationOrder:
            return .evaluationPriority
        case .paintabilityEvaluationReadiness, .evaluationConfidence:
            return .confidence
        }
    }

    var identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier { decision.identifier }
    var category: GenerationEngine3PaintabilityEvaluationDecisionCategory { decision.category }
    var confidence: GenerationEngine3PaintabilityEvaluationConfidence { decision.confidence }
    var context: GenerationEngine3PaintabilityEvaluationDecisionContext { decision.context }
    var ordinal: UInt64 { decision.ordinal }
    var descriptor: String { decision.descriptor }
    var sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier? {
        decision.sourceGeometryRefinementDecisionIdentifier
    }
}
