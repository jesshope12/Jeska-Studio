//
//  GenerationEngine3ColourEvidenceAnalysis.swift
//  Jeska Studio
//
//  Generation Engine 3 — Colour Evidence Analysis record.
//
//  Durable result of transforming colour observations into Colour Visual
//  Evidence. Does not generate palettes, create Artistic Findings, or
//  perform generation behaviour.
//

import Foundation

/// Durable record of successful Colour Evidence Analysis for one evidence pass.
///
/// Answers only what colour evidence is supported by observed facts.
/// Preserves observation lineage through Visual Evidence source-observation
/// identifiers and evidence-pass context.
nonisolated struct GenerationEngine3ColourEvidenceAnalysis: Sendable, Hashable, Codable {
    /// Domain that owns colour evidence analysis.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Admitted Source Identity described by the analysed evidence.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Observation pass whose colour observations were analysed.
    let observationPassIdentity: GenerationEngine3ObservationPassIdentity

    /// Evidence pass that owns the produced Visual Evidence body.
    let evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this analysis pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Colour Visual Evidence produced in deterministic order.
    let colourEvidence: [GenerationEngine3ColourEvidence]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        colourEvidence: [GenerationEngine3ColourEvidence]
    ) {
        self.sourceIdentity = sourceIdentity
        self.observationPassIdentity = observationPassIdentity
        self.evidencePassIdentity = evidencePassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.colourEvidence = colourEvidence
    }

    /// Underlying Visual Evidence Framework records in deterministic order.
    var evidence: [GenerationEngine3VisualEvidence] {
        colourEvidence.map(\.evidence)
    }

    /// Number of colour evidence items produced.
    var count: Int { colourEvidence.count }

    /// Whether no colour evidence was produced.
    var isEmpty: Bool { colourEvidence.isEmpty }

    /// Colour evidence kinds present, in production order.
    var kinds: [GenerationEngine3ColourEvidenceKind] {
        colourEvidence.map(\.kind)
    }
}
