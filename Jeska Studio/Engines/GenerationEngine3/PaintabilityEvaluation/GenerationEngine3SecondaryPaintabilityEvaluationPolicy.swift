//
//  GenerationEngine3SecondaryPaintabilityEvaluationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Secondary Paintability Evaluation policy.
//
//  Declares how Primary Paintability Evaluation becomes complementary Secondary
//  Paintability Evaluation Decisions. Does not assemble Paintability Evaluation,
//  validate quality, mutate geometry, or rewrite Primary decisions.
//

import Foundation

/// Deterministic proposal for one Secondary Paintability Evaluation Decision before recording.
///
/// Proposal material only — not Paintability Evaluation Assembly and not Quality Validation.
nonisolated struct GenerationEngine3SecondaryPaintabilityEvaluationDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3SecondaryPaintabilityEvaluationKind
    let identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    let category: GenerationEngine3PaintabilityEvaluationDecisionCategory
    let confidence: GenerationEngine3PaintabilityEvaluationConfidence
    let descriptor: String
    let sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier
    let sourceStrategyDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    let sourcePrimaryDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier

    init(
        kind: GenerationEngine3SecondaryPaintabilityEvaluationKind,
        identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier,
        category: GenerationEngine3PaintabilityEvaluationDecisionCategory,
        confidence: GenerationEngine3PaintabilityEvaluationConfidence,
        descriptor: String,
        sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier,
        sourceStrategyDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier,
        sourcePrimaryDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceGeometryRefinementDecisionIdentifier = sourceGeometryRefinementDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourcePrimaryDecisionIdentifier = sourcePrimaryDecisionIdentifier
    }
}

/// Deterministic Secondary Paintability Evaluation posture for Paintability Evaluation.
///
/// Same Primary, Strategy, Refined Geometry, run binding, configuration, and policy
/// produce the same secondary paintability evaluation decision proposals. Reads
/// Primary, Strategy, and Refined Geometry only — not Artwork Representation,
/// Artwork Plan, Artistic Intent, Visual Evidence, or Quality Validation.
nonisolated struct GenerationEngine3SecondaryPaintabilityEvaluationPolicy: Sendable, Hashable, Codable {
    /// Secondary Paintability Evaluation kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3SecondaryPaintabilityEvaluationKind]

    /// When true, at least one Secondary Paintability Evaluation Decision must be proposed.
    let requiresNonEmptySecondaryDecisions: Bool

    /// When true, Primary Paintability Evaluation must contain at least one decision.
    let requiresNonEmptyPrimaryEvaluation: Bool

    /// When true, Paintability Evaluation Strategy must contain at least one decision.
    let requiresNonEmptyStrategy: Bool

    /// When true, Refined Geometry must contain at least one Geometry Refinement Decision.
    let requiresNonEmptyRefinedGeometry: Bool

    /// When true, Refined Geometry must include neighbourhood boundary / topology support.
    let requiresSecondaryRefinedGeometrySupport: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Source Identity must match run / CAM / Strategy / Primary / context.
    let requiresMatchingSourceIdentity: Bool

    /// When true, Geometry Refinement State must be `.evaluationReady`.
    let requiresEvaluationReadyRefinedGeometry: Bool

    /// Default policy producing the full Secondary Paintability Evaluation kind catalogue.
    static let `default` = GenerationEngine3SecondaryPaintabilityEvaluationPolicy(
        kinds: GenerationEngine3SecondaryPaintabilityEvaluationKind.allCases,
        requiresNonEmptySecondaryDecisions: true,
        requiresNonEmptyPrimaryEvaluation: true,
        requiresNonEmptyStrategy: true,
        requiresNonEmptyRefinedGeometry: true,
        requiresSecondaryRefinedGeometrySupport: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresEvaluationReadyRefinedGeometry: true
    )

    init(
        kinds: [GenerationEngine3SecondaryPaintabilityEvaluationKind],
        requiresNonEmptySecondaryDecisions: Bool = true,
        requiresNonEmptyPrimaryEvaluation: Bool = true,
        requiresNonEmptyStrategy: Bool = true,
        requiresNonEmptyRefinedGeometry: Bool = true,
        requiresSecondaryRefinedGeometrySupport: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresEvaluationReadyRefinedGeometry: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptySecondaryDecisions = requiresNonEmptySecondaryDecisions
        self.requiresNonEmptyPrimaryEvaluation = requiresNonEmptyPrimaryEvaluation
        self.requiresNonEmptyStrategy = requiresNonEmptyStrategy
        self.requiresNonEmptyRefinedGeometry = requiresNonEmptyRefinedGeometry
        self.requiresSecondaryRefinedGeometrySupport = requiresSecondaryRefinedGeometrySupport
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
    }

    /// Evaluates whether Secondary Paintability Evaluation may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, Primary, Refined Geometry, or CAM.
    func evaluateEligibility(
        primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        evaluationContext: GenerationEngine3PaintabilityEvaluationDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Secondary Paintability Evaluation policy declares no secondary paintability evaluation kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Secondary Paintability Evaluation policy declares duplicate secondary paintability evaluation kinds."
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
                    detail: "Secondary Paintability Evaluation requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let geometryContext = refinedGeometry.context

        guard geometryContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Refined Geometry context run identity does not match Generation Run identity."
            )
        }

        guard geometryContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Refined Geometry context configuration identity does not match Generation Run configuration."
            )
        }

        guard geometryContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Refined Geometry context artwork identity does not match Generation Run provenance."
            )
        }

        guard strategy.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Strategy run identity does not match Generation Run identity."
            )
        }

        guard strategy.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Strategy configuration identity does not match Generation Run configuration."
            )
        }

        guard strategy.constructionPassIdentity == geometryContext.constructionPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Strategy does not preserve Region Model pass lineage."
            )
        }

        guard strategy.refinementPassIdentity == geometryContext.refinementPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Strategy does not preserve Refined Geometry pass lineage."
            )
        }

        guard primary.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Primary run identity does not match Generation Run identity."
            )
        }

        guard primary.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Primary configuration identity does not match Generation Run configuration."
            )
        }

        guard primary.constructionPassIdentity == geometryContext.constructionPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Primary does not preserve Region Model pass lineage."
            )
        }

        guard primary.refinementPassIdentity == geometryContext.refinementPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Primary does not preserve Refined Geometry pass lineage."
            )
        }

        guard primary.evaluationPassIdentity == strategy.evaluationPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Primary evaluation pass does not match Strategy evaluation pass."
            )
        }

        guard strategy.evaluationPassIdentity == evaluationContext.evaluationPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation Strategy evaluation pass does not match decision collection evaluation pass."
            )
        }

        guard evaluationContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation decision context run identity does not match Generation Run identity."
            )
        }

        guard evaluationContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard evaluationContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard evaluationContext.preservesRegionModelLineage(
            of: geometryContext.constructionPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation decision context does not preserve Region Model pass lineage."
            )
        }

        guard evaluationContext.preservesRefinedGeometryLineage(
            of: geometryContext.refinementPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Secondary Paintability Evaluation decision context does not preserve Refined Geometry pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .missingRequiredFacet,
                    detail: "Secondary Paintability Evaluation requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard geometryContext.sourceIdentity == runSource,
                  geometryContext.sourceIdentity == modelSource,
                  strategy.sourceIdentity == geometryContext.sourceIdentity,
                  primary.sourceIdentity == geometryContext.sourceIdentity,
                  evaluationContext.sourceIdentity == geometryContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .ownershipViolation,
                    detail: "Secondary Paintability Evaluation Source Identity does not match run, Canonical Artwork Model, Strategy, Primary, or decision context."
                )
            }
        }

        if requiresNonEmptyPrimaryEvaluation, primary.isEmpty {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Secondary Paintability Evaluation requires non-empty Primary Paintability Evaluation."
            )
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Secondary Paintability Evaluation requires non-empty Paintability Evaluation Strategy."
            )
        }

        if requiresNonEmptyRefinedGeometry, refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Secondary Paintability Evaluation requires non-empty Refined Geometry."
            )
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Secondary Paintability Evaluation requires evaluation-ready Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }

            guard strategy.refinementState == .evaluationReady,
                  primary.refinementState == .evaluationReady
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Secondary Paintability Evaluation requires evaluation-ready Strategy and Primary grounding."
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
                detail: "Secondary Paintability Evaluation requires authoritative Geometry Refinement Confidence; found \(refinedGeometry.refinementConfidence.rawValue)."
            )
        }

        if requiresSecondaryRefinedGeometrySupport {
            let hasSecondarySupport = refinedGeometry.orderedDecisions.contains {
                GenerationEngine3SecondaryPaintabilityEvaluationDecision.isSecondaryRefinementCategory($0.category)
            }
            guard hasSecondarySupport else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Secondary Paintability Evaluation requires Refined Geometry boundaryQuality or topologicalCurrency support."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Secondary Paintability Evaluation Decision proposals
    /// from Primary + Strategy + Refined Geometry.
    ///
    /// Uses neighbourhood-oriented Refined Geometry categories only. Does not invent
    /// upstream content, rewrite Primary, assemble Paintability Evaluation, or mutate geometry.
    func proposals(
        from primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        refinedGeometry: GenerationEngine3RefinedGeometry
    ) throws -> [GenerationEngine3SecondaryPaintabilityEvaluationDecisionProposal] {
        let refinementByIdentifier = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.secondaryPaintabilityEvaluation.proposals.indexRefinedGeometry"
        ) {
            Dictionary(
                uniqueKeysWithValues: refinedGeometry.orderedDecisions.map { ($0.identifier, $0) }
            )
        }
        var proposals: [GenerationEngine3SecondaryPaintabilityEvaluationDecisionProposal] = []

        for kind in kinds {
            switch kind {
            case .secondaryRegionAccessibility,
                 .secondaryRegionReadability,
                 .secondaryInteractionSuitability,
                 .secondaryStructuralPaintability:
                for strategyDecision in strategy.strategyDecisions {
                    guard let refinement = refinementDecision(
                        for: strategyDecision,
                        in: refinementByIdentifier
                    ),
                    GenerationEngine3SecondaryPaintabilityEvaluationDecision.isSupported(
                        by: refinement.category,
                        for: kind
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: GenerationEngine3SecondaryPaintabilityEvaluationDecision.preferredPrimaryKind(for: kind),
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: kind,
                            token: refinement.category.rawValue,
                            strategyDecision: strategyDecision,
                            refinementDecision: refinement,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryEvaluationOrdering:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .evaluationSequencing
                        || strategyDecision.kind == .evaluationOrder
                    else { continue }
                    guard let refinement = refinementDecision(
                        for: strategyDecision,
                        in: refinementByIdentifier
                    ),
                    GenerationEngine3SecondaryPaintabilityEvaluationDecision.isSecondaryRefinementCategory(
                        refinement.category
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryEvaluationOrdering,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .secondaryEvaluationOrdering,
                            token: refinement.category.rawValue,
                            strategyDecision: strategyDecision,
                            refinementDecision: refinement,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryEvaluationPriority:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .evaluationPriority else { continue }
                    guard let refinement = refinementDecision(
                        for: strategyDecision,
                        in: refinementByIdentifier
                    ),
                    GenerationEngine3SecondaryPaintabilityEvaluationDecision.isSecondaryRefinementCategory(
                        refinement.category
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryEvaluationPriority,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .secondaryEvaluationPriority,
                            token: refinement.category.rawValue,
                            strategyDecision: strategyDecision,
                            refinementDecision: refinement,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryEvaluationReadiness:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .paintabilityEvaluationReadiness else { continue }
                    guard let refinement = refinementDecision(
                        for: strategyDecision,
                        in: refinementByIdentifier
                    )
                    else { continue }
                    // Readiness may anchor on any strategy-linked refinement; prefer secondary cats when present.
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryEvaluationReadiness,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .secondaryEvaluationReadiness,
                            token: "readiness",
                            strategyDecision: strategyDecision,
                            refinementDecision: refinement,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryEvaluationConfidence:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .evaluationConfidence else { continue }
                    guard let refinement = refinementDecision(
                        for: strategyDecision,
                        in: refinementByIdentifier
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryEvaluationConfidence,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .secondaryEvaluationConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            refinementDecision: refinement,
                            primaryDecision: primaryAnchor
                        )
                    )
                }
            }
        }

        if requiresNonEmptySecondaryDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Secondary Paintability Evaluation requires at least one strategy-supported Secondary Paintability Evaluation Decision."
            )
        }

        return proposals
    }

    /// Aggregates Secondary Paintability Evaluation Confidence as the weakest secondary decision confidence.
    static func evaluationConfidence(
        from decisions: [GenerationEngine3SecondaryPaintabilityEvaluationDecision]
    ) throws -> GenerationEngine3PaintabilityEvaluationConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Secondary Paintability Evaluation cannot derive Paintability Evaluation Confidence from an empty decision set."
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

    /// Deterministic Primary Paintability Evaluation lineage anchor for a Strategy Decision.
    ///
    /// Prefers a primary decision sharing the same Strategy Decision identity,
    /// then a preferred primary kind, then primary readiness, then the first
    /// primary decision.
    private func primaryLineageAnchor(
        for strategyDecision: GenerationEngine3PaintabilityEvaluationStrategyDecision,
        preferredPrimaryKind: GenerationEngine3PrimaryPaintabilityEvaluationKind?,
        primary: GenerationEngine3PrimaryPaintabilityEvaluation
    ) -> GenerationEngine3PrimaryPaintabilityEvaluationDecision? {
        if let shared = primary.primaryDecisions.first(where: {
            $0.sourceStrategyDecisionIdentifier == strategyDecision.identifier
        }) {
            return shared
        }

        if let preferredPrimaryKind,
           let preferred = primary.primaryDecisions.first(where: {
               $0.kind == preferredPrimaryKind
           })
        {
            return preferred
        }

        if let readiness = primary.primaryDecisions.first(where: {
            $0.kind == .primaryEvaluationReadiness
        }) {
            return readiness
        }

        return primary.primaryDecisions.first
    }

    private func proposal(
        kind: GenerationEngine3SecondaryPaintabilityEvaluationKind,
        token: String,
        strategyDecision: GenerationEngine3PaintabilityEvaluationStrategyDecision,
        refinementDecision: GenerationEngine3GeometryRefinementDecision,
        primaryDecision: GenerationEngine3PrimaryPaintabilityEvaluationDecision
    ) -> GenerationEngine3SecondaryPaintabilityEvaluationDecisionProposal {
        let category = GenerationEngine3SecondaryPaintabilityEvaluationDecision.category(for: kind)
        let refinementMapped = Self.evaluationConfidence(from: refinementDecision.confidence)
        let confidence = Self.weaker(
            Self.weaker(strategyDecision.confidence, refinementMapped),
            primaryDecision.confidence
        )

        return GenerationEngine3SecondaryPaintabilityEvaluationDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "secondaryPaintabilityEvaluation.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: confidence,
            descriptor: "secondaryPaintabilityEvaluation.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourceGeometryRefinementDecisionIdentifier: refinementDecision.identifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier,
            sourcePrimaryDecisionIdentifier: primaryDecision.identifier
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
