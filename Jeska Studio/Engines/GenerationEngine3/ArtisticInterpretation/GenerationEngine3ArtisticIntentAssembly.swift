//
//  GenerationEngine3ArtisticIntentAssembly.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artistic Intent Assembly record.
//
//  Durable organised Artistic Intent ready for Artwork Planning. Does not
//  create Artistic Findings, write Artwork Plans, build regions, or advance
//  lifecycle.
//

import Foundation

/// Organised Artistic Intent assembled for one interpretation pass.
///
/// Answers only how Artistic Findings are organised into one coherent artistic
/// direction. Preserves Artistic Finding lineage and Canonical Artwork Model
/// provenance identities without writing facets.
nonisolated struct GenerationEngine3ArtisticIntentAssembly: Sendable, Hashable, Codable {
    /// Domain that owns Artistic Intent Assembly.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Admitted Source Identity described by the assembled intent.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Visual Evidence pass whose evidence grounded the assembled findings.
    let evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity

    /// Interpretation pass that owns the source Artistic Finding Collection.
    let interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this assembly pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Shared lineage context preserved from the Artistic Finding Collection.
    let context: GenerationEngine3ArtisticFindingContext

    /// Organised Artistic Intent produced by this assembly.
    let intent: GenerationEngine3ArtisticIntent

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        context: GenerationEngine3ArtisticFindingContext,
        intent: GenerationEngine3ArtisticIntent
    ) {
        self.sourceIdentity = sourceIdentity
        self.evidencePassIdentity = evidencePassIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.context = context
        self.intent = intent
    }

    /// Intent-group kinds present, in group order.
    var kinds: [GenerationEngine3ArtisticIntentGroupKind] {
        intent.kinds
    }

    /// All assembled findings flattened in group order.
    var orderedFindings: [GenerationEngine3ArtisticFinding] {
        intent.orderedFindings
    }

    /// Total number of assembled findings.
    var findingCount: Int {
        intent.findingCount
    }

    /// Number of non-empty intent groups.
    var groupCount: Int {
        intent.groupCount
    }

    /// Aggregate Interpretation Confidence from the assembled intent.
    var interpretationConfidence: GenerationEngine3ArtisticFindingConfidence {
        intent.interpretationConfidence
    }
}
