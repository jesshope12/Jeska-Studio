//
//  GenerationEngine3SpatialEvidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Spatial Evidence record.
//
//  Descriptive spatial Visual Evidence only. Does not identify focal points,
//  infer importance, recommend composition changes, create Artistic Findings,
//  or author regions.
//

import Foundation

/// Spatial evidence kinds produced by Spatial Evidence Analysis.
///
/// Kind identity for spatial Visual Evidence only. All kinds are stored under
/// the Visual Evidence Model category `.spatial`. They are not Structural
/// Evidence, Colour Evidence, Artistic Findings, or authored geometry.
nonisolated enum GenerationEngine3SpatialEvidenceKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Observed relative positioning among parts.
    case relativePositioning

    /// Observed spatial relationships among parts.
    case spatialRelationship

    /// Observed orientation cues.
    case orientation

    /// Observed alignment cues.
    case alignment

    /// Observed spatial distribution organisation.
    case distribution

    /// Observed spatial density cues.
    case density

    /// Observed spatial neighbourhood relationships.
    case neighbourhood

    /// Observed spatial continuity cues.
    case continuity

    /// Observed spatial organisation cues.
    case spatialOrganisation
}

/// One immutable spatial Visual Evidence item.
///
/// Wraps a Visual Evidence Framework record that must be category `.spatial`.
/// Answers only what spatial evidence is supported by observed facts — not
/// focal points, compositional importance, or artistic meaning.
nonisolated struct GenerationEngine3SpatialEvidence: Sendable, Hashable, Codable {
    /// Domain that owns spatial evidence analysis.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Spatial evidence kind represented by this record.
    let kind: GenerationEngine3SpatialEvidenceKind

    /// Underlying Visual Evidence Framework record (category `.spatial`).
    let evidence: GenerationEngine3VisualEvidence

    /// Creates spatial evidence over a Visual Evidence record.
    ///
    /// Fail-closed when the Visual Evidence record is not category `.spatial`.
    init(
        kind: GenerationEngine3SpatialEvidenceKind,
        evidence: GenerationEngine3VisualEvidence
    ) throws {
        guard evidence.category == .spatial else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Spatial evidence requires Visual Evidence category spatial; found \(evidence.category.rawValue)."
            )
        }

        self.kind = kind
        self.evidence = evidence
    }

    var identifier: GenerationEngine3VisualEvidenceIdentifier { evidence.identifier }
    var confidence: GenerationEngine3VisualEvidenceConfidence { evidence.confidence }
    var context: GenerationEngine3VisualEvidenceContext { evidence.context }
    var ordinal: UInt64 { evidence.ordinal }
    var descriptor: String { evidence.descriptor }
    var sourceObservationIdentifier: GenerationEngine3ObservationIdentifier? {
        evidence.sourceObservationIdentifier
    }
}
