//
//  GenerationEngine3Identity.swift
//  Jeska Studio
//
//  Generation Engine 3 — opaque identity value types for determinism,
//  provenance, and run scoping. Exact facet encodings remain deferred.
//

import Foundation

/// Identity of one Generation Engine 3 authoring run.
///
/// One run owns exactly one Canonical Artwork Model evolution.
nonisolated struct GenerationEngine3RunIdentity: Hashable, Sendable, Codable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    /// Provenance string for package lineage. Not a new identity.
    var provenanceString: String { rawValue }
}

/// Stable identity of an authoring configuration posture.
///
/// Same inputs and configuration identity must yield the same authored outcomes.
nonisolated struct GenerationEngine3ConfigurationIdentity: Hashable, Sendable, Codable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    /// Provenance string for package lineage. Not a new identity.
    var provenanceString: String { rawValue }
}

/// Stable identity of the Artwork being authored.
///
/// Survives across authoring runs for the same Artwork. Does not encode
/// facet content or publication package bytes.
nonisolated struct GenerationEngine3ArtworkIdentity: Hashable, Sendable, Codable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    /// Provenance string for package identity. Not a new identity.
    var provenanceString: String { rawValue }
}

/// Conceptual engine / version / posture identity used for the run.
nonisolated struct GenerationEngine3EnginePostureIdentity: Hashable, Sendable, Codable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

/// Stable identity of admitted source material for an authoring run.
///
/// Identity only. Admission characteristics, suitability flags, and other
/// Source Identity facet meaning are owned by Import and are not represented here.
nonisolated struct GenerationEngine3SourceIdentity: Hashable, Sendable, Codable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    /// Provenance string for package lineage. Not a new identity.
    var provenanceString: String { rawValue }
}

/// Opaque linkage from Generation Run provenance to admitted Source Identity.
///
/// Import writes Source Identity into the Canonical Artwork Model; the run
/// retains this linkage as execution-state provenance only.
nonisolated struct GenerationEngine3SourceIdentityLinkage: Hashable, Sendable, Codable {
    let sourceIdentity: GenerationEngine3SourceIdentity

    init(_ sourceIdentity: GenerationEngine3SourceIdentity) {
        self.sourceIdentity = sourceIdentity
    }
}
