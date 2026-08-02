//
//  GenerationEngine3RegionDensityPlanningDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Density Planning decision record.
//
//  Planning decision about how region density should vary across the artwork,
//  respecting Preservation, Simplification, and Detail Planning. Does not
//  create regions, modify geometry, or perform Artwork Authoring.
//

import Foundation

/// Region Density Planning kinds produced by Region Density Planning.
///
/// Kind identity for Region Density Planning Decisions only. Decisions remain
/// explainable judgements grounded in Artistic Intent and constrained by
/// upstream planning — not region geometry, region construction, or
/// paintability evaluation.
nonisolated enum GenerationEngine3RegionDensityPlanningKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Where region density should be allocated under Intent and constraints.
    case densityAllocation

    /// Hierarchy among density variation opportunities.
    case densityHierarchy

    /// Relative priority among density variation opportunities.
    case densityPriority

    /// Intended density transitions across the artwork.
    case densityTransitions

    /// Where region density should concentrate during authorship.
    case densityConcentration

    /// Density confidence markers for planning certainty.
    case densityConfidence
}

/// One immutable Region Density Planning Decision item.
///
/// Wraps an Artwork Plan Framework Planning Decision produced by Region
/// Density Planning. Answers only how region density should vary — not how
/// regions or geometry should be built.
nonisolated struct GenerationEngine3RegionDensityPlanningDecision: Sendable, Hashable, Codable {
    /// Domain that owns Region Density Planning.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Region Density Planning kind represented by this record.
    let kind: GenerationEngine3RegionDensityPlanningKind

    /// Underlying Artwork Plan Framework Planning Decision.
    let decision: GenerationEngine3PlanningDecision

    /// Creates a Region Density Planning Decision over a Planning Decision record.
    ///
    /// Fail-closed when the Planning Decision category is not `.regionDensity`,
    /// or when Artistic Finding lineage is absent.
    init(
        kind: GenerationEngine3RegionDensityPlanningKind,
        decision: GenerationEngine3PlanningDecision
    ) throws {
        guard decision.category == .regionDensity else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning Decision requires Planning Decision category regionDensity; found \(decision.category.rawValue)."
            )
        }

        guard decision.sourceFindingIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning Decision requires Artistic Intent lineage via sourceFindingIdentifier."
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
