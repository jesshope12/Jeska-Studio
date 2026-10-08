//
//  GenerationEngine3PaletteStrategyDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — plan-level Palette Strategy decision.
//
//  Colour-economy / harmony / numbering posture grounded in Artistic Intent.
//  Does not enumerate physical colours, assign paint numbers, or realise
//  region–colour assignments.
//

import Foundation

/// Palette Strategy kinds named by Artwork Planning.
///
/// Colour economy, harmony, and numbering posture only. Not a colour count,
/// not a physical palette entry, and not a realised paint-number assignment.
nonisolated enum GenerationEngine3PaletteStrategyKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Which colour roles later authoring may economise.
    case colourEconomy

    /// How evidenced colour relationships should be kept harmonious.
    case harmony

    /// Numbering posture for later realisation. Not a paint-number assignment.
    case numbering
}

/// One immutable Palette Strategy decision.
///
/// Wraps an Artwork Plan Framework Planning Decision of category `.palette`.
/// Answers only what colour-economy posture Artistic Intent supports.
nonisolated struct GenerationEngine3PaletteStrategyDecision: Sendable, Hashable, Codable {
    /// Domain that owns Palette Strategy.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Palette Strategy kind represented by this record.
    let kind: GenerationEngine3PaletteStrategyKind

    /// Underlying Artwork Plan Framework Planning Decision.
    let decision: GenerationEngine3PlanningDecision

    /// Creates a Palette Strategy decision over a Planning Decision record.
    ///
    /// Fail-closed when the category is not `.palette`, or when Artistic
    /// Finding lineage is absent.
    init(
        kind: GenerationEngine3PaletteStrategyKind,
        decision: GenerationEngine3PlanningDecision
    ) throws {
        guard decision.category == .palette else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Palette Strategy decision requires Planning Decision category palette; found \(decision.category.rawValue)."
            )
        }

        guard decision.sourceFindingIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Palette Strategy decision requires Artistic Intent lineage via sourceFindingIdentifier."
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
