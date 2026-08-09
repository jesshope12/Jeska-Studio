//
//  GenerationEngine3QualityValidationGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Representation Framework grouping.
//
//  Organises existing Quality Validation Decisions into deterministic
//  Quality Validation groups. Does not create Quality Validation Decisions,
//  evaluate paintability, plan annotation, or decide publication readiness.
//

import Foundation

/// Domain group kind used when organising Quality Validation Decisions into Quality Validation.
///
/// Groups architecture-owned overall-quality decision families. Not Paintability
/// Evaluation ownership, not Annotation ownership, and not Publication ownership.
nonisolated enum GenerationEngine3QualityValidationGroupKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Decisions judging overall artwork coherence.
    case overallCoherence

    /// Decisions judging structural consistency across admitted authorities.
    case structuralConsistency

    /// Decisions judging region completeness.
    case regionCompleteness

    /// Decisions judging geometry consistency.
    case geometryConsistency

    /// Decisions judging paintability-result integrity.
    case paintabilityResultIntegrity

    /// Decisions judging artwork completeness.
    case artworkCompleteness

    /// Decisions judging internal consistency among admitted inputs.
    case internalConsistency

    /// Decisions judging generation integrity.
    case generationIntegrity

    /// Decisions judging colour / palette consistency from admitted authoritative data.
    case colourPaletteConsistency

    /// Quality Validation groups produced by architecture-owned validation decision families.
    static let qualityValidationDomainGroups: [GenerationEngine3QualityValidationGroupKind] = [
        .overallCoherence,
        .structuralConsistency,
        .regionCompleteness,
        .geometryConsistency,
        .paintabilityResultIntegrity,
        .artworkCompleteness,
        .internalConsistency,
        .generationIntegrity,
        .colourPaletteConsistency,
    ]

    /// Recovers Quality Validation group kind from a Quality Validation Decision category.
    static func classifying(
        _ decision: GenerationEngine3QualityValidationDecision
    ) -> GenerationEngine3QualityValidationGroupKind? {
        switch decision.category {
        case .overallCoherence:
            return .overallCoherence
        case .structuralConsistency:
            return .structuralConsistency
        case .regionCompleteness:
            return .regionCompleteness
        case .geometryConsistency:
            return .geometryConsistency
        case .paintabilityResultIntegrity:
            return .paintabilityResultIntegrity
        case .artworkCompleteness:
            return .artworkCompleteness
        case .internalConsistency:
            return .internalConsistency
        case .generationIntegrity:
            return .generationIntegrity
        case .colourPaletteConsistency:
            return .colourPaletteConsistency
        case .validationReadiness, .confidence:
            return nil
        }
    }
}

/// One deterministic group of related Quality Validation Decisions within Quality Validation.
///
/// Groups share a single Quality Validation group kind. Contents remain existing
/// Quality Validation Representation Framework records — organisation does not
/// create decisions.
nonisolated struct GenerationEngine3QualityValidationDecisionGroup: Sendable, Hashable, Codable {
    /// Quality Validation group kind shared by every member.
    let kind: GenerationEngine3QualityValidationGroupKind

    /// Group members in deterministic collection order.
    let decisions: [GenerationEngine3QualityValidationDecision]

    /// Creates a Quality Validation Decision group.
    ///
    /// Fail-closed when any decision does not classify to `kind`.
    init(
        kind: GenerationEngine3QualityValidationGroupKind,
        decisions: [GenerationEngine3QualityValidationDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3QualityValidationGroupKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation Decision group kind \(kind.rawValue) does not match decision category \(decision.category.rawValue)."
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
