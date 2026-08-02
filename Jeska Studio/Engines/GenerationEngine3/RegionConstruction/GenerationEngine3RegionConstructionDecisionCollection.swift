//
//  GenerationEngine3RegionConstructionDecisionCollection.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Model Framework collection.
//
//  Append-only, deterministically ordered Region Construction Decisions for
//  one construction pass. Does not perform construction, refine geometry,
//  or produce generation behaviour.
//

import Foundation

/// Append-only collection of Region Construction Decisions for one construction pass.
///
/// Owned by Region Construction. Preserves deterministic ordering and rejects
/// cross-pass / duplicate-identity contamination. Does not construct regions
/// or populate Canonical Artwork Model facet content.
nonisolated struct GenerationEngine3RegionConstructionDecisionCollection: Sendable, Hashable, Codable {
    /// Domain that owns Region Construction Decisions.
    static let owningDomain: GenerationEngine3Domain = .regionConstruction

    /// Shared lineage context for every decision in this collection.
    let context: GenerationEngine3RegionConstructionDecisionContext

    /// Decisions in deterministic order (ordinal, then identifier).
    private(set) var decisions: [GenerationEngine3RegionConstructionDecision]

    /// Next ordinal to assign when recording through this collection.
    private var nextOrdinal: UInt64

    /// Creates an empty collection for the given construction-pass context.
    init(context: GenerationEngine3RegionConstructionDecisionContext) {
        self.context = context
        self.decisions = []
        self.nextOrdinal = 0
    }

    /// Creates a collection from existing decisions sharing one context.
    ///
    /// Validates context ownership and identifier uniqueness. Stores decisions
    /// in deterministic order.
    init(
        context: GenerationEngine3RegionConstructionDecisionContext,
        decisions: [GenerationEngine3RegionConstructionDecision]
    ) throws {
        self.context = context
        self.decisions = []
        self.nextOrdinal = 0

        for decision in decisions {
            try append(decision)
        }
    }

    /// Number of recorded decisions.
    var count: Int { decisions.count }

    /// Whether the collection contains no decisions.
    var isEmpty: Bool { decisions.isEmpty }

    /// Decisions in deterministic order.
    ///
    /// Alias of stored order — storage is kept sorted after every mutation.
    var ordered: [GenerationEngine3RegionConstructionDecision] { decisions }

    /// Returns the decision with the given identifier, if present.
    func decision(
        for identifier: GenerationEngine3RegionConstructionDecisionIdentifier
    ) -> GenerationEngine3RegionConstructionDecision? {
        decisions.first { $0.identifier == identifier }
    }

    /// Whether a decision with the given identifier is present.
    func contains(identifier: GenerationEngine3RegionConstructionDecisionIdentifier) -> Bool {
        decision(for: identifier) != nil
    }

    /// Decisions filtered to a single category, in deterministic order.
    func decisions(
        in category: GenerationEngine3RegionConstructionDecisionCategory
    ) -> [GenerationEngine3RegionConstructionDecision] {
        decisions.filter { $0.category == category }
    }

    /// Appends an existing decision under collection ownership rules.
    ///
    /// Rejects mismatched context and duplicate identifiers. Re-sorts to
    /// preserve deterministic ordering. Does not invent decision content.
    mutating func append(_ decision: GenerationEngine3RegionConstructionDecision) throws {
        guard decision.context == context else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Region Construction Decision context does not match Region Construction Decision collection context."
            )
        }

        guard !contains(identifier: decision.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Region Construction Decision identifier already exists in the Region Construction Decision collection."
            )
        }

        decisions.append(decision)
        decisions.sort()

        if decision.ordinal >= nextOrdinal {
            nextOrdinal = decision.ordinal + 1
        }
    }

    /// Records a new Region Construction Decision with the next deterministic ordinal.
    ///
    /// Creates an immutable decision bound to this collection’s context.
    @discardableResult
    mutating func record(
        identifier: GenerationEngine3RegionConstructionDecisionIdentifier,
        category: GenerationEngine3RegionConstructionDecisionCategory,
        confidence: GenerationEngine3RegionConstructionConfidence,
        descriptor: String,
        sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier? = nil
    ) throws -> GenerationEngine3RegionConstructionDecision {
        let decision = GenerationEngine3RegionConstructionDecision(
            identifier: identifier,
            category: category,
            confidence: confidence,
            context: context,
            ordinal: nextOrdinal,
            descriptor: descriptor,
            sourceAuthoringDecisionIdentifier: sourceAuthoringDecisionIdentifier
        )
        try append(decision)
        return decision
    }

    // MARK: - Codable

    private enum CodingKeys: String, CodingKey {
        case context
        case decisions
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(
            GenerationEngine3RegionConstructionDecisionContext.self,
            forKey: .context
        )
        let decisions = try container.decode(
            [GenerationEngine3RegionConstructionDecision].self,
            forKey: .decisions
        )
        try self.init(context: context, decisions: decisions)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(decisions, forKey: .decisions)
    }
}
