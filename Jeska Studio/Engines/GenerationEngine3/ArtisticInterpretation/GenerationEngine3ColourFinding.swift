//
//  GenerationEngine3ColourFinding.swift
//  Jeska Studio
//
//  Generation Engine 3 — Colour Artistic Finding record.
//
//  Interpretive colour Artistic Finding only. Does not create Artistic
//  Intent, Artwork Plans, palettes, paint numbers, or generation behaviour.
//

import Foundation

/// Colour finding kinds produced by Colour Interpretation.
///
/// Kind identity for colour Artistic Findings only. Findings remain
/// explainable judgements grounded in Colour Visual Evidence — not palette
/// commitments, merge decisions, or paint-number assignments.
nonisolated enum GenerationEngine3ColourFindingKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Artistic judgement of colour importance among evidenced colour masses.
    case colourImportance

    /// Colour harmony significance grounded in colour evidence.
    case colourHarmony

    /// Colour contrast significance grounded in colour evidence.
    case colourContrastSignificance

    /// Colour continuity significance grounded in colour evidence.
    case colourContinuitySignificance

    /// Colour hierarchy among evidenced colour organisation.
    case colourHierarchy

    /// Colour relationships among evidenced colour masses.
    case colourRelationships

    /// Colour coherence of the evidenced colour organisation.
    case colourCoherence
}

/// One immutable colour Artistic Finding item.
///
/// Wraps an Artistic Findings Framework record produced by Colour
/// Interpretation. Answers only what artistic significance is supported by
/// Colour Visual Evidence — not what palette or paint numbers should result.
nonisolated struct GenerationEngine3ColourFinding: Sendable, Hashable, Codable {
    /// Domain that owns Colour Interpretation.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Colour finding kind represented by this record.
    let kind: GenerationEngine3ColourFindingKind

    /// Underlying Artistic Findings Framework record.
    let finding: GenerationEngine3ArtisticFinding

    /// Creates a colour finding over an Artistic Finding record.
    ///
    /// Fail-closed when the Artistic Finding category does not match the
    /// colour finding kind, or when Visual Evidence lineage is absent.
    init(
        kind: GenerationEngine3ColourFindingKind,
        finding: GenerationEngine3ArtisticFinding
    ) throws {
        let expectedCategory = Self.artisticFindingCategory(for: kind)
        guard finding.category == expectedCategory else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Colour finding kind \(kind.rawValue) requires Artistic Finding category \(expectedCategory.rawValue); found \(finding.category.rawValue)."
            )
        }

        guard finding.sourceEvidenceIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Colour finding requires Visual Evidence lineage via sourceEvidenceIdentifier."
            )
        }

        self.kind = kind
        self.finding = finding
    }

    /// Artistic Findings Framework category owned by a colour finding kind.
    static func artisticFindingCategory(
        for kind: GenerationEngine3ColourFindingKind
    ) -> GenerationEngine3ArtisticFindingCategory {
        switch kind {
        case .colourImportance, .colourHarmony, .colourHierarchy, .colourRelationships:
            return .significance
        case .colourContrastSignificance:
            return .emphasis
        case .colourContinuitySignificance:
            return .preservation
        case .colourCoherence:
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
