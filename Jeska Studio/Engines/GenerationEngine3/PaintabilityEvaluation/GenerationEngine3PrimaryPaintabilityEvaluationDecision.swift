//
//  GenerationEngine3PrimaryPaintabilityEvaluationDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Paintability Evaluation decision record.
//
//  Evaluation decision about primary paintability of authoritative Refined Geometry.
//  Does not perform secondary evaluation, assemble Paintability Evaluation, validate
//  quality, mutate geometry, or perform generation.
//

import Foundation

/// Primary Paintability Evaluation kinds produced by Primary Paintability Evaluation.
///
/// Kind identity for Primary Paintability Evaluation Decisions only. Decisions
/// remain explainable judgements grounded in Paintability Evaluation Strategy and
/// Refined Geometry — not secondary evaluation or quality validation.
nonisolated enum GenerationEngine3PrimaryPaintabilityEvaluationKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Whether refined units are structurally usable as paintable regions.
    case primaryRegionUsability

    /// Whether refined geometry can reasonably be reached and filled by hand.
    case primaryRegionAccessibility

    /// Whether refined geometry has sufficient clarity for painter understanding.
    case primaryRegionReadability

    /// Whether refined geometry supports coherent freehand paint interaction.
    case primaryInteractionSuitability

    /// Whether refined form and boundary geometry are fair to paint against.
    case primaryGeometricPaintability

    /// Whether broader refined structure supports coherent painting.
    case primaryStructuralPaintability

    /// Primary evaluation ordering derived from Paintability Evaluation Strategy sequencing / order.
    case primaryEvaluationOrdering

    /// Primary evaluation priorities derived from Paintability Evaluation Strategy priorities.
    case primaryEvaluationPriority

    /// Primary evaluation readiness signalling (not domain validation-ready publication).
    case primaryEvaluationReadiness

    /// Primary Paintability Evaluation Confidence markers.
    case primaryEvaluationConfidence
}

/// One immutable Primary Paintability Evaluation Decision item.
///
/// Wraps a Paintability Evaluation Representation Framework Decision produced by
/// Primary Paintability Evaluation. Answers only primary paintability judgement —
/// not secondary evaluation, assembly, or quality validation.
nonisolated struct GenerationEngine3PrimaryPaintabilityEvaluationDecision: Sendable, Hashable, Codable {
    /// Domain that owns Primary Paintability Evaluation.
    static let owningDomain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Primary Paintability Evaluation kind represented by this record.
    let kind: GenerationEngine3PrimaryPaintabilityEvaluationKind

    /// Underlying Paintability Evaluation Representation Framework Decision.
    let decision: GenerationEngine3PaintabilityEvaluationDecision

    /// Paintability Evaluation Strategy Decision identity this primary decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier

    /// Creates a Primary Paintability Evaluation Decision over a framework Decision record.
    ///
    /// Fail-closed when the Paintability Evaluation Decision category does not match
    /// the primary kind, or when Refined Geometry lineage is absent.
    init(
        kind: GenerationEngine3PrimaryPaintabilityEvaluationKind,
        decision: GenerationEngine3PaintabilityEvaluationDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Primary Paintability Evaluation Decision kind \(kind.rawValue) does not allow Paintability Evaluation Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourceGeometryRefinementDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Primary Paintability Evaluation Decision requires Refined Geometry lineage via sourceGeometryRefinementDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }

    /// Whether `category` is lawful for the given primary paintability evaluation kind.
    static func allows(
        _ category: GenerationEngine3PaintabilityEvaluationDecisionCategory,
        for kind: GenerationEngine3PrimaryPaintabilityEvaluationKind
    ) -> Bool {
        switch kind {
        case .primaryRegionUsability:
            return category == .regionUsability
        case .primaryRegionAccessibility:
            return category == .regionAccessibility
        case .primaryRegionReadability:
            return category == .regionReadability
        case .primaryInteractionSuitability:
            return category == .interactionSuitability
        case .primaryGeometricPaintability:
            return category == .geometricPaintability
        case .primaryStructuralPaintability:
            return category == .structuralPaintability
        case .primaryEvaluationOrdering, .primaryEvaluationPriority:
            return category == .evaluationPriority
        case .primaryEvaluationReadiness, .primaryEvaluationConfidence:
            return category == .confidence
        }
    }

    /// Paintability Evaluation Decision category owned by the given primary kind.
    static func category(
        for kind: GenerationEngine3PrimaryPaintabilityEvaluationKind
    ) -> GenerationEngine3PaintabilityEvaluationDecisionCategory {
        switch kind {
        case .primaryRegionUsability:
            return .regionUsability
        case .primaryRegionAccessibility:
            return .regionAccessibility
        case .primaryRegionReadability:
            return .regionReadability
        case .primaryInteractionSuitability:
            return .interactionSuitability
        case .primaryGeometricPaintability:
            return .geometricPaintability
        case .primaryStructuralPaintability:
            return .structuralPaintability
        case .primaryEvaluationOrdering, .primaryEvaluationPriority:
            return .evaluationPriority
        case .primaryEvaluationReadiness, .primaryEvaluationConfidence:
            return .confidence
        }
    }

    /// Whether a Geometry Refinement Decision category supports the given primary evaluation kind.
    static func isSupported(
        by refinementCategory: GenerationEngine3GeometryRefinementDecisionCategory,
        for kind: GenerationEngine3PrimaryPaintabilityEvaluationKind
    ) -> Bool {
        switch kind {
        case .primaryRegionUsability:
            return refinementCategory == .identityContinuity || refinementCategory == .geometryForm
        case .primaryRegionAccessibility:
            return refinementCategory == .boundaryQuality || refinementCategory == .topologicalCurrency
        case .primaryRegionReadability:
            return refinementCategory == .regionReadability
        case .primaryInteractionSuitability:
            return refinementCategory == .geometryForm
                || refinementCategory == .regionReadability
                || refinementCategory == .topologicalCurrency
        case .primaryGeometricPaintability:
            return refinementCategory == .geometryForm || refinementCategory == .boundaryQuality
        case .primaryStructuralPaintability:
            return refinementCategory == .topologicalCurrency || refinementCategory == .identityContinuity
        case .primaryEvaluationOrdering, .primaryEvaluationPriority,
             .primaryEvaluationReadiness, .primaryEvaluationConfidence:
            // Orchestration kinds are strategy-anchored; any Refined Geometry lineage is lawful.
            return true
        }
    }

    /// Whether a Geometry Refinement Decision category contributes primary paintability support.
    static func isPrimaryRefinementCategory(
        _ category: GenerationEngine3GeometryRefinementDecisionCategory
    ) -> Bool {
        switch category {
        case .geometryForm, .boundaryQuality, .regionReadability, .topologicalCurrency, .identityContinuity:
            return true
        case .refinementPriority, .confidence:
            return false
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
