//
//  GenerationEngine3VisualEvidenceCollection.swift
//  Jeska Studio
//
//  Generation Engine 3 — Visual Evidence Framework collection.
//
//  Append-only, deterministically ordered Visual Evidence for one evidence
//  pass. Does not perform analysis, create Artistic Findings, or mutate the
//  Artwork Plan.
//

import Foundation

/// Append-only collection of Visual Evidence for one evidence pass.
///
/// Owned by Visual Analysis under Scene Understanding facet ownership rules.
/// Preserves deterministic ordering and rejects cross-pass / duplicate-identity
/// contamination. Does not inspect imagery or populate Canonical Artwork Model
/// facet content.
nonisolated struct GenerationEngine3VisualEvidenceCollection: Sendable, Hashable, Codable {
    /// Domain that owns Visual Evidence structuring.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Shared lineage context for every evidence record in this collection.
    let context: GenerationEngine3VisualEvidenceContext

    /// Evidence records in deterministic order (ordinal, then identifier).
    private(set) var evidence: [GenerationEngine3VisualEvidence]

    /// Next ordinal to assign when recording through this collection.
    private var nextOrdinal: UInt64

    /// Creates an empty collection for the given evidence-pass context.
    init(context: GenerationEngine3VisualEvidenceContext) {
        self.context = context
        self.evidence = []
        self.nextOrdinal = 0
    }

    /// Creates a collection from existing evidence sharing one context.
    ///
    /// Validates context ownership and identifier uniqueness. Stores evidence
    /// in deterministic order.
    init(
        context: GenerationEngine3VisualEvidenceContext,
        evidence: [GenerationEngine3VisualEvidence]
    ) throws {
        self.context = context
        self.evidence = []
        self.nextOrdinal = 0

        for item in evidence {
            try append(item)
        }
    }

    /// Number of recorded evidence items.
    var count: Int { evidence.count }

    /// Whether the collection contains no evidence.
    var isEmpty: Bool { evidence.isEmpty }

    /// Evidence in deterministic order.
    ///
    /// Alias of stored order — storage is kept sorted after every mutation.
    var ordered: [GenerationEngine3VisualEvidence] { evidence }

    /// Returns the evidence with the given identifier, if present.
    func evidence(
        for identifier: GenerationEngine3VisualEvidenceIdentifier
    ) -> GenerationEngine3VisualEvidence? {
        evidence.first { $0.identifier == identifier }
    }

    /// Whether evidence with the given identifier is present.
    func contains(identifier: GenerationEngine3VisualEvidenceIdentifier) -> Bool {
        evidence(for: identifier) != nil
    }

    /// Evidence filtered to a single category, in deterministic order.
    func evidence(
        in category: GenerationEngine3VisualEvidenceCategory
    ) -> [GenerationEngine3VisualEvidence] {
        evidence.filter { $0.category == category }
    }

    /// Appends an existing evidence record under collection ownership rules.
    ///
    /// Rejects mismatched context and duplicate identifiers. Re-sorts to
    /// preserve deterministic ordering. Does not invent evidence content.
    mutating func append(_ item: GenerationEngine3VisualEvidence) throws {
        guard item.context == context else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Visual Evidence context does not match Visual Evidence collection context."
            )
        }

        guard !contains(identifier: item.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual Evidence identifier already exists in the Visual Evidence collection."
            )
        }

        evidence.append(item)
        evidence.sort()

        if item.ordinal >= nextOrdinal {
            nextOrdinal = item.ordinal + 1
        }
    }

    /// Records new Visual Evidence with the next deterministic ordinal.
    ///
    /// Creates an immutable evidence record bound to this collection’s context.
    @discardableResult
    mutating func record(
        identifier: GenerationEngine3VisualEvidenceIdentifier,
        category: GenerationEngine3VisualEvidenceCategory,
        confidence: GenerationEngine3VisualEvidenceConfidence,
        descriptor: String,
        sourceObservationIdentifier: GenerationEngine3ObservationIdentifier? = nil
    ) throws -> GenerationEngine3VisualEvidence {
        let item = GenerationEngine3VisualEvidence(
            identifier: identifier,
            category: category,
            confidence: confidence,
            context: context,
            ordinal: nextOrdinal,
            descriptor: descriptor,
            sourceObservationIdentifier: sourceObservationIdentifier
        )
        try append(item)
        return item
    }

    // MARK: - Codable

    private enum CodingKeys: String, CodingKey {
        case context
        case evidence
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(GenerationEngine3VisualEvidenceContext.self, forKey: .context)
        let evidence = try container.decode(
            [GenerationEngine3VisualEvidence].self,
            forKey: .evidence
        )
        try self.init(context: context, evidence: evidence)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(evidence, forKey: .evidence)
    }
}
