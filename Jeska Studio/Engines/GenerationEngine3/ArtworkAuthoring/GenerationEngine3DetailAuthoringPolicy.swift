//
//  GenerationEngine3DetailAuthoringPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Detail Authoring policy.
//
//  Declares how Structural Authoring becomes Detail Authoring Decisions.
//  Does not assemble Artwork Representation, construct regions, refine
//  geometry, evaluate paintability, or perform generation behaviour.
//

import Foundation

/// Deterministic proposal for one Detail Authoring Decision before recording.
///
/// Proposal material only — not Representation Assembly and not region authorship.
nonisolated struct GenerationEngine3DetailAuthoringDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3DetailAuthoringKind
    let identifier: GenerationEngine3AuthoringDecisionIdentifier
    let category: GenerationEngine3AuthoringDecisionCategory
    let confidence: GenerationEngine3AuthoringConfidence
    let descriptor: String
    let sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier
    let sourceStrategyDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier
    let sourceStructuralDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier

    init(
        kind: GenerationEngine3DetailAuthoringKind,
        identifier: GenerationEngine3AuthoringDecisionIdentifier,
        category: GenerationEngine3AuthoringDecisionCategory,
        confidence: GenerationEngine3AuthoringConfidence,
        descriptor: String,
        sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier,
        sourceStrategyDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier,
        sourceStructuralDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourcePlanningDecisionIdentifier = sourcePlanningDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourceStructuralDecisionIdentifier = sourceStructuralDecisionIdentifier
    }
}

/// Deterministic Detail Authoring posture for Artwork Authoring.
///
/// Same Structural Authoring, Authoring Strategy, Artwork Plan, run binding,
/// configuration, and policy produce the same detail authoring decision
/// proposals. Reads Structural Authoring, Authoring Strategy, and Artwork Plan
/// only — not Artistic Intent, Visual Evidence, or Geometry.
nonisolated struct GenerationEngine3DetailAuthoringPolicy: Sendable, Hashable, Codable {
    /// Detail Authoring kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3DetailAuthoringKind]

    /// When true, at least one Detail Authoring Decision must be proposed.
    let requiresNonEmptyDetailDecisions: Bool

    /// When true, Structural Authoring must contain at least one decision.
    let requiresNonEmptyStructuralAuthoring: Bool

    /// When true, Authoring Strategy must contain at least one decision.
    let requiresNonEmptyStrategy: Bool

    /// When true, Artwork Plan must contain at least one Planning Decision.
    let requiresNonEmptyPlan: Bool

    /// When true, Artwork Plan must include detail or region-density decisions.
    let requiresDetailPlanSupport: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Plan / Strategy / Structural Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full Detail Authoring kind catalogue.
    static let `default` = GenerationEngine3DetailAuthoringPolicy(
        kinds: GenerationEngine3DetailAuthoringKind.allCases,
        requiresNonEmptyDetailDecisions: true,
        requiresNonEmptyStructuralAuthoring: true,
        requiresNonEmptyStrategy: true,
        requiresNonEmptyPlan: true,
        requiresDetailPlanSupport: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3DetailAuthoringKind],
        requiresNonEmptyDetailDecisions: Bool = true,
        requiresNonEmptyStructuralAuthoring: Bool = true,
        requiresNonEmptyStrategy: Bool = true,
        requiresNonEmptyPlan: Bool = true,
        requiresDetailPlanSupport: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyDetailDecisions = requiresNonEmptyDetailDecisions
        self.requiresNonEmptyStructuralAuthoring = requiresNonEmptyStructuralAuthoring
        self.requiresNonEmptyStrategy = requiresNonEmptyStrategy
        self.requiresNonEmptyPlan = requiresNonEmptyPlan
        self.requiresDetailPlanSupport = requiresDetailPlanSupport
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether Detail Authoring may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        structural: GenerationEngine3StructuralAuthoring,
        strategy: GenerationEngine3AuthoringStrategy,
        plan: GenerationEngine3ArtworkPlan,
        authoringContext: GenerationEngine3AuthoringDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Detail Authoring policy declares no detail authoring kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Detail Authoring policy declares duplicate detail authoring kinds."
            )
        }

        if requiresAdmittedLifecycle {
            let stage = run.lifecycleStage
            let ordered = GenerationEngine3LifecycleTransitionPolicy.orderedStages
            guard
                let admittedIndex = ordered.firstIndex(of: .admitted),
                let stageIndex = ordered.firstIndex(of: stage),
                stageIndex >= admittedIndex
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .missingRequiredFacet,
                    detail: "Detail Authoring requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let planContext = plan.context

        guard planContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring Plan context run identity does not match Generation Run identity."
            )
        }

        guard planContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring Plan context configuration identity does not match Generation Run configuration."
            )
        }

        guard planContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring Plan context artwork identity does not match Generation Run provenance."
            )
        }

        guard strategy.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring Strategy run identity does not match Generation Run identity."
            )
        }

        guard strategy.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring Strategy configuration identity does not match Generation Run configuration."
            )
        }

        guard strategy.planningPassIdentity == planContext.planningPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring Strategy does not preserve Artwork Plan pass lineage."
            )
        }

        guard structural.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring Structural Authoring run identity does not match Generation Run identity."
            )
        }

        guard structural.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring Structural Authoring configuration identity does not match Generation Run configuration."
            )
        }

        guard structural.planningPassIdentity == planContext.planningPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring Structural Authoring does not preserve Artwork Plan pass lineage."
            )
        }

        guard structural.authoringPassIdentity == strategy.authoringPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring Structural Authoring authoring pass does not match Authoring Strategy authoring pass."
            )
        }

        guard strategy.authoringPassIdentity == authoringContext.authoringPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring Strategy authoring pass does not match decision collection authoring pass."
            )
        }

        guard authoringContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring decision context run identity does not match Generation Run identity."
            )
        }

        guard authoringContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard authoringContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard authoringContext.preservesArtworkPlanLineage(
            of: planContext.planningPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Detail Authoring decision context does not preserve Artwork Plan pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .missingRequiredFacet,
                    detail: "Detail Authoring requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard planContext.sourceIdentity == runSource,
                  planContext.sourceIdentity == modelSource,
                  strategy.sourceIdentity == planContext.sourceIdentity,
                  structural.sourceIdentity == planContext.sourceIdentity,
                  authoringContext.sourceIdentity == planContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .ownershipViolation,
                    detail: "Detail Authoring Source Identity does not match run, Canonical Artwork Model, Strategy, Structural Authoring, or decision context."
                )
            }
        }

        if requiresNonEmptyStructuralAuthoring, structural.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Detail Authoring requires non-empty Structural Authoring."
            )
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Detail Authoring requires non-empty Authoring Strategy."
            )
        }

        if requiresNonEmptyPlan, plan.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Detail Authoring requires non-empty Artwork Plan."
            )
        }

        if requiresDetailPlanSupport {
            let hasDetailSupport = plan.orderedDecisions.contains {
                GenerationEngine3DetailAuthoringDecision.isDetailPlanningCategory($0.category)
            }
            guard hasDetailSupport else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .contractUnmet,
                    detail: "Detail Authoring requires Artwork Plan detail or regionDensity support."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Detail Authoring Decision proposals from Structural + Strategy + Plan.
    ///
    /// Uses Structural Authoring, Authoring Strategy Decisions, and Artwork Plan
    /// lineage only. Does not invent upstream content or assemble Artwork Representation.
    func proposals(
        from structural: GenerationEngine3StructuralAuthoring,
        strategy: GenerationEngine3AuthoringStrategy,
        plan: GenerationEngine3ArtworkPlan
    ) throws -> [GenerationEngine3DetailAuthoringDecisionProposal] {
        let planByIdentifier = Dictionary(
            uniqueKeysWithValues: plan.orderedDecisions.map { ($0.identifier, $0) }
        )
        var proposals: [GenerationEngine3DetailAuthoringDecisionProposal] = []

        for kind in kinds {
            switch kind {
            case .detailExecution:
                for strategyDecision in strategy.strategyDecisions {
                    guard let planning = planningDecision(
                        for: strategyDecision,
                        in: planByIdentifier
                    ),
                    GenerationEngine3DetailAuthoringDecision.isDetailPlanningCategory(
                        planning.category
                    )
                    else { continue }
                    guard let structuralAnchor = structuralLineageAnchor(
                        for: strategyDecision,
                        preferredStructuralKind: nil,
                        structural: structural
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .detailExecution,
                            token: planning.category.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning,
                            structuralDecision: structuralAnchor
                        )
                    )
                }

            case .detailOrdering:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .executionSequencing
                        || strategyDecision.kind == .authoringOrder
                    else { continue }
                    guard let planning = planningDecision(
                        for: strategyDecision,
                        in: planByIdentifier
                    ),
                    GenerationEngine3DetailAuthoringDecision.isDetailPlanningCategory(
                        planning.category
                    )
                    else { continue }
                    guard let structuralAnchor = structuralLineageAnchor(
                        for: strategyDecision,
                        preferredStructuralKind: .structuralOrdering,
                        structural: structural
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .detailOrdering,
                            token: planning.category.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning,
                            structuralDecision: structuralAnchor
                        )
                    )
                }

            case .detailPriority:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .executionPriority else { continue }
                    guard let planning = planningDecision(
                        for: strategyDecision,
                        in: planByIdentifier
                    ),
                    GenerationEngine3DetailAuthoringDecision.isDetailPlanningCategory(
                        planning.category
                    )
                    else { continue }
                    guard let structuralAnchor = structuralLineageAnchor(
                        for: strategyDecision,
                        preferredStructuralKind: .structuralPriority,
                        structural: structural
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .detailPriority,
                            token: planning.category.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning,
                            structuralDecision: structuralAnchor
                        )
                    )
                }

            case .detailReadiness:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .representationReadiness else { continue }
                    guard let planning = planningDecision(
                        for: strategyDecision,
                        in: planByIdentifier
                    )
                    else { continue }
                    guard let structuralAnchor = structuralLineageAnchor(
                        for: strategyDecision,
                        preferredStructuralKind: .structuralRepresentationReadiness,
                        structural: structural
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .detailReadiness,
                            token: "readiness",
                            strategyDecision: strategyDecision,
                            planningDecision: planning,
                            structuralDecision: structuralAnchor
                        )
                    )
                }

            case .detailAuthoringConfidence:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .representationConfidence else { continue }
                    guard let planning = planningDecision(
                        for: strategyDecision,
                        in: planByIdentifier
                    )
                    else { continue }
                    guard let structuralAnchor = structuralLineageAnchor(
                        for: strategyDecision,
                        preferredStructuralKind: .structuralAuthoringConfidence,
                        structural: structural
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .detailAuthoringConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning,
                            structuralDecision: structuralAnchor
                        )
                    )
                }
            }
        }

        if requiresNonEmptyDetailDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Detail Authoring requires at least one strategy-supported Detail Authoring Decision."
            )
        }

        return proposals
    }

    // MARK: - Private

    private func planningDecision(
        for strategyDecision: GenerationEngine3AuthoringStrategyDecision,
        in planByIdentifier: [GenerationEngine3PlanningDecisionIdentifier: GenerationEngine3PlanningDecision]
    ) -> GenerationEngine3PlanningDecision? {
        guard let planningID = strategyDecision.sourcePlanningDecisionIdentifier else {
            return nil
        }
        return planByIdentifier[planningID]
    }

    /// Deterministic Structural Authoring lineage anchor for a Strategy Decision.
    ///
    /// Prefers a structural decision sharing the same Strategy Decision identity,
    /// then a preferred structural kind, then structural readiness, then the
    /// first structural decision.
    private func structuralLineageAnchor(
        for strategyDecision: GenerationEngine3AuthoringStrategyDecision,
        preferredStructuralKind: GenerationEngine3StructuralAuthoringKind?,
        structural: GenerationEngine3StructuralAuthoring
    ) -> GenerationEngine3StructuralAuthoringDecision? {
        if let shared = structural.structuralDecisions.first(where: {
            $0.sourceStrategyDecisionIdentifier == strategyDecision.identifier
        }) {
            return shared
        }

        if let preferredStructuralKind,
           let preferred = structural.structuralDecisions.first(where: {
               $0.kind == preferredStructuralKind
           })
        {
            return preferred
        }

        if let readiness = structural.structuralDecisions.first(where: {
            $0.kind == .structuralRepresentationReadiness
        }) {
            return readiness
        }

        return structural.structuralDecisions.first
    }

    private func proposal(
        kind: GenerationEngine3DetailAuthoringKind,
        token: String,
        strategyDecision: GenerationEngine3AuthoringStrategyDecision,
        planningDecision: GenerationEngine3PlanningDecision,
        structuralDecision: GenerationEngine3StructuralAuthoringDecision
    ) throws -> GenerationEngine3DetailAuthoringDecisionProposal {
        let category = try GenerationEngine3DetailAuthoringDecision.category(
            for: kind,
            planningCategory: planningDecision.category
        )

        return GenerationEngine3DetailAuthoringDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3AuthoringDecisionIdentifier(
                "detailAuthoring.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: strategyDecision.confidence,
            descriptor: "detailAuthoring.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourcePlanningDecisionIdentifier: planningDecision.identifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier,
            sourceStructuralDecisionIdentifier: structuralDecision.identifier
        )
    }
}
