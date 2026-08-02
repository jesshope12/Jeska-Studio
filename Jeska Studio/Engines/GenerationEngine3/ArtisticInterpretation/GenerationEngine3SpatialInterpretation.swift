//
//  GenerationEngine3SpatialInterpretation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Spatial Interpretation record.
//
//  Durable result of transforming Spatial Visual Evidence into Spatial
//  Artistic Findings. Does not create Artistic Intent, Artwork Plans,
//  regions, or perform generation behaviour.
//

import Foundation

/// Durable record of successful Spatial Interpretation for one interpretation pass.
///
/// Answers only what artistic significance is supported by spatial evidence.
/// Preserves Visual Evidence lineage through Artistic Finding source-evidence
/// identifiers and interpretation-pass context.
nonisolated struct GenerationEngine3SpatialInterpretation: Sendable, Hashable, Codable {
    /// Domain that owns Spatial Interpretation.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Admitted Source Identity described by the interpreted findings.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Visual Evidence pass whose spatial evidence was interpreted.
    let evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity

    /// Interpretation pass that owns the produced Artistic Findings body.
    let interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this interpretation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Spatial Artistic Findings produced in deterministic order.
    let spatialFindings: [GenerationEngine3SpatialFinding]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        spatialFindings: [GenerationEngine3SpatialFinding]
    ) {
        self.sourceIdentity = sourceIdentity
        self.evidencePassIdentity = evidencePassIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.spatialFindings = spatialFindings
    }

    /// Underlying Artistic Findings Framework records in deterministic order.
    var findings: [GenerationEngine3ArtisticFinding] {
        spatialFindings.map(\.finding)
    }

    /// Number of spatial findings produced.
    var count: Int { spatialFindings.count }

    /// Whether no spatial findings were produced.
    var isEmpty: Bool { spatialFindings.isEmpty }

    /// Spatial finding kinds present, in production order.
    var kinds: [GenerationEngine3SpatialFindingKind] {
        spatialFindings.map(\.kind)
    }
}
