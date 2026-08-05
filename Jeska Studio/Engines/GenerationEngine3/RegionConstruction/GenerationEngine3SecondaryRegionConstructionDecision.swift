//
//  GenerationEngine3SecondaryRegionConstructionDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Region Construction decision record.
//
//  Construction decision about how supporting regions should be constructed
//  around the primary region structure. Does not assemble the Region Model,
//  refine geometry, evaluate paintability, or perform generation behaviour.
//

import Foundation

/// Secondary Region Construction kinds produced by Secondary Region Construction.
///
/// Kind identity for Secondary Region Construction Decisions only. Decisions
/// remain explainable judgements grounded in Primary Region Construction,
/// Construction Strategy, and the Artwork Representation — not Region Model
/// Assembly or geometry.
nonisolated enum GenerationEngine3SecondaryRegionConstructionKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Supporting region creation grounded in representation detail posture.
    case secondaryRegionCreation

    /// Supporting region ordering derived from Construction Strategy sequencing / order.
    case secondaryRegionOrdering

    /// Supporting region priorities derived from Construction Strategy priorities.
    case secondaryRegionPriority

    /// Supporting region readiness signalling.
    case secondaryRegionReadiness

    /// Supporting construction confidence markers.
    case secondaryConstructionConfidence
}

/// One immutable Secondary Region Construction Decision item.
///
/// Wraps a Region Model Framework Region Construction Decision produced by
/// Secondary Region Construction. Answers only how supporting regions should
/// be constructed — not how the Region Model should be assembled or geometry refined.
nonisolated struct GenerationEngine3SecondaryRegionConstructionDecision: Sendable, Hashable, Codable {
    /// Domain that owns Secondary Region Construction.
    static let owningDomain: GenerationEngine3Domain = .regionConstruction

    /// Secondary Region Construction kind represented by this record.
    let kind: GenerationEngine3SecondaryRegionConstructionKind

    /// Underlying Region Model Framework Region Construction Decision.
    let decision: GenerationEngine3RegionConstructionDecision

    /// Construction Strategy Decision identity this secondary decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier

    /// Primary Region Construction Decision identity this secondary decision builds upon.
    let sourcePrimaryDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier

    /// Creates a Secondary Region Construction Decision over a Region Construction Decision record.
    ///
    /// Fail-closed when the Region Construction Decision category does not match
    /// the secondary kind, or when Artwork Representation lineage is absent.
    init(
        kind: GenerationEngine3SecondaryRegionConstructionKind,
        decision: GenerationEngine3RegionConstructionDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier,
        sourcePrimaryDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Secondary Region Construction Decision kind \(kind.rawValue) does not allow Region Construction Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourceAuthoringDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Secondary Region Construction Decision requires Artwork Representation lineage via sourceAuthoringDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourcePrimaryDecisionIdentifier = sourcePrimaryDecisionIdentifier
    }

    /// Whether `category` is lawful for the given secondary region construction kind.
    static func allows(
        _ category: GenerationEngine3RegionConstructionDecisionCategory,
        for kind: GenerationEngine3SecondaryRegionConstructionKind
    ) -> Bool {
        switch kind {
        case .secondaryRegionCreation:
            return category == .regionIdentity
        case .secondaryRegionOrdering, .secondaryRegionPriority:
            return category == .constructionPriority
        case .secondaryRegionReadiness, .secondaryConstructionConfidence:
            return category == .confidence
        }
    }

    /// Region Construction Decision category for a secondary kind grounded in an authoring category.
    static func category(
        for kind: GenerationEngine3SecondaryRegionConstructionKind,
        authoringCategory: GenerationEngine3AuthoringDecisionCategory
    ) throws -> GenerationEngine3RegionConstructionDecisionCategory {
        switch kind {
        case .secondaryRegionCreation:
            guard Self.isSecondaryAuthoringCategory(authoringCategory) else {
                throw GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .contractUnmet,
                    detail: "Secondary region creation requires detail or regionDensity Authoring Decision category; found \(authoringCategory.rawValue)."
                )
            }
            return .regionIdentity
        case .secondaryRegionOrdering, .secondaryRegionPriority:
            return .constructionPriority
        case .secondaryRegionReadiness, .secondaryConstructionConfidence:
            return .confidence
        }
    }

    /// Whether an Authoring Decision category supports secondary region construction
    /// (detail / region-density supporting posture).
    static func isSecondaryAuthoringCategory(
        _ category: GenerationEngine3AuthoringDecisionCategory
    ) -> Bool {
        category == .detail || category == .regionDensity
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
