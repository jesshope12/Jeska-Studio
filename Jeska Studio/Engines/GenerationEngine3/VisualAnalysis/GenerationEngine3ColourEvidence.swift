//
//  GenerationEngine3ColourEvidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Colour Evidence record.
//
//  Descriptive colour Visual Evidence only. Does not generate palettes,
//  reduce or merge colours, infer artistic importance, create Artistic
//  Findings, or author paint numbers.
//

import Foundation

/// Colour evidence kinds produced by Colour Evidence Analysis.
///
/// Kind identity for colour Visual Evidence only. All kinds are stored under
/// the Visual Evidence Model category `.colour`. They are not Palette Design,
/// Structural Evidence, Spatial Evidence, or Artistic Findings.
nonisolated enum GenerationEngine3ColourEvidenceKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Observed colour continuity cues supported by colour observations.
    case continuity

    /// Observed colour relationships among masses.
    case relationship

    /// Observed colour consistency across colour observations.
    case consistency

    /// Observed colour transition character.
    case transition

    /// Observed colour neighbourhood relationships.
    case neighbourhood

    /// Observed colour distribution organisation.
    case distribution
}

/// One immutable colour Visual Evidence item.
///
/// Wraps a Visual Evidence Framework record that must be category `.colour`.
/// Answers only what colour evidence is supported by observed facts — not
/// palette commitment, merge decisions, paint numbers, or artistic meaning.
nonisolated struct GenerationEngine3ColourEvidence: Sendable, Hashable, Codable {
    /// Domain that owns colour evidence analysis.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Colour evidence kind represented by this record.
    let kind: GenerationEngine3ColourEvidenceKind

    /// Underlying Visual Evidence Framework record (category `.colour`).
    let evidence: GenerationEngine3VisualEvidence

    /// Creates colour evidence over a Visual Evidence record.
    ///
    /// Fail-closed when the Visual Evidence record is not category `.colour`.
    init(
        kind: GenerationEngine3ColourEvidenceKind,
        evidence: GenerationEngine3VisualEvidence
    ) throws {
        guard evidence.category == .colour else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour evidence requires Visual Evidence category colour; found \(evidence.category.rawValue)."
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
