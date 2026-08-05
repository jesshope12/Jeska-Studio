//
//  GenerationEngine3PrimaryGeometryRefinementDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Geometry Refinement decision record.
//
//  Refinement decision about how primary region geometry should be refined.
//  Does not perform secondary refinement, assemble Refined Geometry, evaluate
//  paintability, or perform generation.
//

import Foundation

/// Primary Geometry Refinement kinds produced by Primary Geometry Refinement.
///
/// Kind identity for Primary Geometry Refinement Decisions only. Decisions
/// remain explainable judgements grounded in Geometry Refinement Strategy and
/// the Region Model — not secondary refinement or paintability.
nonisolated enum GenerationEngine3PrimaryGeometryRefinementKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Primary geometry form refinement grounded in Region Model region identity.
    case primaryGeometryForm

    /// Primary geometry ordering derived from Geometry Refinement Strategy sequencing / order.
    case primaryGeometryOrdering

    /// Primary geometry priorities derived from Geometry Refinement Strategy priorities.
    case primaryGeometryPriority

    /// Primary geometry readiness signalling.
    case primaryGeometryReadiness

    /// Primary refinement confidence markers.
    case primaryRefinementConfidence
}

/// One immutable Primary Geometry Refinement Decision item.
///
/// Wraps a Geometry Refinement Representation Framework Decision produced by
/// Primary Geometry Refinement. Answers only how primary region geometry should
/// be refined — not how secondary refinement or paintability should run.
nonisolated struct GenerationEngine3PrimaryGeometryRefinementDecision: Sendable, Hashable, Codable {
    /// Domain that owns Primary Geometry Refinement.
    static let owningDomain: GenerationEngine3Domain = .geometryRefinement

    /// Primary Geometry Refinement kind represented by this record.
    let kind: GenerationEngine3PrimaryGeometryRefinementKind

    /// Underlying Geometry Refinement Representation Framework Decision.
    let decision: GenerationEngine3GeometryRefinementDecision

    /// Geometry Refinement Strategy Decision identity this primary decision realises.
    let sourceStrategyDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier

    /// Creates a Primary Geometry Refinement Decision over a framework Decision record.
    ///
    /// Fail-closed when the Geometry Refinement Decision category does not match
    /// the primary kind, or when Region Model lineage is absent.
    init(
        kind: GenerationEngine3PrimaryGeometryRefinementKind,
        decision: GenerationEngine3GeometryRefinementDecision,
        sourceStrategyDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier
    ) throws {
        guard Self.allows(decision.category, for: kind) else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Primary Geometry Refinement Decision kind \(kind.rawValue) does not allow Geometry Refinement Decision category \(decision.category.rawValue)."
            )
        }

        guard decision.sourceRegionConstructionDecisionIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Primary Geometry Refinement Decision requires Region Model lineage via sourceRegionConstructionDecisionIdentifier."
            )
        }

        self.kind = kind
        self.decision = decision
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }

    /// Whether `category` is lawful for the given primary geometry refinement kind.
    static func allows(
        _ category: GenerationEngine3GeometryRefinementDecisionCategory,
        for kind: GenerationEngine3PrimaryGeometryRefinementKind
    ) -> Bool {
        switch kind {
        case .primaryGeometryForm:
            return category == .geometryForm
        case .primaryGeometryOrdering, .primaryGeometryPriority:
            return category == .refinementPriority
        case .primaryGeometryReadiness, .primaryRefinementConfidence:
            return category == .confidence
        }
    }

    /// Geometry Refinement Decision category for a primary kind grounded in a construction category.
    static func category(
        for kind: GenerationEngine3PrimaryGeometryRefinementKind,
        constructionCategory: GenerationEngine3RegionConstructionDecisionCategory
    ) throws -> GenerationEngine3GeometryRefinementDecisionCategory {
        switch kind {
        case .primaryGeometryForm:
            guard Self.isPrimaryConstructionCategory(constructionCategory) else {
                throw GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Primary geometry form requires regionIdentity Region Construction Decision category; found \(constructionCategory.rawValue)."
                )
            }
            return .geometryForm
        case .primaryGeometryOrdering, .primaryGeometryPriority:
            return .refinementPriority
        case .primaryGeometryReadiness, .primaryRefinementConfidence:
            return .confidence
        }
    }

    /// Whether a Region Construction Decision category supports primary geometry refinement
    /// (region identity — the constructed paintable units whose form is refined first).
    static func isPrimaryConstructionCategory(
        _ category: GenerationEngine3RegionConstructionDecisionCategory
    ) -> Bool {
        category == .regionIdentity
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
