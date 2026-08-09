//
//  GenerationEngine3PrimaryQualityValidationDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Quality Validation decision record.
//
//  Evaluation decision about primary overall quality of admitted completed-generation
//  authorities. Does not perform secondary validation, assemble Quality Validation,
//  plan annotation, decide publication, or mutate upstream artefacts.
//

import Foundation

/// Primary Quality Validation kinds produced by Primary Quality Validation.
///
/// Kind identity for Primary Quality Validation Decisions only. Decisions remain
/// explainable judgements grounded in Quality Validation Strategy and admitted
/// upstream authorities — not secondary validation, assembly, annotation, or publication.
nonisolated enum GenerationEngine3PrimaryQualityValidationKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Overall coherence of the completed generated artwork under admitted authorities.
    case primaryOverallCoherence

    /// Structural consistency across admitted structural authorities.
    case primaryStructuralConsistency

    /// Completeness of authoritative Region Model structure.
    case primaryRegionCompleteness

    /// Consistency of authoritative Refined Geometry with Region Model lineage.
    case primaryGeometryConsistency

    /// Integrity of authoritative Paintability Evaluation without re-running it.
    case primaryPaintabilityResultIntegrity

    /// Completeness of authoritative Artwork Representation.
    case primaryArtworkCompleteness

    /// Internal consistency among admitted authoritative representations.
    case primaryInternalConsistency

    /// Generation integrity of run / configuration / source identity agreement.
    case primaryGenerationIntegrity

    /// Colour / palette consistency from admitted Region Model palette realisation only.
    case primaryColourPaletteConsistency

    /// Primary validation ordering derived from Quality Validation Strategy sequencing / order.
    case primaryValidationOrdering

    /// Primary validation priorities derived from Quality Validation Strategy priorities.
    case primaryValidationPriority

    /// Primary validation readiness signalling (not domain validation-ready publication).
    case primaryValidationReadiness

    /// Primary Quality Validation Confidence markers.
    case primaryValidationConfidence
}

/// One immutable Primary Quality Validation Decision item.
///
/// Wraps a Quality Validation Representation Framework Decision produced by
/// Primary Quality Validation. Answers only primary overall-quality judgement —
/// not secondary validation, assembly, annotation, or publication.
nonisolated struct GenerationEngine3PrimaryQualityValidationDecision: Sendable, Hashable, Codable {
    /// Domain that owns Primary Quality Validation.
    static let owningDomain: GenerationEngine3Domain = .qualityValidation

    /// Primary Quality Validation kind represented by this record.
    let kind: GenerationEngine3PrimaryQualityValidationKind

    /// Underlying Quality Validation Representation Framework Decision.
    let decision: GenerationEngine3QualityValidationDecision

    /// Quality Validation Strategy Decision identity this primary decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier

    /// Creates a Primary Quality Validation Decision over a framework Decision record.
    ///
    /// Fail-closed when the Quality Validation Decision category does not match
    /// the primary kind, or when Paintability Evaluation lineage is absent.
    init(
        kind: GenerationEngine3PrimaryQualityValidationKind,
        decision: GenerationEngine3QualityValidationDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Primary Quality Validation Decision kind \(kind.rawValue) does not allow Quality Validation Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourcePaintabilityEvaluationDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Primary Quality Validation Decision requires Paintability Evaluation lineage via sourcePaintabilityEvaluationDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }

    /// Whether `category` is lawful for the given primary quality validation kind.
    static func allows(
        _ category: GenerationEngine3QualityValidationDecisionCategory,
        for kind: GenerationEngine3PrimaryQualityValidationKind
    ) -> Bool {
        category == Self.category(for: kind)
    }

    /// Quality Validation Decision category owned by the given primary kind.
    static func category(
        for kind: GenerationEngine3PrimaryQualityValidationKind
    ) -> GenerationEngine3QualityValidationDecisionCategory {
        switch kind {
        case .primaryOverallCoherence:
            return .overallCoherence
        case .primaryStructuralConsistency:
            return .structuralConsistency
        case .primaryRegionCompleteness:
            return .regionCompleteness
        case .primaryGeometryConsistency:
            return .geometryConsistency
        case .primaryPaintabilityResultIntegrity:
            return .paintabilityResultIntegrity
        case .primaryArtworkCompleteness:
            return .artworkCompleteness
        case .primaryInternalConsistency:
            return .internalConsistency
        case .primaryGenerationIntegrity:
            return .generationIntegrity
        case .primaryColourPaletteConsistency:
            return .colourPaletteConsistency
        case .primaryValidationOrdering, .primaryValidationPriority:
            return .validationReadiness
        case .primaryValidationReadiness, .primaryValidationConfidence:
            return .confidence
        }
    }

    /// Primary evaluation dimension kinds that require authoritative completed-generation support.
    static let evaluationDimensionKinds: [GenerationEngine3PrimaryQualityValidationKind] = [
        .primaryOverallCoherence,
        .primaryStructuralConsistency,
        .primaryRegionCompleteness,
        .primaryGeometryConsistency,
        .primaryPaintabilityResultIntegrity,
        .primaryArtworkCompleteness,
        .primaryInternalConsistency,
        .primaryGenerationIntegrity,
        .primaryColourPaletteConsistency,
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
