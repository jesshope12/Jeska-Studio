//
//  GenerationEngine3StructuralEvidenceAnalysis.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Evidence Analysis record.
//
//  Durable result of transforming structural observations into Structural
//  Visual Evidence. Does not create Artistic Findings, author regions, or
//  perform generation behaviour.
//

import Foundation

/// Durable record of successful Structural Evidence Analysis for one evidence pass.
///
/// Answers only what structural evidence is supported by observed facts.
/// Preserves observation lineage through Visual Evidence source-observation
/// identifiers and evidence-pass context.
nonisolated struct GenerationEngine3StructuralEvidenceAnalysis: Sendable, Hashable, Codable {
    /// Domain that owns structural evidence analysis.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Admitted Source Identity described by the analysed evidence.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Observation pass whose structural observations were analysed.
    let observationPassIdentity: GenerationEngine3ObservationPassIdentity

    /// Evidence pass that owns the produced Visual Evidence body.
    let evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this analysis pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Structural Visual Evidence produced in deterministic order.
    let structuralEvidence: [GenerationEngine3StructuralEvidence]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        structuralEvidence: [GenerationEngine3StructuralEvidence]
    ) {
        self.sourceIdentity = sourceIdentity
        self.observationPassIdentity = observationPassIdentity
        self.evidencePassIdentity = evidencePassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.structuralEvidence = structuralEvidence
    }

    /// Underlying Visual Evidence Framework records in deterministic order.
    var evidence: [GenerationEngine3VisualEvidence] {
        structuralEvidence.map(\.evidence)
    }

    /// Number of structural evidence items produced.
    var count: Int { structuralEvidence.count }

    /// Whether no structural evidence was produced.
    var isEmpty: Bool { structuralEvidence.isEmpty }

    /// Structural evidence kinds present, in production order.
    var kinds: [GenerationEngine3StructuralEvidenceKind] {
        structuralEvidence.map(\.kind)
    }
}
