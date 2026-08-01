//
//  GenerationEngine3VisualEvidenceIdentifier.swift
//  Jeska Studio
//
//  Generation Engine 3 — Visual Evidence Framework identity values.
//
//  Opaque, deterministic identities for evidence records and evidence passes.
//  Callers supply stable raw values; this framework never invents random IDs.
//

import Foundation

/// Stable identity of one Visual Evidence record.
///
/// Identity only. Does not encode pixels, analysis algorithms, or artistic
/// meaning.
nonisolated struct GenerationEngine3VisualEvidenceIdentifier: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3VisualEvidenceIdentifier,
        rhs: GenerationEngine3VisualEvidenceIdentifier
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Stable identity of one intentional Visual Evidence structuring pass.
///
/// One pass owns one coherent Visual Evidence Collection for a run.
/// Intentional re-analysis produces a new pass identity under architecture
/// rules.
nonisolated struct GenerationEngine3VisualEvidencePassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3VisualEvidencePassIdentity,
        rhs: GenerationEngine3VisualEvidencePassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
