//
//  GenerationEngine3QualityValidationDecisionIdentifier.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Representation Framework identity values.
//
//  Opaque, deterministic identities for Quality Validation Decisions and
//  validation passes. Callers supply stable raw values; this framework
//  never invents random IDs.
//

import Foundation

/// Stable identity of one Quality Validation Decision record.
///
/// Identity only. Does not encode validation algorithms, paintability
/// evaluation, annotation planning, publication readiness, or generation behaviour.
nonisolated struct GenerationEngine3QualityValidationDecisionIdentifier: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3QualityValidationDecisionIdentifier,
        rhs: GenerationEngine3QualityValidationDecisionIdentifier
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Stable identity of one intentional Quality Validation pass.
///
/// One pass owns one coherent Quality Validation Decision Collection /
/// Quality Validation for a run. Intentional re-validation produces a new
/// pass identity under architecture rules.
nonisolated struct GenerationEngine3QualityValidationPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3QualityValidationPassIdentity,
        rhs: GenerationEngine3QualityValidationPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
