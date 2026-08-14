//
//  GenerationEngine3PublicationDecisionIdentifier.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Representation Framework identity values.
//
//  Opaque, deterministic identities for Publication Decisions and publication
//  passes. Callers supply stable raw values; this framework never invents
//  random IDs or uses timestamps as semantic identity.
//

import Foundation

/// Stable identity of one Publication Decision record.
///
/// Identity only. Does not encode publication algorithms, export projection,
/// rendering, CAM mutation, or generation behaviour.
nonisolated struct GenerationEngine3PublicationDecisionIdentifier: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3PublicationDecisionIdentifier,
        rhs: GenerationEngine3PublicationDecisionIdentifier
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Stable identity of one intentional Publication pass.
///
/// One pass owns one coherent Publication Decision Collection / Publication
/// for a run. Intentional re-publication produces a new pass identity under
/// architecture rules.
nonisolated struct GenerationEngine3PublicationPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    /// Provenance string for package lineage. Not a new identity.
    var provenanceString: String { rawValue }

    static func < (
        lhs: GenerationEngine3PublicationPassIdentity,
        rhs: GenerationEngine3PublicationPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
