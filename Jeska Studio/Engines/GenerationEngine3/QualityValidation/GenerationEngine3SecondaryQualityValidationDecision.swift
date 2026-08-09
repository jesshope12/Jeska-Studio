//
//  GenerationEngine3SecondaryQualityValidationDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Quality Validation decision record.
//
//  Complementary relationship validation decision around Primary Quality
//  Validation. Does not assemble Quality Validation, rewrite Primary decisions,
//  plan annotation, decide publication, or mutate upstream artefacts.
//

import Foundation

/// Secondary Quality Validation kinds produced by Secondary Quality Validation.
///
/// Kind identity for Secondary Quality Validation Decisions only. Decisions remain
/// explainable complementary relationship judgements grounded in Primary Quality
/// Validation, Quality Validation Strategy, and admitted completed-generation
/// authorities — not Assembly, Annotation, or Publication.
nonisolated enum GenerationEngine3SecondaryQualityValidationKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Cross-representation consistency among Artwork, Region, Geometry, and Paintability.
    case secondaryCrossRepresentationConsistency

    /// Region Model ↔ Refined Geometry relationship consistency.
    case secondaryRegionGeometryRelationship

    /// Refined Geometry ↔ Paintability Evaluation relationship integrity.
    case secondaryGeometryPaintabilityRelationship

    /// Artwork Representation ↔ Region Model relationship consistency.
    case secondaryArtworkRegionRelationship

    /// Artwork Representation ↔ Refined Geometry traceable association.
    case secondaryArtworkGeometryRelationship

    /// Paintability Evaluation ↔ Primary Quality Validation relationship integrity.
    case secondaryPaintabilityPrimaryRelationship

    /// Cross-stage lineage integrity through Authoring → … → Primary → Secondary.
    case secondaryCrossStageLineageIntegrity

    /// Cross-stage identity integrity (source / artwork / run / configuration / passes).
    case secondaryCrossStageIdentityIntegrity

    /// Colour / palette relationship consistency from admitted Region Model palette only.
    case secondaryColourPaletteRelationship

    /// Complementary validation ordering derived from Strategy sequencing / order.
    case secondaryValidationOrdering

    /// Complementary validation priorities derived from Strategy priorities.
    case secondaryValidationPriority

    /// Complementary validation readiness signalling (not domain validation-ready publication).
    case secondaryValidationReadiness

    /// Complementary Quality Validation Confidence markers.
    case secondaryValidationConfidence
}

/// One immutable Secondary Quality Validation Decision item.
///
/// Wraps a Quality Validation Representation Framework Decision produced by
/// Secondary Quality Validation. Answers only complementary relationship
/// judgement around Primary — not Assembly, Annotation, or Publication.
nonisolated struct GenerationEngine3SecondaryQualityValidationDecision: Sendable, Hashable, Codable {
    /// Domain that owns Secondary Quality Validation.
    static let owningDomain: GenerationEngine3Domain = .qualityValidation

    /// Secondary Quality Validation kind represented by this record.
    let kind: GenerationEngine3SecondaryQualityValidationKind

    /// Underlying Quality Validation Representation Framework Decision.
    let decision: GenerationEngine3QualityValidationDecision

    /// Quality Validation Strategy Decision identity this secondary decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier

    /// Primary Quality Validation Decision identity this secondary decision builds upon.
    let sourcePrimaryDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier

    /// Creates a Secondary Quality Validation Decision over a framework Decision record.
    ///
    /// Fail-closed when the Quality Validation Decision category does not match
    /// the secondary kind, or when Paintability Evaluation lineage is absent.
    init(
        kind: GenerationEngine3SecondaryQualityValidationKind,
        decision: GenerationEngine3QualityValidationDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier,
        sourcePrimaryDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation Decision kind \(kind.rawValue) does not allow Quality Validation Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourcePaintabilityEvaluationDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation Decision requires Paintability Evaluation lineage via sourcePaintabilityEvaluationDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourcePrimaryDecisionIdentifier = sourcePrimaryDecisionIdentifier
    }

    /// Whether `category` is lawful for the given secondary quality validation kind.
    static func allows(
        _ category: GenerationEngine3QualityValidationDecisionCategory,
        for kind: GenerationEngine3SecondaryQualityValidationKind
    ) -> Bool {
        category == Self.category(for: kind)
    }

    /// Quality Validation Decision category owned by the given secondary kind.
    ///
    /// Maps complementary relationship kinds onto the existing E3.39 category vocabulary.
    static func category(
        for kind: GenerationEngine3SecondaryQualityValidationKind
    ) -> GenerationEngine3QualityValidationDecisionCategory {
        switch kind {
        case .secondaryCrossRepresentationConsistency:
            return .overallCoherence
        case .secondaryRegionGeometryRelationship:
            return .geometryConsistency
        case .secondaryGeometryPaintabilityRelationship:
            return .paintabilityResultIntegrity
        case .secondaryArtworkRegionRelationship:
            return .regionCompleteness
        case .secondaryArtworkGeometryRelationship:
            return .structuralConsistency
        case .secondaryPaintabilityPrimaryRelationship:
            return .paintabilityResultIntegrity
        case .secondaryCrossStageLineageIntegrity:
            return .internalConsistency
        case .secondaryCrossStageIdentityIntegrity:
            return .generationIntegrity
        case .secondaryColourPaletteRelationship:
            return .colourPaletteConsistency
        case .secondaryValidationOrdering, .secondaryValidationPriority:
            return .validationReadiness
        case .secondaryValidationReadiness, .secondaryValidationConfidence:
            return .confidence
        }
    }

    /// Preferred Primary kind used when anchoring a Secondary kind.
    static func preferredPrimaryKind(
        for kind: GenerationEngine3SecondaryQualityValidationKind
    ) -> GenerationEngine3PrimaryQualityValidationKind? {
        switch kind {
        case .secondaryCrossRepresentationConsistency:
            return .primaryOverallCoherence
        case .secondaryRegionGeometryRelationship:
            return .primaryGeometryConsistency
        case .secondaryGeometryPaintabilityRelationship:
            return .primaryPaintabilityResultIntegrity
        case .secondaryArtworkRegionRelationship:
            return .primaryRegionCompleteness
        case .secondaryArtworkGeometryRelationship:
            return .primaryStructuralConsistency
        case .secondaryPaintabilityPrimaryRelationship:
            return .primaryPaintabilityResultIntegrity
        case .secondaryCrossStageLineageIntegrity:
            return .primaryInternalConsistency
        case .secondaryCrossStageIdentityIntegrity:
            return .primaryGenerationIntegrity
        case .secondaryColourPaletteRelationship:
            return .primaryColourPaletteConsistency
        case .secondaryValidationOrdering:
            return .primaryValidationOrdering
        case .secondaryValidationPriority:
            return .primaryValidationPriority
        case .secondaryValidationReadiness:
            return .primaryValidationReadiness
        case .secondaryValidationConfidence:
            return .primaryValidationConfidence
        }
    }

    /// Secondary relationship dimension kinds that require authoritative completed-generation support.
    static let relationshipDimensionKinds: [GenerationEngine3SecondaryQualityValidationKind] = [
        .secondaryCrossRepresentationConsistency,
        .secondaryRegionGeometryRelationship,
        .secondaryGeometryPaintabilityRelationship,
        .secondaryArtworkRegionRelationship,
        .secondaryArtworkGeometryRelationship,
        .secondaryPaintabilityPrimaryRelationship,
        .secondaryCrossStageLineageIntegrity,
        .secondaryCrossStageIdentityIntegrity,
        .secondaryColourPaletteRelationship,
    ]

    var identifier: GenerationEngine3QualityValidationDecisionIdentifier { decision.identifier }
    var category: GenerationEngine3QualityValidationDecisionCategory { decision.category }
    var confidence: GenerationEngine3QualityValidationConfidence { decision.confidence }
    var context: GenerationEngine3QualityValidationDecisionContext { decision.context }
    var ordinal: UInt64 { decision.ordinal }
    var descriptor: String { decision.descriptor }
    var sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier? {
        decision.sourcePaintabilityEvaluationDecisionIdentifier
    }
}
