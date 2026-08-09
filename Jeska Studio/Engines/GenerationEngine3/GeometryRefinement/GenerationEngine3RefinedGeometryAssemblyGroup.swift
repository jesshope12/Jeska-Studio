//
//  GenerationEngine3RefinedGeometryAssemblyGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Refined Geometry Assembly grouping.
//
//  Organises existing Geometry Refinement Decisions into deterministic assembly
//  lineage groups. Does not create Geometry Refinement Decisions, refine
//  geometry, or evaluate paintability.
//

import Foundation

/// Domain lineage kind used when consolidating Geometry Refinement Decisions
/// into authoritative Refined Geometry.
///
/// Groups Geometry Refinement Strategy, Primary Geometry Refinement, and
/// Secondary Geometry Refinement decisions. Not category-family organisation
/// (owned by the Representation Framework) and not Paintability Evaluation.
nonisolated enum GenerationEngine3RefinedGeometryAssemblyLineageKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Decisions produced by Geometry Refinement Strategy.
    case geometryRefinementStrategy

    /// Decisions produced by Primary Geometry Refinement.
    case primaryGeometryRefinement

    /// Decisions produced by Secondary Geometry Refinement.
    case secondaryGeometryRefinement

    /// Assembly lineages produced by the implemented Geometry Refinement subsystems.
    static let geometryRefinementDomainLineages: [GenerationEngine3RefinedGeometryAssemblyLineageKind] = [
        .geometryRefinementStrategy,
        .primaryGeometryRefinement,
        .secondaryGeometryRefinement,
    ]

    /// Recovers assembly lineage kind from Geometry Refinement Decision descriptor lineage.
    ///
    /// Uses refinement subsystem descriptor conventions:
    /// `geometryRefinementStrategy.*`, `primaryGeometryRefinement.*`,
    /// `secondaryGeometryRefinement.*`.
    static func classifying(
        _ decision: GenerationEngine3GeometryRefinementDecision
    ) -> GenerationEngine3RefinedGeometryAssemblyLineageKind? {
        if decision.descriptor.hasPrefix("geometryRefinementStrategy.") {
            return .geometryRefinementStrategy
        }
        if decision.descriptor.hasPrefix("primaryGeometryRefinement.") {
            return .primaryGeometryRefinement
        }
        if decision.descriptor.hasPrefix("secondaryGeometryRefinement.") {
            return .secondaryGeometryRefinement
        }
        return nil
    }
}

/// One deterministic lineage group of related Geometry Refinement Decisions
/// within Refined Geometry Assembly.
///
/// Groups share a single assembly lineage kind. Contents remain existing
/// Geometry Refinement Representation Framework records — assembly does not
/// create decisions.
nonisolated struct GenerationEngine3RefinedGeometryAssemblyLineageGroup: Sendable, Hashable, Codable {
    /// Assembly lineage kind shared by every member.
    let kind: GenerationEngine3RefinedGeometryAssemblyLineageKind

    /// Group members in deterministic collection order.
    let decisions: [GenerationEngine3GeometryRefinementDecision]

    /// Creates a Refined Geometry Assembly lineage group.
    ///
    /// Fail-closed when any decision does not classify to `kind`.
    init(
        kind: GenerationEngine3RefinedGeometryAssemblyLineageKind,
        decisions: [GenerationEngine3GeometryRefinementDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3RefinedGeometryAssemblyLineageKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Refined Geometry Assembly lineage group kind \(kind.rawValue) does not match decision descriptor lineage."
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
