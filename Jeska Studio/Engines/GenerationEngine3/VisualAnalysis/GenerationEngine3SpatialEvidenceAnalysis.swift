//
//  GenerationEngine3SpatialEvidenceAnalysis.swift
//  Jeska Studio
//
//  Generation Engine 3 — Spatial Evidence Analysis record.
//
//  Durable result of transforming spatial observations into Spatial Visual
//  Evidence. Does not create Artistic Findings, author regions, or perform
//  generation behaviour.
//

import Foundation

/// Durable record of successful Spatial Evidence Analysis for one evidence pass.
///
/// Answers only what spatial evidence is supported by observed facts.
/// Preserves observation lineage through Visual Evidence source-observation
/// identifiers and evidence-pass context.
nonisolated struct GenerationEngine3SpatialEvidenceAnalysis: Sendable, Hashable, Codable {
    /// Domain that owns spatial evidence analysis.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Admitted Source Identity described by the analysed evidence.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Observation pass whose spatial observations were analysed.
    let observationPassIdentity: GenerationEngine3ObservationPassIdentity

    /// Evidence pass that owns the produced Visual Evidence body.
    let evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this analysis pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Spatial Visual Evidence produced in deterministic order.
    let spatialEvidence: [GenerationEngine3SpatialEvidence]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        spatialEvidence: [GenerationEngine3SpatialEvidence]
    ) {
        self.sourceIdentity = sourceIdentity
        self.observationPassIdentity = observationPassIdentity
        self.evidencePassIdentity = evidencePassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.spatialEvidence = spatialEvidence
    }

    /// Underlying Visual Evidence Framework records in deterministic order.
    var evidence: [GenerationEngine3VisualEvidence] {
        spatialEvidence.map(\.evidence)
    }

    /// Number of spatial evidence items produced.
    var count: Int { spatialEvidence.count }

    /// Whether no spatial evidence was produced.
    var isEmpty: Bool { spatialEvidence.isEmpty }

    /// Spatial evidence kinds present, in production order.
    var kinds: [GenerationEngine3SpatialEvidenceKind] {
        spatialEvidence.map(\.kind)
    }
}
