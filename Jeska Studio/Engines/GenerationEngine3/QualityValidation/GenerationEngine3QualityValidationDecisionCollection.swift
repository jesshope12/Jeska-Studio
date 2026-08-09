//
//  GenerationEngine3QualityValidationDecisionCollection.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Representation Framework collection.
//
//  Append-only, deterministically ordered Quality Validation Decisions for
//  one validation pass. Does not perform validation, evaluate paintability,
//  plan annotation, or produce generation behaviour.
//

import Foundation

/// Append-only collection of Quality Validation Decisions for one validation pass.
///
/// Owned by Quality Validation. Preserves deterministic ordering and rejects
/// cross-pass / duplicate-identity contamination. Does not validate quality
/// or populate Canonical Artwork Model facet content.
nonisolated struct GenerationEngine3QualityValidationDecisionCollection: Sendable, Hashable, Codable {
    /// Domain that owns Quality Validation Decisions.
    static let owningDomain: GenerationEngine3Domain = .qualityValidation

    /// Shared lineage context for every decision in this collection.
    let context: GenerationEngine3QualityValidationDecisionContext

    /// Decisions in deterministic order (ordinal, then identifier).
    private(set) var decisions: [GenerationEngine3QualityValidationDecision]

    /// Next ordinal to assign when recording through this collection.
    private var nextOrdinal: UInt64

    /// Creates an empty collection for the given validation-pass context.
    init(context: GenerationEngine3QualityValidationDecisionContext) {
        self.context = context
        self.decisions = []
        self.nextOrdinal = 0
    }

    /// Creates a collection from existing decisions sharing one context.
    ///
    /// Validates context ownership and identifier uniqueness. Stores decisions
    /// in deterministic order.
    init(
        context: GenerationEngine3QualityValidationDecisionContext,
        decisions: [GenerationEngine3QualityValidationDecision]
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
    var ordered: [GenerationEngine3QualityValidationDecision] { decisions }

    /// Returns the decision with the given identifier, if present.
    func decision(
        for identifier: GenerationEngine3QualityValidationDecisionIdentifier
    ) -> GenerationEngine3QualityValidationDecision? {
        decisions.first { $0.identifier == identifier }
    }

    /// Whether a decision with the given identifier is present.
    func contains(identifier: GenerationEngine3QualityValidationDecisionIdentifier) -> Bool {
        decision(for: identifier) != nil
    }

    /// Decisions filtered to a single category, in deterministic order.
    func decisions(
        in category: GenerationEngine3QualityValidationDecisionCategory
    ) -> [GenerationEngine3QualityValidationDecision] {
        decisions.filter { $0.category == category }
    }

    /// Appends an existing decision under collection ownership rules.
    ///
    /// Rejects mismatched context and duplicate identifiers. Re-sorts to
    /// preserve deterministic ordering. Does not invent decision content.
    mutating func append(_ decision: GenerationEngine3QualityValidationDecision) throws {
        guard decision.context == context else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation Decision context does not match Quality Validation Decision collection context."
            )
        }

        guard !contains(identifier: decision.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation Decision identifier already exists in the Quality Validation Decision collection."
            )
        }

        decisions.append(decision)
        decisions.sort()

        if decision.ordinal >= nextOrdinal {
            nextOrdinal = decision.ordinal + 1
        }
    }

    /// Records a new Quality Validation Decision with the next deterministic ordinal.
    ///
    /// Creates an immutable decision bound to this collection’s context.
    @discardableResult
    mutating func record(
        identifier: GenerationEngine3QualityValidationDecisionIdentifier,
        category: GenerationEngine3QualityValidationDecisionCategory,
        confidence: GenerationEngine3QualityValidationConfidence,
        descriptor: String,
        sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier? = nil
    ) throws -> GenerationEngine3QualityValidationDecision {
        let decision = GenerationEngine3QualityValidationDecision(
            identifier: identifier,
            category: category,
            confidence: confidence,
            context: context,
            ordinal: nextOrdinal,
            descriptor: descriptor,
            sourcePaintabilityEvaluationDecisionIdentifier: sourcePaintabilityEvaluationDecisionIdentifier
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
            GenerationEngine3QualityValidationDecisionContext.self,
            forKey: .context
        )
        let decisions = try container.decode(
            [GenerationEngine3QualityValidationDecision].self,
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
