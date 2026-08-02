//
//  GenerationEngine3DetailAuthoringDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Detail Authoring decision record.
//
//  Authoring decision about how the detailed aspects of the Artwork
//  Representation should be authored. Does not assemble Artwork Representation,
//  construct regions, refine geometry, evaluate paintability, or perform
//  generation behaviour.
//

import Foundation

/// Detail Authoring kinds produced by Detail Authoring.
///
/// Kind identity for Detail Authoring Decisions only. Decisions remain
/// explainable judgements grounded in Structural Authoring, Authoring Strategy,
/// and the Artwork Plan — not region geometry or generation behaviour.
nonisolated enum GenerationEngine3DetailAuthoringKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Detail execution of detail / region-density plan posture.
    case detailExecution

    /// Detail ordering derived from Authoring Strategy sequencing / order.
    case detailOrdering

    /// Detail priorities derived from Authoring Strategy execution priorities.
    case detailPriority

    /// Detail representation readiness signalling.
    case detailReadiness

    /// Detail authoring confidence markers.
    case detailAuthoringConfidence
}

/// One immutable Detail Authoring Decision item.
///
/// Wraps an Artwork Representation Framework Authoring Decision produced by
/// Detail Authoring. Answers only how detailed aspects should be authored —
/// not how representation assembly, regions, or geometry should be built.
nonisolated struct GenerationEngine3DetailAuthoringDecision: Sendable, Hashable, Codable {
    /// Domain that owns Detail Authoring.
    static let owningDomain: GenerationEngine3Domain = .artworkAuthoring

    /// Detail Authoring kind represented by this record.
    let kind: GenerationEngine3DetailAuthoringKind

    /// Underlying Artwork Representation Framework Authoring Decision.
    let decision: GenerationEngine3AuthoringDecision

    /// Authoring Strategy Decision identity this detail decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier

    /// Structural Authoring Decision identity this detail decision builds upon.
    let sourceStructuralDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier

    /// Creates a Detail Authoring Decision over an Authoring Decision record.
    ///
    /// Fail-closed when the Authoring Decision category does not match the
    /// detail kind, or when Artwork Plan lineage is absent.
    init(
        kind: GenerationEngine3DetailAuthoringKind,
        decision: GenerationEngine3AuthoringDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier,
        sourceStructuralDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Detail Authoring Decision kind \(kind.rawValue) does not allow Authoring Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourcePlanningDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Detail Authoring Decision requires Artwork Plan lineage via sourcePlanningDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourceStructuralDecisionIdentifier = sourceStructuralDecisionIdentifier
    }

    /// Whether `category` is lawful for the given detail authoring kind.
    static func allows(
        _ category: GenerationEngine3AuthoringDecisionCategory,
        for kind: GenerationEngine3DetailAuthoringKind
    ) -> Bool {
        switch kind {
        case .detailExecution:
            return category == .detail || category == .regionDensity
        case .detailOrdering, .detailPriority:
            return category == .executionPriority
        case .detailReadiness, .detailAuthoringConfidence:
            return category == .confidence
        }
    }

    /// Authoring Decision category for a detail kind grounded in a planning category.
    static func category(
        for kind: GenerationEngine3DetailAuthoringKind,
        planningCategory: GenerationEngine3PlanningDecisionCategory
    ) throws -> GenerationEngine3AuthoringDecisionCategory {
        switch kind {
        case .detailExecution:
            switch planningCategory {
            case .detail:
                return .detail
            case .regionDensity:
                return .regionDensity
            case .preservation, .simplification, .executionPriority, .palette, .confidence:
                throw GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .contractUnmet,
                    detail: "Detail execution requires detail or regionDensity Planning Decision category; found \(planningCategory.rawValue)."
                )
            }
        case .detailOrdering, .detailPriority:
            return .executionPriority
        case .detailReadiness, .detailAuthoringConfidence:
            return .confidence
        }
    }

    /// Whether a Planning Decision category is detail-oriented (detail / region density).
    static func isDetailPlanningCategory(
        _ category: GenerationEngine3PlanningDecisionCategory
    ) -> Bool {
        category == .detail || category == .regionDensity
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
