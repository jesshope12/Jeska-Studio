//
//  GenerationEngine3PrimaryPaintabilityEvaluationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Primary Paintability Evaluation policy.
//
//  Declares how Paintability Evaluation Strategy and Refined Geometry become
//  Primary Paintability Evaluation Decisions. Does not perform secondary
//  evaluation, assemble Paintability Evaluation, validate quality, mutate
//  geometry, or perform generation behaviour.
//

import Foundation

/// Deterministic proposal for one Primary Paintability Evaluation Decision before recording.
///
/// Proposal material only — not Secondary Paintability Evaluation and not Paintability Evaluation Assembly.
nonisolated struct GenerationEngine3PrimaryPaintabilityEvaluationDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3PrimaryPaintabilityEvaluationKind
    let identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    let category: GenerationEngine3PaintabilityEvaluationDecisionCategory
    let confidence: GenerationEngine3PaintabilityEvaluationConfidence
    let descriptor: String
    let sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier
    let sourceStrategyDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier

    init(
        kind: GenerationEngine3PrimaryPaintabilityEvaluationKind,
        identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier,
        category: GenerationEngine3PaintabilityEvaluationDecisionCategory,
        confidence: GenerationEngine3PaintabilityEvaluationConfidence,
        descriptor: String,
        sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier,
        sourceStrategyDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceGeometryRefinementDecisionIdentifier = sourceGeometryRefinementDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }
}

/// Deterministic Primary Paintability Evaluation posture for Paintability Evaluation.
///
/// Same Paintability Evaluation Strategy, Refined Geometry, run binding, configuration,
/// and policy produce the same primary paintability evaluation decision proposals.
/// Reads Strategy and Refined Geometry only — not Artwork Representation, Artwork Plan,
/// Artistic Intent, Visual Evidence, Secondary Paintability Evaluation, or Quality Validation.
nonisolated struct GenerationEngine3PrimaryPaintabilityEvaluationPolicy: Sendable, Hashable, Codable {
    /// Primary Paintability Evaluation kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3PrimaryPaintabilityEvaluationKind]

    /// When true, at least one Primary Paintability Evaluation Decision must be proposed.
    let requiresNonEmptyPrimaryDecisions: Bool

    /// When true, Paintability Evaluation Strategy must contain at least one decision.
    let requiresNonEmptyStrategy: Bool

    /// When true, Refined Geometry must contain at least one Geometry Refinement Decision.
    let requiresNonEmptyRefinedGeometry: Bool

    /// When true, Refined Geometry must include support for every enabled evaluation dimension.
    let requiresPrimaryRefinedGeometrySupport: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Refined Geometry / Strategy Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, Geometry Refinement State must be `.evaluationReady`.
    let requiresEvaluationReadyRefinedGeometry: Bool

    /// Default policy producing the full Primary Paintability Evaluation kind catalogue.
    static let `default` = GenerationEngine3PrimaryPaintabilityEvaluationPolicy(
        kinds: GenerationEngine3PrimaryPaintabilityEvaluationKind.allCases,
        requiresNonEmptyPrimaryDecisions: true,
        requiresNonEmptyStrategy: true,
        requiresNonEmptyRefinedGeometry: true,
        requiresPrimaryRefinedGeometrySupport: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresEvaluationReadyRefinedGeometry: true
    )

    init(
        kinds: [GenerationEngine3PrimaryPaintabilityEvaluationKind],
        requiresNonEmptyPrimaryDecisions: Bool = true,
        requiresNonEmptyStrategy: Bool = true,
        requiresNonEmptyRefinedGeometry: Bool = true,
        requiresPrimaryRefinedGeometrySupport: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresEvaluationReadyRefinedGeometry: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyPrimaryDecisions = requiresNonEmptyPrimaryDecisions
        self.requiresNonEmptyStrategy = requiresNonEmptyStrategy
        self.requiresNonEmptyRefinedGeometry = requiresNonEmptyRefinedGeometry
        self.requiresPrimaryRefinedGeometrySupport = requiresPrimaryRefinedGeometrySupport
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
    }

    /// Primary evaluation dimension kinds that require Refined Geometry category support.
    static let evaluationDimensionKinds: [GenerationEngine3PrimaryPaintabilityEvaluationKind] = [
        .primaryRegionUsability,
        .primaryRegionAccessibility,
        .primaryRegionReadability,
        .primaryInteractionSuitability,
        .primaryGeometricPaintability,
        .primaryStructuralPaintability,
    ]

    /// Evaluates whether Primary Paintability Evaluation may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, Refined Geometry, or Canonical Artwork Model.
    func evaluateEligibility(
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        evaluationContext: GenerationEngine3PaintabilityEvaluationDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Primary Paintability Evaluation policy declares no primary paintability evaluation kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Primary Paintability Evaluation policy declares duplicate primary paintability evaluation kinds."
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
                    domain: .paintabilityEvaluation,
                    kind: .missingRequiredFacet,
                    detail: "Primary Paintability Evaluation requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let geometryContext = refinedGeometry.context

        guard geometryContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation Refined Geometry context run identity does not match Generation Run identity."
            )
        }

        guard geometryContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation Refined Geometry context configuration identity does not match Generation Run configuration."
            )
        }

        guard geometryContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation Refined Geometry context artwork identity does not match Generation Run provenance."
            )
        }

        guard strategy.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation Strategy run identity does not match Generation Run identity."
            )
        }

        guard strategy.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation Strategy configuration identity does not match Generation Run configuration."
            )
        }

        guard strategy.constructionPassIdentity == geometryContext.constructionPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation Strategy does not preserve Region Model pass lineage."
            )
        }

        guard strategy.refinementPassIdentity == geometryContext.refinementPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation Strategy does not preserve Refined Geometry pass lineage."
            )
        }

        guard strategy.evaluationPassIdentity == evaluationContext.evaluationPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation Strategy evaluation pass does not match decision collection evaluation pass."
            )
        }

        guard evaluationContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation decision context run identity does not match Generation Run identity."
            )
        }

        guard evaluationContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard evaluationContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard evaluationContext.preservesRegionModelLineage(
            of: geometryContext.constructionPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation decision context does not preserve Region Model pass lineage."
            )
        }

        guard evaluationContext.preservesRefinedGeometryLineage(
            of: geometryContext.refinementPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Primary Paintability Evaluation decision context does not preserve Refined Geometry pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .missingRequiredFacet,
                    detail: "Primary Paintability Evaluation requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard geometryContext.sourceIdentity == runSource,
                  geometryContext.sourceIdentity == modelSource,
                  strategy.sourceIdentity == geometryContext.sourceIdentity,
                  evaluationContext.sourceIdentity == geometryContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .ownershipViolation,
                    detail: "Primary Paintability Evaluation Source Identity does not match run, Canonical Artwork Model, Strategy, or decision context."
                )
            }
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Primary Paintability Evaluation requires non-empty Paintability Evaluation Strategy."
            )
        }

        if requiresNonEmptyRefinedGeometry, refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Primary Paintability Evaluation requires non-empty Refined Geometry."
            )
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Primary Paintability Evaluation requires evaluation-ready Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }

            guard strategy.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Primary Paintability Evaluation requires evaluation-ready Strategy grounding; found \(strategy.refinementState.rawValue)."
                )
            }
        }

        switch refinedGeometry.refinementConfidence {
        case .strong, .moderate:
            break
        case .weak, .ambiguous, .conflicting:
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Primary Paintability Evaluation requires authoritative Geometry Refinement Confidence; found \(refinedGeometry.refinementConfidence.rawValue)."
            )
        }

        if requiresPrimaryRefinedGeometrySupport {
            for dimensionKind in Self.evaluationDimensionKinds where kinds.contains(dimensionKind) {
                let hasSupport = refinedGeometry.orderedDecisions.contains {
                    GenerationEngine3PrimaryPaintabilityEvaluationDecision.isSupported(
                        by: $0.category,
                        for: dimensionKind
                    )
                }
                guard hasSupport else {
                    return GenerationEngine3ContractError(
                        domain: .paintabilityEvaluation,
                        kind: .contractUnmet,
                        detail: "Primary Paintability Evaluation requires Refined Geometry support for \(dimensionKind.rawValue)."
                    )
                }
            }
        }

        return nil
    }

    /// Produces deterministic Primary Paintability Evaluation Decision proposals from Strategy + Refined Geometry.
    ///
    /// Uses Paintability Evaluation Strategy Decisions and Refined Geometry lineage only.
    /// Performs primary paintability evaluation commitments; does not invent strategy content,
    /// perform secondary evaluation, assemble Paintability Evaluation, or mutate geometry.
    func proposals(
        from strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        refinedGeometry: GenerationEngine3RefinedGeometry
    ) throws -> [GenerationEngine3PrimaryPaintabilityEvaluationDecisionProposal] {
        let refinementByIdentifier = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.primaryPaintabilityEvaluation.proposals.indexRefinedGeometry"
        ) {
            Dictionary(
                uniqueKeysWithValues: refinedGeometry.orderedDecisions.map { ($0.identifier, $0) }
            )
        }
        var proposals: [GenerationEngine3PrimaryPaintabilityEvaluationDecisionProposal] = []

        try GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.primaryPaintabilityEvaluation.proposals.enumerate"
        ) {
            for kind in kinds {
            switch kind {
            case .primaryRegionUsability,
                 .primaryRegionAccessibility,
                 .primaryRegionReadability,
                 .primaryInteractionSuitability,
                 .primaryGeometricPaintability,
                 .primaryStructuralPaintability:
                for strategyDecision in strategy.strategyDecisions {
                    guard let refinement = refinementDecision(
                        for: strategyDecision,
                        in: refinementByIdentifier
                    ),
                    GenerationEngine3PrimaryPaintabilityEvaluationDecision.isSupported(
                        by: refinement.category,
                        for: kind
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: kind,
                            token: refinement.category.rawValue,
                            strategyDecision: strategyDecision,
                            refinementDecision: refinement
                        )
                    )
                }

            case .primaryEvaluationOrdering:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .evaluationSequencing
                        || strategyDecision.kind == .evaluationOrder
                    else { continue }
                    guard let refinement = refinementDecision(
                        for: strategyDecision,
                        in: refinementByIdentifier
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .primaryEvaluationOrdering,
                            token: refinement.category.rawValue,
                            strategyDecision: strategyDecision,
                            refinementDecision: refinement
                        )
                    )
                }

            case .primaryEvaluationPriority:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .evaluationPriority else { continue }
                    guard let refinement = refinementDecision(
                        for: strategyDecision,
                        in: refinementByIdentifier
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .primaryEvaluationPriority,
                            token: refinement.category.rawValue,
                            strategyDecision: strategyDecision,
                            refinementDecision: refinement
                        )
                    )
                }

            case .primaryEvaluationReadiness:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .paintabilityEvaluationReadiness else { continue }
                    guard let refinement = refinementDecision(
                        for: strategyDecision,
                        in: refinementByIdentifier
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .primaryEvaluationReadiness,
                            token: "readiness",
                            strategyDecision: strategyDecision,
                            refinementDecision: refinement
                        )
                    )
                }

            case .primaryEvaluationConfidence:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .evaluationConfidence else { continue }
                    guard let refinement = refinementDecision(
                        for: strategyDecision,
                        in: refinementByIdentifier
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .primaryEvaluationConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            refinementDecision: refinement
                        )
                    )
                }
            }
            }
        }

        if requiresNonEmptyPrimaryDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Primary Paintability Evaluation requires at least one strategy-supported Primary Paintability Evaluation Decision."
            )
        }

        return proposals
    }

    /// Aggregates Primary Paintability Evaluation Confidence as the weakest decision confidence.
    ///
    /// Fail-closed when decisions are empty. Does not modify Geometry Refinement Confidence.
    static func evaluationConfidence(
        from decisions: [GenerationEngine3PrimaryPaintabilityEvaluationDecision]
    ) throws -> GenerationEngine3PaintabilityEvaluationConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Primary Paintability Evaluation cannot derive Paintability Evaluation Confidence from an empty decision set."
            )
        }

        return decisions.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    /// Maps Geometry Refinement Confidence onto Paintability Evaluation Confidence without upgrade.
    static func evaluationConfidence(
        from refinementConfidence: GenerationEngine3GeometryRefinementConfidence
    ) -> GenerationEngine3PaintabilityEvaluationConfidence {
        switch refinementConfidence {
        case .strong: return .strong
        case .moderate: return .moderate
        case .weak: return .weak
        case .ambiguous: return .ambiguous
        case .conflicting: return .conflicting
        }
    }

    // MARK: - Private

    private func refinementDecision(
        for strategyDecision: GenerationEngine3PaintabilityEvaluationStrategyDecision,
        in refinementByIdentifier: [GenerationEngine3GeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecision]
    ) -> GenerationEngine3GeometryRefinementDecision? {
        guard let refinementID = strategyDecision.sourceGeometryRefinementDecisionIdentifier else {
            return nil
        }
        return refinementByIdentifier[refinementID]
    }

    private func proposal(
        kind: GenerationEngine3PrimaryPaintabilityEvaluationKind,
        token: String,
        strategyDecision: GenerationEngine3PaintabilityEvaluationStrategyDecision,
        refinementDecision: GenerationEngine3GeometryRefinementDecision
    ) -> GenerationEngine3PrimaryPaintabilityEvaluationDecisionProposal {
        let category = GenerationEngine3PrimaryPaintabilityEvaluationDecision.category(for: kind)
        let refinementMapped = Self.evaluationConfidence(from: refinementDecision.confidence)
        let confidence = Self.weaker(strategyDecision.confidence, refinementMapped)

        return GenerationEngine3PrimaryPaintabilityEvaluationDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "primaryPaintabilityEvaluation.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: confidence,
            descriptor: "primaryPaintabilityEvaluation.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourceGeometryRefinementDecisionIdentifier: refinementDecision.identifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier
        )
    }

    private static func weaker(
        _ lhs: GenerationEngine3PaintabilityEvaluationConfidence,
        _ rhs: GenerationEngine3PaintabilityEvaluationConfidence
    ) -> GenerationEngine3PaintabilityEvaluationConfidence {
        confidenceIsWeaker(lhs, rhs) ? lhs : rhs
    }

    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3PaintabilityEvaluationConfidence,
        _ rhs: GenerationEngine3PaintabilityEvaluationConfidence
    ) -> Bool {
        confidenceRank(lhs) > confidenceRank(rhs)
    }

    private static func confidenceRank(
        _ confidence: GenerationEngine3PaintabilityEvaluationConfidence
    ) -> Int {
        switch confidence {
        case .strong: return 0
        case .moderate: return 1
        case .weak: return 2
        case .ambiguous: return 3
        case .conflicting: return 4
        }
    }
}
