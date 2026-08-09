//
//  GenerationEngine3PublicationAssemblyGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Assembly grouping.
//

import Foundation

/// Subsystem lineage used by Assembly. This is intentionally distinct from
/// Representation Framework decision-category grouping.
nonisolated enum GenerationEngine3PublicationAssemblyLineageKind: String, Sendable, Hashable, Codable, CaseIterable {
    case publicationStrategy
    case primaryPublication
    case secondaryPublication

    static let publicationDomainLineages: [Self] = [
        .publicationStrategy,
        .primaryPublication,
        .secondaryPublication,
    ]

    static func classifying(
        _ decision: GenerationEngine3PublicationDecision
    ) -> Self? {
        if decision.descriptor.hasPrefix("publicationStrategy.") {
            return .publicationStrategy
        }
        if decision.descriptor.hasPrefix("primaryPublication.") {
            return .primaryPublication
        }
        if decision.descriptor.hasPrefix("secondaryPublication.") {
            return .secondaryPublication
        }
        return nil
    }
}

/// One deterministic subsystem-lineage group of existing publication decisions.
nonisolated struct GenerationEngine3PublicationAssemblyLineageGroup: Sendable, Hashable, Codable {
    let kind: GenerationEngine3PublicationAssemblyLineageKind
    let decisions: [GenerationEngine3PublicationDecision]

    init(
        kind: GenerationEngine3PublicationAssemblyLineageKind,
        decisions: [GenerationEngine3PublicationDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3PublicationAssemblyLineageKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication Assembly lineage group kind \(kind.rawValue) does not match decision descriptor lineage."
                )
            }
        }
        self.kind = kind
        self.decisions = decisions
    }

    var count: Int { decisions.count }
    var isEmpty: Bool { decisions.isEmpty }
}
