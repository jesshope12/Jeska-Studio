//
//  GenerationEngine3AuthoringDecisionCollection.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Representation Framework collection.
//
//  Append-only, deterministically ordered Authoring Decisions for one
//  authoring pass. Does not perform authoring, produce regions, geometry,
//  or generation behaviour.
//

import Foundation

/// Append-only collection of Authoring Decisions for one authoring pass.
///
/// Owned by Artwork Authoring. Preserves deterministic ordering and rejects
/// cross-pass / duplicate-identity contamination. Does not author strategies
/// or populate Canonical Artwork Model facet content.
nonisolated struct GenerationEngine3AuthoringDecisionCollection: Sendable, Hashable, Codable {
    /// Domain that owns Authoring Decisions.
    static let owningDomain: GenerationEngine3Domain = .artworkAuthoring

    /// Shared lineage context for every decision in this collection.
    let context: GenerationEngine3AuthoringDecisionContext

    /// Decisions in deterministic order (ordinal, then identifier).
    private(set) var decisions: [GenerationEngine3AuthoringDecision]

    /// Next ordinal to assign when recording through this collection.
    private var nextOrdinal: UInt64

    /// Creates an empty collection for the given authoring-pass context.
    init(context: GenerationEngine3AuthoringDecisionContext) {
        self.context = context
        self.decisions = []
        self.nextOrdinal = 0
    }

    /// Creates a collection from existing decisions sharing one context.
    ///
    /// Validates context ownership and identifier uniqueness. Stores decisions
    /// in deterministic order.
    init(
        context: GenerationEngine3AuthoringDecisionContext,
        decisions: [GenerationEngine3AuthoringDecision]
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
    var ordered: [GenerationEngine3AuthoringDecision] { decisions }

    /// Returns the decision with the given identifier, if present.
    func decision(
        for identifier: GenerationEngine3AuthoringDecisionIdentifier
    ) -> GenerationEngine3AuthoringDecision? {
        decisions.first { $0.identifier == identifier }
    }

    /// Whether a decision with the given identifier is present.
    func contains(identifier: GenerationEngine3AuthoringDecisionIdentifier) -> Bool {
        decision(for: identifier) != nil
    }

    /// Decisions filtered to a single category, in deterministic order.
    func decisions(
        in category: GenerationEngine3AuthoringDecisionCategory
    ) -> [GenerationEngine3AuthoringDecision] {
        decisions.filter { $0.category == category }
    }

    /// Appends an existing decision under collection ownership rules.
    ///
    /// Rejects mismatched context and duplicate identifiers. Re-sorts to
    /// preserve deterministic ordering. Does not invent decision content.
    mutating func append(_ decision: GenerationEngine3AuthoringDecision) throws {
        guard decision.context == context else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Authoring Decision context does not match Authoring Decision collection context."
            )
        }

        guard !contains(identifier: decision.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Authoring Decision identifier already exists in the Authoring Decision collection."
            )
        }

        decisions.append(decision)
        decisions.sort()

        if decision.ordinal >= nextOrdinal {
            nextOrdinal = decision.ordinal + 1
        }
    }

    /// Records a new Authoring Decision with the next deterministic ordinal.
    ///
    /// Creates an immutable decision bound to this collection’s context.
    @discardableResult
    mutating func record(
        identifier: GenerationEngine3AuthoringDecisionIdentifier,
        category: GenerationEngine3AuthoringDecisionCategory,
        confidence: GenerationEngine3AuthoringConfidence,
        descriptor: String,
        sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier? = nil
    ) throws -> GenerationEngine3AuthoringDecision {
        let decision = GenerationEngine3AuthoringDecision(
            identifier: identifier,
            category: category,
            confidence: confidence,
            context: context,
            ordinal: nextOrdinal,
            descriptor: descriptor,
            sourcePlanningDecisionIdentifier: sourcePlanningDecisionIdentifier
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
            GenerationEngine3AuthoringDecisionContext.self,
            forKey: .context
        )
        let decisions = try container.decode(
            [GenerationEngine3AuthoringDecision].self,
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
