//
//  GenerationEngine3ArtisticIntent.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artistic Intent record.
//
//  Organised Artistic Findings forming one coherent artistic direction.
//  Does not create findings, write Artwork Plans, build regions, or advance
//  lifecycle.
//

import Foundation

/// Domain group kind used when organising Artistic Findings into Artistic Intent.
///
/// Groups Structural, Colour, and Spatial interpretive findings. Not an
/// Artwork Plan commitment and not a Region Model hierarchy.
nonisolated enum GenerationEngine3ArtisticIntentGroupKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Findings produced by Structural Interpretation.
    case structural

    /// Findings produced by Colour Interpretation.
    case colour

    /// Findings produced by Spatial Interpretation.
    case spatial

    /// Recovers intent-group kind from Artistic Finding descriptor lineage.
    ///
    /// Uses interpreter descriptor conventions:
    /// `structuralFinding.*`, `colourFinding.*`, `spatialFinding.*`.
    static func classifying(
        _ finding: GenerationEngine3ArtisticFinding
    ) -> GenerationEngine3ArtisticIntentGroupKind? {
        if finding.descriptor.hasPrefix("structuralFinding.") {
            return .structural
        }
        if finding.descriptor.hasPrefix("colourFinding.") {
            return .colour
        }
        if finding.descriptor.hasPrefix("spatialFinding.") {
            return .spatial
        }
        return nil
    }
}

/// One deterministic group of related Artistic Findings within Artistic Intent.
///
/// Groups share a single intent-group kind. Contents remain existing Artistic
/// Findings Framework records — assembly does not create findings.
nonisolated struct GenerationEngine3ArtisticFindingGroup: Sendable, Hashable, Codable {
    /// Intent-group kind shared by every member.
    let kind: GenerationEngine3ArtisticIntentGroupKind

    /// Group members in deterministic collection order.
    let findings: [GenerationEngine3ArtisticFinding]

    /// Creates an artistic-finding group.
    ///
    /// Fail-closed when any finding does not classify to `kind`.
    init(
        kind: GenerationEngine3ArtisticIntentGroupKind,
        findings: [GenerationEngine3ArtisticFinding]
    ) throws {
        for finding in findings {
            guard GenerationEngine3ArtisticIntentGroupKind.classifying(finding) == kind else {
                throw GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .contractUnmet,
                    detail: "Artistic finding group kind \(kind.rawValue) does not match finding descriptor lineage."
                )
            }
        }

        self.kind = kind
        self.findings = findings
    }

    /// Number of findings in this group.
    var count: Int { findings.count }

    /// Whether this group contains no findings.
    var isEmpty: Bool { findings.isEmpty }
}

/// Organised Artistic Intent assembled from an Artistic Finding Collection.
///
/// Answers only how Artistic Findings are organised into one coherent artistic
/// direction for Artwork Planning. Does not create findings, write plans,
/// mutate facets, or advance lifecycle.
nonisolated struct GenerationEngine3ArtisticIntent: Sendable, Hashable, Codable {
    /// Domain that owns Artistic Intent.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Shared lineage context preserved from the Artistic Finding Collection.
    let context: GenerationEngine3ArtisticFindingContext

    /// Intent-group kinds organised in deterministic policy order.
    let groups: [GenerationEngine3ArtisticFindingGroup]

    /// Aggregate Interpretation Confidence derived from assembled findings.
    ///
    /// Equals the weakest finding confidence present. Does not invent a new
    /// finding; records assembly-level certainty for planning readiness.
    let interpretationConfidence: GenerationEngine3ArtisticFindingConfidence

    init(
        context: GenerationEngine3ArtisticFindingContext,
        groups: [GenerationEngine3ArtisticFindingGroup],
        interpretationConfidence: GenerationEngine3ArtisticFindingConfidence
    ) {
        self.context = context
        self.groups = groups
        self.interpretationConfidence = interpretationConfidence
    }

    /// Intent-group kinds present, in group order.
    var kinds: [GenerationEngine3ArtisticIntentGroupKind] {
        groups.map(\.kind)
    }

    /// All assembled findings flattened in group order, preserving
    /// within-group deterministic ordering.
    var orderedFindings: [GenerationEngine3ArtisticFinding] {
        groups.flatMap(\.findings)
    }

    /// Total number of assembled findings.
    var findingCount: Int {
        orderedFindings.count
    }

    /// Number of non-empty intent groups.
    var groupCount: Int {
        groups.count
    }

    /// Whether no findings were assembled.
    var isEmpty: Bool {
        orderedFindings.isEmpty
    }
}
