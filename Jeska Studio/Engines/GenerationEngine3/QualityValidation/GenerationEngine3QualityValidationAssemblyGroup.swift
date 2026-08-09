//
//  GenerationEngine3QualityValidationAssemblyGroup.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Assembly grouping.
//
//  Organises existing Quality Validation Decisions into deterministic
//  assembly lineage groups. Does not create Quality Validation Decisions,
//  evaluate quality, plan annotation, or decide publication.
//

import Foundation

/// Domain lineage kind used when consolidating Quality Validation Decisions
/// into authoritative Quality Validation.
///
/// Groups Quality Validation Strategy, Primary Quality Validation, and
/// Secondary Quality Validation decisions. Not category-family organisation
/// (owned by the Representation Framework) and not Annotation / Publication.
nonisolated enum GenerationEngine3QualityValidationAssemblyLineageKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Decisions produced by Quality Validation Strategy.
    case qualityValidationStrategy

    /// Decisions produced by Primary Quality Validation.
    case primaryQualityValidation

    /// Decisions produced by Secondary Quality Validation.
    case secondaryQualityValidation

    /// Assembly lineages produced by the implemented Quality Validation subsystems.
    static let qualityValidationDomainLineages: [GenerationEngine3QualityValidationAssemblyLineageKind] = [
        .qualityValidationStrategy,
        .primaryQualityValidation,
        .secondaryQualityValidation,
    ]

    /// Recovers assembly lineage kind from Quality Validation Decision descriptor lineage.
    ///
    /// Uses validation subsystem descriptor conventions:
    /// `qualityValidationStrategy.*`, `primaryQualityValidation.*`,
    /// `secondaryQualityValidation.*`.
    static func classifying(
        _ decision: GenerationEngine3QualityValidationDecision
    ) -> GenerationEngine3QualityValidationAssemblyLineageKind? {
        if decision.descriptor.hasPrefix("qualityValidationStrategy.") {
            return .qualityValidationStrategy
        }
        if decision.descriptor.hasPrefix("primaryQualityValidation.") {
            return .primaryQualityValidation
        }
        if decision.descriptor.hasPrefix("secondaryQualityValidation.") {
            return .secondaryQualityValidation
        }
        return nil
    }
}

/// One deterministic lineage group of related Quality Validation Decisions
/// within Quality Validation Assembly.
///
/// Groups share a single assembly lineage kind. Contents remain existing
/// Quality Validation Representation Framework records — assembly does not
/// create decisions.
nonisolated struct GenerationEngine3QualityValidationAssemblyLineageGroup: Sendable, Hashable, Codable {
    /// Assembly lineage kind shared by every member.
    let kind: GenerationEngine3QualityValidationAssemblyLineageKind

    /// Group members in deterministic collection order.
    let decisions: [GenerationEngine3QualityValidationDecision]

    /// Creates a Quality Validation Assembly lineage group.
    ///
    /// Fail-closed when any decision does not classify to `kind`.
    init(
        kind: GenerationEngine3QualityValidationAssemblyLineageKind,
        decisions: [GenerationEngine3QualityValidationDecision]
    ) throws {
        for decision in decisions {
            guard GenerationEngine3QualityValidationAssemblyLineageKind.classifying(decision) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation Assembly lineage group kind \(kind.rawValue) does not match decision descriptor lineage."
                )
            }
        }

        self.kind = kind
        self.decisions = decisions
    }

    /// Number of decisions in this group.
    var count: Int { decisions.count }

    /// Whether this group contains no decisions.
    var isEmpty: Bool { decisions.isEmpty }
}
