//
//  GenerationEngine3LateStageCompactIntegrityIdentifierSet.swift
//  Jeska Studio
//
//  Generation Engine 3 — late-stage compact integrity ID collections
//  (E3.59 R5-T Phase 1). Deterministic ordered unique opaque IDs. Does not
//  resolve against Assemblies or exclude orchestration categories (Phase 2).
//

import Foundation

/// Immutable deterministic collection of Paintability Evaluation decision IDs.
///
/// Exposed order is authoritative. Membership may be tested without exposing a
/// mutable store. Does not embed decision bodies.
nonisolated struct GenerationEngine3PaintabilityEvaluationCompactIntegrityIdentifierSet: Sendable, Hashable, Codable {
    private let orderedIdentifiers: [GenerationEngine3PaintabilityEvaluationDecisionIdentifier]

    /// Deterministic unique order as supplied at construction (duplicates rejected).
    var orderedDecisionIdentifiers: [GenerationEngine3PaintabilityEvaluationDecisionIdentifier] {
        orderedIdentifiers
    }

    /// Creates an integrity ID set, rejecting duplicates.
    init(orderedDecisionIdentifiers: [GenerationEngine3PaintabilityEvaluationDecisionIdentifier]) throws {
        self.orderedIdentifiers = try GenerationEngine3LateStageCompactOrderedUnique.make(
            orderedDecisionIdentifiers,
            domain: .paintabilityEvaluation,
            label: "Paintability Evaluation"
        )
    }

    func contains(_ identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier) -> Bool {
        orderedIdentifiers.contains(identifier)
    }

    var isEmpty: Bool { orderedIdentifiers.isEmpty }
    var count: Int { orderedIdentifiers.count }
}

/// Immutable deterministic collection of Quality Validation decision IDs.
nonisolated struct GenerationEngine3QualityValidationCompactIntegrityIdentifierSet: Sendable, Hashable, Codable {
    private let orderedIdentifiers: [GenerationEngine3QualityValidationDecisionIdentifier]

    var orderedDecisionIdentifiers: [GenerationEngine3QualityValidationDecisionIdentifier] {
        orderedIdentifiers
    }

    init(orderedDecisionIdentifiers: [GenerationEngine3QualityValidationDecisionIdentifier]) throws {
        self.orderedIdentifiers = try GenerationEngine3LateStageCompactOrderedUnique.make(
            orderedDecisionIdentifiers,
            domain: .qualityValidation,
            label: "Quality Validation"
        )
    }

    func contains(_ identifier: GenerationEngine3QualityValidationDecisionIdentifier) -> Bool {
        orderedIdentifiers.contains(identifier)
    }

    var isEmpty: Bool { orderedIdentifiers.isEmpty }
    var count: Int { orderedIdentifiers.count }
}

/// Immutable deterministic collection of Annotation & Label Planning decision IDs.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningCompactIntegrityIdentifierSet: Sendable, Hashable, Codable {
    private let orderedIdentifiers: [GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier]

    var orderedDecisionIdentifiers: [GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier] {
        orderedIdentifiers
    }

    init(orderedDecisionIdentifiers: [GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier]) throws {
        self.orderedIdentifiers = try GenerationEngine3LateStageCompactOrderedUnique.make(
            orderedDecisionIdentifiers,
            domain: .labelPlanning,
            label: "Annotation & Label Planning"
        )
    }

    func contains(_ identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier) -> Bool {
        orderedIdentifiers.contains(identifier)
    }

    var isEmpty: Bool { orderedIdentifiers.isEmpty }
    var count: Int { orderedIdentifiers.count }
}

/// Immutable deterministic PE → RG geometry source integrity IDs.
///
/// Opaque Geometry Refinement decision identifiers only. Phase 1 does not
/// resolve them against PE or RG products.
nonisolated struct GenerationEngine3LateStageGeometrySourceIntegrity: Sendable, Hashable, Codable {
    private let orderedIdentifiers: [GenerationEngine3GeometryRefinementDecisionIdentifier]

    /// Deterministic unique order of geometry source decision identifiers.
    var orderedGeometryRefinementDecisionIdentifiers: [GenerationEngine3GeometryRefinementDecisionIdentifier] {
        orderedIdentifiers
    }

    init(
        orderedGeometryRefinementDecisionIdentifiers: [GenerationEngine3GeometryRefinementDecisionIdentifier]
    ) throws {
        self.orderedIdentifiers = try GenerationEngine3LateStageCompactOrderedUnique.make(
            orderedGeometryRefinementDecisionIdentifiers,
            domain: .paintabilityEvaluation,
            label: "geometry source integrity"
        )
    }

    func contains(_ identifier: GenerationEngine3GeometryRefinementDecisionIdentifier) -> Bool {
        orderedIdentifiers.contains(identifier)
    }

    var isEmpty: Bool { orderedIdentifiers.isEmpty }
    var count: Int { orderedIdentifiers.count }
    var nonEmpty: Bool { !orderedIdentifiers.isEmpty }
}

/// Shared ordered-unique construction for compact integrity collections.
nonisolated enum GenerationEngine3LateStageCompactOrderedUnique {
    static func make<ID: Hashable>(
        _ identifiers: [ID],
        domain: GenerationEngine3Domain,
        label: String
    ) throws -> [ID] {
        var seen: Set<ID> = []
        var ordered: [ID] = []
        ordered.reserveCapacity(identifiers.count)
        for identifier in identifiers {
            if seen.contains(identifier) {
                throw GenerationEngine3ContractError(
                    domain: domain,
                    kind: .contractUnmet,
                    detail: "Late-stage compact \(label) identifier set rejects duplicate identifiers; order must be unique."
                )
            }
            seen.insert(identifier)
            ordered.append(identifier)
        }
        return ordered
    }
}
