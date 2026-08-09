//
//  GenerationEngine3PaintabilityEvaluationDecisionIdentifier.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Representation Framework identity values.
//
//  Opaque, deterministic identities for Paintability Evaluation Decisions and
//  evaluation passes. Callers supply stable raw values; this framework
//  never invents random IDs.
//

import Foundation

/// Stable identity of one Paintability Evaluation Decision record.
///
/// Identity only. Does not encode evaluation algorithms, geometry refinement,
/// quality validation, or generation behaviour.
nonisolated struct GenerationEngine3PaintabilityEvaluationDecisionIdentifier: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3PaintabilityEvaluationDecisionIdentifier,
        rhs: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Stable identity of one intentional Paintability Evaluation pass.
///
/// One pass owns one coherent Paintability Evaluation Decision Collection /
/// Paintability Evaluation for a run. Intentional re-evaluation produces a new
/// pass identity under architecture rules.
nonisolated struct GenerationEngine3PaintabilityEvaluationPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3PaintabilityEvaluationPassIdentity,
        rhs: GenerationEngine3PaintabilityEvaluationPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
