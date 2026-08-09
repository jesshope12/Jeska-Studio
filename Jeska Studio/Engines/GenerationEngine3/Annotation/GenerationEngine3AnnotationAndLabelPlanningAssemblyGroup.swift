//
//  GenerationEngine3AnnotationAndLabelPlanningAssemblyGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Assembly grouping.
//

import Foundation

/// Subsystem lineage used by Assembly. This is intentionally distinct from
/// Representation Framework decision-category grouping.
nonisolated enum GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind: String, Sendable, Hashable, Codable, CaseIterable {
    case annotationAndLabelPlanningStrategy
    case primaryAnnotationAndLabelPlanning
    case secondaryAnnotationAndLabelPlanning

    static let annotationAndLabelPlanningDomainLineages: [Self] = [
        .annotationAndLabelPlanningStrategy,
        .primaryAnnotationAndLabelPlanning,
        .secondaryAnnotationAndLabelPlanning,
    ]

    static func classifying(
        _ decision: GenerationEngine3AnnotationAndLabelPlanningDecision
    ) -> Self? {
        if decision.descriptor.hasPrefix("annotationAndLabelPlanningStrategy.") {
            return .annotationAndLabelPlanningStrategy
        }
        if decision.descriptor.hasPrefix("primaryAnnotationAndLabelPlanning.") {
            return .primaryAnnotationAndLabelPlanning
        }
        if decision.descriptor.hasPrefix("secondaryAnnotationAndLabelPlanning.") {
            return .secondaryAnnotationAndLabelPlanning
        }
        return nil
    }
}

/// One deterministic subsystem-lineage group of existing planning decisions.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageGroup: Sendable, Hashable, Codable {
    let kind: GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind
    let decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision]

    init(
        kind: GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind,
        decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Annotation & Label Planning Assembly lineage group kind \(kind.rawValue) does not match decision descriptor lineage."
                )
            }
        }
        self.kind = kind
        self.decisions = decisions
    }

    var count: Int { decisions.count }
    var isEmpty: Bool { decisions.isEmpty }
}
