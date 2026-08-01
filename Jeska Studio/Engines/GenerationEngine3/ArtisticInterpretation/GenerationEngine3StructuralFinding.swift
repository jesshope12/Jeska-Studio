//
//  GenerationEngine3StructuralFinding.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Artistic Finding record.
//
//  Interpretive structural Artistic Finding only. Does not create Artistic
//  Intent, Artwork Plans, regions, or generation behaviour.
//

import Foundation

/// Structural finding kinds produced by Structural Interpretation.
///
/// Kind identity for structural Artistic Findings only. Findings remain
/// explainable judgements grounded in Structural Visual Evidence — not
/// region geometry, simplification execution, or Artwork Plan commitments.
nonisolated enum GenerationEngine3StructuralFindingKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Artistic judgement of structural importance among evidenced forms.
    case structuralImportance

    /// Preservation priority grounded in structural evidence.
    case preservationPriority

    /// Structural hierarchy among evidenced forms.
    case structuralHierarchy

    /// Dominant structural forms carrying artistic identity.
    case dominantStructuralForm

    /// Supporting structural forms subordinate to dominant organisation.
    case supportingStructuralForm

    /// Structural coherence of the evidenced organisation.
    case structuralCoherence
}

/// One immutable structural Artistic Finding item.
///
/// Wraps an Artistic Findings Framework record produced by Structural
/// Interpretation. Answers only what artistic significance is supported by
/// Structural Visual Evidence — not how regions should be created.
nonisolated struct GenerationEngine3StructuralFinding: Sendable, Hashable, Codable {
    /// Domain that owns Structural Interpretation.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Structural finding kind represented by this record.
    let kind: GenerationEngine3StructuralFindingKind

    /// Underlying Artistic Findings Framework record.
    let finding: GenerationEngine3ArtisticFinding

    /// Creates a structural finding over an Artistic Finding record.
    ///
    /// Fail-closed when the Artistic Finding category does not match the
    /// structural finding kind, or when Visual Evidence lineage is absent.
    init(
        kind: GenerationEngine3StructuralFindingKind,
        finding: GenerationEngine3ArtisticFinding
    ) throws {
        let expectedCategory = Self.artisticFindingCategory(for: kind)
        guard finding.category == expectedCategory else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Structural finding kind \(kind.rawValue) requires Artistic Finding category \(expectedCategory.rawValue); found \(finding.category.rawValue)."
            )
        }

        guard finding.sourceEvidenceIdentifier != nil else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Structural finding requires Visual Evidence lineage via sourceEvidenceIdentifier."
            )
        }

        self.kind = kind
        self.finding = finding
    }

    /// Artistic Findings Framework category owned by a structural finding kind.
    static func artisticFindingCategory(
        for kind: GenerationEngine3StructuralFindingKind
    ) -> GenerationEngine3ArtisticFindingCategory {
        switch kind {
        case .structuralImportance, .structuralHierarchy:
            return .structuralImportance
        case .preservationPriority:
            return .preservation
        case .dominantStructuralForm, .supportingStructuralForm:
            return .significance
        case .structuralCoherence:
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
