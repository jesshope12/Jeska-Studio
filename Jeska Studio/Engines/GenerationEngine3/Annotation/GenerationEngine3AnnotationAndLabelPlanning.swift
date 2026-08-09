//
//  GenerationEngine3AnnotationAndLabelPlanning.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Representation Framework representation record.
//
//  Organised Annotation & Label Planning Decisions forming one coherent Annotation
//  & Label Planning result. Does not perform planning, place labels, detect
//  collisions, decide publication readiness, or produce generation behaviour.
//

import Foundation

/// Organised Annotation & Label Planning assembled from an Annotation & Label Planning Decision Collection.
///
/// Answers only how Annotation & Label Planning Decisions are organised as one coherent
/// Annotation & Label Planning for Publication. Does not perform planning
/// strategies, mutate Canonical Artwork Model facets, or advance lifecycle.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanning: Sendable, Hashable, Codable {
    /// Domain that owns Annotation & Label Planning.
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    /// Shared lineage context preserved from the Annotation & Label Planning Decision Collection.
    let context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext

    /// Annotation & Label Planning group kinds organised in deterministic policy order.
    let groups: [GenerationEngine3AnnotationAndLabelPlanningDecisionGroup]

    /// Annotation & Label Planning Decisions that populate and explain this Annotation & Label Planning.
    ///
    /// Flattened from `groups` in group order when groups are present,
    /// otherwise the supplied collection. Same decision records — not newly created.
    let decisions: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection

    /// Aggregate Annotation & Label Planning Confidence for this Annotation & Label Planning.
    let planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence

    /// Explicit planning state for this Annotation & Label Planning.
    let planningState: GenerationEngine3AnnotationAndLabelPlanningState

    /// Creates Annotation & Label Planning from organised Annotation & Label Planning Decision groups.
    ///
    /// Fail-closed when any group decision context does not match the
    /// Annotation & Label Planning context. Does not create new Annotation & Label Planning Decisions.
    init(
        context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        groups: [GenerationEngine3AnnotationAndLabelPlanningDecisionGroup],
        planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState
    ) throws {
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: context)
        for group in groups {
            for decision in group.decisions {
                guard decision.context == context else {
                    throw GenerationEngine3ContractError(
                        domain: .labelPlanning,
                        kind: .ownershipViolation,
                        detail: "Annotation & Label Planning context does not match Annotation & Label Planning Decision context in group \(group.kind.rawValue)."
                    )
                }
                try collection.append(decision)
            }
        }

        self.init(
            context: context,
            groups: groups,
            decisions: collection,
            planningConfidence: planningConfidence,
            planningState: planningState
        )
    }

    /// Creates Annotation & Label Planning from an existing Annotation & Label Planning Decision Collection.
    ///
    /// When every decision classifies into an Annotation & Label Planning group, organises
    /// groups deterministically. Otherwise stores an empty group list and keeps
    /// the supplied collection (framework-compatible flat Annotation & Label Planning).
    /// Fail-closed when the collection context does not match.
    init(
        context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        decisions: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection,
        planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState
    ) throws {
        guard decisions.context == context else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Annotation & Label Planning context does not match Annotation & Label Planning Decision collection context."
            )
        }

        let allClassifiable = decisions.ordered.allSatisfy {
            GenerationEngine3AnnotationAndLabelPlanningGroupKind.classifying($0) != nil
        }

        if allClassifiable, !decisions.isEmpty {
            let groups = try Self.organise(
                decisions: decisions.ordered,
                includedGroups: GenerationEngine3AnnotationAndLabelPlanningGroupKind.annotationAndLabelPlanningDomainGroups
            )
            try self.init(
                context: context,
                groups: groups,
                planningConfidence: planningConfidence,
                planningState: planningState
            )
        } else {
            self.init(
                context: context,
                groups: [],
                decisions: decisions,
                planningConfidence: planningConfidence,
                planningState: planningState
            )
        }
    }

    /// Creates empty Annotation & Label Planning for the given planning-pass context.
    init(
        context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence = .ambiguous,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState = .incomplete
    ) {
        self.init(
            context: context,
            groups: [],
            decisions: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: context),
            planningConfidence: planningConfidence,
            planningState: planningState
        )
    }

    /// Designated storage initializer.
    private init(
        context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        groups: [GenerationEngine3AnnotationAndLabelPlanningDecisionGroup],
        decisions: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection,
        planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState
    ) {
        self.context = context
        self.groups = groups
        self.decisions = decisions
        self.planningConfidence = planningConfidence
        self.planningState = planningState
    }

    /// Annotation & Label Planning group kinds present, in group order.
    var kinds: [GenerationEngine3AnnotationAndLabelPlanningGroupKind] {
        groups.map(\.kind)
    }

    /// Number of planning decisions in this Annotation & Label Planning.
    var decisionCount: Int {
        decisions.count
    }

    /// Number of non-empty Annotation & Label Planning groups.
    var groupCount: Int {
        groups.count
    }

    /// Whether this Annotation & Label Planning contains no planning decisions.
    var isEmpty: Bool {
        decisions.isEmpty
    }

    /// Decisions in deterministic collection order (group order when grouped).
    var orderedDecisions: [GenerationEngine3AnnotationAndLabelPlanningDecision] {
        if groups.isEmpty {
            return decisions.ordered
        }
        return groups.flatMap(\.decisions)
    }

    /// Whether this Annotation & Label Planning preserves lineage to the given Artwork Authoring pass.
    func preservesArtworkRepresentationLineage(
        of candidate: GenerationEngine3ArtworkAuthoringPassIdentity
    ) -> Bool {
        context.preservesArtworkRepresentationLineage(of: candidate)
    }

    /// Whether this Annotation & Label Planning preserves lineage to the given Region Construction pass.
    func preservesRegionModelLineage(
        of candidate: GenerationEngine3RegionConstructionPassIdentity
    ) -> Bool {
        context.preservesRegionModelLineage(of: candidate)
    }

    /// Whether this Annotation & Label Planning preserves lineage to the given Geometry Refinement pass.
    func preservesRefinedGeometryLineage(
        of candidate: GenerationEngine3GeometryRefinementPassIdentity
    ) -> Bool {
        context.preservesRefinedGeometryLineage(of: candidate)
    }

    /// Whether this Annotation & Label Planning preserves lineage to the given Paintability Evaluation pass.
    func preservesPaintabilityEvaluationLineage(
        of candidate: GenerationEngine3PaintabilityEvaluationPassIdentity
    ) -> Bool {
        context.preservesPaintabilityEvaluationLineage(of: candidate)
    }

    /// Whether this Annotation & Label Planning preserves lineage to the given Quality Validation pass.
    func preservesQualityValidationLineage(
        of candidate: GenerationEngine3QualityValidationPassIdentity
    ) -> Bool {
        context.preservesQualityValidationLineage(of: candidate)
    }

    /// Whether this Annotation & Label Planning belongs to the given planning pass.
    func belongs(to candidate: GenerationEngine3AnnotationAndLabelPlanningPassIdentity) -> Bool {
        context.belongs(to: candidate)
    }

    /// Organises decisions into deterministic Annotation & Label Planning groups without creating decisions.
    ///
    /// Empty included groups are omitted. Unclassifiable decisions fail closed.
    static func organise(
        decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision],
        includedGroups: [GenerationEngine3AnnotationAndLabelPlanningGroupKind]
    ) throws -> [GenerationEngine3AnnotationAndLabelPlanningDecisionGroup] {
        for decision in decisions {
            guard GenerationEngine3AnnotationAndLabelPlanningGroupKind.classifying(decision) != nil else {
                throw GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Annotation & Label Planning organisation could not classify Annotation & Label Planning Decision category into an Annotation & Label Planning group."
                )
            }
        }

        var groups: [GenerationEngine3AnnotationAndLabelPlanningDecisionGroup] = []
        for kind in includedGroups {
            let members = decisions.filter {
                GenerationEngine3AnnotationAndLabelPlanningGroupKind.classifying($0) == kind
            }
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3AnnotationAndLabelPlanningDecisionGroup(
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
        case planningConfidence
        case planningState
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(
            GenerationEngine3AnnotationAndLabelPlanningDecisionContext.self,
            forKey: .context
        )
        let planningConfidence = try container.decode(
            GenerationEngine3AnnotationAndLabelPlanningConfidence.self,
            forKey: .planningConfidence
        )
        let planningState = try container.decode(
            GenerationEngine3AnnotationAndLabelPlanningState.self,
            forKey: .planningState
        )

        if container.contains(.groups) {
            let groups = try container.decode(
                [GenerationEngine3AnnotationAndLabelPlanningDecisionGroup].self,
                forKey: .groups
            )
            if !groups.isEmpty {
                try self.init(
                    context: context,
                    groups: groups,
                    planningConfidence: planningConfidence,
                    planningState: planningState
                )
                return
            }
        }

        let decisions = try container.decode(
            GenerationEngine3AnnotationAndLabelPlanningDecisionCollection.self,
            forKey: .decisions
        )
        try self.init(
            context: context,
            decisions: decisions,
            planningConfidence: planningConfidence,
            planningState: planningState
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(planningConfidence, forKey: .planningConfidence)
        try container.encode(planningState, forKey: .planningState)
        if groups.isEmpty {
            try container.encode(decisions, forKey: .decisions)
            try container.encode(groups, forKey: .groups)
        } else {
            try container.encode(groups, forKey: .groups)
        }
    }
}
