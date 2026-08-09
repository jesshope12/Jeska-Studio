//
//  GenerationEngine3AnnotationAndLabelPlanningStrategyDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Strategy decision record.
//
//  Strategy decision about how admitted Quality Validation and completed-generation
//  authorities should be executed for Annotation & Label Planning. Does not perform
//  primary/secondary planning, place labels, assemble plans, or publish planningReady.
//

import Foundation

/// Annotation & Label Planning Strategy kinds produced by Annotation & Label Planning Strategy.
///
/// Kind identity for Annotation & Label Planning Strategy Decisions only. Decisions
/// remain orchestration judgements grounded in admitted upstream authorities —
/// not primary/secondary planning, placement, collision, readability, or publication.
nonisolated enum GenerationEngine3AnnotationAndLabelPlanningStrategyKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Planning sequencing across Quality Validation groups.
    case planningSequencing

    /// Planning priorities among Quality Validation–grounded planning commitments.
    case planningPriority

    /// Planning order derived from deterministic Quality Validation group order.
    case planningOrder

    /// Annotation & Label Planning readiness signalling for downstream Primary planning.
    case annotationPlanningReadiness

    /// Annotation & Label Planning Confidence markers for planning certainty constraints.
    case planningConfidence
}

/// One immutable Annotation & Label Planning Strategy Decision item.
///
/// Wraps an Annotation & Label Planning Representation Framework Decision produced by
/// Annotation & Label Planning Strategy. Answers only how admitted upstream authorities
/// should be executed — not how primary/secondary planning or placement should run.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningStrategyDecision: Sendable, Hashable, Codable {
    /// Domain that owns Annotation & Label Planning Strategy.
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    /// Annotation & Label Planning Strategy kind represented by this record.
    let kind: GenerationEngine3AnnotationAndLabelPlanningStrategyKind

    /// Underlying Annotation & Label Planning Representation Framework Decision.
    let decision: GenerationEngine3AnnotationAndLabelPlanningDecision

    /// Creates an Annotation & Label Planning Strategy Decision over a framework Decision record.
    ///
    /// Fail-closed when the Annotation & Label Planning Decision category does not match
    /// the strategy kind, or when Quality Validation lineage is absent.
    init(
        kind: GenerationEngine3AnnotationAndLabelPlanningStrategyKind,
        decision: GenerationEngine3AnnotationAndLabelPlanningDecision
    ) throws {
        let expectedCategory = Self.category(for: kind)
        guard decision.category == expectedCategory else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning Strategy Decision kind \(kind.rawValue) requires Annotation & Label Planning Decision category \(expectedCategory.rawValue); found \(decision.category.rawValue)."
            )
        }

        guard decision.sourceQualityValidationDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning Strategy Decision requires Quality Validation lineage via sourceQualityValidationDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
    }

    /// Annotation & Label Planning Decision category owned by the given strategy kind.
    static func category(
        for kind: GenerationEngine3AnnotationAndLabelPlanningStrategyKind
    ) -> GenerationEngine3AnnotationAndLabelPlanningDecisionCategory {
        switch kind {
        case .planningSequencing, .planningPriority, .planningOrder:
            return .planningReadiness
        case .annotationPlanningReadiness, .planningConfidence:
            return .confidence
        }
    }

    var identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier { decision.identifier }
    var category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory { decision.category }
    var confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence { decision.confidence }
    var context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext { decision.context }
    var ordinal: UInt64 { decision.ordinal }
    var descriptor: String { decision.descriptor }
    var sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier? {
        decision.sourceQualityValidationDecisionIdentifier
    }
}
