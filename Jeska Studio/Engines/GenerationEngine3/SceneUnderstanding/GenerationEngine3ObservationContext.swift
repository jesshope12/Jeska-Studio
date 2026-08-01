//
//  GenerationEngine3ObservationContext.swift
//  Jeska Studio
//
//  Generation Engine 3 — Observation Framework lineage context.
//
//  Binds observations to Canonical Artwork Model identity relationships.
//  Does not write facets, create Visual Evidence, or perform analysis.
//

import Foundation

/// Lineage context shared by observations within one observation pass.
///
/// Integrates with the Canonical Artwork Model through existing identity
/// values (artwork, run, source, configuration). Scene Understanding owns
/// observational writing; this type only records ownership linkage.
nonisolated struct GenerationEngine3ObservationContext: Sendable, Hashable, Codable {
    /// Domain that owns observational recording.
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    /// Artwork being authored.
    let artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Generation Run that owns the Canonical Artwork Model evolution.
    let runIdentity: GenerationEngine3RunIdentity

    /// Admitted Source Identity the observations describe.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Configuration posture participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Observation pass that produced these observations.
    let observationPassIdentity: GenerationEngine3ObservationPassIdentity

    /// Creates an observation context from explicit identity linkage.
    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity
    ) {
        self.artworkIdentity = artworkIdentity
        self.runIdentity = runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.observationPassIdentity = observationPassIdentity
    }

    /// Creates an observation context from Canonical Artwork Model core identity.
    ///
    /// Requires admitted Source Identity. Does not mutate the model.
    init(
        coreIdentity: GenerationEngine3CoreArtworkIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity
    ) throws {
        guard let sourceIdentity = coreIdentity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .missingRequiredFacet,
                detail: "Observation context requires admitted Source Identity."
            )
        }

        self.artworkIdentity = coreIdentity.artworkIdentity
        self.runIdentity = coreIdentity.runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.observationPassIdentity = observationPassIdentity
    }

    /// Whether this context is owned by the given Generation Run.
    func isOwnedBy(runIdentity candidate: GenerationEngine3RunIdentity) -> Bool {
        runIdentity == candidate
    }

    /// Whether this context is linked to the given admitted source.
    func isLinked(to candidate: GenerationEngine3SourceIdentity) -> Bool {
        sourceIdentity == candidate
    }

    /// Whether this context belongs to the given observation pass.
    func belongs(to candidate: GenerationEngine3ObservationPassIdentity) -> Bool {
        observationPassIdentity == candidate
    }
}
