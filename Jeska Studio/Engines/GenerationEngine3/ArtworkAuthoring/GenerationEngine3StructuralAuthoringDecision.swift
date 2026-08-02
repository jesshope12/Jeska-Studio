//
//  GenerationEngine3StructuralAuthoringDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Authoring decision record.
//
//  Authoring decision about how the structural framework of the Artwork
//  Representation should be authored. Does not author fine detail, assemble
//  Artwork Representation, construct regions, refine geometry, or perform
//  generation behaviour.
//

import Foundation

/// Structural Authoring kinds produced by Structural Authoring.
///
/// Kind identity for Structural Authoring Decisions only. Decisions remain
/// explainable judgements grounded in Authoring Strategy and the Artwork Plan —
/// not region geometry, detail authoring, or generation behaviour.
nonisolated enum GenerationEngine3StructuralAuthoringKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Structural execution of preservation / simplification plan posture.
    case structuralExecution

    /// Structural ordering derived from Authoring Strategy sequencing / order.
    case structuralOrdering

    /// Structural priorities derived from Authoring Strategy execution priorities.
    case structuralPriority

    /// Structural representation readiness signalling.
    case structuralRepresentationReadiness

    /// Structural authoring confidence markers.
    case structuralAuthoringConfidence
}

/// One immutable Structural Authoring Decision item.
///
/// Wraps an Artwork Representation Framework Authoring Decision produced by
/// Structural Authoring. Answers only how the structural framework should be
/// authored — not how detail, regions, or geometry should be built.
nonisolated struct GenerationEngine3StructuralAuthoringDecision: Sendable, Hashable, Codable {
    /// Domain that owns Structural Authoring.
    static let owningDomain: GenerationEngine3Domain = .artworkAuthoring

    /// Structural Authoring kind represented by this record.
    let kind: GenerationEngine3StructuralAuthoringKind

    /// Underlying Artwork Representation Framework Authoring Decision.
    let decision: GenerationEngine3AuthoringDecision

    /// Authoring Strategy Decision identity this structural decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier

    /// Creates a Structural Authoring Decision over an Authoring Decision record.
    ///
    /// Fail-closed when the Authoring Decision category does not match the
    /// structural kind, or when Artwork Plan lineage is absent.
    init(
        kind: GenerationEngine3StructuralAuthoringKind,
        decision: GenerationEngine3AuthoringDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Structural Authoring Decision kind \(kind.rawValue) does not allow Authoring Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourcePlanningDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Structural Authoring Decision requires Artwork Plan lineage via sourcePlanningDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }

    /// Whether `category` is lawful for the given structural authoring kind.
    static func allows(
        _ category: GenerationEngine3AuthoringDecisionCategory,
        for kind: GenerationEngine3StructuralAuthoringKind
    ) -> Bool {
        switch kind {
        case .structuralExecution:
            return category == .preservation || category == .simplification
        case .structuralOrdering, .structuralPriority:
            return category == .executionPriority
        case .structuralRepresentationReadiness, .structuralAuthoringConfidence:
            return category == .confidence
        }
    }

    /// Authoring Decision category for a structural kind grounded in a planning category.
    static func category(
        for kind: GenerationEngine3StructuralAuthoringKind,
        planningCategory: GenerationEngine3PlanningDecisionCategory
    ) throws -> GenerationEngine3AuthoringDecisionCategory {
        switch kind {
        case .structuralExecution:
            switch planningCategory {
            case .preservation:
                return .preservation
            case .simplification:
                return .simplification
            case .detail, .regionDensity, .executionPriority, .palette, .confidence:
                throw GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .contractUnmet,
                    detail: "Structural execution requires preservation or simplification Planning Decision category; found \(planningCategory.rawValue)."
                )
            }
        case .structuralOrdering, .structuralPriority:
            return .executionPriority
        case .structuralRepresentationReadiness, .structuralAuthoringConfidence:
            return .confidence
        }
    }

    /// Whether a Planning Decision category is structural (preservation / simplification).
    static func isStructuralPlanningCategory(
        _ category: GenerationEngine3PlanningDecisionCategory
    ) -> Bool {
        category == .preservation || category == .simplification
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
