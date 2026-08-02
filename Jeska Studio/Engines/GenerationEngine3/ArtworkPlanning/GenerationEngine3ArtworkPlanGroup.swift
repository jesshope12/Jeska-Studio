//
//  GenerationEngine3ArtworkPlanGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Plan Assembly grouping.
//
//  Organises existing Planning Decisions into deterministic plan groups.
//  Does not create Planning Decisions, build regions, or perform authoring.
//

import Foundation

/// Domain group kind used when organising Planning Decisions into an Artwork Plan.
///
/// Groups Preservation, Simplification, Detail, and Region Density planning
/// decisions. Not a Region Model hierarchy and not an authoring execution plan.
nonisolated enum GenerationEngine3ArtworkPlanGroupKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Decisions produced by Preservation Planning.
    case preservation

    /// Decisions produced by Simplification Planning.
    case simplification

    /// Decisions produced by Detail Planning.
    case detail

    /// Decisions produced by Region Density Planning.
    case regionDensity

    /// Plan groups produced by the implemented planning subsystems.
    static let artworkPlanningDomainGroups: [GenerationEngine3ArtworkPlanGroupKind] = [
        .preservation,
        .simplification,
        .detail,
        .regionDensity,
    ]

    /// Recovers plan-group kind from a Planning Decision category.
    static func classifying(
        _ decision: GenerationEngine3PlanningDecision
    ) -> GenerationEngine3ArtworkPlanGroupKind? {
        switch decision.category {
        case .preservation:
            return .preservation
        case .simplification:
            return .simplification
        case .detail:
            return .detail
        case .regionDensity:
            return .regionDensity
        case .executionPriority, .palette, .confidence:
            return nil
        }
    }
}

/// One deterministic group of related Planning Decisions within an Artwork Plan.
///
/// Groups share a single plan-group kind. Contents remain existing Artwork Plan
/// Framework records — assembly does not create decisions.
nonisolated struct GenerationEngine3PlanningDecisionGroup: Sendable, Hashable, Codable {
    /// Plan-group kind shared by every member.
    let kind: GenerationEngine3ArtworkPlanGroupKind

    /// Group members in deterministic collection order.
    let decisions: [GenerationEngine3PlanningDecision]

    /// Creates a planning-decision group.
    ///
    /// Fail-closed when any decision does not classify to `kind`.
    init(
        kind: GenerationEngine3ArtworkPlanGroupKind,
        decisions: [GenerationEngine3PlanningDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3ArtworkPlanGroupKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .contractUnmet,
                    detail: "Planning decision group kind \(kind.rawValue) does not match decision category \(decision.category.rawValue)."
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
