//
//  GenerationEngine3StructuralInterpretation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Interpretation record.
//
//  Durable result of transforming Structural Visual Evidence into Structural
//  Artistic Findings. Does not create Artistic Intent, Artwork Plans, or
//  perform generation behaviour.
//

import Foundation

/// Durable record of successful Structural Interpretation for one interpretation pass.
///
/// Answers only what artistic significance is supported by structural evidence.
/// Preserves Visual Evidence lineage through Artistic Finding source-evidence
/// identifiers and interpretation-pass context.
nonisolated struct GenerationEngine3StructuralInterpretation: Sendable, Hashable, Codable {
    /// Domain that owns Structural Interpretation.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Admitted Source Identity described by the interpreted findings.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Visual Evidence pass whose structural evidence was interpreted.
    let evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity

    /// Interpretation pass that owns the produced Artistic Findings body.
    let interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this interpretation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Structural Artistic Findings produced in deterministic order.
    let structuralFindings: [GenerationEngine3StructuralFinding]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        structuralFindings: [GenerationEngine3StructuralFinding]
    ) {
        self.sourceIdentity = sourceIdentity
        self.evidencePassIdentity = evidencePassIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.structuralFindings = structuralFindings
    }

    /// Underlying Artistic Findings Framework records in deterministic order.
    var findings: [GenerationEngine3ArtisticFinding] {
        structuralFindings.map(\.finding)
    }

    /// Number of structural findings produced.
    var count: Int { structuralFindings.count }

    /// Whether no structural findings were produced.
    var isEmpty: Bool { structuralFindings.isEmpty }

    /// Structural finding kinds present, in production order.
    var kinds: [GenerationEngine3StructuralFindingKind] {
        structuralFindings.map(\.kind)
    }
}
