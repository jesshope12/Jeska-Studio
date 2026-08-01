//
//  GenerationEngine3Identity.swift
//  Jeska Studio
//
//  Generation Engine 3 — opaque identity wrappers for determinism and run scoping.
//  Exact artwork/model encodings remain deferred to later phases.
//

import Foundation

/// Identity of one Generation Engine 3 authoring run.
///
/// One run owns exactly one Canonical Artwork Model evolution.
nonisolated struct GenerationEngine3RunIdentity: Hashable, Sendable, Codable {
    let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

/// Stable identity of an authoring configuration posture.
///
/// Same inputs and configuration identity must yield the same authored outcomes.
nonisolated struct GenerationEngine3ConfigurationIdentity: Hashable, Sendable, Codable {
    let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

/// Stable identity of the Artwork being authored.
nonisolated struct GenerationEngine3ArtworkIdentity: Hashable, Sendable, Codable {
    let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

/// Conceptual engine / version / posture identity used for the run.
nonisolated struct GenerationEngine3EnginePostureIdentity: Hashable, Sendable, Codable {
    let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

/// Opaque linkage to admitted source identity for the run.
///
/// Import writes Source Identity into the Canonical Artwork Model; the run
/// retains this linkage as execution-state provenance only.
nonisolated struct GenerationEngine3SourceIdentityLinkage: Hashable, Sendable, Codable {
    let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}
