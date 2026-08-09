//
//  GenerationEngine3PaintabilityEvaluationAssemblyGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Assembly grouping.
//
//  Organises existing Paintability Evaluation Decisions into deterministic
//  assembly lineage groups. Does not create Paintability Evaluation Decisions,
//  evaluate paintability, or validate quality.
//

import Foundation

/// Domain lineage kind used when consolidating Paintability Evaluation Decisions
/// into authoritative Paintability Evaluation.
///
/// Groups Paintability Evaluation Strategy, Primary Paintability Evaluation, and
/// Secondary Paintability Evaluation decisions. Not category-family organisation
/// (owned by the Representation Framework) and not Quality Validation.
nonisolated enum GenerationEngine3PaintabilityEvaluationAssemblyLineageKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Decisions produced by Paintability Evaluation Strategy.
    case paintabilityEvaluationStrategy

    /// Decisions produced by Primary Paintability Evaluation.
    case primaryPaintabilityEvaluation

    /// Decisions produced by Secondary Paintability Evaluation.
    case secondaryPaintabilityEvaluation

    /// Assembly lineages produced by the implemented Paintability Evaluation subsystems.
    static let paintabilityEvaluationDomainLineages: [GenerationEngine3PaintabilityEvaluationAssemblyLineageKind] = [
        .paintabilityEvaluationStrategy,
        .primaryPaintabilityEvaluation,
        .secondaryPaintabilityEvaluation,
    ]

    /// Recovers assembly lineage kind from Paintability Evaluation Decision descriptor lineage.
    ///
    /// Uses evaluation subsystem descriptor conventions:
    /// `paintabilityEvaluationStrategy.*`, `primaryPaintabilityEvaluation.*`,
    /// `secondaryPaintabilityEvaluation.*`.
    static func classifying(
        _ decision: GenerationEngine3PaintabilityEvaluationDecision
    ) -> GenerationEngine3PaintabilityEvaluationAssemblyLineageKind? {
        if decision.descriptor.hasPrefix("paintabilityEvaluationStrategy.") {
            return .paintabilityEvaluationStrategy
        }
        if decision.descriptor.hasPrefix("primaryPaintabilityEvaluation.") {
            return .primaryPaintabilityEvaluation
        }
        if decision.descriptor.hasPrefix("secondaryPaintabilityEvaluation.") {
            return .secondaryPaintabilityEvaluation
        }
        return nil
    }
}

/// One deterministic lineage group of related Paintability Evaluation Decisions
/// within Paintability Evaluation Assembly.
///
/// Groups share a single assembly lineage kind. Contents remain existing
/// Paintability Evaluation Representation Framework records — assembly does not
/// create decisions.
nonisolated struct GenerationEngine3PaintabilityEvaluationAssemblyLineageGroup: Sendable, Hashable, Codable {
    /// Assembly lineage kind shared by every member.
    let kind: GenerationEngine3PaintabilityEvaluationAssemblyLineageKind

    /// Group members in deterministic collection order.
    let decisions: [GenerationEngine3PaintabilityEvaluationDecision]

    /// Creates a Paintability Evaluation Assembly lineage group.
    ///
    /// Fail-closed when any decision does not classify to `kind`.
    init(
        kind: GenerationEngine3PaintabilityEvaluationAssemblyLineageKind,
        decisions: [GenerationEngine3PaintabilityEvaluationDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation Assembly lineage group kind \(kind.rawValue) does not match decision descriptor lineage."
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
