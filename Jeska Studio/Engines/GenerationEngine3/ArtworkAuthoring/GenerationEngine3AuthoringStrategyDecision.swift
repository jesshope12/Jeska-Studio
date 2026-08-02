//
//  GenerationEngine3AuthoringStrategyDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Authoring Strategy decision record.
//
//  Authoring decision about how the Artwork Plan should be executed.
//  Does not construct regions, refine geometry, evaluate paintability,
//  assemble Artwork Representation, or perform generation behaviour.
//

import Foundation

/// Authoring Strategy kinds produced by Authoring Strategy.
///
/// Kind identity for Authoring Strategy Decisions only. Decisions remain
/// explainable judgements grounded in the Artwork Plan — not region geometry,
/// structural realisation, or detail authoring.
nonisolated enum GenerationEngine3AuthoringStrategyKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Execution sequencing across Artwork Plan groups.
    case executionSequencing

    /// Execution priorities among plan-grounded authoring commitments.
    case executionPriority

    /// Authoring order derived from deterministic plan-group order.
    case authoringOrder

    /// Representation readiness signalling for downstream construction.
    case representationReadiness

    /// Representation confidence markers for authoring certainty.
    case representationConfidence
}

/// One immutable Authoring Strategy Decision item.
///
/// Wraps an Artwork Representation Framework Authoring Decision produced by
/// Authoring Strategy. Answers only how the Artwork Plan should be executed —
/// not how regions or geometry should be built.
nonisolated struct GenerationEngine3AuthoringStrategyDecision: Sendable, Hashable, Codable {
    /// Domain that owns Authoring Strategy.
    static let owningDomain: GenerationEngine3Domain = .artworkAuthoring

    /// Authoring Strategy kind represented by this record.
    let kind: GenerationEngine3AuthoringStrategyKind

    /// Underlying Artwork Representation Framework Authoring Decision.
    let decision: GenerationEngine3AuthoringDecision

    /// Creates an Authoring Strategy Decision over an Authoring Decision record.
    ///
    /// Fail-closed when the Authoring Decision category does not match the
    /// strategy kind, or when Artwork Plan lineage is absent.
    init(
        kind: GenerationEngine3AuthoringStrategyKind,
        decision: GenerationEngine3AuthoringDecision
    ) throws {
        let expectedCategory = Self.category(for: kind)
        guard decision.category == expectedCategory else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Authoring Strategy Decision kind \(kind.rawValue) requires Authoring Decision category \(expectedCategory.rawValue); found \(decision.category.rawValue)."
            )
        }

        guard decision.sourcePlanningDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Authoring Strategy Decision requires Artwork Plan lineage via sourcePlanningDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
    }

    /// Authoring Decision category owned by the given strategy kind.
    static func category(
        for kind: GenerationEngine3AuthoringStrategyKind
    ) -> GenerationEngine3AuthoringDecisionCategory {
        switch kind {
        case .executionSequencing, .executionPriority, .authoringOrder:
            return .executionPriority
        case .representationReadiness, .representationConfidence:
            return .confidence
        }
    }

    var identifier: GenerationEngine3AuthoringDecisionIdentifier { decision.identifier }
    var category: GenerationEngine3AuthoringDecisionCategory { decision.category }
    var confidence: GenerationEngine3AuthoringConfidence { decision.confidence }
    var context: GenerationEngine3AuthoringDecisionContext { decision.context }
    var ordinal: UInt64 { decision.ordinal }
    var descriptor: String { decision.descriptor }
    var sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier? {
        decision.sourcePlanningDecisionIdentifier
    }
}
