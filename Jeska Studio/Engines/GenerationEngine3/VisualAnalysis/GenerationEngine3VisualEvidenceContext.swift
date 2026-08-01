//
//  GenerationEngine3VisualEvidenceContext.swift
//  Jeska Studio
//
//  Generation Engine 3 — Visual Evidence Framework lineage context.
//
//  Binds Visual Evidence to Canonical Artwork Model identity relationships and
//  observation-pass lineage. Does not write facets, perform analysis, or
//  create Artistic Findings.
//

import Foundation

/// Lineage context shared by Visual Evidence within one evidence pass.
///
/// Integrates with the Canonical Artwork Model through existing identity
/// values (artwork, run, source, configuration). Preserves observation-pass
/// lineage so structured evidence remains traceable to the Observation
/// Framework pass that supplied descriptive material.
nonisolated struct GenerationEngine3VisualEvidenceContext: Sendable, Hashable, Codable {
    /// Domain that owns Visual Evidence structuring.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Artwork being authored.
    let artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Generation Run that owns the Canonical Artwork Model evolution.
    let runIdentity: GenerationEngine3RunIdentity

    /// Admitted Source Identity the evidence describes.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Configuration posture participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Observation pass whose observations feed this evidence body.
    let observationPassIdentity: GenerationEngine3ObservationPassIdentity

    /// Evidence pass that owns this structured evidence body.
    let evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity

    /// Creates a Visual Evidence context from explicit identity linkage.
    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity
    ) {
        self.artworkIdentity = artworkIdentity
        self.runIdentity = runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.observationPassIdentity = observationPassIdentity
        self.evidencePassIdentity = evidencePassIdentity
    }

    /// Creates a Visual Evidence context from Canonical Artwork Model core identity.
    ///
    /// Requires admitted Source Identity. Does not mutate the model.
    init(
        coreIdentity: GenerationEngine3CoreArtworkIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity
    ) throws {
        guard let sourceIdentity = coreIdentity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .missingRequiredFacet,
                detail: "Visual Evidence context requires admitted Source Identity."
            )
        }

        self.artworkIdentity = coreIdentity.artworkIdentity
        self.runIdentity = coreIdentity.runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.observationPassIdentity = observationPassIdentity
        self.evidencePassIdentity = evidencePassIdentity
    }

    /// Creates a Visual Evidence context from an Observation Framework context.
    ///
    /// Reuses observation-pass and CAM identity linkage. Does not copy
    /// observation records or perform analysis.
    init(
        observationContext: GenerationEngine3ObservationContext,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity
    ) {
        self.artworkIdentity = observationContext.artworkIdentity
        self.runIdentity = observationContext.runIdentity
        self.sourceIdentity = observationContext.sourceIdentity
        self.configurationIdentity = observationContext.configurationIdentity
        self.observationPassIdentity = observationContext.observationPassIdentity
        self.evidencePassIdentity = evidencePassIdentity
    }

    /// Whether this context is owned by the given Generation Run.
    func isOwnedBy(runIdentity candidate: GenerationEngine3RunIdentity) -> Bool {
        runIdentity == candidate
    }

    /// Whether this context is linked to the given admitted source.
    func isLinked(to candidate: GenerationEngine3SourceIdentity) -> Bool {
        sourceIdentity == candidate
    }

    /// Whether this context preserves lineage to the given observation pass.
    func preservesObservationLineage(
        of candidate: GenerationEngine3ObservationPassIdentity
    ) -> Bool {
        observationPassIdentity == candidate
    }

    /// Whether this context belongs to the given evidence pass.
    func belongs(to candidate: GenerationEngine3VisualEvidencePassIdentity) -> Bool {
        evidencePassIdentity == candidate
    }
}
