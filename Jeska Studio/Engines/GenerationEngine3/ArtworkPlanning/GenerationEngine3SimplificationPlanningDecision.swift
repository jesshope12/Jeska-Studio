//
//  GenerationEngine3SimplificationPlanningDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Simplification Planning decision record.
//
//  Planning decision about what may be simplified without violating
//  Preservation Planning. Does not allocate detail, determine region density,
//  build regions, modify geometry, or perform Artwork Authoring.
//

import Foundation

/// Simplification Planning kinds produced by Simplification Planning.
///
/// Kind identity for Simplification Planning Decisions only. Decisions remain
/// explainable judgements grounded in Artistic Intent and constrained by
/// Preservation Planning — not region geometry, detail allocation, or
/// density commitments.
nonisolated enum GenerationEngine3SimplificationPlanningKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Elements eligible for simplification under Intent and preservation constraints.
    case simplificationEligibility

    /// Relative priority among lawful simplification opportunities.
    case simplificationPriority

    /// Reduction tolerance for calming releasable complexity.
    case reductionTolerance

    /// Structural simplification limits protecting preserved structure.
    case structuralSimplificationLimit

    /// Simplification hierarchy among lawful simplification opportunities.
    case simplificationHierarchy

    /// Simplification confidence markers for planning certainty.
    case simplificationConfidence
}

/// One immutable Simplification Planning Decision item.
///
/// Wraps an Artwork Plan Framework Planning Decision produced by Simplification
/// Planning. Answers only what artistic elements may be simplified without
/// violating the preservation strategy — not how regions or geometry should
/// be built.
nonisolated struct GenerationEngine3SimplificationPlanningDecision: Sendable, Hashable, Codable {
    /// Domain that owns Simplification Planning.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Simplification Planning kind represented by this record.
    let kind: GenerationEngine3SimplificationPlanningKind

    /// Underlying Artwork Plan Framework Planning Decision.
    let decision: GenerationEngine3PlanningDecision

    /// Creates a Simplification Planning Decision over a Planning Decision record.
    ///
    /// Fail-closed when the Planning Decision category is not `.simplification`,
    /// or when Artistic Finding lineage is absent.
    init(
        kind: GenerationEngine3SimplificationPlanningKind,
        decision: GenerationEngine3PlanningDecision
    ) throws {
        guard decision.category == .simplification else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Simplification Planning Decision requires Planning Decision category simplification; found \(decision.category.rawValue)."
            )
        }

        guard decision.sourceFindingIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Simplification Planning Decision requires Artistic Intent lineage via sourceFindingIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
    }

    var identifier: GenerationEngine3PlanningDecisionIdentifier { decision.identifier }
    var category: GenerationEngine3PlanningDecisionCategory { decision.category }
    var confidence: GenerationEngine3PlanningConfidence { decision.confidence }
    var context: GenerationEngine3PlanningDecisionContext { decision.context }
    var ordinal: UInt64 { decision.ordinal }
    var descriptor: String { decision.descriptor }
    var sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier? {
        decision.sourceFindingIdentifier
    }
}
