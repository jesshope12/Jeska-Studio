//
//  GenerationEngine3AnnotationAndLabelPlanningDecisionCollection.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Representation Framework collection.
//
//  Append-only, deterministically ordered Annotation & Label Planning Decisions for
//  one planning pass. Does not perform planning, place labels, detect collisions,
//  or produce generation behaviour.
//

import Foundation

/// Append-only collection of Annotation & Label Planning Decisions for one planning pass.
///
/// Owned by Annotation & Label Planning. Preserves deterministic ordering and rejects
/// cross-pass / duplicate-identity contamination. Does not plan annotations
/// or populate Canonical Artwork Model facet content.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningDecisionCollection: Sendable, Hashable, Codable {
    /// Domain that owns Annotation & Label Planning Decisions.
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    /// Shared lineage context for every decision in this collection.
    let context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext

    /// Decisions in deterministic order (ordinal, then identifier).
    private(set) var decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision]

    /// Next ordinal to assign when recording through this collection.
    private var nextOrdinal: UInt64

    /// Creates an empty collection for the given planning-pass context.
    init(context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext) {
        self.context = context
        self.decisions = []
        self.nextOrdinal = 0
    }

    /// Creates a collection from existing decisions sharing one context.
    ///
    /// Validates context ownership and identifier uniqueness. Stores decisions
    /// in deterministic order.
    init(
        context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision]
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
    var ordered: [GenerationEngine3AnnotationAndLabelPlanningDecision] { decisions }

    /// Returns the decision with the given identifier, if present.
    func decision(
        for identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    ) -> GenerationEngine3AnnotationAndLabelPlanningDecision? {
        decisions.first { $0.identifier == identifier }
    }

    /// Whether a decision with the given identifier is present.
    func contains(identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier) -> Bool {
        decision(for: identifier) != nil
    }

    /// Decisions filtered to a single category, in deterministic order.
    func decisions(
        in category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory
    ) -> [GenerationEngine3AnnotationAndLabelPlanningDecision] {
        decisions.filter { $0.category == category }
    }

    /// Appends an existing decision under collection ownership rules.
    ///
    /// Rejects mismatched context and duplicate identifiers. Re-sorts to
    /// preserve deterministic ordering. Does not invent decision content.
    mutating func append(_ decision: GenerationEngine3AnnotationAndLabelPlanningDecision) throws {
        guard decision.context == context else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Annotation & Label Planning Decision context does not match Annotation & Label Planning Decision collection context."
            )
        }

        guard !contains(identifier: decision.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning Decision identifier already exists in the Annotation & Label Planning Decision collection."
            )
        }

        decisions.append(decision)
        decisions.sort()

        if decision.ordinal >= nextOrdinal {
            nextOrdinal = decision.ordinal + 1
        }
    }

    /// Records a new Annotation & Label Planning Decision with the next deterministic ordinal.
    ///
    /// Creates an immutable decision bound to this collection’s context.
    @discardableResult
    mutating func record(
        identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier,
        category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        descriptor: String,
        labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation? = nil,
        labelPlacement: GenerationEngine3AnnotationAndLabelPlanningLabelPlacement? = nil,
        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier? = nil
    ) throws -> GenerationEngine3AnnotationAndLabelPlanningDecision {
        let decision = GenerationEngine3AnnotationAndLabelPlanningDecision(
            identifier: identifier,
            category: category,
            confidence: confidence,
            context: context,
            ordinal: nextOrdinal,
            descriptor: descriptor,
            labelAssociation: labelAssociation,
            labelPlacement: labelPlacement,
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
            GenerationEngine3AnnotationAndLabelPlanningDecisionContext.self,
            forKey: .context
        )
        let decisions = try container.decode(
            [GenerationEngine3AnnotationAndLabelPlanningDecision].self,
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
