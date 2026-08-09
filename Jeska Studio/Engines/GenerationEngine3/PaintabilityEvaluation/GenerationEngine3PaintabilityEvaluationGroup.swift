//
//  GenerationEngine3PaintabilityEvaluationGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Representation Framework grouping.
//
//  Organises existing Paintability Evaluation Decisions into deterministic
//  Paintability Evaluation groups. Does not create Paintability Evaluation
//  Decisions, refine geometry, or validate quality.
//

import Foundation

/// Domain group kind used when organising Paintability Evaluation Decisions into Paintability Evaluation.
///
/// Groups architecture-owned evaluation decision families. Not Geometry Refinement
/// ownership and not Quality Validation ownership.
nonisolated enum GenerationEngine3PaintabilityEvaluationGroupKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Decisions judging region usability as practical painting units.
    case regionUsability

    /// Decisions judging region accessibility for freehand reach and fill.
    case regionAccessibility

    /// Decisions judging region readability of extent and separation.
    case regionReadability

    /// Decisions judging interaction suitability of form and neighbourhood.
    case interactionSuitability

    /// Decisions judging geometric paintability of refined form and boundaries.
    case geometricPaintability

    /// Decisions judging structural / page-level paintability.
    case structuralPaintability

    /// Paintability Evaluation groups produced by architecture-owned evaluation decision families.
    static let paintabilityEvaluationDomainGroups: [GenerationEngine3PaintabilityEvaluationGroupKind] = [
        .regionUsability,
        .regionAccessibility,
        .regionReadability,
        .interactionSuitability,
        .geometricPaintability,
        .structuralPaintability,
    ]

    /// Recovers Paintability Evaluation group kind from a Paintability Evaluation Decision category.
    static func classifying(
        _ decision: GenerationEngine3PaintabilityEvaluationDecision
    ) -> GenerationEngine3PaintabilityEvaluationGroupKind? {
        switch decision.category {
        case .regionUsability:
            return .regionUsability
        case .regionAccessibility:
            return .regionAccessibility
        case .regionReadability:
            return .regionReadability
        case .interactionSuitability:
            return .interactionSuitability
        case .geometricPaintability:
            return .geometricPaintability
        case .structuralPaintability:
            return .structuralPaintability
        case .evaluationPriority, .confidence:
            return nil
        }
    }
}

/// One deterministic group of related Paintability Evaluation Decisions within Paintability Evaluation.
///
/// Groups share a single Paintability Evaluation group kind. Contents remain existing
/// Paintability Evaluation Representation Framework records — organisation does not
/// create decisions.
nonisolated struct GenerationEngine3PaintabilityEvaluationDecisionGroup: Sendable, Hashable, Codable {
    /// Paintability Evaluation group kind shared by every member.
    let kind: GenerationEngine3PaintabilityEvaluationGroupKind

    /// Group members in deterministic collection order.
    let decisions: [GenerationEngine3PaintabilityEvaluationDecision]

    /// Creates a Paintability Evaluation Decision group.
    ///
    /// Fail-closed when any decision does not classify to `kind`.
    init(
        kind: GenerationEngine3PaintabilityEvaluationGroupKind,
        decisions: [GenerationEngine3PaintabilityEvaluationDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3PaintabilityEvaluationGroupKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation Decision group kind \(kind.rawValue) does not match decision category \(decision.category.rawValue)."
                )
            }
        }

        self.kind = kind
        self.decisions = decisions
    }

    /// Number of decisions in this group.
    var count: Int { decisions.count }

    /// Whether this group contains no decisions.
    var isEmpty: Bool { decisions.isEmpty }
}
