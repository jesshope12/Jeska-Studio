//
//  GenerationEngine3Provenance.swift
//  Jeska Studio
//
//  Generation Engine 3 — Generation Run provenance (execution state).
//

import Foundation

/// Traceable identity relationships for one Generation Run.
///
/// Answers which artwork, engine posture, and (when admitted) source identity
/// this run is bound to. Does not contain visual evidence or authored facets.
nonisolated struct GenerationEngine3Provenance: Sendable, Hashable, Codable {
    /// Artwork being authored by this run.
    var artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Engine / version / posture identity participating in reproducibility.
    var enginePostureIdentity: GenerationEngine3EnginePostureIdentity

    /// Link to admitted source identity once Import has established it.
    var sourceIdentityLinkage: GenerationEngine3SourceIdentityLinkage?

    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        enginePostureIdentity: GenerationEngine3EnginePostureIdentity,
        sourceIdentityLinkage: GenerationEngine3SourceIdentityLinkage? = nil
    ) {
        self.artworkIdentity = artworkIdentity
        self.enginePostureIdentity = enginePostureIdentity
        self.sourceIdentityLinkage = sourceIdentityLinkage
    }

    /// Admitted source identity projected from provenance linkage, if any.
    var sourceIdentity: GenerationEngine3SourceIdentity? {
        sourceIdentityLinkage?.sourceIdentity
    }
}
