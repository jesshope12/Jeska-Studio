//
//  GenerationEngine3VisualEvidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Visual Evidence Framework evidence record.
//
//  Immutable representation of one deterministic Visual Evidence item.
//  Does not perform analysis, create Artistic Findings, or author artwork.
//

import Foundation

/// One immutable Visual Evidence record.
///
/// Represents how evidence is stored: identity, category, confidence, lineage
/// context, deterministic ordinal, opaque descriptor, and optional observation
/// lineage. This type does not analyse sources or interpret artistic meaning.
nonisolated struct GenerationEngine3VisualEvidence: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns Visual Evidence structuring.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Stable identity of this evidence record within its evidence pass.
    let identifier: GenerationEngine3VisualEvidenceIdentifier

    /// Visual Evidence Model category for this record.
    let category: GenerationEngine3VisualEvidenceCategory

    /// Explicit evidential certainty for this record.
    let confidence: GenerationEngine3VisualEvidenceConfidence

    /// Lineage context shared with the owning evidence pass.
    let context: GenerationEngine3VisualEvidenceContext

    /// Monotonic ordinal within the evidence pass for deterministic ordering.
    let ordinal: UInt64

    /// Opaque descriptive token for this evidence record.
    ///
    /// Stable caller-supplied material only. Not pixel data, not an analysis
    /// algorithm output schema, and not an artistic conclusion.
    let descriptor: String

    /// Optional Observation Framework identifier this evidence was structured from.
    ///
    /// Preserves fine-grained observation lineage when supplied. Absence is
    /// lawful when evidence is pass-scoped rather than observation-scoped.
    let sourceObservationIdentifier: GenerationEngine3ObservationIdentifier?

    /// Creates an immutable Visual Evidence record.
    init(
        identifier: GenerationEngine3VisualEvidenceIdentifier,
        category: GenerationEngine3VisualEvidenceCategory,
        confidence: GenerationEngine3VisualEvidenceConfidence,
        context: GenerationEngine3VisualEvidenceContext,
        ordinal: UInt64,
        descriptor: String,
        sourceObservationIdentifier: GenerationEngine3ObservationIdentifier? = nil
    ) {
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.context = context
        self.ordinal = ordinal
        self.descriptor = descriptor
        self.sourceObservationIdentifier = sourceObservationIdentifier
    }

    /// Deterministic total order: ordinal ascending, then identifier ascending.
    static func < (
        lhs: GenerationEngine3VisualEvidence,
        rhs: GenerationEngine3VisualEvidence
    ) -> Bool {
        if lhs.ordinal != rhs.ordinal {
            return lhs.ordinal < rhs.ordinal
        }
        return lhs.identifier < rhs.identifier
    }
}
