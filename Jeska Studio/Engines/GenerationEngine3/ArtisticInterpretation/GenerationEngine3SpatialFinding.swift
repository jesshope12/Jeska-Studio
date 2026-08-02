//
//  GenerationEngine3SpatialFinding.swift
//  Jeska Studio
//
//  Generation Engine 3 — Spatial Artistic Finding record.
//
//  Interpretive spatial Artistic Finding only. Does not create Artistic
//  Intent, Artwork Plans, regions, geometry changes, or generation behaviour.
//

import Foundation

/// Spatial finding kinds produced by Spatial Interpretation.
///
/// Kind identity for spatial Artistic Findings only. Findings remain
/// explainable judgements grounded in Spatial Visual Evidence — not region
/// construction, geometry mutation, or simplification algorithms.
nonisolated enum GenerationEngine3SpatialFindingKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Artistic judgement of spatial importance among evidenced arrangements.
    case spatialImportance

    /// Spatial hierarchy among evidenced spatial organisation.
    case spatialHierarchy

    /// Spatial balance significance grounded in spatial evidence.
    case spatialBalance

    /// Spatial relationships among evidenced parts.
    case spatialRelationships

    /// Compositional coherence of the evidenced spatial arrangement.
    case compositionalCoherence

    /// Spatial continuity significance grounded in spatial evidence.
    case spatialContinuity

    /// Spatial organisation significance grounded in spatial evidence.
    case spatialOrganisation

    /// Spatial emphasis / de-emphasis posture grounded in spatial evidence.
    case spatialEmphasis
}

/// One immutable spatial Artistic Finding item.
///
/// Wraps an Artistic Findings Framework record produced by Spatial
/// Interpretation. Answers only what artistic significance is supported by
/// Spatial Visual Evidence — not how regions or geometry should be built.
nonisolated struct GenerationEngine3SpatialFinding: Sendable, Hashable, Codable {
    /// Domain that owns Spatial Interpretation.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Spatial finding kind represented by this record.
    let kind: GenerationEngine3SpatialFindingKind

    /// Underlying Artistic Findings Framework record.
    let finding: GenerationEngine3ArtisticFinding

    /// Creates a spatial finding over an Artistic Finding record.
    ///
    /// Fail-closed when the Artistic Finding category does not match the
    /// spatial finding kind, or when Visual Evidence lineage is absent.
    init(
        kind: GenerationEngine3SpatialFindingKind,
        finding: GenerationEngine3ArtisticFinding
    ) throws {
        let expectedCategory = Self.artisticFindingCategory(for: kind)
        guard finding.category == expectedCategory else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Spatial finding kind \(kind.rawValue) requires Artistic Finding category \(expectedCategory.rawValue); found \(finding.category.rawValue)."
            )
        }

        guard finding.sourceEvidenceIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Spatial finding requires Visual Evidence lineage via sourceEvidenceIdentifier."
            )
        }

        self.kind = kind
        self.finding = finding
    }

    /// Artistic Findings Framework category owned by a spatial finding kind.
    static func artisticFindingCategory(
        for kind: GenerationEngine3SpatialFindingKind
    ) -> GenerationEngine3ArtisticFindingCategory {
        switch kind {
        case .spatialImportance, .spatialHierarchy, .spatialBalance, .spatialRelationships, .spatialOrganisation:
            return .significance
        case .spatialEmphasis:
            return .emphasis
        case .spatialContinuity:
            return .preservation
        case .compositionalCoherence:
            return .confidence
        }
    }

    var identifier: GenerationEngine3ArtisticFindingIdentifier { finding.identifier }
    var category: GenerationEngine3ArtisticFindingCategory { finding.category }
    var confidence: GenerationEngine3ArtisticFindingConfidence { finding.confidence }
    var context: GenerationEngine3ArtisticFindingContext { finding.context }
    var ordinal: UInt64 { finding.ordinal }
    var descriptor: String { finding.descriptor }
    var sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier? {
        finding.sourceEvidenceIdentifier
    }
}
