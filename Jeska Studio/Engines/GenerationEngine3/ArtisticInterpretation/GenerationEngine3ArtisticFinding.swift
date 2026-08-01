//
//  GenerationEngine3ArtisticFinding.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artistic Findings Framework finding record.
//
//  Immutable representation of one deterministic Artistic Finding.
//  Does not perform interpretation, produce Artistic Intent, or author artwork.
//

import Foundation

/// One immutable Artistic Finding record.
///
/// Represents how findings are stored: identity, category, confidence, lineage
/// context, deterministic ordinal, opaque descriptor, and optional Visual
/// Evidence lineage. This type does not interpret evidence or create plans.
nonisolated struct GenerationEngine3ArtisticFinding: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns Artistic Findings.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Stable identity of this finding within its interpretation pass.
    let identifier: GenerationEngine3ArtisticFindingIdentifier

    /// Artistic Finding category for this record.
    let category: GenerationEngine3ArtisticFindingCategory

    /// Explicit interpretive certainty for this record.
    let confidence: GenerationEngine3ArtisticFindingConfidence

    /// Lineage context shared with the owning interpretation pass.
    let context: GenerationEngine3ArtisticFindingContext

    /// Monotonic ordinal within the interpretation pass for deterministic ordering.
    let ordinal: UInt64

    /// Opaque descriptive token for this finding record.
    ///
    /// Stable caller-supplied material only. Not Visual Evidence content, not
    /// an interpretation algorithm output schema, and not an Artwork Plan.
    let descriptor: String

    /// Optional Visual Evidence identifier this finding was derived from.
    ///
    /// Preserves fine-grained evidence lineage when supplied. Absence is
    /// lawful when a finding is pass-scoped rather than evidence-item-scoped.
    let sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier?

    /// Creates an immutable Artistic Finding record.
    init(
        identifier: GenerationEngine3ArtisticFindingIdentifier,
        category: GenerationEngine3ArtisticFindingCategory,
        confidence: GenerationEngine3ArtisticFindingConfidence,
        context: GenerationEngine3ArtisticFindingContext,
        ordinal: UInt64,
        descriptor: String,
        sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier? = nil
    ) {
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.context = context
        self.ordinal = ordinal
        self.descriptor = descriptor
        self.sourceEvidenceIdentifier = sourceEvidenceIdentifier
    }

    /// Deterministic total order: ordinal ascending, then identifier ascending.
    static func < (
        lhs: GenerationEngine3ArtisticFinding,
        rhs: GenerationEngine3ArtisticFinding
    ) -> Bool {
        if lhs.ordinal != rhs.ordinal {
            return lhs.ordinal < rhs.ordinal
        }
        return lhs.identifier < rhs.identifier
    }
}
