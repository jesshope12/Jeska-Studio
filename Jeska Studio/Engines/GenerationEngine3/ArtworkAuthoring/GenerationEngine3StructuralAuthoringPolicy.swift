//
//  GenerationEngine3StructuralAuthoringPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Structural Authoring policy.
//
//  Declares how Authoring Strategy becomes Structural Authoring Decisions.
//  Does not author fine detail, assemble Artwork Representation, construct
//  regions, refine geometry, or perform generation behaviour.
//

import Foundation

/// Deterministic proposal for one Structural Authoring Decision before recording.
///
/// Proposal material only — not Detail Authoring and not region authorship.
nonisolated struct GenerationEngine3StructuralAuthoringDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3StructuralAuthoringKind
    let identifier: GenerationEngine3AuthoringDecisionIdentifier
    let category: GenerationEngine3AuthoringDecisionCategory
    let confidence: GenerationEngine3AuthoringConfidence
    let descriptor: String
    let sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier
    let sourceStrategyDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier

    init(
        kind: GenerationEngine3StructuralAuthoringKind,
        identifier: GenerationEngine3AuthoringDecisionIdentifier,
        category: GenerationEngine3AuthoringDecisionCategory,
        confidence: GenerationEngine3AuthoringConfidence,
        descriptor: String,
        sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier,
        sourceStrategyDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourcePlanningDecisionIdentifier = sourcePlanningDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }
}

/// Deterministic Structural Authoring posture for Artwork Authoring.
///
/// Same Authoring Strategy, Artwork Plan, run binding, configuration, and
/// policy produce the same structural authoring decision proposals. Reads
/// Authoring Strategy and Artwork Plan only — not Artistic Intent, Visual
/// Evidence, Detail Authoring, or Geometry.
nonisolated struct GenerationEngine3StructuralAuthoringPolicy: Sendable, Hashable, Codable {
    /// Structural Authoring kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3StructuralAuthoringKind]

    /// When true, at least one Structural Authoring Decision must be proposed.
    let requiresNonEmptyStructuralDecisions: Bool

    /// When true, Authoring Strategy must contain at least one decision.
    let requiresNonEmptyStrategy: Bool

    /// When true, Artwork Plan must contain at least one Planning Decision.
    let requiresNonEmptyPlan: Bool

    /// When true, Artwork Plan must include preservation or simplification decisions.
    let requiresStructuralPlanSupport: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Plan / Strategy Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full Structural Authoring kind catalogue.
    static let `default` = GenerationEngine3StructuralAuthoringPolicy(
        kinds: GenerationEngine3StructuralAuthoringKind.allCases,
        requiresNonEmptyStructuralDecisions: true,
        requiresNonEmptyStrategy: true,
        requiresNonEmptyPlan: true,
        requiresStructuralPlanSupport: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3StructuralAuthoringKind],
        requiresNonEmptyStructuralDecisions: Bool = true,
        requiresNonEmptyStrategy: Bool = true,
        requiresNonEmptyPlan: Bool = true,
        requiresStructuralPlanSupport: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyStructuralDecisions = requiresNonEmptyStructuralDecisions
        self.requiresNonEmptyStrategy = requiresNonEmptyStrategy
        self.requiresNonEmptyPlan = requiresNonEmptyPlan
        self.requiresStructuralPlanSupport = requiresStructuralPlanSupport
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether Structural Authoring may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        strategy: GenerationEngine3AuthoringStrategy,
        plan: GenerationEngine3ArtworkPlan,
        authoringContext: GenerationEngine3AuthoringDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Structural Authoring policy declares no structural authoring kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Structural Authoring policy declares duplicate structural authoring kinds."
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
                    detail: "Structural Authoring requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let planContext = plan.context

        guard planContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Structural Authoring Plan context run identity does not match Generation Run identity."
            )
        }

        guard planContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Structural Authoring Plan context configuration identity does not match Generation Run configuration."
            )
        }

        guard planContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Structural Authoring Plan context artwork identity does not match Generation Run provenance."
            )
        }

        guard strategy.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Structural Authoring Strategy run identity does not match Generation Run identity."
            )
        }

        guard strategy.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Structural Authoring Strategy configuration identity does not match Generation Run configuration."
            )
        }

        guard strategy.planningPassIdentity == planContext.planningPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Structural Authoring Strategy does not preserve Artwork Plan pass lineage."
            )
        }

        guard strategy.authoringPassIdentity == authoringContext.authoringPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Structural Authoring Strategy authoring pass does not match decision collection authoring pass."
            )
        }

        guard authoringContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Structural Authoring decision context run identity does not match Generation Run identity."
            )
        }

        guard authoringContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Structural Authoring decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard authoringContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Structural Authoring decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard authoringContext.preservesArtworkPlanLineage(
            of: planContext.planningPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Structural Authoring decision context does not preserve Artwork Plan pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .missingRequiredFacet,
                    detail: "Structural Authoring requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard planContext.sourceIdentity == runSource,
                  planContext.sourceIdentity == modelSource,
                  strategy.sourceIdentity == planContext.sourceIdentity,
                  authoringContext.sourceIdentity == planContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .ownershipViolation,
                    detail: "Structural Authoring Source Identity does not match run, Canonical Artwork Model, Strategy, or decision context."
                )
            }
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Structural Authoring requires non-empty Authoring Strategy."
            )
        }

        if requiresNonEmptyPlan, plan.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Structural Authoring requires non-empty Artwork Plan."
            )
        }

        if requiresStructuralPlanSupport {
            let hasStructuralSupport = plan.orderedDecisions.contains {
                GenerationEngine3StructuralAuthoringDecision.isStructuralPlanningCategory($0.category)
            }
            guard hasStructuralSupport else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .contractUnmet,
                    detail: "Structural Authoring requires Artwork Plan preservation or simplification support."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Structural Authoring Decision proposals from Strategy + Plan.
    ///
    /// Uses Authoring Strategy Decisions and Artwork Plan lineage only. Does not
    /// invent strategy content, author fine detail, or assemble Artwork Representation.
    func proposals(
        from strategy: GenerationEngine3AuthoringStrategy,
        plan: GenerationEngine3ArtworkPlan
    ) throws -> [GenerationEngine3StructuralAuthoringDecisionProposal] {
        let planByIdentifier = Dictionary(
            uniqueKeysWithValues: plan.orderedDecisions.map { ($0.identifier, $0) }
        )
        var proposals: [GenerationEngine3StructuralAuthoringDecisionProposal] = []

        for kind in kinds {
            switch kind {
            case .structuralExecution:
                for strategyDecision in strategy.strategyDecisions {
                    guard let planning = planningDecision(
                        for: strategyDecision,
                        in: planByIdentifier
                    ),
                    GenerationEngine3StructuralAuthoringDecision.isStructuralPlanningCategory(
                        planning.category
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .structuralExecution,
                            token: planning.category.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning
                        )
                    )
                }

            case .structuralOrdering:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .executionSequencing
                        || strategyDecision.kind == .authoringOrder
                    else { continue }
                    guard let planning = planningDecision(
                        for: strategyDecision,
                        in: planByIdentifier
                    ),
                    GenerationEngine3StructuralAuthoringDecision.isStructuralPlanningCategory(
                        planning.category
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .structuralOrdering,
                            token: planning.category.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning
                        )
                    )
                }

            case .structuralPriority:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .executionPriority else { continue }
                    guard let planning = planningDecision(
                        for: strategyDecision,
                        in: planByIdentifier
                    ),
                    GenerationEngine3StructuralAuthoringDecision.isStructuralPlanningCategory(
                        planning.category
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .structuralPriority,
                            token: planning.category.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning
                        )
                    )
                }

            case .structuralRepresentationReadiness:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .representationReadiness else { continue }
                    guard let planning = planningDecision(
                        for: strategyDecision,
                        in: planByIdentifier
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .structuralRepresentationReadiness,
                            token: "readiness",
                            strategyDecision: strategyDecision,
                            planningDecision: planning
                        )
                    )
                }

            case .structuralAuthoringConfidence:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .representationConfidence else { continue }
                    guard let planning = planningDecision(
                        for: strategyDecision,
                        in: planByIdentifier
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .structuralAuthoringConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning
                        )
                    )
                }
            }
        }

        if requiresNonEmptyStructuralDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Structural Authoring requires at least one strategy-supported Structural Authoring Decision."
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

    private func proposal(
        kind: GenerationEngine3StructuralAuthoringKind,
        token: String,
        strategyDecision: GenerationEngine3AuthoringStrategyDecision,
        planningDecision: GenerationEngine3PlanningDecision
    ) throws -> GenerationEngine3StructuralAuthoringDecisionProposal {
        let category = try GenerationEngine3StructuralAuthoringDecision.category(
            for: kind,
            planningCategory: planningDecision.category
        )

        return GenerationEngine3StructuralAuthoringDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3AuthoringDecisionIdentifier(
                "structuralAuthoring.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: strategyDecision.confidence,
            descriptor: "structuralAuthoring.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourcePlanningDecisionIdentifier: planningDecision.identifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier
        )
    }
}
