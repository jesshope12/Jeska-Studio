//
//  GenerationEngine3ColourInterpretation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Colour Interpretation record.
//
//  Durable result of transforming Colour Visual Evidence into Colour
//  Artistic Findings. Does not create Artistic Intent, Artwork Plans,
//  palettes, or perform generation behaviour.
//

import Foundation

/// Durable record of successful Colour Interpretation for one interpretation pass.
///
/// Answers only what artistic significance is supported by colour evidence.
/// Preserves Visual Evidence lineage through Artistic Finding source-evidence
/// identifiers and interpretation-pass context.
nonisolated struct GenerationEngine3ColourInterpretation: Sendable, Hashable, Codable {
    /// Domain that owns Colour Interpretation.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Admitted Source Identity described by the interpreted findings.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Visual Evidence pass whose colour evidence was interpreted.
    let evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity

    /// Interpretation pass that owns the produced Artistic Findings body.
    let interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this interpretation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Colour Artistic Findings produced in deterministic order.
    let colourFindings: [GenerationEngine3ColourFinding]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        colourFindings: [GenerationEngine3ColourFinding]
    ) {
        self.sourceIdentity = sourceIdentity
        self.evidencePassIdentity = evidencePassIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.colourFindings = colourFindings
    }

    /// Underlying Artistic Findings Framework records in deterministic order.
    var findings: [GenerationEngine3ArtisticFinding] {
        colourFindings.map(\.finding)
    }

    /// Number of colour findings produced.
    var count: Int { colourFindings.count }

    /// Whether no colour findings were produced.
    var isEmpty: Bool { colourFindings.isEmpty }

    /// Colour finding kinds present, in production order.
    var kinds: [GenerationEngine3ColourFindingKind] {
        colourFindings.map(\.kind)
    }
}
