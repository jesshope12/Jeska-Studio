//
//  GenerationEngine3ArtisticFindingCollection.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artistic Findings Framework collection.
//
//  Append-only, deterministically ordered Artistic Findings for one
//  interpretation pass. Does not perform interpretation, produce Artistic
//  Intent, or mutate the Artwork Plan.
//

import Foundation

/// Append-only collection of Artistic Findings for one interpretation pass.
///
/// Owned by Artistic Interpretation. Preserves deterministic ordering and
/// rejects cross-pass / duplicate-identity contamination. Does not interpret
/// Visual Evidence or populate Canonical Artwork Model facet content.
nonisolated struct GenerationEngine3ArtisticFindingCollection: Sendable, Hashable, Codable {
    /// Domain that owns Artistic Findings.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Shared lineage context for every finding in this collection.
    let context: GenerationEngine3ArtisticFindingContext

    /// Findings in deterministic order (ordinal, then identifier).
    private(set) var findings: [GenerationEngine3ArtisticFinding]

    /// Next ordinal to assign when recording through this collection.
    private var nextOrdinal: UInt64

    /// Creates an empty collection for the given interpretation-pass context.
    init(context: GenerationEngine3ArtisticFindingContext) {
        self.context = context
        self.findings = []
        self.nextOrdinal = 0
    }

    /// Creates a collection from existing findings sharing one context.
    ///
    /// Validates context ownership and identifier uniqueness. Stores findings
    /// in deterministic order.
    init(
        context: GenerationEngine3ArtisticFindingContext,
        findings: [GenerationEngine3ArtisticFinding]
    ) throws {
        self.context = context
        self.findings = []
        self.nextOrdinal = 0

        for finding in findings {
            try append(finding)
        }
    }

    /// Number of recorded findings.
    var count: Int { findings.count }

    /// Whether the collection contains no findings.
    var isEmpty: Bool { findings.isEmpty }

    /// Findings in deterministic order.
    ///
    /// Alias of stored order — storage is kept sorted after every mutation.
    var ordered: [GenerationEngine3ArtisticFinding] { findings }

    /// Returns the finding with the given identifier, if present.
    func finding(
        for identifier: GenerationEngine3ArtisticFindingIdentifier
    ) -> GenerationEngine3ArtisticFinding? {
        findings.first { $0.identifier == identifier }
    }

    /// Whether a finding with the given identifier is present.
    func contains(identifier: GenerationEngine3ArtisticFindingIdentifier) -> Bool {
        finding(for: identifier) != nil
    }

    /// Findings filtered to a single category, in deterministic order.
    func findings(
        in category: GenerationEngine3ArtisticFindingCategory
    ) -> [GenerationEngine3ArtisticFinding] {
        findings.filter { $0.category == category }
    }

    /// Appends an existing finding under collection ownership rules.
    ///
    /// Rejects mismatched context and duplicate identifiers. Re-sorts to
    /// preserve deterministic ordering. Does not invent finding content.
    mutating func append(_ finding: GenerationEngine3ArtisticFinding) throws {
        guard finding.context == context else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Artistic Finding context does not match Artistic Finding collection context."
            )
        }

        guard !contains(identifier: finding.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Artistic Finding identifier already exists in the Artistic Finding collection."
            )
        }

        findings.append(finding)
        findings.sort()

        if finding.ordinal >= nextOrdinal {
            nextOrdinal = finding.ordinal + 1
        }
    }

    /// Records a new Artistic Finding with the next deterministic ordinal.
    ///
    /// Creates an immutable finding bound to this collection’s context.
    @discardableResult
    mutating func record(
        identifier: GenerationEngine3ArtisticFindingIdentifier,
        category: GenerationEngine3ArtisticFindingCategory,
        confidence: GenerationEngine3ArtisticFindingConfidence,
        descriptor: String,
        sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier? = nil
    ) throws -> GenerationEngine3ArtisticFinding {
        let finding = GenerationEngine3ArtisticFinding(
            identifier: identifier,
            category: category,
            confidence: confidence,
            context: context,
            ordinal: nextOrdinal,
            descriptor: descriptor,
            sourceEvidenceIdentifier: sourceEvidenceIdentifier
        )
        try append(finding)
        return finding
    }

    // MARK: - Codable

    private enum CodingKeys: String, CodingKey {
        case context
        case findings
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(GenerationEngine3ArtisticFindingContext.self, forKey: .context)
        let findings = try container.decode(
            [GenerationEngine3ArtisticFinding].self,
            forKey: .findings
        )
        try self.init(context: context, findings: findings)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(findings, forKey: .findings)
    }
}
