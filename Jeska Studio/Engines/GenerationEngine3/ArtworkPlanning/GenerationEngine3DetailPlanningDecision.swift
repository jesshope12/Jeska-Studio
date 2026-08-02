//
//  GenerationEngine3DetailPlanningDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Detail Planning decision record.
//
//  Planning decision about where artistic detail should be concentrated,
//  respecting Preservation and Simplification Planning. Does not determine
//  region density, build regions, modify geometry, or perform Artwork Authoring.
//

import Foundation

/// Detail Planning kinds produced by Detail Planning.
///
/// Kind identity for Detail Planning Decisions only. Decisions remain
/// explainable judgements grounded in Artistic Intent and constrained by
/// Preservation and Simplification Planning — not region geometry, region
/// counts, or density commitments.
nonisolated enum GenerationEngine3DetailPlanningKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Where artistic detail should be emphasised during authorship.
    case detailEmphasis

    /// Where detail should be allocated under Intent and planning constraints.
    case detailAllocation

    /// Hierarchy among detail concentration opportunities.
    case detailHierarchy

    /// Relative priority among detail concentration opportunities.
    case detailPriority

    /// Intended distribution of detail across the artwork.
    case detailDistribution

    /// Detail confidence markers for planning certainty.
    case detailConfidence
}

/// One immutable Detail Planning Decision item.
///
/// Wraps an Artwork Plan Framework Planning Decision produced by Detail
/// Planning. Answers only where artistic detail should be concentrated —
/// not how regions or geometry should be built.
nonisolated struct GenerationEngine3DetailPlanningDecision: Sendable, Hashable, Codable {
    /// Domain that owns Detail Planning.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Detail Planning kind represented by this record.
    let kind: GenerationEngine3DetailPlanningKind

    /// Underlying Artwork Plan Framework Planning Decision.
    let decision: GenerationEngine3PlanningDecision

    /// Creates a Detail Planning Decision over a Planning Decision record.
    ///
    /// Fail-closed when the Planning Decision category is not `.detail`,
    /// or when Artistic Finding lineage is absent.
    init(
        kind: GenerationEngine3DetailPlanningKind,
        decision: GenerationEngine3PlanningDecision
    ) throws {
        guard decision.category == .detail else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Detail Planning Decision requires Planning Decision category detail; found \(decision.category.rawValue)."
            )
        }

        guard decision.sourceFindingIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Detail Planning Decision requires Artistic Intent lineage via sourceFindingIdentifier."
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
