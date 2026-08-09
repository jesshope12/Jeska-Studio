//
//  GenerationEngine3QualityValidationStrategyDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Strategy decision record.
//
//  Strategy decision about how admitted completed-generation authorities should
//  be executed for Quality Validation. Does not perform primary/secondary
//  validation, assemble Quality Validation, plan annotation, or decide publication.
//

import Foundation

/// Quality Validation Strategy kinds produced by Quality Validation Strategy.
///
/// Kind identity for Quality Validation Strategy Decisions only. Decisions
/// remain orchestration judgements grounded in admitted upstream authorities —
/// not primary quality validation, secondary quality validation, annotation,
/// or publication readiness.
nonisolated enum GenerationEngine3QualityValidationStrategyKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Validation sequencing across Paintability Evaluation groups.
    case validationSequencing

    /// Validation priorities among Paintability Evaluation–grounded validation commitments.
    case validationPriority

    /// Validation order derived from deterministic Paintability Evaluation group order.
    case validationOrder

    /// Quality Validation readiness signalling for downstream Primary Quality Validation.
    case qualityValidationReadiness

    /// Quality Validation Confidence markers for validation certainty constraints.
    case validationConfidence
}

/// One immutable Quality Validation Strategy Decision item.
///
/// Wraps a Quality Validation Representation Framework Decision produced by
/// Quality Validation Strategy. Answers only how admitted upstream authorities
/// should be executed — not how primary/secondary validation or annotation should run.
nonisolated struct GenerationEngine3QualityValidationStrategyDecision: Sendable, Hashable, Codable {
    /// Domain that owns Quality Validation Strategy.
    static let owningDomain: GenerationEngine3Domain = .qualityValidation

    /// Quality Validation Strategy kind represented by this record.
    let kind: GenerationEngine3QualityValidationStrategyKind

    /// Underlying Quality Validation Representation Framework Decision.
    let decision: GenerationEngine3QualityValidationDecision

    /// Creates a Quality Validation Strategy Decision over a framework Decision record.
    ///
    /// Fail-closed when the Quality Validation Decision category does not match
    /// the strategy kind, or when Paintability Evaluation lineage is absent.
    init(
        kind: GenerationEngine3QualityValidationStrategyKind,
        decision: GenerationEngine3QualityValidationDecision
    ) throws {
        let expectedCategory = Self.category(for: kind)
        guard decision.category == expectedCategory else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation Strategy Decision kind \(kind.rawValue) requires Quality Validation Decision category \(expectedCategory.rawValue); found \(decision.category.rawValue)."
            )
        }

        guard decision.sourcePaintabilityEvaluationDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation Strategy Decision requires Paintability Evaluation lineage via sourcePaintabilityEvaluationDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
    }

    /// Quality Validation Decision category owned by the given strategy kind.
    static func category(
        for kind: GenerationEngine3QualityValidationStrategyKind
    ) -> GenerationEngine3QualityValidationDecisionCategory {
        switch kind {
        case .validationSequencing, .validationPriority, .validationOrder:
            return .validationReadiness
        case .qualityValidationReadiness, .validationConfidence:
            return .confidence
        }
    }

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
