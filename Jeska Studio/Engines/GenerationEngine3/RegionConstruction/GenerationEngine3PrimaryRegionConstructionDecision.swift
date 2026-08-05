//
//  GenerationEngine3PrimaryRegionConstructionDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Region Construction decision record.
//
//  Construction decision about how primary paintable regions should be
//  constructed. Does not construct secondary regions, assemble the Region
//  Model, refine geometry, evaluate paintability, or perform generation.
//

import Foundation

/// Primary Region Construction kinds produced by Primary Region Construction.
///
/// Kind identity for Primary Region Construction Decisions only. Decisions
/// remain explainable judgements grounded in Construction Strategy and the
/// Artwork Representation — not secondary region construction or geometry.
nonisolated enum GenerationEngine3PrimaryRegionConstructionKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Primary region creation grounded in representation structural posture.
    case primaryRegionCreation

    /// Primary region ordering derived from Construction Strategy sequencing / order.
    case primaryRegionOrdering

    /// Primary region priorities derived from Construction Strategy priorities.
    case primaryRegionPriority

    /// Primary region readiness signalling.
    case primaryRegionReadiness

    /// Primary construction confidence markers.
    case primaryConstructionConfidence
}

/// One immutable Primary Region Construction Decision item.
///
/// Wraps a Region Model Framework Region Construction Decision produced by
/// Primary Region Construction. Answers only how primary paintable regions
/// should be constructed — not how secondary regions or geometry should be built.
nonisolated struct GenerationEngine3PrimaryRegionConstructionDecision: Sendable, Hashable, Codable {
    /// Domain that owns Primary Region Construction.
    static let owningDomain: GenerationEngine3Domain = .regionConstruction

    /// Primary Region Construction kind represented by this record.
    let kind: GenerationEngine3PrimaryRegionConstructionKind

    /// Underlying Region Model Framework Region Construction Decision.
    let decision: GenerationEngine3RegionConstructionDecision

    /// Construction Strategy Decision identity this primary decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier

    /// Creates a Primary Region Construction Decision over a Region Construction Decision record.
    ///
    /// Fail-closed when the Region Construction Decision category does not match
    /// the primary kind, or when Artwork Representation lineage is absent.
    init(
        kind: GenerationEngine3PrimaryRegionConstructionKind,
        decision: GenerationEngine3RegionConstructionDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Primary Region Construction Decision kind \(kind.rawValue) does not allow Region Construction Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourceAuthoringDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Primary Region Construction Decision requires Artwork Representation lineage via sourceAuthoringDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }

    /// Whether `category` is lawful for the given primary region construction kind.
    static func allows(
        _ category: GenerationEngine3RegionConstructionDecisionCategory,
        for kind: GenerationEngine3PrimaryRegionConstructionKind
    ) -> Bool {
        switch kind {
        case .primaryRegionCreation:
            return category == .regionIdentity
        case .primaryRegionOrdering, .primaryRegionPriority:
            return category == .constructionPriority
        case .primaryRegionReadiness, .primaryConstructionConfidence:
            return category == .confidence
        }
    }

    /// Region Construction Decision category for a primary kind grounded in an authoring category.
    static func category(
        for kind: GenerationEngine3PrimaryRegionConstructionKind,
        authoringCategory: GenerationEngine3AuthoringDecisionCategory
    ) throws -> GenerationEngine3RegionConstructionDecisionCategory {
        switch kind {
        case .primaryRegionCreation:
            guard Self.isPrimaryAuthoringCategory(authoringCategory) else {
                throw GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .contractUnmet,
                    detail: "Primary region creation requires preservation or simplification Authoring Decision category; found \(authoringCategory.rawValue)."
                )
            }
            return .regionIdentity
        case .primaryRegionOrdering, .primaryRegionPriority:
            return .constructionPriority
        case .primaryRegionReadiness, .primaryConstructionConfidence:
            return .confidence
        }
    }

    /// Whether an Authoring Decision category supports primary region construction
    /// (preservation / simplification structural posture).
    static func isPrimaryAuthoringCategory(
        _ category: GenerationEngine3AuthoringDecisionCategory
    ) -> Bool {
        category == .preservation || category == .simplification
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
