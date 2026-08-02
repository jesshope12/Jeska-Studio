//
//  GenerationEngine3PreservationPlanningDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Preservation Planning decision record.
//
//  Planning decision about what must be preserved during authoring.
//  Does not simplify artwork, determine detail density, build regions,
//  modify geometry, or perform Artwork Authoring.
//

import Foundation

/// Preservation Planning kinds produced by Preservation Planning.
///
/// Kind identity for Preservation Planning Decisions only. Decisions remain
/// explainable judgements grounded in Artistic Intent — not region geometry,
/// simplification execution, or detail-density commitments.
nonisolated enum GenerationEngine3PreservationPlanningKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Critical structures that authorship must protect.
    case criticalStructure

    /// Essential forms carrying artistic identity.
    case essentialForm

    /// High-priority artistic features requiring protection posture.
    case highPriorityFeature

    /// Mandatory preservation commitments grounded in Intent.
    case mandatoryPreservation

    /// Preservation hierarchy among protected elements.
    case preservationHierarchy

    /// Preservation confidence markers for planning certainty.
    case preservationConfidence
}

/// One immutable Preservation Planning Decision item.
///
/// Wraps an Artwork Plan Framework Planning Decision produced by Preservation
/// Planning. Answers only what artistic elements must be preserved during
/// authoring — not how regions or geometry should be built.
nonisolated struct GenerationEngine3PreservationPlanningDecision: Sendable, Hashable, Codable {
    /// Domain that owns Preservation Planning.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Preservation Planning kind represented by this record.
    let kind: GenerationEngine3PreservationPlanningKind

    /// Underlying Artwork Plan Framework Planning Decision.
    let decision: GenerationEngine3PlanningDecision

    /// Creates a Preservation Planning Decision over a Planning Decision record.
    ///
    /// Fail-closed when the Planning Decision category is not `.preservation`,
    /// or when Artistic Finding lineage is absent.
    init(
        kind: GenerationEngine3PreservationPlanningKind,
        decision: GenerationEngine3PlanningDecision
    ) throws {
        guard decision.category == .preservation else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Preservation Planning Decision requires Planning Decision category preservation; found \(decision.category.rawValue)."
            )
        }

        guard decision.sourceFindingIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Preservation Planning Decision requires Artistic Intent lineage via sourceFindingIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
    }

    var identifier: GenerationEngine3PlanningDecisionIdentifier { decision.identifier }
    var category: GenerationEngine3PlanningDecisionCategory { decision.category }
    var confidence: GenerationEngine3PlanningConfidence { decision.confidence }
    var context: GenerationEngine3PlanningDecisionContext { decision.context }
    var ordinal: UInt64 { decision.ordinal }
    var descriptor: String { decision.descriptor }
    var sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier? {
        decision.sourceFindingIdentifier
    }
}
