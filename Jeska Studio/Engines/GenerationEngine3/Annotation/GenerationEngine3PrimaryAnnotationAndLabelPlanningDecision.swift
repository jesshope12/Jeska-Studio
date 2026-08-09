//
//  GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Annotation & Label Planning decision record.
//
//  Planning decision about primary/direct annotation and label planning of admitted
//  authorities. Does not perform secondary relationship planning, assemble final
//  plans, publish planningReady, place rendered labels, or mutate upstream artefacts.
//

import Foundation

/// Primary Annotation & Label Planning kinds produced by Primary Annotation & Label Planning.
///
/// Kind identity for Primary planning Decisions only. Decisions remain explainable
/// judgements grounded in Annotation & Label Planning Strategy and admitted upstream
/// authorities — not Secondary, Assembly, Publication, or rendering.
nonisolated enum GenerationEngine3PrimaryAnnotationAndLabelPlanningKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Direct annotation eligibility / requirement organisation.
    case primaryAnnotationEligibility

    /// Direct annotation association with admitted authoritative identities.
    case primaryAnnotationAssociation

    /// Direct annotation ordering.
    case primaryAnnotationOrdering

    /// Direct annotation priority.
    case primaryAnnotationPriority

    /// Direct label eligibility for a paintable region.
    case primaryLabelEligibility

    /// Direct label / number association for a paintable region.
    case primaryLabelAssociation

    /// Direct label placement planning intent for a paintable region.
    case primaryLabelPlacement

    /// Direct label readability planning evidence for a paintable region.
    case primaryLabelReadability

    /// Direct label ordering.
    case primaryLabelOrdering

    /// Direct label priority.
    case primaryLabelPriority

    /// Primary planning ordering derived from Strategy sequencing / order.
    case primaryPlanningOrdering

    /// Primary planning priorities derived from Strategy priorities.
    case primaryPlanningPriority

    /// Primary planning readiness signalling (not domain planningReady publication).
    case primaryPlanningReadiness

    /// Primary Annotation & Label Planning Confidence markers.
    case primaryPlanningConfidence
}

/// One immutable Primary Annotation & Label Planning Decision item.
///
/// Wraps an Annotation & Label Planning Representation Framework Decision produced by
/// Primary planning. Answers only primary/direct planning judgement —
/// not Secondary, Assembly, Publication, or rendering.
nonisolated struct GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision: Sendable, Hashable, Codable {
    /// Domain that owns Primary Annotation & Label Planning.
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    /// Primary Annotation & Label Planning kind represented by this record.
    let kind: GenerationEngine3PrimaryAnnotationAndLabelPlanningKind

    /// Underlying Annotation & Label Planning Representation Framework Decision.
    let decision: GenerationEngine3AnnotationAndLabelPlanningDecision

    /// Annotation & Label Planning Strategy Decision identity this primary decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier

    /// Creates a Primary Annotation & Label Planning Decision over a framework Decision record.
    ///
    /// Fail-closed when the Decision category does not match the primary kind,
    /// or when Quality Validation lineage is absent.
    init(
        kind: GenerationEngine3PrimaryAnnotationAndLabelPlanningKind,
        decision: GenerationEngine3AnnotationAndLabelPlanningDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning Decision kind \(kind.rawValue) does not allow Annotation & Label Planning Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourceQualityValidationDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning Decision requires Quality Validation lineage via sourceQualityValidationDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }

    /// Whether `category` is lawful for the given primary planning kind.
    static func allows(
        _ category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory,
        for kind: GenerationEngine3PrimaryAnnotationAndLabelPlanningKind
    ) -> Bool {
        category == Self.category(for: kind)
    }

    /// Annotation & Label Planning Decision category owned by the given primary kind.
    static func category(
        for kind: GenerationEngine3PrimaryAnnotationAndLabelPlanningKind
    ) -> GenerationEngine3AnnotationAndLabelPlanningDecisionCategory {
        switch kind {
        case .primaryAnnotationEligibility:
            return .annotationEligibility
        case .primaryAnnotationAssociation:
            return .annotationAssociation
        case .primaryAnnotationOrdering:
            return .annotationOrdering
        case .primaryAnnotationPriority:
            return .annotationPriority
        case .primaryLabelEligibility:
            return .labelEligibility
        case .primaryLabelAssociation:
            return .labelAssociation
        case .primaryLabelPlacement:
            return .labelPlacement
        case .primaryLabelReadability:
            return .labelReadability
        case .primaryLabelOrdering:
            return .labelOrdering
        case .primaryLabelPriority:
            return .labelPriority
        case .primaryPlanningOrdering, .primaryPlanningPriority:
            return .planningReadiness
        case .primaryPlanningReadiness, .primaryPlanningConfidence:
            return .confidence
        }
    }

    /// Primary planning dimension kinds that require authoritative completed-generation support.
    static let planningDimensionKinds: [GenerationEngine3PrimaryAnnotationAndLabelPlanningKind] = [
        .primaryAnnotationEligibility,
        .primaryAnnotationAssociation,
        .primaryAnnotationOrdering,
        .primaryAnnotationPriority,
        .primaryLabelEligibility,
        .primaryLabelAssociation,
        .primaryLabelPlacement,
        .primaryLabelReadability,
        .primaryLabelOrdering,
        .primaryLabelPriority,
    ]

    var identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier { decision.identifier }
    var category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory { decision.category }
    var confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence { decision.confidence }
    var context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext { decision.context }
    var ordinal: UInt64 { decision.ordinal }
    var descriptor: String { decision.descriptor }
    var labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation? {
        decision.labelAssociation
    }
    var labelPlacement: GenerationEngine3AnnotationAndLabelPlanningLabelPlacement? {
        decision.labelPlacement
    }
    var sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier? {
        decision.sourceQualityValidationDecisionIdentifier
    }
}
