//
//  GenerationEngine3VisualEvidenceAssembly.swift
//  Jeska Studio
//
//  Generation Engine 3 — Visual Evidence Assembly record.
//
//  Organised Visual Evidence groups ready for Artistic Interpretation.
//  Does not create Visual Evidence, interpret meaning, create Artistic
//  Findings, or author regions.
//

import Foundation

/// One deterministic group of related Visual Evidence within an assembly.
///
/// Groups share a single Visual Evidence Model category. Contents remain
/// descriptive Visual Evidence Framework records — not Artistic Findings.
nonisolated struct GenerationEngine3VisualEvidenceGroup: Sendable, Hashable, Codable {
    /// Visual Evidence Model category shared by every member.
    let category: GenerationEngine3VisualEvidenceCategory

    /// Group members in deterministic collection order.
    let evidence: [GenerationEngine3VisualEvidence]

    /// Creates a visual-evidence group.
    ///
    /// Fail-closed when any evidence item does not match `category`.
    init(
        category: GenerationEngine3VisualEvidenceCategory,
        evidence: [GenerationEngine3VisualEvidence]
    ) throws {
        for item in evidence {
            guard item.category == category else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Visual evidence group category \(category.rawValue) does not match evidence category \(item.category.rawValue)."
                )
            }
        }

        self.category = category
        self.evidence = evidence
    }

    /// Number of evidence items in this group.
    var count: Int { evidence.count }

    /// Whether this group contains no evidence.
    var isEmpty: Bool { evidence.isEmpty }
}

/// Organised Visual Evidence assembled from a Visual Evidence Collection.
///
/// Answers only how Visual Evidence is organised for Artistic Interpretation.
/// Does not interpret meaning, assign importance, create evidence, or advance
/// lifecycle.
nonisolated struct GenerationEngine3VisualEvidenceAssembly: Sendable, Hashable, Codable {
    /// Domain that owns visual-evidence organisation.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Admitted Source Identity described by the assembled evidence.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Observation pass linked by the Visual Evidence context.
    let observationPassIdentity: GenerationEngine3ObservationPassIdentity

    /// Evidence pass that owns the source Visual Evidence Collection.
    let evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this assembly pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Shared lineage context preserved from the Visual Evidence Collection.
    let context: GenerationEngine3VisualEvidenceContext

    /// Category groups in deterministic policy order.
    let groups: [GenerationEngine3VisualEvidenceGroup]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        context: GenerationEngine3VisualEvidenceContext,
        groups: [GenerationEngine3VisualEvidenceGroup]
    ) {
        self.sourceIdentity = sourceIdentity
        self.observationPassIdentity = observationPassIdentity
        self.evidencePassIdentity = evidencePassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.context = context
        self.groups = groups
    }

    /// Categories present in the assembly, in group order.
    var categories: [GenerationEngine3VisualEvidenceCategory] {
        groups.map(\.category)
    }

    /// All assembled evidence flattened in group order, preserving
    /// within-group deterministic ordering.
    var orderedEvidence: [GenerationEngine3VisualEvidence] {
        groups.flatMap(\.evidence)
    }

    /// Total number of assembled evidence items.
    var evidenceCount: Int {
        orderedEvidence.count
    }

    /// Number of non-empty category groups.
    var groupCount: Int {
        groups.count
    }
}
