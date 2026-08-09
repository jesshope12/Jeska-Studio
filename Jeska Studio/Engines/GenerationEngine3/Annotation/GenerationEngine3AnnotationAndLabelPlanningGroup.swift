//
//  GenerationEngine3AnnotationAndLabelPlanningGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Representation Framework grouping.
//
//  Organises existing Annotation & Label Planning Decisions into deterministic
//  Annotation & Label Planning groups. Does not create Annotation & Label Planning
//  Decisions, place labels, detect collisions, or decide publication readiness.
//

import Foundation

/// Domain group kind used when organising Annotation & Label Planning Decisions into Annotation & Label Planning.
///
/// Groups architecture-owned planning decision families. Not Quality Validation
/// ownership, not Publication ownership, and not Strategy / Primary / Secondary /
/// Assembly lineage groups.
nonisolated enum GenerationEngine3AnnotationAndLabelPlanningGroupKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Decisions judging annotation eligibility / requirement organisation.
    case annotationEligibility

    /// Decisions judging annotation association with admitted authorities.
    case annotationAssociation

    /// Decisions judging label eligibility.
    case labelEligibility

    /// Decisions judging label association with region / colour / number identity.
    case labelAssociation

    /// Decisions recording planned label placement intent.
    case labelPlacement

    /// Decisions recording planned label readability evidence.
    case labelReadability

    /// Decisions recording planned label collision / relationship evidence.
    case labelCollision

    /// Annotation & Label Planning groups produced by architecture-owned planning decision families.
    static let annotationAndLabelPlanningDomainGroups: [GenerationEngine3AnnotationAndLabelPlanningGroupKind] = [
        .annotationEligibility,
        .annotationAssociation,
        .labelEligibility,
        .labelAssociation,
        .labelPlacement,
        .labelReadability,
        .labelCollision,
    ]

    /// Recovers Annotation & Label Planning group kind from an Annotation & Label Planning Decision category.
    static func classifying(
        _ decision: GenerationEngine3AnnotationAndLabelPlanningDecision
    ) -> GenerationEngine3AnnotationAndLabelPlanningGroupKind? {
        switch decision.category {
        case .annotationEligibility:
            return .annotationEligibility
        case .annotationAssociation:
            return .annotationAssociation
        case .labelEligibility:
            return .labelEligibility
        case .labelAssociation:
            return .labelAssociation
        case .labelPlacement:
            return .labelPlacement
        case .labelReadability:
            return .labelReadability
        case .labelCollision:
            return .labelCollision
        case .annotationOrdering, .annotationPriority, .labelOrdering, .labelPriority, .planningReadiness, .confidence:
            return nil
        }
    }
}

/// One deterministic group of related Annotation & Label Planning Decisions within Annotation & Label Planning.
///
/// Groups share a single Annotation & Label Planning group kind. Contents remain existing
/// Annotation & Label Planning Representation Framework records — organisation does not
/// create decisions.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningDecisionGroup: Sendable, Hashable, Codable {
    /// Annotation & Label Planning group kind shared by every member.
    let kind: GenerationEngine3AnnotationAndLabelPlanningGroupKind

    /// Group members in deterministic collection order.
    let decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision]

    /// Creates an Annotation & Label Planning Decision group.
    ///
    /// Fail-closed when any decision does not classify to `kind`.
    init(
        kind: GenerationEngine3AnnotationAndLabelPlanningGroupKind,
        decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3AnnotationAndLabelPlanningGroupKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Annotation & Label Planning Decision group kind \(kind.rawValue) does not match decision category \(decision.category.rawValue)."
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
