//
//  GenerationEngine3StructuralEvidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Evidence record.
//
//  Descriptive structural Visual Evidence only. Does not infer artistic
//  importance, identify subjects, recommend simplification, create Artistic
//  Findings, or author regions.
//

import Foundation

/// Structural evidence kinds produced by Structural Evidence Analysis.
///
/// Kind identity for structural Visual Evidence only. All kinds are stored
/// under the Visual Evidence Model category `.structural`. They are not
/// Colour Evidence, Spatial Evidence, Artistic Findings, or authored geometry.
nonisolated enum GenerationEngine3StructuralEvidenceKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Observed structural continuity cues supported by structural observations.
    case continuity

    /// Observed structural boundary cues supported by structural observations.
    case boundary

    /// Observed structural organisation of major forms / masses.
    case organisation

    /// Observed connected structural relationships among parts.
    case connectedRelationship

    /// Observed structural consistency across structural observations.
    case consistency

    /// Observed structural hierarchy cues (descriptive nesting / containment only).
    case hierarchy
}

/// One immutable structural Visual Evidence item.
///
/// Wraps a Visual Evidence Framework record that must be category `.structural`.
/// Answers only what structural evidence is supported by observed facts — not
/// importance, subjects, simplification, or artistic meaning.
nonisolated struct GenerationEngine3StructuralEvidence: Sendable, Hashable, Codable {
    /// Domain that owns structural evidence analysis.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Structural evidence kind represented by this record.
    let kind: GenerationEngine3StructuralEvidenceKind

    /// Underlying Visual Evidence Framework record (category `.structural`).
    let evidence: GenerationEngine3VisualEvidence

    /// Creates structural evidence over a Visual Evidence record.
    ///
    /// Fail-closed when the Visual Evidence record is not category `.structural`.
    init(
        kind: GenerationEngine3StructuralEvidenceKind,
        evidence: GenerationEngine3VisualEvidence
    ) throws {
        guard evidence.category == .structural else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Structural evidence requires Visual Evidence category structural; found \(evidence.category.rawValue)."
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
