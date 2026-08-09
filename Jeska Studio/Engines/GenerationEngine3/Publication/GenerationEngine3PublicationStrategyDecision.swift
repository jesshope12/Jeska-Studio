//
//  GenerationEngine3PublicationStrategyDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Strategy decision record.
//
//  Strategy decision about how admitted Annotation & Label Planning and
//  completed-generation authorities should be executed for Publication.
//  Does not perform primary/secondary publication, assemble Publication,
//  export, render, or publish publicationReady.
//

import Foundation

/// Publication Strategy kinds produced by Publication Strategy.
///
/// Kind identity for Publication Strategy Decisions only. Decisions remain
/// orchestration judgements grounded in admitted upstream authorities —
/// not primary publication, secondary publication, Assembly, Export, or
/// commercial readiness.
nonisolated enum GenerationEngine3PublicationStrategyKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Publication sequencing across Annotation & Label Planning groups.
    case publicationSequencing

    /// Publication priorities among Annotation & Label Planning–grounded publication commitments.
    case publicationPriority

    /// Publication order derived from deterministic Annotation & Label Planning group order.
    case publicationOrder

    /// Publication readiness signalling for downstream Primary Publication.
    ///
    /// Intermediate Strategy readiness planning only — does not publish
    /// authoritative `publicationReady`.
    case publicationReadiness

    /// Publication Confidence markers for publication certainty constraints.
    case publicationConfidence
}

/// One immutable Publication Strategy Decision item.
///
/// Wraps a Publication Representation Framework Decision produced by
/// Publication Strategy. Answers only how admitted upstream authorities
/// should be executed — not how primary/secondary publication or Export should run.
nonisolated struct GenerationEngine3PublicationStrategyDecision: Sendable, Hashable, Codable {
    /// Domain that owns Publication Strategy.
    static let owningDomain: GenerationEngine3Domain = .publication

    /// Publication Strategy kind represented by this record.
    let kind: GenerationEngine3PublicationStrategyKind

    /// Underlying Publication Representation Framework Decision.
    let decision: GenerationEngine3PublicationDecision

    /// Creates a Publication Strategy Decision over a framework Decision record.
    ///
    /// Fail-closed when the Publication Decision category does not match
    /// the strategy kind, or when Annotation & Label Planning lineage is absent.
    init(
        kind: GenerationEngine3PublicationStrategyKind,
        decision: GenerationEngine3PublicationDecision
    ) throws {
        let expectedCategory = Self.category(for: kind)
        guard decision.category == expectedCategory else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication Strategy Decision kind \(kind.rawValue) requires Publication Decision category \(expectedCategory.rawValue); found \(decision.category.rawValue)."
            )
        }

        guard decision.sourceAnnotationAndLabelPlanningDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication Strategy Decision requires Annotation & Label Planning lineage via sourceAnnotationAndLabelPlanningDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
    }

    /// Publication Decision category owned by the given strategy kind.
    static func category(
        for kind: GenerationEngine3PublicationStrategyKind
    ) -> GenerationEngine3PublicationDecisionCategory {
        switch kind {
        case .publicationSequencing, .publicationPriority, .publicationOrder:
            return .publicationReadiness
        case .publicationReadiness, .publicationConfidence:
            return .confidence
        }
    }

    var identifier: GenerationEngine3PublicationDecisionIdentifier { decision.identifier }
    var category: GenerationEngine3PublicationDecisionCategory { decision.category }
    var confidence: GenerationEngine3PublicationConfidence { decision.confidence }
    var context: GenerationEngine3PublicationDecisionContext { decision.context }
    var ordinal: UInt64 { decision.ordinal }
    var descriptor: String { decision.descriptor }
    var sourceAnnotationAndLabelPlanningDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier? {
        decision.sourceAnnotationAndLabelPlanningDecisionIdentifier
    }
    var sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier? {
        decision.sourceQualityValidationDecisionIdentifier
    }
}
