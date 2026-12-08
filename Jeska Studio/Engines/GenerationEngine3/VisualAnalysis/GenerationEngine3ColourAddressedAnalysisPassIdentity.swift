//
//  GenerationEngine3ColourAddressedAnalysisPassIdentity.swift
//  Jeska Studio
//
//  Generation Engine 3 — colour-addressed analysis pass identity.
//
//  Caller-supplied identity for one Visual Analysis measurement pass.
//  Distinct from the source-level visual-evidence pass. This type never
//  invents random identifiers.
//

import Foundation

/// Stable identity of one colour-addressed Visual Analysis pass.
///
/// One pass owns one colour-addressed evidence collection. Intentional
/// re-analysis produces a new pass identity. This is not
/// `GenerationEngine3VisualEvidencePassIdentity`.
nonisolated struct GenerationEngine3ColourAddressedAnalysisPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3ColourAddressedAnalysisPassIdentity,
        rhs: GenerationEngine3ColourAddressedAnalysisPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
