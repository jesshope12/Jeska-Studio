//
//  GenerationEngine3GeometryRefinementStrategyDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Strategy decision record.
//
//  Refinement decision about how the Region Model should be executed for
//  Geometry Refinement. Does not perform primary/secondary refinement,
//  evaluate paintability, assemble Refined Geometry, or perform generation.
//

import Foundation

/// Geometry Refinement Strategy kinds produced by Geometry Refinement Strategy.
///
/// Kind identity for Geometry Refinement Strategy Decisions only. Decisions
/// remain explainable judgements grounded in the Region Model — not primary
/// geometry refinement, secondary geometry refinement, or paintability.
nonisolated enum GenerationEngine3GeometryRefinementStrategyKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Refinement sequencing across Region Model groups.
    case refinementSequencing

    /// Refinement priorities among Region Model–grounded refinement commitments.
    case refinementPriority

    /// Refinement order derived from deterministic Region Model group order.
    case refinementOrder

    /// Refined Geometry readiness signalling for downstream Paintability Evaluation.
    case refinedGeometryReadiness

    /// Geometry Refinement Confidence markers for refinement certainty.
    case refinementConfidence
}

/// One immutable Geometry Refinement Strategy Decision item.
///
/// Wraps a Geometry Refinement Representation Framework Decision produced by
/// Geometry Refinement Strategy. Answers only how the Region Model should be
/// executed — not how primary/secondary refinement or paintability should run.
nonisolated struct GenerationEngine3GeometryRefinementStrategyDecision: Sendable, Hashable, Codable {
    /// Domain that owns Geometry Refinement Strategy.
    static let owningDomain: GenerationEngine3Domain = .geometryRefinement

    /// Geometry Refinement Strategy kind represented by this record.
    let kind: GenerationEngine3GeometryRefinementStrategyKind

    /// Underlying Geometry Refinement Representation Framework Decision.
    let decision: GenerationEngine3GeometryRefinementDecision

    /// Creates a Geometry Refinement Strategy Decision over a framework Decision record.
    ///
    /// Fail-closed when the Geometry Refinement Decision category does not match
    /// the strategy kind, or when Region Model lineage is absent.
    init(
        kind: GenerationEngine3GeometryRefinementStrategyKind,
        decision: GenerationEngine3GeometryRefinementDecision
    ) throws {
        let expectedCategory = Self.category(for: kind)
        guard decision.category == expectedCategory else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement Strategy Decision kind \(kind.rawValue) requires Geometry Refinement Decision category \(expectedCategory.rawValue); found \(decision.category.rawValue)."
            )
        }

        guard decision.sourceRegionConstructionDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement Strategy Decision requires Region Model lineage via sourceRegionConstructionDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
    }

    /// Geometry Refinement Decision category owned by the given strategy kind.
    static func category(
        for kind: GenerationEngine3GeometryRefinementStrategyKind
    ) -> GenerationEngine3GeometryRefinementDecisionCategory {
        switch kind {
        case .refinementSequencing, .refinementPriority, .refinementOrder:
            return .refinementPriority
        case .refinedGeometryReadiness, .refinementConfidence:
            return .confidence
        }
    }

    var identifier: GenerationEngine3GeometryRefinementDecisionIdentifier { decision.identifier }
    var category: GenerationEngine3GeometryRefinementDecisionCategory { decision.category }
    var confidence: GenerationEngine3GeometryRefinementConfidence { decision.confidence }
    var context: GenerationEngine3GeometryRefinementDecisionContext { decision.context }
    var ordinal: UInt64 { decision.ordinal }
    var descriptor: String { decision.descriptor }
    var sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier? {
        decision.sourceRegionConstructionDecisionIdentifier
    }
}
