//
//  GenerationEngine3PublicationGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Representation Framework grouping.
//
//  Organises existing Publication Decisions into deterministic Publication
//  groups. Does not create Publication Decisions, perform publication, export,
//  or decide commercial readiness.
//

import Foundation

/// Domain group kind used when organising Publication Decisions into Publication.
///
/// Groups architecture-owned publication decision families. Not Quality
/// Validation ownership, not Annotation & Label Planning ownership, and not
/// Strategy / Primary / Secondary / Assembly lineage groups.
nonisolated enum GenerationEngine3PublicationGroupKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Decisions judging publication eligibility.
    case publicationEligibility

    /// Decisions judging publication completeness.
    case publicationCompleteness

    /// Decisions judging publication structure eligibility.
    case publicationStructure

    /// Decisions judging cross-component / cross-representation consistency.
    case publicationConsistency

    /// Decisions judging direct projection eligibility for Export.
    case publicationProjectionReadiness

    /// Decisions judging required publication component integrity.
    case publicationComponentIntegrity

    /// Decisions judging authoritative publication representation integrity.
    case publicationRepresentationIntegrity

    /// Publication groups produced by architecture-owned publication decision families.
    static let publicationDomainGroups: [GenerationEngine3PublicationGroupKind] = [
        .publicationEligibility,
        .publicationCompleteness,
        .publicationStructure,
        .publicationConsistency,
        .publicationProjectionReadiness,
        .publicationComponentIntegrity,
        .publicationRepresentationIntegrity,
    ]

    /// Recovers Publication group kind from a Publication Decision category.
    static func classifying(
        _ decision: GenerationEngine3PublicationDecision
    ) -> GenerationEngine3PublicationGroupKind? {
        switch decision.category {
        case .publicationEligibility:
            return .publicationEligibility
        case .publicationCompleteness:
            return .publicationCompleteness
        case .publicationStructure:
            return .publicationStructure
        case .publicationConsistency:
            return .publicationConsistency
        case .publicationProjectionReadiness:
            return .publicationProjectionReadiness
        case .publicationComponentIntegrity:
            return .publicationComponentIntegrity
        case .publicationRepresentationIntegrity:
            return .publicationRepresentationIntegrity
        case .publicationOrdering, .publicationPriority, .publicationReadiness, .confidence:
            return nil
        }
    }
}

/// One deterministic group of related Publication Decisions within Publication.
///
/// Groups share a single Publication group kind. Contents remain existing
/// Publication Representation Framework records — organisation does not
/// create decisions.
nonisolated struct GenerationEngine3PublicationDecisionGroup: Sendable, Hashable, Codable {
    /// Publication group kind shared by every member.
    let kind: GenerationEngine3PublicationGroupKind

    /// Group members in deterministic collection order.
    let decisions: [GenerationEngine3PublicationDecision]

    /// Creates a Publication Decision group.
    ///
    /// Fail-closed when any decision does not classify to `kind`.
    init(
        kind: GenerationEngine3PublicationGroupKind,
        decisions: [GenerationEngine3PublicationDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3PublicationGroupKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication Decision group kind \(kind.rawValue) does not match decision category \(decision.category.rawValue)."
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
