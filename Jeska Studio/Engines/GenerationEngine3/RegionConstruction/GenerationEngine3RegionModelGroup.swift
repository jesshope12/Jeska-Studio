//
//  GenerationEngine3RegionModelGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Model Assembly grouping.
//
//  Organises existing Region Construction Decisions into deterministic Region
//  Model groups. Does not create Region Construction Decisions, refine
//  geometry, or perform generation behaviour.
//

import Foundation

/// Domain group kind used when organising Region Construction Decisions into a Region Model.
///
/// Groups Construction Strategy, Primary Region Construction, and Secondary
/// Region Construction decisions. Not geometry authorship and not paintability.
nonisolated enum GenerationEngine3RegionModelGroupKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Decisions produced by Construction Strategy.
    case constructionStrategy

    /// Decisions produced by Primary Region Construction.
    case primaryRegionConstruction

    /// Decisions produced by Secondary Region Construction.
    case secondaryRegionConstruction

    /// Region Model groups produced by the implemented Region Construction subsystems.
    static let regionConstructionDomainGroups: [GenerationEngine3RegionModelGroupKind] = [
        .constructionStrategy,
        .primaryRegionConstruction,
        .secondaryRegionConstruction,
    ]

    /// Recovers Region Model group kind from Region Construction Decision descriptor lineage.
    ///
    /// Uses construction subsystem descriptor conventions:
    /// `constructionStrategy.*`, `primaryRegionConstruction.*`, `secondaryRegionConstruction.*`.
    static func classifying(
        _ decision: GenerationEngine3RegionConstructionDecision
    ) -> GenerationEngine3RegionModelGroupKind? {
        if decision.descriptor.hasPrefix("constructionStrategy.") {
            return .constructionStrategy
        }
        if decision.descriptor.hasPrefix("primaryRegionConstruction.") {
            return .primaryRegionConstruction
        }
        if decision.descriptor.hasPrefix("secondaryRegionConstruction.") {
            return .secondaryRegionConstruction
        }
        return nil
    }
}

/// One deterministic group of related Region Construction Decisions within a Region Model.
///
/// Groups share a single Region Model group kind. Contents remain existing
/// Region Model Framework records — assembly does not create decisions.
nonisolated struct GenerationEngine3RegionConstructionDecisionGroup: Sendable, Hashable, Codable {
    /// Region Model group kind shared by every member.
    let kind: GenerationEngine3RegionModelGroupKind

    /// Group members in deterministic collection order.
    let decisions: [GenerationEngine3RegionConstructionDecision]

    /// Creates a Region Construction Decision group.
    ///
    /// Fail-closed when any decision does not classify to `kind`.
    init(
        kind: GenerationEngine3RegionModelGroupKind,
        decisions: [GenerationEngine3RegionConstructionDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3RegionModelGroupKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .contractUnmet,
                    detail: "Region Construction Decision group kind \(kind.rawValue) does not match decision descriptor lineage."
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
