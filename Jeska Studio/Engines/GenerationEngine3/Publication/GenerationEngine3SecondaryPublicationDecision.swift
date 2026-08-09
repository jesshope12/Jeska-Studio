//
//  GenerationEngine3SecondaryPublicationDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Publication decision record.
//
//  Complementary relationship publication decision around Primary Publication.
//  Does not rewrite Primary decisions, assemble Publication, publish
//  publicationReady, export, render, or mutate upstream artefacts.
//

import Foundation

/// Secondary Publication kinds produced by Secondary Publication.
///
/// Kind identity for Secondary Publication Decisions only. Decisions remain
/// explainable complementary relationship judgements grounded in Primary
/// Publication, Strategy, and admitted authorities — not Assembly, Export,
/// or rendering.
nonisolated enum GenerationEngine3SecondaryPublicationKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Cross-component consistency among Primary publication components.
    case secondaryCrossComponentConsistency

    /// Cross-representation consistency among admitted publication authorities.
    case secondaryCrossRepresentationConsistency

    /// Complementary publication layout relationship among Primary structure outputs.
    case secondaryPublicationLayoutRelationship

    /// Projection compatibility relationship around Primary projection readiness.
    case secondaryProjectionCompatibility

    /// Package-level structured consistency among required publication components.
    case secondaryPackageConsistency

    /// Annotation & Label Planning ↔ Publication relationship consistency.
    case secondaryAnnotationPublicationRelationship

    /// Complementary publication dependency consistency among Primary eligibility / components.
    case secondaryPublicationDependencyConsistency

    /// Complementary publication ordering derived from Strategy sequencing / order.
    case secondaryPublicationOrdering

    /// Complementary publication priorities derived from Strategy priorities.
    case secondaryPublicationPriority

    /// Complementary publication readiness signalling (not domain publicationReady).
    case secondaryPublicationReadiness

    /// Complementary Publication Confidence markers.
    case secondaryPublicationConfidence
}

/// One immutable Secondary Publication Decision item.
///
/// Wraps a Publication Representation Framework Decision produced by
/// Secondary Publication. Answers only complementary relationship judgement
/// around Primary — not Assembly, Export, or rendering.
nonisolated struct GenerationEngine3SecondaryPublicationDecision: Sendable, Hashable, Codable {
    /// Domain that owns Secondary Publication.
    static let owningDomain: GenerationEngine3Domain = .publication

    /// Secondary Publication kind represented by this record.
    let kind: GenerationEngine3SecondaryPublicationKind

    /// Underlying Publication Representation Framework Decision.
    let decision: GenerationEngine3PublicationDecision

    /// Publication Strategy Decision identity this secondary decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier

    /// Primary Publication Decision identity this secondary decision builds upon.
    let sourcePrimaryDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier

    /// Creates a Secondary Publication Decision over a framework Decision record.
    ///
    /// Fail-closed when the Decision category does not match the secondary kind,
    /// or when Annotation & Label Planning lineage is absent.
    init(
        kind: GenerationEngine3SecondaryPublicationKind,
        decision: GenerationEngine3PublicationDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier,
        sourcePrimaryDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication Decision kind \(kind.rawValue) does not allow Publication Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourceAnnotationAndLabelPlanningDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication Decision requires Annotation & Label Planning lineage via sourceAnnotationAndLabelPlanningDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourcePrimaryDecisionIdentifier = sourcePrimaryDecisionIdentifier
    }

    /// Whether `category` is lawful for the given secondary publication kind.
    static func allows(
        _ category: GenerationEngine3PublicationDecisionCategory,
        for kind: GenerationEngine3SecondaryPublicationKind
    ) -> Bool {
        category == Self.category(for: kind)
    }

    /// Publication Decision category owned by the given secondary kind.
    ///
    /// Relationship kinds map onto `publicationConsistency` (unused by Primary).
    /// Meta kinds align with Strategy-facing readiness / confidence categories.
    static func category(
        for kind: GenerationEngine3SecondaryPublicationKind
    ) -> GenerationEngine3PublicationDecisionCategory {
        switch kind {
        case .secondaryCrossComponentConsistency,
             .secondaryCrossRepresentationConsistency,
             .secondaryPublicationLayoutRelationship,
             .secondaryProjectionCompatibility,
             .secondaryPackageConsistency,
             .secondaryAnnotationPublicationRelationship,
             .secondaryPublicationDependencyConsistency:
            return .publicationConsistency
        case .secondaryPublicationOrdering, .secondaryPublicationPriority:
            return .publicationReadiness
        case .secondaryPublicationReadiness, .secondaryPublicationConfidence:
            return .confidence
        }
    }

    /// Preferred Primary kind used when anchoring a Secondary kind.
    static func preferredPrimaryKind(
        for kind: GenerationEngine3SecondaryPublicationKind
    ) -> GenerationEngine3PrimaryPublicationKind? {
        switch kind {
        case .secondaryCrossComponentConsistency:
            return .primaryPublicationComponentIntegrity
        case .secondaryCrossRepresentationConsistency:
            return .primaryPublicationRepresentationIntegrity
        case .secondaryPublicationLayoutRelationship:
            return .primaryPublicationStructure
        case .secondaryProjectionCompatibility:
            return .primaryPublicationProjectionReadiness
        case .secondaryPackageConsistency:
            return .primaryPublicationComponentIntegrity
        case .secondaryAnnotationPublicationRelationship:
            return .primaryPublicationCompleteness
        case .secondaryPublicationDependencyConsistency:
            return .primaryPublicationEligibility
        case .secondaryPublicationOrdering:
            return .primaryPublicationOrdering
        case .secondaryPublicationPriority:
            return .primaryPublicationPriority
        case .secondaryPublicationReadiness:
            return .primaryPublicationReadiness
        case .secondaryPublicationConfidence:
            return .primaryPublicationConfidence
        }
    }

    /// Secondary relationship dimension kinds that require authoritative Primary support.
    static let relationshipDimensionKinds: [GenerationEngine3SecondaryPublicationKind] = [
        .secondaryCrossComponentConsistency,
        .secondaryCrossRepresentationConsistency,
        .secondaryPublicationLayoutRelationship,
        .secondaryProjectionCompatibility,
        .secondaryPackageConsistency,
        .secondaryAnnotationPublicationRelationship,
        .secondaryPublicationDependencyConsistency,
    ]

    /// Publication Strategy kinds Secondary Publication knows how to consume.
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
