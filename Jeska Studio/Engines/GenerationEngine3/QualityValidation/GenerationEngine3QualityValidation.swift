//
//  GenerationEngine3QualityValidation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Representation Framework representation record.
//
//  Organised Quality Validation Decisions forming one coherent Quality
//  Validation. Does not perform validation, evaluate paintability, plan
//  annotation, decide publication readiness, or produce generation behaviour.
//

import Foundation

/// Organised Quality Validation assembled from a Quality Validation Decision Collection.
///
/// Answers only how Quality Validation Decisions are organised as one coherent
/// Quality Validation for Annotation & Label Planning. Does not perform validation
/// strategies, mutate Canonical Artwork Model facets, or advance lifecycle.
nonisolated struct GenerationEngine3QualityValidation: Sendable, Hashable, Codable {
    /// Domain that owns Quality Validation.
    static let owningDomain: GenerationEngine3Domain = .qualityValidation

    /// Shared lineage context preserved from the Quality Validation Decision Collection.
    let context: GenerationEngine3QualityValidationDecisionContext

    /// Quality Validation group kinds organised in deterministic policy order.
    let groups: [GenerationEngine3QualityValidationDecisionGroup]

    /// Quality Validation Decisions that populate and explain this Quality Validation.
    ///
    /// Flattened from `groups` in group order when groups are present,
    /// otherwise the supplied collection. Same decision records — not newly created.
    let decisions: GenerationEngine3QualityValidationDecisionCollection

    /// Aggregate Quality Validation Confidence for this Quality Validation.
    let validationConfidence: GenerationEngine3QualityValidationConfidence

    /// Explicit evaluative state for this Quality Validation.
    let validationState: GenerationEngine3QualityValidationState

    /// Creates Quality Validation from organised Quality Validation Decision groups.
    ///
    /// Fail-closed when any group decision context does not match the
    /// Quality Validation context. Does not create new Quality Validation Decisions.
    init(
        context: GenerationEngine3QualityValidationDecisionContext,
        groups: [GenerationEngine3QualityValidationDecisionGroup],
        validationConfidence: GenerationEngine3QualityValidationConfidence,
        validationState: GenerationEngine3QualityValidationState
    ) throws {
        var collection = GenerationEngine3QualityValidationDecisionCollection(context: context)
        for group in groups {
            for decision in group.decisions {
                guard decision.context == context else {
                    throw GenerationEngine3ContractError(
                        domain: .qualityValidation,
                        kind: .ownershipViolation,
                        detail: "Quality Validation context does not match Quality Validation Decision context in group \(group.kind.rawValue)."
                    )
                }
                try collection.append(decision)
            }
        }

        self.init(
            context: context,
            groups: groups,
            decisions: collection,
            validationConfidence: validationConfidence,
            validationState: validationState
        )
    }

    /// Creates Quality Validation from an existing Quality Validation Decision Collection.
    ///
    /// When every decision classifies into a Quality Validation group, organises
    /// groups deterministically. Otherwise stores an empty group list and keeps
    /// the supplied collection (framework-compatible flat Quality Validation).
    /// Fail-closed when the collection context does not match.
    init(
        context: GenerationEngine3QualityValidationDecisionContext,
        decisions: GenerationEngine3QualityValidationDecisionCollection,
        validationConfidence: GenerationEngine3QualityValidationConfidence,
        validationState: GenerationEngine3QualityValidationState
    ) throws {
        guard decisions.context == context else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation context does not match Quality Validation Decision collection context."
            )
        }

        let allClassifiable = decisions.ordered.allSatisfy {
            GenerationEngine3QualityValidationGroupKind.classifying($0) != nil
        }

        if allClassifiable, !decisions.isEmpty {
            let groups = try Self.organise(
                decisions: decisions.ordered,
                includedGroups: GenerationEngine3QualityValidationGroupKind.qualityValidationDomainGroups
            )
            try self.init(
                context: context,
                groups: groups,
                validationConfidence: validationConfidence,
                validationState: validationState
            )
        } else {
            self.init(
                context: context,
                groups: [],
                decisions: decisions,
                validationConfidence: validationConfidence,
                validationState: validationState
            )
        }
    }

    /// Creates empty Quality Validation for the given validation-pass context.
    init(
        context: GenerationEngine3QualityValidationDecisionContext,
        validationConfidence: GenerationEngine3QualityValidationConfidence = .ambiguous,
        validationState: GenerationEngine3QualityValidationState = .incomplete
    ) {
        self.init(
            context: context,
            groups: [],
            decisions: GenerationEngine3QualityValidationDecisionCollection(context: context),
            validationConfidence: validationConfidence,
            validationState: validationState
        )
    }

    /// Designated storage initializer.
    private init(
        context: GenerationEngine3QualityValidationDecisionContext,
        groups: [GenerationEngine3QualityValidationDecisionGroup],
        decisions: GenerationEngine3QualityValidationDecisionCollection,
        validationConfidence: GenerationEngine3QualityValidationConfidence,
        validationState: GenerationEngine3QualityValidationState
    ) {
        self.context = context
        self.groups = groups
        self.decisions = decisions
        self.validationConfidence = validationConfidence
        self.validationState = validationState
    }

    /// Quality Validation group kinds present, in group order.
    var kinds: [GenerationEngine3QualityValidationGroupKind] {
        groups.map(\.kind)
    }

    /// Number of validation decisions in this Quality Validation.
    var decisionCount: Int {
        decisions.count
    }

    /// Number of non-empty Quality Validation groups.
    var groupCount: Int {
        groups.count
    }

    /// Whether this Quality Validation contains no validation decisions.
    var isEmpty: Bool {
        decisions.isEmpty
    }

    /// Decisions in deterministic collection order (group order when grouped).
    var orderedDecisions: [GenerationEngine3QualityValidationDecision] {
        if groups.isEmpty {
            return decisions.ordered
        }
        return groups.flatMap(\.decisions)
    }

    /// Whether this Quality Validation preserves lineage to the given Artwork Authoring pass.
    func preservesArtworkRepresentationLineage(
        of candidate: GenerationEngine3ArtworkAuthoringPassIdentity
    ) -> Bool {
        context.preservesArtworkRepresentationLineage(of: candidate)
    }

    /// Whether this Quality Validation preserves lineage to the given Region Construction pass.
    func preservesRegionModelLineage(
        of candidate: GenerationEngine3RegionConstructionPassIdentity
    ) -> Bool {
        context.preservesRegionModelLineage(of: candidate)
    }

    /// Whether this Quality Validation preserves lineage to the given Geometry Refinement pass.
    func preservesRefinedGeometryLineage(
        of candidate: GenerationEngine3GeometryRefinementPassIdentity
    ) -> Bool {
        context.preservesRefinedGeometryLineage(of: candidate)
    }

    /// Whether this Quality Validation preserves lineage to the given Paintability Evaluation pass.
    func preservesPaintabilityEvaluationLineage(
        of candidate: GenerationEngine3PaintabilityEvaluationPassIdentity
    ) -> Bool {
        context.preservesPaintabilityEvaluationLineage(of: candidate)
    }

    /// Whether this Quality Validation belongs to the given validation pass.
    func belongs(to candidate: GenerationEngine3QualityValidationPassIdentity) -> Bool {
        context.belongs(to: candidate)
    }

    /// Organises decisions into deterministic Quality Validation groups without creating decisions.
    ///
    /// Empty included groups are omitted. Unclassifiable decisions fail closed.
    static func organise(
        decisions: [GenerationEngine3QualityValidationDecision],
        includedGroups: [GenerationEngine3QualityValidationGroupKind]
    ) throws -> [GenerationEngine3QualityValidationDecisionGroup] {
        for decision in decisions {
            guard GenerationEngine3QualityValidationGroupKind.classifying(decision) != nil else {
                throw GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation organisation could not classify Quality Validation Decision category into a Quality Validation group."
                )
            }
        }

        var groups: [GenerationEngine3QualityValidationDecisionGroup] = []
        for kind in includedGroups {
            let members = decisions.filter {
                GenerationEngine3QualityValidationGroupKind.classifying($0) == kind
            }
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3QualityValidationDecisionGroup(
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
        case validationConfidence
        case validationState
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(
            GenerationEngine3QualityValidationDecisionContext.self,
            forKey: .context
        )
        let validationConfidence = try container.decode(
            GenerationEngine3QualityValidationConfidence.self,
            forKey: .validationConfidence
        )
        let validationState = try container.decode(
            GenerationEngine3QualityValidationState.self,
            forKey: .validationState
        )

        if container.contains(.groups) {
            let groups = try container.decode(
                [GenerationEngine3QualityValidationDecisionGroup].self,
                forKey: .groups
            )
            if !groups.isEmpty {
                try self.init(
                    context: context,
                    groups: groups,
                    validationConfidence: validationConfidence,
                    validationState: validationState
                )
                return
            }
        }

        let decisions = try container.decode(
            GenerationEngine3QualityValidationDecisionCollection.self,
            forKey: .decisions
        )
        try self.init(
            context: context,
            decisions: decisions,
            validationConfidence: validationConfidence,
            validationState: validationState
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(validationConfidence, forKey: .validationConfidence)
        try container.encode(validationState, forKey: .validationState)
        if groups.isEmpty {
            try container.encode(decisions, forKey: .decisions)
            try container.encode(groups, forKey: .groups)
        } else {
            try container.encode(groups, forKey: .groups)
        }
    }
}
