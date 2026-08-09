//
//  GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Representation Framework identity values.
//
//  Opaque, deterministic identities for Annotation & Label Planning Decisions and
//  planning passes. Callers supply stable raw values; this framework
//  never invents random IDs.
//

import Foundation

/// Stable identity of one Annotation & Label Planning Decision record.
///
/// Identity only. Does not encode planning algorithms, placement, collision,
/// rendering, publication, or generation behaviour.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier,
        rhs: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Stable identity of one intentional Annotation & Label Planning pass.
///
/// One pass owns one coherent Annotation & Label Planning Decision Collection /
/// Annotation & Label Planning for a run. Intentional re-planning produces a new
/// pass identity under architecture rules.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        rhs: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
