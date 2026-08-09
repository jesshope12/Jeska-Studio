//
//  GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Annotation & Label Planning decision record.
//
//  Complementary relationship planning decision around Primary Annotation & Label
//  Planning. Does not rewrite Primary decisions, assemble final plans, publish
//  planningReady, render labels, or mutate upstream artefacts.
//

import Foundation

/// Secondary Annotation & Label Planning kinds produced by Secondary planning.
///
/// Kind identity for Secondary planning Decisions only. Decisions remain
/// explainable complementary relationship judgements grounded in Primary
/// Annotation & Label Planning, Strategy, and admitted completed-generation
/// authorities — not Assembly, Publication, or rendering.
nonisolated enum GenerationEngine3SecondaryAnnotationAndLabelPlanningKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Cross-region / complementary annotation relationship among Primary annotation outputs.
    case secondaryAnnotationRelationship

    /// Neighbouring-region annotation relationship planning.
    case secondaryAnnotationNeighbourhood

    /// Complementary annotation layout relationship (not Assembly consolidation).
    case secondaryAnnotationLayout

    /// Label-to-label relationship among Primary label association outputs.
    case secondaryLabelRelationship

    /// Planned label collision relationship among Primary label placements.
    case secondaryLabelCollision

    /// Neighbouring-label relationship among Primary label placements.
    case secondaryLabelNeighbourhood

    /// Complementary / global label layout relationship.
    case secondaryLabelLayout

    /// Complementary readability relationship among neighbouring placements.
    case secondaryLabelReadability

    /// Complementary label ordering relationship.
    case secondaryLabelOrdering

    /// Complementary label priority relationship.
    case secondaryLabelPriority

    /// Complementary planning ordering derived from Strategy sequencing / order.
    case secondaryPlanningOrdering

    /// Complementary planning priorities derived from Strategy priorities.
    case secondaryPlanningPriority

    /// Complementary planning readiness signalling (not domain planningReady publication).
    case secondaryPlanningReadiness

    /// Complementary Annotation & Label Planning Confidence markers.
    case secondaryPlanningConfidence
}

/// One immutable Secondary Annotation & Label Planning Decision item.
///
/// Wraps an Annotation & Label Planning Representation Framework Decision produced by
/// Secondary planning. Answers only complementary relationship judgement around
/// Primary — not Assembly, Publication, or rendering.
nonisolated struct GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision: Sendable, Hashable, Codable {
    /// Domain that owns Secondary Annotation & Label Planning.
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    /// Secondary Annotation & Label Planning kind represented by this record.
    let kind: GenerationEngine3SecondaryAnnotationAndLabelPlanningKind

    /// Underlying Annotation & Label Planning Representation Framework Decision.
    let decision: GenerationEngine3AnnotationAndLabelPlanningDecision

    /// Annotation & Label Planning Strategy Decision identity this secondary decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier

    /// Primary Annotation & Label Planning Decision identity this secondary decision builds upon.
    let sourcePrimaryDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier

    /// Creates a Secondary Annotation & Label Planning Decision over a framework Decision record.
    ///
    /// Fail-closed when the Decision category does not match the secondary kind,
    /// or when Quality Validation lineage is absent.
    init(
        kind: GenerationEngine3SecondaryAnnotationAndLabelPlanningKind,
        decision: GenerationEngine3AnnotationAndLabelPlanningDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier,
        sourcePrimaryDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning Decision kind \(kind.rawValue) does not allow Annotation & Label Planning Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourceQualityValidationDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning Decision requires Quality Validation lineage via sourceQualityValidationDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourcePrimaryDecisionIdentifier = sourcePrimaryDecisionIdentifier
    }

    /// Whether `category` is lawful for the given secondary planning kind.
    static func allows(
        _ category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory,
        for kind: GenerationEngine3SecondaryAnnotationAndLabelPlanningKind
    ) -> Bool {
        category == Self.category(for: kind)
    }

    /// Annotation & Label Planning Decision category owned by the given secondary kind.
    ///
    /// Maps complementary relationship kinds onto the existing E3.46 category vocabulary.
    static func category(
        for kind: GenerationEngine3SecondaryAnnotationAndLabelPlanningKind
    ) -> GenerationEngine3AnnotationAndLabelPlanningDecisionCategory {
        switch kind {
        case .secondaryAnnotationRelationship, .secondaryAnnotationNeighbourhood:
            return .annotationAssociation
        case .secondaryAnnotationLayout:
            return .annotationOrdering
        case .secondaryLabelRelationship:
            return .labelAssociation
        case .secondaryLabelCollision, .secondaryLabelNeighbourhood:
            return .labelCollision
        case .secondaryLabelLayout:
            return .labelPlacement
        case .secondaryLabelReadability:
            return .labelReadability
        case .secondaryLabelOrdering:
            return .labelOrdering
        case .secondaryLabelPriority:
            return .labelPriority
        case .secondaryPlanningOrdering, .secondaryPlanningPriority:
            return .planningReadiness
        case .secondaryPlanningReadiness, .secondaryPlanningConfidence:
            return .confidence
        }
    }

    /// Preferred Primary kind used when anchoring a Secondary kind.
    static func preferredPrimaryKind(
        for kind: GenerationEngine3SecondaryAnnotationAndLabelPlanningKind
    ) -> GenerationEngine3PrimaryAnnotationAndLabelPlanningKind? {
        switch kind {
        case .secondaryAnnotationRelationship, .secondaryAnnotationNeighbourhood:
            return .primaryAnnotationAssociation
        case .secondaryAnnotationLayout:
            return .primaryAnnotationOrdering
        case .secondaryLabelRelationship:
            return .primaryLabelAssociation
        case .secondaryLabelCollision, .secondaryLabelNeighbourhood, .secondaryLabelLayout:
            return .primaryLabelPlacement
        case .secondaryLabelReadability:
            return .primaryLabelReadability
        case .secondaryLabelOrdering:
            return .primaryLabelOrdering
        case .secondaryLabelPriority:
            return .primaryLabelPriority
        case .secondaryPlanningOrdering:
            return .primaryPlanningOrdering
        case .secondaryPlanningPriority:
            return .primaryPlanningPriority
        case .secondaryPlanningReadiness:
            return .primaryPlanningReadiness
        case .secondaryPlanningConfidence:
            return .primaryPlanningConfidence
        }
    }

    /// Secondary relationship dimension kinds that require authoritative Primary support.
    static let relationshipDimensionKinds: [GenerationEngine3SecondaryAnnotationAndLabelPlanningKind] = [
        .secondaryAnnotationRelationship,
        .secondaryAnnotationNeighbourhood,
        .secondaryAnnotationLayout,
        .secondaryLabelRelationship,
        .secondaryLabelCollision,
        .secondaryLabelNeighbourhood,
        .secondaryLabelLayout,
        .secondaryLabelReadability,
        .secondaryLabelOrdering,
        .secondaryLabelPriority,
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
