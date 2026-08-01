//
//  GenerationEngine3CrossDomainEvidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Cross-domain Evidence record.
//
//  Descriptive cross-domain Visual Evidence only. Does not identify subjects,
//  infer artistic importance, recommend simplification, create Artistic
//  Findings, or author regions.
//

import Foundation

/// Cross-domain evidence kinds produced by Cross-domain Evidence Analysis.
///
/// Kind identity for correlations among existing Visual Evidence domains.
/// All kinds are stored under the Visual Evidence Model category `.integrity`.
/// They are not Structural, Colour, or Spatial domain analysis, and not
/// Artistic Findings.
nonisolated enum GenerationEngine3CrossDomainEvidenceKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Agreement supported across multiple evidence domains.
    case domainAgreement

    /// Reinforcing evidence across domains.
    case reinforcingEvidence

    /// Complementary evidence across domains.
    case complementaryEvidence

    /// Consistency of confidence / support across domains.
    case evidenceConsistency

    /// Correlation among evidence domains.
    case evidenceCorrelation

    /// Cross-domain support for the shared evidence body.
    case crossDomainSupport

    /// Confidence reinforcement across contributing domains.
    case confidenceReinforcement
}

/// One immutable cross-domain Visual Evidence item.
///
/// Wraps a Visual Evidence Framework record that must be category `.integrity`.
/// Answers only what evidence is consistently supported across domains — not
/// subjects, importance, preservation, or regions.
nonisolated struct GenerationEngine3CrossDomainEvidence: Sendable, Hashable, Codable {
    /// Domain that owns cross-domain evidence analysis.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Cross-domain evidence kind represented by this record.
    let kind: GenerationEngine3CrossDomainEvidenceKind

    /// Underlying Visual Evidence Framework record (category `.integrity`).
    let evidence: GenerationEngine3VisualEvidence

    /// Source Visual Evidence identifiers this correlation was derived from.
    ///
    /// Preserves source-evidence lineage in deterministic identifier order.
    let sourceEvidenceIdentifiers: [GenerationEngine3VisualEvidenceIdentifier]

    /// Creates cross-domain evidence over a Visual Evidence record.
    ///
    /// Fail-closed when the Visual Evidence record is not category `.integrity`.
    init(
        kind: GenerationEngine3CrossDomainEvidenceKind,
        evidence: GenerationEngine3VisualEvidence,
        sourceEvidenceIdentifiers: [GenerationEngine3VisualEvidenceIdentifier]
    ) throws {
        guard evidence.category == .integrity else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Cross-domain evidence requires Visual Evidence category integrity; found \(evidence.category.rawValue)."
            )
        }

        self.kind = kind
        self.evidence = evidence
        self.sourceEvidenceIdentifiers = sourceEvidenceIdentifiers.sorted()
    }

    var identifier: GenerationEngine3VisualEvidenceIdentifier { evidence.identifier }
    var confidence: GenerationEngine3VisualEvidenceConfidence { evidence.confidence }
    var context: GenerationEngine3VisualEvidenceContext { evidence.context }
    var ordinal: UInt64 { evidence.ordinal }
    var descriptor: String { evidence.descriptor }
}
