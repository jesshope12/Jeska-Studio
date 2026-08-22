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

    /// Insertion-order storage. Not the public ordering authority.
    private var storedDecisions: [GenerationEngine3PaintabilityEvaluationDecision]

    /// Identifier → index in `storedDecisions`.
    ///
    /// Acceleration only. Deterministic order remains `ordered` / Comparable.
    /// Duplicate rejection and fail-closed lookup consult this map, then return
    /// the stored decision body. The map is never encoded and is not a separate
    /// semantic authority.
    private var identifierIndex: [GenerationEngine3PaintabilityEvaluationDecisionIdentifier: Int]

    /// Next ordinal to assign when recording through this collection.
    private var nextOrdinal: UInt64

    /// Creates an empty collection for the given evaluation-pass context.
    init(context: GenerationEngine3PaintabilityEvaluationDecisionContext) {
        self.context = context
        self.storedDecisions = []
        self.identifierIndex = [:]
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
        self.storedDecisions = []
        self.identifierIndex = [:]
        self.nextOrdinal = 0

        for decision in decisions {
            try append(decision)
        }
    }

    /// Number of recorded decisions.
    var count: Int { storedDecisions.count }

    /// Whether the collection contains no decisions.
    var isEmpty: Bool { storedDecisions.isEmpty }

    /// Decisions in deterministic order (ordinal, then identifier).
    ///
    /// Public storage alias of `ordered`. Ordering is materialised when observed,
    /// not after every append.
    var decisions: [GenerationEngine3PaintabilityEvaluationDecision] { ordered }

    /// Decisions in deterministic order (ordinal, then identifier).
    var ordered: [GenerationEngine3PaintabilityEvaluationDecision] {
        #if DEBUG
        return GenerationEngine3PaintabilityCollectionProbe.recordOrderedMaterialisation {
            storedDecisions.sorted()
        }
        #else
        return storedDecisions.sorted()
        #endif
    }

    /// Returns the decision with the given identifier, if present.
    func decision(
        for identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    ) -> GenerationEngine3PaintabilityEvaluationDecision? {
        #if DEBUG
        GenerationEngine3PaintabilityCollectionProbe.recordLookup()
        #endif
        guard let index = identifierIndex[identifier] else { return nil }
        return storedDecisions[index]
    }

    /// Whether a decision with the given identifier is present.
    func contains(identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier) -> Bool {
        decision(for: identifier) != nil
    }

    /// Decisions filtered to a single category, in deterministic order.
    func decisions(
        in category: GenerationEngine3PaintabilityEvaluationDecisionCategory
    ) -> [GenerationEngine3PaintabilityEvaluationDecision] {
        ordered.filter { $0.category == category }
    }

    /// Appends an existing decision under collection ownership rules.
    ///
    /// Rejects mismatched context and duplicate identifiers. Does not invent
    /// decision content.
    ///
    /// Duplicate-identifier semantics (preserved exactly):
    /// - a second append/record with an existing identifier fails closed
    ///   (`contractUnmet`)
    /// - the existing decision body is not overwritten or discarded
    /// - the duplicate is not inserted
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

        identifierIndex[decision.identifier] = storedDecisions.count
        storedDecisions.append(decision)
        #if DEBUG
        GenerationEngine3PaintabilityCollectionProbe.recordAppend()
        #endif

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

    // MARK: - Equatable / Hashable

    /// Equality is by context, deterministic ordered decisions, and next ordinal.
    /// The identifier index is an acceleration structure and is not compared.
    static func == (
        lhs: GenerationEngine3PaintabilityEvaluationDecisionCollection,
        rhs: GenerationEngine3PaintabilityEvaluationDecisionCollection
    ) -> Bool {
        lhs.context == rhs.context
            && lhs.nextOrdinal == rhs.nextOrdinal
            && lhs.ordered == rhs.ordered
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(context)
        hasher.combine(nextOrdinal)
        hasher.combine(ordered)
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
        try container.encode(ordered, forKey: .decisions)
    }
}

#if DEBUG
/// DEBUG-only accounting for identifier lookups, appends, and ordered materialisation.
/// Does not change production collection behaviour.
nonisolated enum GenerationEngine3PaintabilityCollectionProbe {
    private static let lock = NSLock()
    private static var appendCount = 0
    private static var lookupCount = 0
    private static var sortCount = 0
    private static var sortSeconds: CFAbsoluteTime = 0

    static func reset() {
        lock.lock()
        appendCount = 0
        lookupCount = 0
        sortCount = 0
        sortSeconds = 0
        lock.unlock()
    }

    static func recordLookup() {
        lock.lock()
        lookupCount += 1
        lock.unlock()
    }

    static func recordAppend() {
        lock.lock()
        appendCount += 1
        lock.unlock()
    }

    static func recordOrderedMaterialisation<T>(_ materialise: () -> T) -> T {
        lock.lock()
        sortCount += 1
        lock.unlock()
        let started = CFAbsoluteTimeGetCurrent()
        let value = materialise()
        let elapsed = CFAbsoluteTimeGetCurrent() - started
        lock.lock()
        sortSeconds += elapsed
        lock.unlock()
        return value
    }

    static func snapshot() -> String {
        lock.lock()
        defer { lock.unlock() }
        return "appends=\(appendCount) indexedLookups=\(lookupCount) orderedMaterialisations=\(sortCount) sort=\(Int((sortSeconds * 1000).rounded()))ms"
    }
}
#endif
