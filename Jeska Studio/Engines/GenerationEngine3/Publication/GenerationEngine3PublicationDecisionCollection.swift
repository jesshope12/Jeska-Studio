//
//  GenerationEngine3PublicationDecisionCollection.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Representation Framework collection.
//
//  Append-only, deterministically ordered Publication Decisions for one
//  publication pass. Does not perform publication, export, rendering, or
//  produce generation behaviour.
//

import Foundation

/// Append-only collection of Publication Decisions for one publication pass.
///
/// Owned by Publication. Preserves deterministic ordering and rejects
/// cross-pass / duplicate-identity contamination. Does not publish artwork
/// or populate Canonical Artwork Model facet content.
nonisolated struct GenerationEngine3PublicationDecisionCollection: Sendable, Hashable, Codable {
    /// Domain that owns Publication Decisions.
    static let owningDomain: GenerationEngine3Domain = .publication

    /// Shared lineage context for every decision in this collection.
    let context: GenerationEngine3PublicationDecisionContext

    /// Decisions in deterministic order (ordinal, then identifier).
    private(set) var decisions: [GenerationEngine3PublicationDecision]

    /// Next ordinal to assign when recording through this collection.
    private var nextOrdinal: UInt64

    /// Creates an empty collection for the given publication-pass context.
    init(context: GenerationEngine3PublicationDecisionContext) {
        self.context = context
        self.decisions = []
        self.nextOrdinal = 0
    }

    /// Creates a collection from existing decisions sharing one context.
    ///
    /// Validates context ownership and identifier uniqueness. Stores decisions
    /// in deterministic order.
    init(
        context: GenerationEngine3PublicationDecisionContext,
        decisions: [GenerationEngine3PublicationDecision]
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
    var ordered: [GenerationEngine3PublicationDecision] { decisions }

    /// Returns the decision with the given identifier, if present.
    func decision(
        for identifier: GenerationEngine3PublicationDecisionIdentifier
    ) -> GenerationEngine3PublicationDecision? {
        decisions.first { $0.identifier == identifier }
    }

    /// Whether a decision with the given identifier is present.
    func contains(identifier: GenerationEngine3PublicationDecisionIdentifier) -> Bool {
        decision(for: identifier) != nil
    }

    /// Decisions filtered to a single category, in deterministic order.
    func decisions(
        in category: GenerationEngine3PublicationDecisionCategory
    ) -> [GenerationEngine3PublicationDecision] {
        decisions.filter { $0.category == category }
    }

    /// Appends an existing decision under collection ownership rules.
    ///
    /// Rejects mismatched context and duplicate identifiers. Re-sorts to
    /// preserve deterministic ordering. Does not invent decision content.
    mutating func append(_ decision: GenerationEngine3PublicationDecision) throws {
        guard decision.context == context else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Publication Decision context does not match Publication Decision collection context."
            )
        }

        guard !contains(identifier: decision.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication Decision identifier already exists in the Publication Decision collection."
            )
        }

        decisions.append(decision)
        decisions.sort()

        if decision.ordinal >= nextOrdinal {
            nextOrdinal = decision.ordinal + 1
        }
    }

    /// Records a new Publication Decision with the next deterministic ordinal.
    ///
    /// Creates an immutable decision bound to this collection’s context.
    @discardableResult
    mutating func record(
        identifier: GenerationEngine3PublicationDecisionIdentifier,
        category: GenerationEngine3PublicationDecisionCategory,
        confidence: GenerationEngine3PublicationConfidence,
        descriptor: String,
        sourceAnnotationAndLabelPlanningDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier? = nil,
        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier? = nil
    ) throws -> GenerationEngine3PublicationDecision {
        let decision = GenerationEngine3PublicationDecision(
            identifier: identifier,
            category: category,
            confidence: confidence,
            context: context,
            ordinal: nextOrdinal,
            descriptor: descriptor,
            sourceAnnotationAndLabelPlanningDecisionIdentifier: sourceAnnotationAndLabelPlanningDecisionIdentifier,
            sourceQualityValidationDecisionIdentifier: sourceQualityValidationDecisionIdentifier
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
            GenerationEngine3PublicationDecisionContext.self,
            forKey: .context
        )
        let decisions = try container.decode(
            [GenerationEngine3PublicationDecision].self,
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
