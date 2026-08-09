//
//  GenerationEngine3Publication.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Representation Framework representation record.
//
//  Organised Publication Decisions forming one coherent Publication result.
//  Does not perform publication, export, rendering, write CAM, or produce
//  generation behaviour.
//

import Foundation

/// Organised Publication assembled from a Publication Decision Collection.
///
/// Answers only how Publication Decisions are organised as one coherent
/// Publication for Export. Does not perform publication strategies, mutate
/// Canonical Artwork Model facets, write package bytes, or advance lifecycle.
nonisolated struct GenerationEngine3Publication: Sendable, Hashable, Codable {
    /// Domain that owns Publication.
    static let owningDomain: GenerationEngine3Domain = .publication

    /// Shared lineage context preserved from the Publication Decision Collection.
    let context: GenerationEngine3PublicationDecisionContext

    /// Publication group kinds organised in deterministic policy order.
    let groups: [GenerationEngine3PublicationDecisionGroup]

    /// Publication Decisions that populate and explain this Publication.
    ///
    /// Flattened from `groups` in group order when groups are present,
    /// otherwise the supplied collection. Same decision records — not newly created.
    let decisions: GenerationEngine3PublicationDecisionCollection

    /// Aggregate Publication Confidence for this Publication.
    let publicationConfidence: GenerationEngine3PublicationConfidence

    /// Explicit publication state for this Publication.
    let publicationState: GenerationEngine3PublicationState

    /// Creates Publication from organised Publication Decision groups.
    ///
    /// Fail-closed when any group decision context does not match the
    /// Publication context. Does not create new Publication Decisions.
    init(
        context: GenerationEngine3PublicationDecisionContext,
        groups: [GenerationEngine3PublicationDecisionGroup],
        publicationConfidence: GenerationEngine3PublicationConfidence,
        publicationState: GenerationEngine3PublicationState
    ) throws {
        var collection = GenerationEngine3PublicationDecisionCollection(context: context)
        for group in groups {
            for decision in group.decisions {
                guard decision.context == context else {
                    throw GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .ownershipViolation,
                        detail: "Publication context does not match Publication Decision context in group \(group.kind.rawValue)."
                    )
                }
                try collection.append(decision)
            }
        }

        self.init(
            context: context,
            groups: groups,
            decisions: collection,
            publicationConfidence: publicationConfidence,
            publicationState: publicationState
        )
    }

    /// Creates Publication from an existing Publication Decision Collection.
    ///
    /// When every decision classifies into a Publication group, organises
    /// groups deterministically. Otherwise stores an empty group list and keeps
    /// the supplied collection (framework-compatible flat Publication).
    /// Fail-closed when the collection context does not match.
    init(
        context: GenerationEngine3PublicationDecisionContext,
        decisions: GenerationEngine3PublicationDecisionCollection,
        publicationConfidence: GenerationEngine3PublicationConfidence,
        publicationState: GenerationEngine3PublicationState
    ) throws {
        guard decisions.context == context else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Publication context does not match Publication Decision collection context."
            )
        }

        let allClassifiable = decisions.ordered.allSatisfy {
            GenerationEngine3PublicationGroupKind.classifying($0) != nil
        }

        if allClassifiable, !decisions.isEmpty {
            let groups = try Self.organise(
                decisions: decisions.ordered,
                includedGroups: GenerationEngine3PublicationGroupKind.publicationDomainGroups
            )
            try self.init(
                context: context,
                groups: groups,
                publicationConfidence: publicationConfidence,
                publicationState: publicationState
            )
        } else {
            self.init(
                context: context,
                groups: [],
                decisions: decisions,
                publicationConfidence: publicationConfidence,
                publicationState: publicationState
            )
        }
    }

    /// Creates empty Publication for the given publication-pass context.
    init(
        context: GenerationEngine3PublicationDecisionContext,
        publicationConfidence: GenerationEngine3PublicationConfidence = .ambiguous,
        publicationState: GenerationEngine3PublicationState = .incomplete
    ) {
        self.init(
            context: context,
            groups: [],
            decisions: GenerationEngine3PublicationDecisionCollection(context: context),
            publicationConfidence: publicationConfidence,
            publicationState: publicationState
        )
    }

    /// Designated storage initializer.
    private init(
        context: GenerationEngine3PublicationDecisionContext,
        groups: [GenerationEngine3PublicationDecisionGroup],
        decisions: GenerationEngine3PublicationDecisionCollection,
        publicationConfidence: GenerationEngine3PublicationConfidence,
        publicationState: GenerationEngine3PublicationState
    ) {
        self.context = context
        self.groups = groups
        self.decisions = decisions
        self.publicationConfidence = publicationConfidence
        self.publicationState = publicationState
    }

    /// Publication group kinds present, in group order.
    var kinds: [GenerationEngine3PublicationGroupKind] {
        groups.map(\.kind)
    }

    /// Number of publication decisions in this Publication.
    var decisionCount: Int {
        decisions.count
    }

    /// Number of non-empty Publication groups.
    var groupCount: Int {
        groups.count
    }

    /// Whether this Publication contains no publication decisions.
    var isEmpty: Bool {
        decisions.isEmpty
    }

    /// Decisions in deterministic collection order (group order when grouped).
    var orderedDecisions: [GenerationEngine3PublicationDecision] {
        if groups.isEmpty {
            return decisions.ordered
        }
        return groups.flatMap(\.decisions)
    }

    /// Whether this Publication preserves lineage to the given Artwork Authoring pass.
    func preservesArtworkRepresentationLineage(
        of candidate: GenerationEngine3ArtworkAuthoringPassIdentity
    ) -> Bool {
        context.preservesArtworkRepresentationLineage(of: candidate)
    }

    /// Whether this Publication preserves lineage to the given Region Construction pass.
    func preservesRegionModelLineage(
        of candidate: GenerationEngine3RegionConstructionPassIdentity
    ) -> Bool {
        context.preservesRegionModelLineage(of: candidate)
    }

    /// Whether this Publication preserves lineage to the given Geometry Refinement pass.
    func preservesRefinedGeometryLineage(
        of candidate: GenerationEngine3GeometryRefinementPassIdentity
    ) -> Bool {
        context.preservesRefinedGeometryLineage(of: candidate)
    }

    /// Whether this Publication preserves lineage to the given Paintability Evaluation pass.
    func preservesPaintabilityEvaluationLineage(
        of candidate: GenerationEngine3PaintabilityEvaluationPassIdentity
    ) -> Bool {
        context.preservesPaintabilityEvaluationLineage(of: candidate)
    }

    /// Whether this Publication preserves lineage to the given Quality Validation pass.
    func preservesQualityValidationLineage(
        of candidate: GenerationEngine3QualityValidationPassIdentity
    ) -> Bool {
        context.preservesQualityValidationLineage(of: candidate)
    }

    /// Whether this Publication preserves lineage to the given Annotation & Label Planning pass.
    func preservesAnnotationAndLabelPlanningLineage(
        of candidate: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    ) -> Bool {
        context.preservesAnnotationAndLabelPlanningLineage(of: candidate)
    }

    /// Whether this Publication belongs to the given publication pass.
    func belongs(to candidate: GenerationEngine3PublicationPassIdentity) -> Bool {
        context.belongs(to: candidate)
    }

    /// Organises decisions into deterministic Publication groups without creating decisions.
    ///
    /// Empty included groups are omitted. Unclassifiable decisions fail closed.
    static func organise(
        decisions: [GenerationEngine3PublicationDecision],
        includedGroups: [GenerationEngine3PublicationGroupKind]
    ) throws -> [GenerationEngine3PublicationDecisionGroup] {
        for decision in decisions {
            guard GenerationEngine3PublicationGroupKind.classifying(decision) != nil else {
                throw GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication organisation could not classify Publication Decision category into a Publication group."
                )
            }
        }

        var groups: [GenerationEngine3PublicationDecisionGroup] = []
        for kind in includedGroups {
            let members = decisions.filter {
                GenerationEngine3PublicationGroupKind.classifying($0) == kind
            }
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3PublicationDecisionGroup(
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
        case publicationConfidence
        case publicationState
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(
            GenerationEngine3PublicationDecisionContext.self,
            forKey: .context
        )
        let publicationConfidence = try container.decode(
            GenerationEngine3PublicationConfidence.self,
            forKey: .publicationConfidence
        )
        let publicationState = try container.decode(
            GenerationEngine3PublicationState.self,
            forKey: .publicationState
        )

        if container.contains(.groups) {
            let groups = try container.decode(
                [GenerationEngine3PublicationDecisionGroup].self,
                forKey: .groups
            )
            if !groups.isEmpty {
                try self.init(
                    context: context,
                    groups: groups,
                    publicationConfidence: publicationConfidence,
                    publicationState: publicationState
                )
                return
            }
        }

        let decisions = try container.decode(
            GenerationEngine3PublicationDecisionCollection.self,
            forKey: .decisions
        )
        try self.init(
            context: context,
            decisions: decisions,
            publicationConfidence: publicationConfidence,
            publicationState: publicationState
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(publicationConfidence, forKey: .publicationConfidence)
        try container.encode(publicationState, forKey: .publicationState)
        if groups.isEmpty {
            try container.encode(decisions, forKey: .decisions)
            try container.encode(groups, forKey: .groups)
        } else {
            try container.encode(groups, forKey: .groups)
        }
    }
}
