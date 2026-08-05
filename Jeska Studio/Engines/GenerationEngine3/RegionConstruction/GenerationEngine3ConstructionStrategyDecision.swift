//
//  GenerationEngine3ConstructionStrategyDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Construction Strategy decision record.
//
//  Construction decision about how the Artwork Representation should be
//  executed. Does not construct primary/secondary regions, refine geometry,
//  evaluate paintability, assemble the Region Model, or perform generation.
//

import Foundation

/// Construction Strategy kinds produced by Construction Strategy.
///
/// Kind identity for Construction Strategy Decisions only. Decisions remain
/// explainable judgements grounded in the Artwork Representation — not
/// primary region construction, secondary region construction, or geometry.
nonisolated enum GenerationEngine3ConstructionStrategyKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Construction sequencing across Artwork Representation groups.
    case constructionSequencing

    /// Construction priorities among representation-grounded construction commitments.
    case constructionPriority

    /// Construction order derived from deterministic representation-group order.
    case constructionOrder

    /// Region Model readiness signalling for downstream Geometry Refinement.
    case regionModelReadiness

    /// Region Construction Confidence markers for construction certainty.
    case constructionConfidence
}

/// One immutable Construction Strategy Decision item.
///
/// Wraps a Region Model Framework Region Construction Decision produced by
/// Construction Strategy. Answers only how the Artwork Representation should
/// be executed — not how primary/secondary regions or geometry should be built.
nonisolated struct GenerationEngine3ConstructionStrategyDecision: Sendable, Hashable, Codable {
    /// Domain that owns Construction Strategy.
    static let owningDomain: GenerationEngine3Domain = .regionConstruction

    /// Construction Strategy kind represented by this record.
    let kind: GenerationEngine3ConstructionStrategyKind

    /// Underlying Region Model Framework Region Construction Decision.
    let decision: GenerationEngine3RegionConstructionDecision

    /// Creates a Construction Strategy Decision over a Region Construction Decision record.
    ///
    /// Fail-closed when the Region Construction Decision category does not match
    /// the strategy kind, or when Artwork Representation lineage is absent.
    init(
        kind: GenerationEngine3ConstructionStrategyKind,
        decision: GenerationEngine3RegionConstructionDecision
    ) throws {
        let expectedCategory = Self.category(for: kind)
        guard decision.category == expectedCategory else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Construction Strategy Decision kind \(kind.rawValue) requires Region Construction Decision category \(expectedCategory.rawValue); found \(decision.category.rawValue)."
            )
        }

        guard decision.sourceAuthoringDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Construction Strategy Decision requires Artwork Representation lineage via sourceAuthoringDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
    }

    /// Region Construction Decision category owned by the given strategy kind.
    static func category(
        for kind: GenerationEngine3ConstructionStrategyKind
    ) -> GenerationEngine3RegionConstructionDecisionCategory {
        switch kind {
        case .constructionSequencing, .constructionPriority, .constructionOrder:
            return .constructionPriority
        case .regionModelReadiness, .constructionConfidence:
            return .confidence
        }
    }

    var identifier: GenerationEngine3RegionConstructionDecisionIdentifier { decision.identifier }
    var category: GenerationEngine3RegionConstructionDecisionCategory { decision.category }
    var confidence: GenerationEngine3RegionConstructionConfidence { decision.confidence }
    var context: GenerationEngine3RegionConstructionDecisionContext { decision.context }
    var ordinal: UInt64 { decision.ordinal }
    var descriptor: String { decision.descriptor }
    var sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier? {
        decision.sourceAuthoringDecisionIdentifier
    }
}
