//
//  GenerationEngine3ArtworkRepresentationGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Representation Assembly grouping.
//
//  Organises existing Authoring Decisions into deterministic representation
//  groups. Does not create Authoring Decisions, build regions, or perform
//  generation behaviour.
//

import Foundation

/// Domain group kind used when organising Authoring Decisions into an Artwork Representation.
///
/// Groups Authoring Strategy, Structural Authoring, and Detail Authoring
/// decisions. Not a Region Model hierarchy and not geometry authorship.
nonisolated enum GenerationEngine3ArtworkRepresentationGroupKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Decisions produced by Authoring Strategy.
    case authoringStrategy

    /// Decisions produced by Structural Authoring.
    case structuralAuthoring

    /// Decisions produced by Detail Authoring.
    case detailAuthoring

    /// Representation groups produced by the implemented authoring subsystems.
    static let artworkAuthoringDomainGroups: [GenerationEngine3ArtworkRepresentationGroupKind] = [
        .authoringStrategy,
        .structuralAuthoring,
        .detailAuthoring,
    ]

    /// Recovers representation-group kind from Authoring Decision descriptor lineage.
    ///
    /// Uses authoring subsystem descriptor conventions:
    /// `authoringStrategy.*`, `structuralAuthoring.*`, `detailAuthoring.*`.
    static func classifying(
        _ decision: GenerationEngine3AuthoringDecision
    ) -> GenerationEngine3ArtworkRepresentationGroupKind? {
        if decision.descriptor.hasPrefix("authoringStrategy.") {
            return .authoringStrategy
        }
        if decision.descriptor.hasPrefix("structuralAuthoring.") {
            return .structuralAuthoring
        }
        if decision.descriptor.hasPrefix("detailAuthoring.") {
            return .detailAuthoring
        }
        return nil
    }
}

/// One deterministic group of related Authoring Decisions within an Artwork Representation.
///
/// Groups share a single representation-group kind. Contents remain existing
/// Artwork Representation Framework records — assembly does not create decisions.
nonisolated struct GenerationEngine3AuthoringDecisionGroup: Sendable, Hashable, Codable {
    /// Representation-group kind shared by every member.
    let kind: GenerationEngine3ArtworkRepresentationGroupKind

    /// Group members in deterministic collection order.
    let decisions: [GenerationEngine3AuthoringDecision]

    /// Creates an authoring-decision group.
    ///
    /// Fail-closed when any decision does not classify to `kind`.
    init(
        kind: GenerationEngine3ArtworkRepresentationGroupKind,
        decisions: [GenerationEngine3AuthoringDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3ArtworkRepresentationGroupKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .contractUnmet,
                    detail: "Authoring decision group kind \(kind.rawValue) does not match decision descriptor lineage."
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
