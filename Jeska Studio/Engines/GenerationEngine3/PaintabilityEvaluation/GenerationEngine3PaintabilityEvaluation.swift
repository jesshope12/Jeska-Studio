//
//  GenerationEngine3PaintabilityEvaluation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Representation Framework representation record.
//
//  Organised Paintability Evaluation Decisions forming one coherent Paintability
//  Evaluation. Does not perform evaluation, refine geometry, validate quality,
//  or produce generation behaviour.
//

import Foundation

/// Organised Paintability Evaluation assembled from a Paintability Evaluation Decision Collection.
///
/// Answers only how Paintability Evaluation Decisions are organised as one coherent
/// Paintability Evaluation for Quality Validation. Does not perform evaluation
/// strategies, mutate Canonical Artwork Model facets, or advance lifecycle.
nonisolated struct GenerationEngine3PaintabilityEvaluation: Sendable, Hashable, Codable {
    /// Domain that owns Paintability Evaluation.
    static let owningDomain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Shared lineage context preserved from the Paintability Evaluation Decision Collection.
    let context: GenerationEngine3PaintabilityEvaluationDecisionContext

    /// Paintability Evaluation group kinds organised in deterministic policy order.
    let groups: [GenerationEngine3PaintabilityEvaluationDecisionGroup]

    /// Paintability Evaluation Decisions that populate and explain this Paintability Evaluation.
    ///
    /// Flattened from `groups` in group order when groups are present,
    /// otherwise the supplied collection. Same decision records — not newly created.
    let decisions: GenerationEngine3PaintabilityEvaluationDecisionCollection

    /// Aggregate Paintability Evaluation Confidence for this Paintability Evaluation.
    let evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence

    /// Explicit evaluative state for this Paintability Evaluation.
    let evaluationState: GenerationEngine3PaintabilityEvaluationState

    /// Creates Paintability Evaluation from organised Paintability Evaluation Decision groups.
    ///
    /// Fail-closed when any group decision context does not match the
    /// Paintability Evaluation context. Does not create new Paintability Evaluation Decisions.
    init(
        context: GenerationEngine3PaintabilityEvaluationDecisionContext,
        groups: [GenerationEngine3PaintabilityEvaluationDecisionGroup],
        evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence,
        evaluationState: GenerationEngine3PaintabilityEvaluationState
    ) throws {
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        try GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationAssembly.evaluationInit.groupAppend"
        ) {
            for group in groups {
                for decision in group.decisions {
                    guard decision.context == context else {
                        throw GenerationEngine3ContractError(
                            domain: .paintabilityEvaluation,
                            kind: .ownershipViolation,
                            detail: "Paintability Evaluation context does not match Paintability Evaluation Decision context in group \(group.kind.rawValue)."
                        )
                    }
                    try collection.append(decision)
                }
            }
        }

        self.init(
            context: context,
            groups: groups,
            decisions: collection,
            evaluationConfidence: evaluationConfidence,
            evaluationState: evaluationState
        )
    }

    /// Creates Paintability Evaluation from an existing Paintability Evaluation Decision Collection.
    ///
    /// When every decision classifies into a Paintability Evaluation group, organises
    /// groups deterministically. Otherwise stores an empty group list and keeps
    /// the supplied collection (framework-compatible flat Paintability Evaluation).
    /// Fail-closed when the collection context does not match.
    init(
        context: GenerationEngine3PaintabilityEvaluationDecisionContext,
        decisions: GenerationEngine3PaintabilityEvaluationDecisionCollection,
        evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence,
        evaluationState: GenerationEngine3PaintabilityEvaluationState
    ) throws {
        guard decisions.context == context else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation context does not match Paintability Evaluation Decision collection context."
            )
        }

        let allClassifiable = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationAssembly.evaluationInit.classify"
        ) {
            decisions.ordered.allSatisfy {
                GenerationEngine3PaintabilityEvaluationGroupKind.classifying($0) != nil
            }
        }

        if allClassifiable, !decisions.isEmpty {
            let groups = try GenerationEngine3StudioStageLog.publicationSubstage(
                "semantic.paintabilityEvaluationAssembly.evaluationInit.organiseGroups"
            ) {
                try Self.organise(
                    decisions: decisions.ordered,
                    includedGroups: GenerationEngine3PaintabilityEvaluationGroupKind.paintabilityEvaluationDomainGroups
                )
            }
            try self.init(
                context: context,
                groups: groups,
                evaluationConfidence: evaluationConfidence,
                evaluationState: evaluationState
            )
        } else {
            self.init(
                context: context,
                groups: [],
                decisions: decisions,
                evaluationConfidence: evaluationConfidence,
                evaluationState: evaluationState
            )
        }
    }

    /// Creates empty Paintability Evaluation for the given evaluation-pass context.
    init(
        context: GenerationEngine3PaintabilityEvaluationDecisionContext,
        evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence = .ambiguous,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .incomplete
    ) {
        self.init(
            context: context,
            groups: [],
            decisions: GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context),
            evaluationConfidence: evaluationConfidence,
            evaluationState: evaluationState
        )
    }

    /// Designated storage initializer.
    private init(
        context: GenerationEngine3PaintabilityEvaluationDecisionContext,
        groups: [GenerationEngine3PaintabilityEvaluationDecisionGroup],
        decisions: GenerationEngine3PaintabilityEvaluationDecisionCollection,
        evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence,
        evaluationState: GenerationEngine3PaintabilityEvaluationState
    ) {
        self.context = context
        self.groups = groups
        self.decisions = decisions
        self.evaluationConfidence = evaluationConfidence
        self.evaluationState = evaluationState
    }

    /// Paintability Evaluation group kinds present, in group order.
    var kinds: [GenerationEngine3PaintabilityEvaluationGroupKind] {
        groups.map(\.kind)
    }

    /// Number of evaluation decisions in this Paintability Evaluation.
    var decisionCount: Int {
        decisions.count
    }

    /// Number of non-empty Paintability Evaluation groups.
    var groupCount: Int {
        groups.count
    }

    /// Whether this Paintability Evaluation contains no evaluation decisions.
    var isEmpty: Bool {
        decisions.isEmpty
    }

    /// Decisions in deterministic collection order (group order when grouped).
    var orderedDecisions: [GenerationEngine3PaintabilityEvaluationDecision] {
        if groups.isEmpty {
            return decisions.ordered
        }
        return groups.flatMap(\.decisions)
    }

    /// Returns the decision with the given identifier, if present.
    ///
    /// Uses the collection identifier index. Identifiers are unique, so this
    /// matches `orderedDecisions.first(where: { $0.identifier == identifier })`.
    func decision(
        for identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    ) -> GenerationEngine3PaintabilityEvaluationDecision? {
        decisions.decision(for: identifier)
    }

    /// Whether this Paintability Evaluation preserves lineage to the given Geometry Refinement pass.
    func preservesRefinedGeometryLineage(
        of candidate: GenerationEngine3GeometryRefinementPassIdentity
    ) -> Bool {
        context.preservesRefinedGeometryLineage(of: candidate)
    }

    /// Whether this Paintability Evaluation preserves lineage to the given Region Construction pass.
    func preservesRegionModelLineage(
        of candidate: GenerationEngine3RegionConstructionPassIdentity
    ) -> Bool {
        context.preservesRegionModelLineage(of: candidate)
    }

    /// Whether this Paintability Evaluation belongs to the given evaluation pass.
    func belongs(to candidate: GenerationEngine3PaintabilityEvaluationPassIdentity) -> Bool {
        context.belongs(to: candidate)
    }

    /// Organises decisions into deterministic Paintability Evaluation groups without creating decisions.
    ///
    /// Empty included groups are omitted. Unclassifiable decisions fail closed.
    static func organise(
        decisions: [GenerationEngine3PaintabilityEvaluationDecision],
        includedGroups: [GenerationEngine3PaintabilityEvaluationGroupKind]
    ) throws -> [GenerationEngine3PaintabilityEvaluationDecisionGroup] {
        for decision in decisions {
            guard GenerationEngine3PaintabilityEvaluationGroupKind.classifying(decision) != nil else {
                throw GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation organisation could not classify Paintability Evaluation Decision category into a Paintability Evaluation group."
                )
            }
        }

        var groups: [GenerationEngine3PaintabilityEvaluationDecisionGroup] = []
        for kind in includedGroups {
            let members = decisions.filter {
                GenerationEngine3PaintabilityEvaluationGroupKind.classifying($0) == kind
            }
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3PaintabilityEvaluationDecisionGroup(
                kind: kind,
                decisions: members
            )
            groups.append(group)
        }
        return groups
    }

    // MARK: - Codable

    private enum CodingKeys: String, CodingKey {
        case context
        case groups
        case decisions
        case evaluationConfidence
        case evaluationState
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(
            GenerationEngine3PaintabilityEvaluationDecisionContext.self,
            forKey: .context
        )
        let evaluationConfidence = try container.decode(
            GenerationEngine3PaintabilityEvaluationConfidence.self,
            forKey: .evaluationConfidence
        )
        let evaluationState = try container.decode(
            GenerationEngine3PaintabilityEvaluationState.self,
            forKey: .evaluationState
        )

        if container.contains(.groups) {
            let groups = try container.decode(
                [GenerationEngine3PaintabilityEvaluationDecisionGroup].self,
                forKey: .groups
            )
            if !groups.isEmpty {
                try self.init(
                    context: context,
                    groups: groups,
                    evaluationConfidence: evaluationConfidence,
                    evaluationState: evaluationState
                )
                return
            }
        }

        let decisions = try container.decode(
            GenerationEngine3PaintabilityEvaluationDecisionCollection.self,
            forKey: .decisions
        )
        try self.init(
            context: context,
            decisions: decisions,
            evaluationConfidence: evaluationConfidence,
            evaluationState: evaluationState
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(evaluationConfidence, forKey: .evaluationConfidence)
        try container.encode(evaluationState, forKey: .evaluationState)
        if groups.isEmpty {
            try container.encode(decisions, forKey: .decisions)
            try container.encode(groups, forKey: .groups)
        } else {
            try container.encode(groups, forKey: .groups)
        }
    }
}
