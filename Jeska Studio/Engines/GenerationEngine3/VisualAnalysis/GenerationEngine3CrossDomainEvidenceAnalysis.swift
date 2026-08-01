//
//  GenerationEngine3CrossDomainEvidenceAnalysis.swift
//  Jeska Studio
//
//  Generation Engine 3 — Cross-domain Evidence Analysis record.
//
//  Durable result of correlating existing Visual Evidence into Cross-domain
//  Visual Evidence. Does not create Artistic Findings, author regions, or
//  perform generation behaviour.
//

import Foundation

/// Durable record of successful Cross-domain Evidence Analysis for one evidence pass.
///
/// Answers only what evidence is consistently supported across domains.
/// Preserves source-evidence lineage through `sourceEvidenceIdentifiers` on
/// each cross-domain evidence item.
nonisolated struct GenerationEngine3CrossDomainEvidenceAnalysis: Sendable, Hashable, Codable {
    /// Domain that owns cross-domain evidence analysis.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Admitted Source Identity described by the analysed evidence.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Observation pass linked by the Visual Evidence context.
    let observationPassIdentity: GenerationEngine3ObservationPassIdentity

    /// Evidence pass that owns the produced Visual Evidence body.
    let evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this analysis pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Cross-domain Visual Evidence produced in deterministic order.
    let crossDomainEvidence: [GenerationEngine3CrossDomainEvidence]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        crossDomainEvidence: [GenerationEngine3CrossDomainEvidence]
    ) {
        self.sourceIdentity = sourceIdentity
        self.observationPassIdentity = observationPassIdentity
        self.evidencePassIdentity = evidencePassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.crossDomainEvidence = crossDomainEvidence
    }

    /// Underlying Visual Evidence Framework records in deterministic order.
    var evidence: [GenerationEngine3VisualEvidence] {
        crossDomainEvidence.map(\.evidence)
    }

    /// Number of cross-domain evidence items produced.
    var count: Int { crossDomainEvidence.count }

    /// Whether no cross-domain evidence was produced.
    var isEmpty: Bool { crossDomainEvidence.isEmpty }

    /// Cross-domain evidence kinds present, in production order.
    var kinds: [GenerationEngine3CrossDomainEvidenceKind] {
        crossDomainEvidence.map(\.kind)
    }
}
