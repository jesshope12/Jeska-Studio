//
//  GenerationEngine3SecondaryPaintabilityEvaluationDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Paintability Evaluation decision record.
//
//  Complementary evaluation decision around Primary Paintability Evaluation.
//  Does not assemble Paintability Evaluation, validate quality, mutate geometry,
//  rewrite Primary decisions, or perform generation.
//

import Foundation

/// Secondary Paintability Evaluation kinds produced by Secondary Paintability Evaluation.
///
/// Kind identity for Secondary Paintability Evaluation Decisions only. Decisions
/// remain explainable complementary judgements grounded in Primary Paintability
/// Evaluation, Paintability Evaluation Strategy, and neighbourhood-oriented
/// Refined Geometry — not Assembly or Quality Validation.
nonisolated enum GenerationEngine3SecondaryPaintabilityEvaluationKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Complementary accessibility from neighbourhood boundary / topology.
    case secondaryRegionAccessibility

    /// Complementary readability from neighbourhood boundary relationships.
    case secondaryRegionReadability

    /// Complementary interaction suitability across neighbouring refined units.
    case secondaryInteractionSuitability

    /// Complementary structural paintability across multi-region neighbourhoods.
    case secondaryStructuralPaintability

    /// Complementary evaluation ordering derived from Strategy sequencing / order.
    case secondaryEvaluationOrdering

    /// Complementary evaluation priorities derived from Strategy priorities.
    case secondaryEvaluationPriority

    /// Complementary evaluation readiness signalling (not validation-ready publication).
    case secondaryEvaluationReadiness

    /// Complementary Paintability Evaluation Confidence markers.
    case secondaryEvaluationConfidence
}

/// One immutable Secondary Paintability Evaluation Decision item.
///
/// Wraps a Paintability Evaluation Representation Framework Decision produced by
/// Secondary Paintability Evaluation. Answers only complementary paintability
/// judgement around Primary — not Assembly or Quality Validation.
nonisolated struct GenerationEngine3SecondaryPaintabilityEvaluationDecision: Sendable, Hashable, Codable {
    /// Domain that owns Secondary Paintability Evaluation.
    static let owningDomain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Secondary Paintability Evaluation kind represented by this record.
    let kind: GenerationEngine3SecondaryPaintabilityEvaluationKind

    /// Underlying Paintability Evaluation Representation Framework Decision.
    let decision: GenerationEngine3PaintabilityEvaluationDecision

    /// Paintability Evaluation Strategy Decision identity this secondary decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier

    /// Primary Paintability Evaluation Decision identity this secondary decision builds upon.
    let sourcePrimaryDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier

    /// Creates a Secondary Paintability Evaluation Decision over a framework Decision record.
    ///
    /// Fail-closed when the Paintability Evaluation Decision category does not match
    /// the secondary kind, or when Refined Geometry lineage is absent.
    init(
        kind: GenerationEngine3SecondaryPaintabilityEvaluationKind,
        decision: GenerationEngine3PaintabilityEvaluationDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier,
        sourcePrimaryDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Secondary Paintability Evaluation Decision kind \(kind.rawValue) does not allow Paintability Evaluation Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourceGeometryRefinementDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Secondary Paintability Evaluation Decision requires Refined Geometry lineage via sourceGeometryRefinementDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourcePrimaryDecisionIdentifier = sourcePrimaryDecisionIdentifier
    }

    /// Whether `category` is lawful for the given secondary paintability evaluation kind.
    static func allows(
        _ category: GenerationEngine3PaintabilityEvaluationDecisionCategory,
        for kind: GenerationEngine3SecondaryPaintabilityEvaluationKind
    ) -> Bool {
        switch kind {
        case .secondaryRegionAccessibility:
            return category == .regionAccessibility
        case .secondaryRegionReadability:
            return category == .regionReadability
        case .secondaryInteractionSuitability:
            return category == .interactionSuitability
        case .secondaryStructuralPaintability:
            return category == .structuralPaintability
        case .secondaryEvaluationOrdering, .secondaryEvaluationPriority:
            return category == .evaluationPriority
        case .secondaryEvaluationReadiness, .secondaryEvaluationConfidence:
            return category == .confidence
        }
    }

    /// Paintability Evaluation Decision category owned by the given secondary kind.
    static func category(
        for kind: GenerationEngine3SecondaryPaintabilityEvaluationKind
    ) -> GenerationEngine3PaintabilityEvaluationDecisionCategory {
        switch kind {
        case .secondaryRegionAccessibility:
            return .regionAccessibility
        case .secondaryRegionReadability:
            return .regionReadability
        case .secondaryInteractionSuitability:
            return .interactionSuitability
        case .secondaryStructuralPaintability:
            return .structuralPaintability
        case .secondaryEvaluationOrdering, .secondaryEvaluationPriority:
            return .evaluationPriority
        case .secondaryEvaluationReadiness, .secondaryEvaluationConfidence:
            return .confidence
        }
    }

    /// Whether a Geometry Refinement Decision category supports secondary paintability evaluation
    /// (neighbourhood boundary / topology — complementary posture around primary units).
    static func isSecondaryRefinementCategory(
        _ category: GenerationEngine3GeometryRefinementDecisionCategory
    ) -> Bool {
        category == .boundaryQuality || category == .topologicalCurrency
    }

    /// Whether a Geometry Refinement Decision category supports the given secondary evaluation kind.
    static func isSupported(
        by refinementCategory: GenerationEngine3GeometryRefinementDecisionCategory,
        for kind: GenerationEngine3SecondaryPaintabilityEvaluationKind
    ) -> Bool {
        switch kind {
        case .secondaryRegionAccessibility:
            return refinementCategory == .boundaryQuality || refinementCategory == .topologicalCurrency
        case .secondaryRegionReadability:
            return refinementCategory == .boundaryQuality
        case .secondaryInteractionSuitability:
            return refinementCategory == .boundaryQuality || refinementCategory == .topologicalCurrency
        case .secondaryStructuralPaintability:
            return refinementCategory == .topologicalCurrency || refinementCategory == .boundaryQuality
        case .secondaryEvaluationOrdering, .secondaryEvaluationPriority,
             .secondaryEvaluationReadiness, .secondaryEvaluationConfidence:
            return isSecondaryRefinementCategory(refinementCategory)
        }
    }

    /// Preferred Primary kind used when anchoring a Secondary kind.
    static func preferredPrimaryKind(
        for kind: GenerationEngine3SecondaryPaintabilityEvaluationKind
    ) -> GenerationEngine3PrimaryPaintabilityEvaluationKind? {
        switch kind {
        case .secondaryRegionAccessibility:
            return .primaryRegionAccessibility
        case .secondaryRegionReadability:
            return .primaryRegionReadability
        case .secondaryInteractionSuitability:
            return .primaryInteractionSuitability
        case .secondaryStructuralPaintability:
            return .primaryStructuralPaintability
        case .secondaryEvaluationOrdering:
            return .primaryEvaluationOrdering
        case .secondaryEvaluationPriority:
            return .primaryEvaluationPriority
        case .secondaryEvaluationReadiness:
            return .primaryEvaluationReadiness
        case .secondaryEvaluationConfidence:
            return .primaryEvaluationConfidence
        }
    }

    var identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier { decision.identifier }
    var category: GenerationEngine3PaintabilityEvaluationDecisionCategory { decision.category }
    var confidence: GenerationEngine3PaintabilityEvaluationConfidence { decision.confidence }
    var context: GenerationEngine3PaintabilityEvaluationDecisionContext { decision.context }
    var ordinal: UInt64 { decision.ordinal }
    var descriptor: String { decision.descriptor }
    var sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier? {
        decision.sourceGeometryRefinementDecisionIdentifier
    }
}
