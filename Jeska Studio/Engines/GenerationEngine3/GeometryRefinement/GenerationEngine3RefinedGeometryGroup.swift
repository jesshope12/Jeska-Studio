//
//  GenerationEngine3RefinedGeometryGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Representation Framework grouping.
//
//  Organises existing Geometry Refinement Decisions into deterministic Refined
//  Geometry groups. Does not create Geometry Refinement Decisions, construct
//  regions, or evaluate paintability.
//

import Foundation

/// Domain group kind used when organising Geometry Refinement Decisions into Refined Geometry.
///
/// Groups architecture-owned refinement decision families. Not Region Construction
/// ownership and not Paintability Evaluation ownership.
nonisolated enum GenerationEngine3RefinedGeometryGroupKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Decisions improving painter-facing geometry form.
    case geometryForm

    /// Decisions improving boundary geometry-bearing quality.
    case boundaryQuality

    /// Decisions improving region readability.
    case regionReadability

    /// Decisions updating lawful topological currency.
    case topologicalCurrency

    /// Decisions preserving identity continuity or recording lawful succession.
    case identityContinuity

    /// Refined Geometry groups produced by architecture-owned refinement decision families.
    static let geometryRefinementDomainGroups: [GenerationEngine3RefinedGeometryGroupKind] = [
        .geometryForm,
        .boundaryQuality,
        .regionReadability,
        .topologicalCurrency,
        .identityContinuity,
    ]

    /// Recovers Refined Geometry group kind from a Geometry Refinement Decision category.
    static func classifying(
        _ decision: GenerationEngine3GeometryRefinementDecision
    ) -> GenerationEngine3RefinedGeometryGroupKind? {
        switch decision.category {
        case .geometryForm:
            return .geometryForm
        case .boundaryQuality:
            return .boundaryQuality
        case .regionReadability:
            return .regionReadability
        case .topologicalCurrency:
            return .topologicalCurrency
        case .identityContinuity:
            return .identityContinuity
        case .refinementPriority, .confidence:
            return nil
        }
    }
}

/// One deterministic group of related Geometry Refinement Decisions within Refined Geometry.
///
/// Groups share a single Refined Geometry group kind. Contents remain existing
/// Geometry Refinement Representation Framework records — organisation does not
/// create decisions.
nonisolated struct GenerationEngine3GeometryRefinementDecisionGroup: Sendable, Hashable, Codable {
    /// Refined Geometry group kind shared by every member.
    let kind: GenerationEngine3RefinedGeometryGroupKind

    /// Group members in deterministic collection order.
    let decisions: [GenerationEngine3GeometryRefinementDecision]

    /// Creates a Geometry Refinement Decision group.
    ///
    /// Fail-closed when any decision does not classify to `kind`.
    init(
        kind: GenerationEngine3RefinedGeometryGroupKind,
        decisions: [GenerationEngine3GeometryRefinementDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3RefinedGeometryGroupKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Geometry Refinement Decision group kind \(kind.rawValue) does not match decision category \(decision.category.rawValue)."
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
