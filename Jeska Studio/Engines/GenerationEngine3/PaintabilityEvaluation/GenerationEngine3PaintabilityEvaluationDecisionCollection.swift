//
//  GenerationEngine3PaintabilityEvaluationDecisionCollection.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Representation Framework collection.
//
//  Append-only, deterministically ordered Paintability Evaluation Decisions for
//  one evaluation pass. Does not perform evaluation, refine geometry,
//  or produce generation behaviour.
//

import Foundation

/// Append-only collection of Paintability Evaluation Decisions for one evaluation pass.
///
/// Owned by Paintability Evaluation. Preserves deterministic ordering and rejects
/// cross-pass / duplicate-identity contamination. Does not evaluate paintability
/// or populate Canonical Artwork Model facet content.
nonisolated struct GenerationEngine3PaintabilityEvaluationDecisionCollection: Sendable, Hashable, Codable {
    /// Domain that owns Paintability Evaluation Decisions.
    static let owningDomain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Shared lineage context for every decision in this collection.
    let context: GenerationEngine3PaintabilityEvaluationDecisionContext

    /// Decisions in deterministic order (ordinal, then identifier).
    private(set) var decisions: [GenerationEngine3PaintabilityEvaluationDecision]

    /// Next ordinal to assign when recording through this collection.
    private var nextOrdinal: UInt64

    /// Creates an empty collection for the given evaluation-pass context.
    init(context: GenerationEngine3PaintabilityEvaluationDecisionContext) {
        self.context = context
        self.decisions = []
        self.nextOrdinal = 0
    }

    /// Creates a collection from existing decisions sharing one context.
    ///
    /// Validates context ownership and identifier uniqueness. Stores decisions
    /// in deterministic order.
    init(
        context: GenerationEngine3PaintabilityEvaluationDecisionContext,
        decisions: [GenerationEngine3PaintabilityEvaluationDecision]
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
    var ordered: [GenerationEngine3PaintabilityEvaluationDecision] { decisions }

    /// Returns the decision with the given identifier, if present.
    func decision(
        for identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    ) -> GenerationEngine3PaintabilityEvaluationDecision? {
        decisions.first { $0.identifier == identifier }
    }

    /// Whether a decision with the given identifier is present.
    func contains(identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier) -> Bool {
        decision(for: identifier) != nil
    }

    /// Decisions filtered to a single category, in deterministic order.
    func decisions(
        in category: GenerationEngine3PaintabilityEvaluationDecisionCategory
    ) -> [GenerationEngine3PaintabilityEvaluationDecision] {
        decisions.filter { $0.category == category }
    }

    /// Appends an existing decision under collection ownership rules.
    ///
    /// Rejects mismatched context and duplicate identifiers. Re-sorts to
    /// preserve deterministic ordering. Does not invent decision content.
    mutating func append(_ decision: GenerationEngine3PaintabilityEvaluationDecision) throws {
        guard decision.context == context else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation Decision context does not match Paintability Evaluation Decision collection context."
            )
        }

        guard !contains(identifier: decision.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation Decision identifier already exists in the Paintability Evaluation Decision collection."
            )
        }

        decisions.append(decision)
        decisions.sort()

        if decision.ordinal >= nextOrdinal {
            nextOrdinal = decision.ordinal + 1
        }
    }

    /// Records a new Paintability Evaluation Decision with the next deterministic ordinal.
    ///
    /// Creates an immutable decision bound to this collection’s context.
    @discardableResult
    mutating func record(
        identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier,
        category: GenerationEngine3PaintabilityEvaluationDecisionCategory,
        confidence: GenerationEngine3PaintabilityEvaluationConfidence,
        descriptor: String,
        sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier? = nil
    ) throws -> GenerationEngine3PaintabilityEvaluationDecision {
        let decision = GenerationEngine3PaintabilityEvaluationDecision(
            identifier: identifier,
            category: category,
            confidence: confidence,
            context: context,
            ordinal: nextOrdinal,
            descriptor: descriptor,
            sourceGeometryRefinementDecisionIdentifier: sourceGeometryRefinementDecisionIdentifier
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
            GenerationEngine3PaintabilityEvaluationDecisionContext.self,
            forKey: .context
        )
        let decisions = try container.decode(
            [GenerationEngine3PaintabilityEvaluationDecision].self,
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
