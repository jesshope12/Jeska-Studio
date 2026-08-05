//
//  GenerationEngine3SecondaryGeometryRefinementDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Geometry Refinement decision record.
//
//  Refinement decision about how complementary geometry should be refined
//  around the primary refined geometry. Does not assemble Refined Geometry,
//  evaluate paintability, or perform generation behaviour.
//

import Foundation

/// Secondary Geometry Refinement kinds produced by Secondary Geometry Refinement.
///
/// Kind identity for Secondary Geometry Refinement Decisions only. Decisions
/// remain explainable judgements grounded in Primary Geometry Refinement,
/// Geometry Refinement Strategy, and the Region Model — not Refined Geometry
/// Assembly or paintability.
nonisolated enum GenerationEngine3SecondaryGeometryRefinementKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Complementary boundary-quality refinement grounded in supporting Region Model structure.
    case secondaryBoundaryQuality

    /// Complementary geometry ordering derived from Geometry Refinement Strategy sequencing / order.
    case secondaryGeometryOrdering

    /// Complementary geometry priorities derived from Geometry Refinement Strategy priorities.
    case secondaryGeometryPriority

    /// Complementary geometry readiness signalling.
    case secondaryGeometryReadiness

    /// Complementary refinement confidence markers.
    case secondaryRefinementConfidence
}

/// One immutable Secondary Geometry Refinement Decision item.
///
/// Wraps a Geometry Refinement Representation Framework Decision produced by
/// Secondary Geometry Refinement. Answers only how complementary geometry should
/// be refined — not how Refined Geometry should be assembled or paintability evaluated.
nonisolated struct GenerationEngine3SecondaryGeometryRefinementDecision: Sendable, Hashable, Codable {
    /// Domain that owns Secondary Geometry Refinement.
    static let owningDomain: GenerationEngine3Domain = .geometryRefinement

    /// Secondary Geometry Refinement kind represented by this record.
    let kind: GenerationEngine3SecondaryGeometryRefinementKind

    /// Underlying Geometry Refinement Representation Framework Decision.
    let decision: GenerationEngine3GeometryRefinementDecision

    /// Geometry Refinement Strategy Decision identity this secondary decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier

    /// Primary Geometry Refinement Decision identity this secondary decision builds upon.
    let sourcePrimaryDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier

    /// Creates a Secondary Geometry Refinement Decision over a framework Decision record.
    ///
    /// Fail-closed when the Geometry Refinement Decision category does not match
    /// the secondary kind, or when Region Model lineage is absent.
    init(
        kind: GenerationEngine3SecondaryGeometryRefinementKind,
        decision: GenerationEngine3GeometryRefinementDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier,
        sourcePrimaryDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Secondary Geometry Refinement Decision kind \(kind.rawValue) does not allow Geometry Refinement Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourceRegionConstructionDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Secondary Geometry Refinement Decision requires Region Model lineage via sourceRegionConstructionDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourcePrimaryDecisionIdentifier = sourcePrimaryDecisionIdentifier
    }

    /// Whether `category` is lawful for the given secondary geometry refinement kind.
    static func allows(
        _ category: GenerationEngine3GeometryRefinementDecisionCategory,
        for kind: GenerationEngine3SecondaryGeometryRefinementKind
    ) -> Bool {
        switch kind {
        case .secondaryBoundaryQuality:
            return category == .boundaryQuality
        case .secondaryGeometryOrdering, .secondaryGeometryPriority:
            return category == .refinementPriority
        case .secondaryGeometryReadiness, .secondaryRefinementConfidence:
            return category == .confidence
        }
    }

    /// Geometry Refinement Decision category for a secondary kind grounded in a construction category.
    static func category(
        for kind: GenerationEngine3SecondaryGeometryRefinementKind,
        constructionCategory: GenerationEngine3RegionConstructionDecisionCategory
    ) throws -> GenerationEngine3GeometryRefinementDecisionCategory {
        switch kind {
        case .secondaryBoundaryQuality:
            guard Self.isSecondaryConstructionCategory(constructionCategory) else {
                throw GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Secondary boundary quality requires structuralRelationship or boundaryParticipation Region Construction Decision category; found \(constructionCategory.rawValue)."
                )
            }
            return .boundaryQuality
        case .secondaryGeometryOrdering, .secondaryGeometryPriority:
            return .refinementPriority
        case .secondaryGeometryReadiness, .secondaryRefinementConfidence:
            return .confidence
        }
    }

    /// Whether a Region Construction Decision category supports secondary geometry refinement
    /// (structural relationship / boundary participation — supporting posture around primary regions).
    static func isSecondaryConstructionCategory(
        _ category: GenerationEngine3RegionConstructionDecisionCategory
    ) -> Bool {
        category == .structuralRelationship || category == .boundaryParticipation
    }

    var identifier: GenerationEngine3GeometryRefinementDecisionIdentifier { decision.identifier }
    var category: GenerationEngine3GeometryRefinementDecisionCategory { decision.category }
    var confidence: GenerationEngine3GeometryRefinementConfidence { decision.confidence }
    var context: GenerationEngine3GeometryRefinementDecisionContext { decision.context }
    var ordinal: UInt64 { decision.ordinal }
    var descriptor: String { decision.descriptor }
    var sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier? {
        decision.sourceRegionConstructionDecisionIdentifier
    }
}
