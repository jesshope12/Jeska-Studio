//
//  GenerationEngine3AuthoringStrategyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Authoring Strategy policy.
//
//  Declares how an Artwork Plan becomes Authoring Strategy Decisions.
//  Does not construct regions, refine geometry, evaluate paintability,
//  assemble Artwork Representation, or perform generation behaviour.
//

import Foundation

/// Deterministic proposal for one Authoring Strategy Decision before recording.
///
/// Proposal material only — not Structural Authoring and not region authorship.
nonisolated struct GenerationEngine3AuthoringStrategyDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3AuthoringStrategyKind
    let identifier: GenerationEngine3AuthoringDecisionIdentifier
    let category: GenerationEngine3AuthoringDecisionCategory
    let confidence: GenerationEngine3AuthoringConfidence
    let descriptor: String
    let sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier

    init(
        kind: GenerationEngine3AuthoringStrategyKind,
        identifier: GenerationEngine3AuthoringDecisionIdentifier,
        category: GenerationEngine3AuthoringDecisionCategory,
        confidence: GenerationEngine3AuthoringConfidence,
        descriptor: String,
        sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourcePlanningDecisionIdentifier = sourcePlanningDecisionIdentifier
    }
}

/// Deterministic Authoring Strategy posture for Artwork Authoring.
///
/// Same Artwork Plan, Planning Confidence, run binding, configuration, and
/// policy produce the same authoring strategy decision proposals. Reads
/// Artwork Plan only — not Artistic Intent, Visual Evidence, or Geometry.
nonisolated struct GenerationEngine3AuthoringStrategyPolicy: Sendable, Hashable, Codable {
    /// Authoring Strategy kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3AuthoringStrategyKind]

    /// When true, at least one Authoring Strategy Decision must be proposed.
    let requiresNonEmptyAuthoringDecisions: Bool

    /// When true, Artwork Plan must contain at least one Planning Decision.
    let requiresNonEmptyPlan: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Plan Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, Planning Confidence must be strong or moderate.
    let requiresSufficientPlanningConfidence: Bool

    /// Default policy producing the full Authoring Strategy kind catalogue.
    static let `default` = GenerationEngine3AuthoringStrategyPolicy(
        kinds: GenerationEngine3AuthoringStrategyKind.allCases,
        requiresNonEmptyAuthoringDecisions: true,
        requiresNonEmptyPlan: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresSufficientPlanningConfidence: true
    )

    init(
        kinds: [GenerationEngine3AuthoringStrategyKind],
        requiresNonEmptyAuthoringDecisions: Bool = true,
        requiresNonEmptyPlan: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresSufficientPlanningConfidence: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyAuthoringDecisions = requiresNonEmptyAuthoringDecisions
        self.requiresNonEmptyPlan = requiresNonEmptyPlan
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresSufficientPlanningConfidence = requiresSufficientPlanningConfidence
    }

    /// Evaluates whether Authoring Strategy may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        plan: GenerationEngine3ArtworkPlan,
        authoringContext: GenerationEngine3AuthoringDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Authoring Strategy policy declares no authoring strategy kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Authoring Strategy policy declares duplicate authoring strategy kinds."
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
                    detail: "Authoring Strategy requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let planContext = plan.context

        guard planContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Authoring Strategy Plan context run identity does not match Generation Run identity."
            )
        }

        guard planContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Authoring Strategy Plan context configuration identity does not match Generation Run configuration."
            )
        }

        guard planContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Authoring Strategy Plan context artwork identity does not match Generation Run provenance."
            )
        }

        guard authoringContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Authoring Strategy decision context run identity does not match Generation Run identity."
            )
        }

        guard authoringContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Authoring Strategy decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard authoringContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Authoring Strategy decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard authoringContext.preservesArtworkPlanLineage(
            of: planContext.planningPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Authoring Strategy decision context does not preserve Artwork Plan pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .missingRequiredFacet,
                    detail: "Authoring Strategy requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard planContext.sourceIdentity == runSource,
                  planContext.sourceIdentity == modelSource,
                  authoringContext.sourceIdentity == planContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .ownershipViolation,
                    detail: "Authoring Strategy Source Identity does not match run, Canonical Artwork Model, or decision context."
                )
            }
        }

        if requiresNonEmptyPlan, plan.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Authoring Strategy requires non-empty Artwork Plan."
            )
        }

        if requiresSufficientPlanningConfidence {
            switch plan.planningConfidence {
            case .strong, .moderate:
                break
            case .weak, .ambiguous, .conflicting:
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .contractUnmet,
                    detail: "Authoring Strategy requires sufficient Planning Confidence; found \(plan.planningConfidence.rawValue)."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Authoring Strategy Decision proposals from `plan`.
    ///
    /// Uses Artwork Plan decisions and groups only. Does not invent plan
    /// content, construct regions, or assemble Artwork Representation.
    func proposals(
        from plan: GenerationEngine3ArtworkPlan
    ) throws -> [GenerationEngine3AuthoringStrategyDecisionProposal] {
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3AuthoringStrategyDecisionProposal] = []

        // Emit kinds in policy kind order for deterministic proposal shape.
        for kind in kinds {
            guard enabledKinds.contains(kind) else { continue }

            switch kind {
            case .executionSequencing:
                for group in plan.groups {
                    guard let anchor = group.decisions.first else { continue }
                    proposals.append(
                        proposal(
                            kind: .executionSequencing,
                            token: group.kind.rawValue,
                            planningDecision: anchor
                        )
                    )
                }

            case .executionPriority:
                for decision in plan.orderedDecisions {
                    proposals.append(
                        proposal(
                            kind: .executionPriority,
                            token: decision.category.rawValue,
                            planningDecision: decision
                        )
                    )
                }

            case .authoringOrder:
                for group in plan.groups {
                    guard let anchor = group.decisions.first else { continue }
                    proposals.append(
                        proposal(
                            kind: .authoringOrder,
                            token: group.kind.rawValue,
                            planningDecision: anchor
                        )
                    )
                }

            case .representationReadiness:
                guard let anchor = plan.orderedDecisions.first else { break }
                proposals.append(
                    proposal(
                        kind: .representationReadiness,
                        token: Self.readinessToken(for: plan.planningConfidence),
                        planningDecision: anchor,
                        confidence: Self.authoringConfidence(from: plan.planningConfidence)
                    )
                )

            case .representationConfidence:
                guard let anchor = plan.orderedDecisions.first else { break }
                proposals.append(
                    proposal(
                        kind: .representationConfidence,
                        token: plan.planningConfidence.rawValue,
                        planningDecision: anchor,
                        confidence: Self.authoringConfidence(from: plan.planningConfidence)
                    )
                )
            }
        }

        if requiresNonEmptyAuthoringDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Authoring Strategy requires at least one plan-supported Authoring Strategy Decision."
            )
        }

        return proposals
    }

    // MARK: - Mapping

    /// Maps Planning Confidence onto Authoring Confidence without upgrade.
    static func authoringConfidence(
        from planningConfidence: GenerationEngine3PlanningConfidence
    ) -> GenerationEngine3AuthoringConfidence {
        switch planningConfidence {
        case .strong: return .strong
        case .moderate: return .moderate
        case .weak: return .weak
        case .ambiguous: return .ambiguous
        case .conflicting: return .conflicting
        }
    }

    /// Deterministic readiness token derived from Planning Confidence.
    static func readinessToken(
        for planningConfidence: GenerationEngine3PlanningConfidence
    ) -> String {
        switch planningConfidence {
        case .strong, .moderate:
            return "constructionReady"
        case .weak:
            return "coherent"
        case .ambiguous, .conflicting:
            return "incomplete"
        }
    }

    // MARK: - Private

    private func proposal(
        kind: GenerationEngine3AuthoringStrategyKind,
        token: String,
        planningDecision: GenerationEngine3PlanningDecision,
        confidence: GenerationEngine3AuthoringConfidence? = nil
    ) -> GenerationEngine3AuthoringStrategyDecisionProposal {
        let resolvedConfidence = confidence
            ?? Self.authoringConfidence(from: planningDecision.confidence)

        return GenerationEngine3AuthoringStrategyDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoringStrategy.\(kind.rawValue).\(token).\(planningDecision.ordinal).\(planningDecision.descriptor)"
            ),
            category: GenerationEngine3AuthoringStrategyDecision.category(for: kind),
            confidence: resolvedConfidence,
            descriptor: "authoringStrategy.\(kind.rawValue):\(token):\(planningDecision.descriptor)",
            sourcePlanningDecisionIdentifier: planningDecision.identifier
        )
    }
}
