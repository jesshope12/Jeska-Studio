//
//  GenerationEngine3PlanningDecisionCollection.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Plan Framework collection.
//
//  Append-only, deterministically ordered Planning Decisions for one
//  planning pass. Does not perform planning, produce regions, geometry,
//  or Artwork Authoring.
//

import Foundation

/// Append-only collection of Planning Decisions for one planning pass.
///
/// Owned by Artwork Planning. Preserves deterministic ordering and rejects
/// cross-pass / duplicate-identity contamination. Does not plan strategies
/// or populate Canonical Artwork Model facet content.
nonisolated struct GenerationEngine3PlanningDecisionCollection: Sendable, Hashable, Codable {
    /// Domain that owns Planning Decisions.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Shared lineage context for every decision in this collection.
    let context: GenerationEngine3PlanningDecisionContext

    /// Decisions in deterministic order (ordinal, then identifier).
    private(set) var decisions: [GenerationEngine3PlanningDecision]

    /// Next ordinal to assign when recording through this collection.
    private var nextOrdinal: UInt64

    /// Creates an empty collection for the given planning-pass context.
    init(context: GenerationEngine3PlanningDecisionContext) {
        self.context = context
        self.decisions = []
        self.nextOrdinal = 0
    }

    /// Creates a collection from existing decisions sharing one context.
    ///
    /// Validates context ownership and identifier uniqueness. Stores decisions
    /// in deterministic order.
    init(
        context: GenerationEngine3PlanningDecisionContext,
        decisions: [GenerationEngine3PlanningDecision]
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
    var ordered: [GenerationEngine3PlanningDecision] { decisions }

    /// Returns the decision with the given identifier, if present.
    func decision(
        for identifier: GenerationEngine3PlanningDecisionIdentifier
    ) -> GenerationEngine3PlanningDecision? {
        decisions.first { $0.identifier == identifier }
    }

    /// Whether a decision with the given identifier is present.
    func contains(identifier: GenerationEngine3PlanningDecisionIdentifier) -> Bool {
        decision(for: identifier) != nil
    }

    /// Decisions filtered to a single category, in deterministic order.
    func decisions(
        in category: GenerationEngine3PlanningDecisionCategory
    ) -> [GenerationEngine3PlanningDecision] {
        decisions.filter { $0.category == category }
    }

    /// Appends an existing decision under collection ownership rules.
    ///
    /// Rejects mismatched context and duplicate identifiers. Re-sorts to
    /// preserve deterministic ordering. Does not invent decision content.
    mutating func append(_ decision: GenerationEngine3PlanningDecision) throws {
        guard decision.context == context else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Planning Decision context does not match Planning Decision collection context."
            )
        }

        guard !contains(identifier: decision.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Planning Decision identifier already exists in the Planning Decision collection."
            )
        }

        decisions.append(decision)
        decisions.sort()

        if decision.ordinal >= nextOrdinal {
            nextOrdinal = decision.ordinal + 1
        }
    }

    /// Records a new Planning Decision with the next deterministic ordinal.
    ///
    /// Creates an immutable decision bound to this collection’s context.
    @discardableResult
    mutating func record(
        identifier: GenerationEngine3PlanningDecisionIdentifier,
        category: GenerationEngine3PlanningDecisionCategory,
        confidence: GenerationEngine3PlanningConfidence,
        descriptor: String,
        sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier? = nil
    ) throws -> GenerationEngine3PlanningDecision {
        let decision = GenerationEngine3PlanningDecision(
            identifier: identifier,
            category: category,
            confidence: confidence,
            context: context,
            ordinal: nextOrdinal,
            descriptor: descriptor,
            sourceFindingIdentifier: sourceFindingIdentifier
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
            GenerationEngine3PlanningDecisionContext.self,
            forKey: .context
        )
        let decisions = try container.decode(
            [GenerationEngine3PlanningDecision].self,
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
