//
//  GenerationEngine3PrimaryPublicationDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Publication decision record.
//
//  Publication decision about primary/direct publication of admitted Strategy
//  and Annotation & Label Planning. Does not perform Secondary publication,
//  assemble Publication, publish publicationReady, export, render, or mutate
//  upstream artefacts.
//

import Foundation

/// Primary Publication kinds produced by Primary Publication.
///
/// Kind identity for Primary Publication Decisions only. Decisions remain
/// explainable judgements grounded in Publication Strategy and admitted
/// upstream authorities — not Secondary, Assembly, Export, or rendering.
nonisolated enum GenerationEngine3PrimaryPublicationKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Direct publication eligibility of planning-ready Annotation & Label Planning.
    case primaryPublicationEligibility

    /// Direct publication completeness of required publication components.
    case primaryPublicationCompleteness

    /// Direct publication structure eligibility of authoritative representations.
    case primaryPublicationStructure

    /// Integrity of authoritative representations for publication projection.
    case primaryPublicationRepresentationIntegrity

    /// Integrity of required publication components with upstream identity/lineage.
    case primaryPublicationComponentIntegrity

    /// Direct projection readiness toward publication projection (not publicationReady).
    case primaryPublicationProjectionReadiness

    /// Primary publication ordering derived from Strategy sequencing / order.
    case primaryPublicationOrdering

    /// Primary publication priorities derived from Strategy priorities.
    case primaryPublicationPriority

    /// Primary publication readiness signalling (not domain publicationReady).
    case primaryPublicationReadiness

    /// Primary Publication Confidence markers.
    case primaryPublicationConfidence
}

/// One immutable Primary Publication Decision item.
///
/// Wraps a Publication Representation Framework Decision produced by
/// Primary Publication. Answers only primary/direct publication judgement —
/// not Secondary, Assembly, Export, or rendering.
nonisolated struct GenerationEngine3PrimaryPublicationDecision: Sendable, Hashable, Codable {
    /// Domain that owns Primary Publication.
    static let owningDomain: GenerationEngine3Domain = .publication

    /// Primary Publication kind represented by this record.
    let kind: GenerationEngine3PrimaryPublicationKind

    /// Underlying Publication Representation Framework Decision.
    let decision: GenerationEngine3PublicationDecision

    /// Publication Strategy Decision identity this primary decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier

    /// Creates a Primary Publication Decision over a framework Decision record.
    ///
    /// Fail-closed when the Decision category does not match the primary kind,
    /// or when Annotation & Label Planning lineage is absent.
    init(
        kind: GenerationEngine3PrimaryPublicationKind,
        decision: GenerationEngine3PublicationDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication Decision kind \(kind.rawValue) does not allow Publication Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourceAnnotationAndLabelPlanningDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication Decision requires Annotation & Label Planning lineage via sourceAnnotationAndLabelPlanningDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }

    /// Whether `category` is lawful for the given primary publication kind.
    static func allows(
        _ category: GenerationEngine3PublicationDecisionCategory,
        for kind: GenerationEngine3PrimaryPublicationKind
    ) -> Bool {
        category == Self.category(for: kind)
    }

    /// Publication Decision category owned by the given primary kind.
    static func category(
        for kind: GenerationEngine3PrimaryPublicationKind
    ) -> GenerationEngine3PublicationDecisionCategory {
        switch kind {
        case .primaryPublicationEligibility:
            return .publicationEligibility
        case .primaryPublicationCompleteness:
            return .publicationCompleteness
        case .primaryPublicationStructure:
            return .publicationStructure
        case .primaryPublicationRepresentationIntegrity:
            return .publicationRepresentationIntegrity
        case .primaryPublicationComponentIntegrity:
            return .publicationComponentIntegrity
        case .primaryPublicationProjectionReadiness:
            return .publicationProjectionReadiness
        case .primaryPublicationOrdering:
            return .publicationOrdering
        case .primaryPublicationPriority:
            return .publicationPriority
        case .primaryPublicationReadiness:
            return .publicationReadiness
        case .primaryPublicationConfidence:
            return .confidence
        }
    }

    /// Primary publication dimension kinds that require authoritative planning support.
    static let publicationDimensionKinds: [GenerationEngine3PrimaryPublicationKind] = [
        .primaryPublicationEligibility,
        .primaryPublicationCompleteness,
        .primaryPublicationStructure,
        .primaryPublicationRepresentationIntegrity,
        .primaryPublicationComponentIntegrity,
        .primaryPublicationProjectionReadiness,
    ]

    /// Publication Strategy kinds Primary Publication knows how to consume.
    static let supportedStrategyKinds: Set<GenerationEngine3PublicationStrategyKind> = Set(
        GenerationEngine3PublicationStrategyKind.allCases
    )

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
