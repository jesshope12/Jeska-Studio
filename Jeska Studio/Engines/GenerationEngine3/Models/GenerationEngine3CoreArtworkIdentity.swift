//
//  GenerationEngine3CoreArtworkIdentity.swift
//  Jeska Studio
//
//  Generation Engine 3 — Core Artwork Identity for the Canonical Artwork Model.
//
//  Composes the Model Identity elements defined by CANONICAL_ARTWORK_MODEL.md.
//  Does not carry facet content, graph structure, or generation behaviour.
//

import Foundation

/// Immutable identity of one Canonical Artwork Model evolution.
///
/// Architecturally, model identity includes artwork identity, authoring run
/// identity, engine posture identity, and source identity linkage.
///
/// Rules expressed by this type:
/// - One authoring run owns exactly one Canonical Artwork Model evolution.
/// - Identity is stable, deterministic, and suitable for persistence.
/// - Source identity may be absent before Import admits material.
nonisolated struct GenerationEngine3CoreArtworkIdentity: Hashable, Sendable, Codable {
    /// Stable identity of the Artwork being authored.
    let artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Identity of this generation attempt / revision of authorship.
    let runIdentity: GenerationEngine3RunIdentity

    /// Engine version / authoring configuration posture for the run.
    let enginePostureIdentity: GenerationEngine3EnginePostureIdentity

    /// Admitted source identity once Import has established it.
    let sourceIdentity: GenerationEngine3SourceIdentity?

    /// Creates a core artwork identity. Source identity is optional until admission.
    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        enginePostureIdentity: GenerationEngine3EnginePostureIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity? = nil
    ) {
        self.artworkIdentity = artworkIdentity
        self.runIdentity = runIdentity
        self.enginePostureIdentity = enginePostureIdentity
        self.sourceIdentity = sourceIdentity
    }

    /// Whether admitted source identity has been bound.
    var hasSourceIdentity: Bool {
        sourceIdentity != nil
    }

    /// Returns a new identity with admitted source identity bound.
    ///
    /// Immutable update: the receiver is unchanged.
    func binding(sourceIdentity: GenerationEngine3SourceIdentity) -> GenerationEngine3CoreArtworkIdentity {
        GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: artworkIdentity,
            runIdentity: runIdentity,
            enginePostureIdentity: enginePostureIdentity,
            sourceIdentity: sourceIdentity
        )
    }

    /// Relationship integrity: this model identity is owned by the given run.
    func isOwnedBy(runIdentity candidate: GenerationEngine3RunIdentity) -> Bool {
        runIdentity == candidate
    }

    /// Relationship integrity: this model identity authors the given artwork.
    func authors(artworkIdentity candidate: GenerationEngine3ArtworkIdentity) -> Bool {
        artworkIdentity == candidate
    }

    /// Relationship integrity: this model identity is linked to the given source.
    func isLinked(to candidate: GenerationEngine3SourceIdentity) -> Bool {
        sourceIdentity == candidate
    }
}
