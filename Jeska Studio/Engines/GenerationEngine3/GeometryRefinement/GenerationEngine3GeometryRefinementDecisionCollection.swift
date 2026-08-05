//
//  GenerationEngine3GeometryRefinementDecisionCollection.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Representation Framework collection.
//
//  Append-only, deterministically ordered Geometry Refinement Decisions for
//  one refinement pass. Does not perform refinement, construct regions,
//  or produce generation behaviour.
//

import Foundation

/// Append-only collection of Geometry Refinement Decisions for one refinement pass.
///
/// Owned by Geometry Refinement. Preserves deterministic ordering and rejects
/// cross-pass / duplicate-identity contamination. Does not refine geometry
/// or populate Canonical Artwork Model facet content.
nonisolated struct GenerationEngine3GeometryRefinementDecisionCollection: Sendable, Hashable, Codable {
    /// Domain that owns Geometry Refinement Decisions.
    static let owningDomain: GenerationEngine3Domain = .geometryRefinement

    /// Shared lineage context for every decision in this collection.
    let context: GenerationEngine3GeometryRefinementDecisionContext

    /// Decisions in deterministic order (ordinal, then identifier).
    private(set) var decisions: [GenerationEngine3GeometryRefinementDecision]

    /// Next ordinal to assign when recording through this collection.
    private var nextOrdinal: UInt64

    /// Creates an empty collection for the given refinement-pass context.
    init(context: GenerationEngine3GeometryRefinementDecisionContext) {
        self.context = context
        self.decisions = []
        self.nextOrdinal = 0
    }

    /// Creates a collection from existing decisions sharing one context.
    ///
    /// Validates context ownership and identifier uniqueness. Stores decisions
    /// in deterministic order.
    init(
        context: GenerationEngine3GeometryRefinementDecisionContext,
        decisions: [GenerationEngine3GeometryRefinementDecision]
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
    var ordered: [GenerationEngine3GeometryRefinementDecision] { decisions }

    /// Returns the decision with the given identifier, if present.
    func decision(
        for identifier: GenerationEngine3GeometryRefinementDecisionIdentifier
    ) -> GenerationEngine3GeometryRefinementDecision? {
        decisions.first { $0.identifier == identifier }
    }

    /// Whether a decision with the given identifier is present.
    func contains(identifier: GenerationEngine3GeometryRefinementDecisionIdentifier) -> Bool {
        decision(for: identifier) != nil
    }

    /// Decisions filtered to a single category, in deterministic order.
    func decisions(
        in category: GenerationEngine3GeometryRefinementDecisionCategory
    ) -> [GenerationEngine3GeometryRefinementDecision] {
        decisions.filter { $0.category == category }
    }

    /// Appends an existing decision under collection ownership rules.
    ///
    /// Rejects mismatched context and duplicate identifiers. Re-sorts to
    /// preserve deterministic ordering. Does not invent decision content.
    mutating func append(_ decision: GenerationEngine3GeometryRefinementDecision) throws {
        guard decision.context == context else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Geometry Refinement Decision context does not match Geometry Refinement Decision collection context."
            )
        }

        guard !contains(identifier: decision.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement Decision identifier already exists in the Geometry Refinement Decision collection."
            )
        }

        decisions.append(decision)
        decisions.sort()

        if decision.ordinal >= nextOrdinal {
            nextOrdinal = decision.ordinal + 1
        }
    }

    /// Records a new Geometry Refinement Decision with the next deterministic ordinal.
    ///
    /// Creates an immutable decision bound to this collection’s context.
    @discardableResult
    mutating func record(
        identifier: GenerationEngine3GeometryRefinementDecisionIdentifier,
        category: GenerationEngine3GeometryRefinementDecisionCategory,
        confidence: GenerationEngine3GeometryRefinementConfidence,
        descriptor: String,
        sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier? = nil
    ) throws -> GenerationEngine3GeometryRefinementDecision {
        let decision = GenerationEngine3GeometryRefinementDecision(
            identifier: identifier,
            category: category,
            confidence: confidence,
            context: context,
            ordinal: nextOrdinal,
            descriptor: descriptor,
            sourceRegionConstructionDecisionIdentifier: sourceRegionConstructionDecisionIdentifier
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
            GenerationEngine3GeometryRefinementDecisionContext.self,
            forKey: .context
        )
        let decisions = try container.decode(
            [GenerationEngine3GeometryRefinementDecision].self,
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
