//
//  GenerationEngine3SecondaryQualityValidationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Secondary Quality Validation policy.
//
//  Declares how Primary Quality Validation becomes complementary Secondary
//  Quality Validation Decisions. Does not assemble Quality Validation, rewrite
//  Primary decisions, plan annotation, or mutate upstream artefacts.
//

import Foundation

/// Deterministic proposal for one Secondary Quality Validation Decision before recording.
///
/// Proposal material only — not Quality Validation Assembly and not Annotation.
nonisolated struct GenerationEngine3SecondaryQualityValidationDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3SecondaryQualityValidationKind
    let identifier: GenerationEngine3QualityValidationDecisionIdentifier
    let category: GenerationEngine3QualityValidationDecisionCategory
    let confidence: GenerationEngine3QualityValidationConfidence
    let descriptor: String
    let sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    let sourceStrategyDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier
    let sourcePrimaryDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier

    init(
        kind: GenerationEngine3SecondaryQualityValidationKind,
        identifier: GenerationEngine3QualityValidationDecisionIdentifier,
        category: GenerationEngine3QualityValidationDecisionCategory,
        confidence: GenerationEngine3QualityValidationConfidence,
        descriptor: String,
        sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier,
        sourceStrategyDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier,
        sourcePrimaryDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourcePaintabilityEvaluationDecisionIdentifier = sourcePaintabilityEvaluationDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourcePrimaryDecisionIdentifier = sourcePrimaryDecisionIdentifier
    }
}

/// Deterministic Secondary Quality Validation posture for Quality Validation.
///
/// Same Primary, Strategy, Paintability Evaluation, Refined Geometry, Region Model,
/// Artwork Representation, run binding, configuration, and policy produce the same
/// secondary quality validation decision proposals. Reads only E3.38-admitted
/// authorities, Strategy, and Primary — not Intent, Plan, Visual Evidence, Labels,
/// Annotation, Publication, or Assembly.
nonisolated struct GenerationEngine3SecondaryQualityValidationPolicy: Sendable, Hashable, Codable {
    /// Secondary Quality Validation kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3SecondaryQualityValidationKind]

    /// When true, at least one Secondary Quality Validation Decision must be proposed.
    let requiresNonEmptySecondaryDecisions: Bool

    /// When true, Primary Quality Validation must contain at least one decision.
    let requiresNonEmptyPrimaryValidation: Bool

    /// When true, Quality Validation Strategy must contain at least one decision.
    let requiresNonEmptyStrategy: Bool

    /// When true, Paintability Evaluation must contain at least one decision.
    let requiresNonEmptyPaintabilityEvaluation: Bool

    /// When true, Refined Geometry must contain at least one decision.
    let requiresNonEmptyRefinedGeometry: Bool

    /// When true, Region Model must contain at least one decision.
    let requiresNonEmptyRegionModel: Bool

    /// When true, Artwork Representation must contain at least one decision.
    let requiresNonEmptyArtworkRepresentation: Bool

    /// When true, Region Model must include `paletteRealisation` when colour palette kind is enabled.
    let requiresPaletteRealisationForColourPalette: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Source Identity must match across run / CAM / admitted authorities.
    let requiresMatchingSourceIdentity: Bool

    /// When true, Paintability Evaluation State must be `.validationReady`.
    let requiresValidationReadyPaintabilityEvaluation: Bool

    /// When true, Refined Geometry State must be `.evaluationReady`.
    let requiresEvaluationReadyRefinedGeometry: Bool

    /// When true, Region Model State must be `.refinementReady`.
    let requiresRefinementReadyRegionModel: Bool

    /// When true, Artwork Representation State must be `.constructionReady`.
    let requiresConstructionReadyArtworkRepresentation: Bool

    /// Default policy producing the full Secondary Quality Validation kind catalogue.
    static let `default` = GenerationEngine3SecondaryQualityValidationPolicy(
        kinds: GenerationEngine3SecondaryQualityValidationKind.allCases,
        requiresNonEmptySecondaryDecisions: true,
        requiresNonEmptyPrimaryValidation: true,
        requiresNonEmptyStrategy: true,
        requiresNonEmptyPaintabilityEvaluation: true,
        requiresNonEmptyRefinedGeometry: true,
        requiresNonEmptyRegionModel: true,
        requiresNonEmptyArtworkRepresentation: true,
        requiresPaletteRealisationForColourPalette: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresValidationReadyPaintabilityEvaluation: true,
        requiresEvaluationReadyRefinedGeometry: true,
        requiresRefinementReadyRegionModel: true,
        requiresConstructionReadyArtworkRepresentation: true
    )

    init(
        kinds: [GenerationEngine3SecondaryQualityValidationKind],
        requiresNonEmptySecondaryDecisions: Bool = true,
        requiresNonEmptyPrimaryValidation: Bool = true,
        requiresNonEmptyStrategy: Bool = true,
        requiresNonEmptyPaintabilityEvaluation: Bool = true,
        requiresNonEmptyRefinedGeometry: Bool = true,
        requiresNonEmptyRegionModel: Bool = true,
        requiresNonEmptyArtworkRepresentation: Bool = true,
        requiresPaletteRealisationForColourPalette: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresValidationReadyPaintabilityEvaluation: Bool = true,
        requiresEvaluationReadyRefinedGeometry: Bool = true,
        requiresRefinementReadyRegionModel: Bool = true,
        requiresConstructionReadyArtworkRepresentation: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptySecondaryDecisions = requiresNonEmptySecondaryDecisions
        self.requiresNonEmptyPrimaryValidation = requiresNonEmptyPrimaryValidation
        self.requiresNonEmptyStrategy = requiresNonEmptyStrategy
        self.requiresNonEmptyPaintabilityEvaluation = requiresNonEmptyPaintabilityEvaluation
        self.requiresNonEmptyRefinedGeometry = requiresNonEmptyRefinedGeometry
        self.requiresNonEmptyRegionModel = requiresNonEmptyRegionModel
        self.requiresNonEmptyArtworkRepresentation = requiresNonEmptyArtworkRepresentation
        self.requiresPaletteRealisationForColourPalette = requiresPaletteRealisationForColourPalette
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresValidationReadyPaintabilityEvaluation = requiresValidationReadyPaintabilityEvaluation
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
        self.requiresRefinementReadyRegionModel = requiresRefinementReadyRegionModel
        self.requiresConstructionReadyArtworkRepresentation = requiresConstructionReadyArtworkRepresentation
    }

    /// Evaluates whether Secondary Quality Validation may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, Primary, or upstream authorities.
    func evaluateEligibility(
        primary: GenerationEngine3PrimaryQualityValidation,
        strategy: GenerationEngine3QualityValidationStrategy,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        validationContext: GenerationEngine3QualityValidationDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation policy declares no secondary quality validation kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation policy declares duplicate secondary quality validation kinds."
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
                    domain: .qualityValidation,
                    kind: .missingRequiredFacet,
                    detail: "Secondary Quality Validation requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        guard strategy.runIdentity == run.runIdentity,
              strategy.configurationIdentity == run.configuration.identity,
              strategy.validationPassIdentity == validationContext.validationPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Secondary Quality Validation Strategy identity does not match Generation Run or validation pass."
            )
        }

        guard primary.runIdentity == run.runIdentity,
              primary.configurationIdentity == run.configuration.identity,
              primary.validationPassIdentity == validationContext.validationPassIdentity,
              primary.validationPassIdentity == strategy.validationPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Secondary Quality Validation Primary identity does not match Generation Run, Strategy, or validation pass."
            )
        }

        guard primary.authoringPassIdentity == strategy.authoringPassIdentity,
              primary.constructionPassIdentity == strategy.constructionPassIdentity,
              primary.refinementPassIdentity == strategy.refinementPassIdentity,
              primary.evaluationPassIdentity == strategy.evaluationPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Secondary Quality Validation Primary does not preserve Strategy pass lineage."
            )
        }

        guard primary.validationState != .validationReady else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation rejects Primary that already claims validationReady; Assembly owns domain readiness."
            )
        }

        guard paintabilityEvaluation.context.runIdentity == run.runIdentity,
              paintabilityEvaluation.context.configurationIdentity == run.configuration.identity,
              paintabilityEvaluation.context.evaluationPassIdentity == strategy.evaluationPassIdentity,
              paintabilityEvaluation.context.evaluationPassIdentity == primary.evaluationPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Secondary Quality Validation Paintability Evaluation identity does not match run, Strategy, or Primary."
            )
        }

        guard refinedGeometry.context.runIdentity == run.runIdentity,
              refinedGeometry.context.configurationIdentity == run.configuration.identity,
              refinedGeometry.context.refinementPassIdentity == strategy.refinementPassIdentity,
              refinedGeometry.context.refinementPassIdentity == primary.refinementPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Secondary Quality Validation Refined Geometry identity does not match run, Strategy, or Primary."
            )
        }

        guard regionModel.context.runIdentity == run.runIdentity,
              regionModel.context.configurationIdentity == run.configuration.identity,
              regionModel.context.constructionPassIdentity == strategy.constructionPassIdentity,
              regionModel.context.constructionPassIdentity == primary.constructionPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Secondary Quality Validation Region Model identity does not match run, Strategy, or Primary."
            )
        }

        guard artworkRepresentation.context.runIdentity == run.runIdentity,
              artworkRepresentation.context.configurationIdentity == run.configuration.identity,
              artworkRepresentation.context.authoringPassIdentity == strategy.authoringPassIdentity,
              artworkRepresentation.context.authoringPassIdentity == primary.authoringPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Secondary Quality Validation Artwork Representation identity does not match run, Strategy, or Primary."
            )
        }

        guard validationContext.runIdentity == run.runIdentity,
              validationContext.configurationIdentity == run.configuration.identity,
              validationContext.artworkIdentity == run.provenance.artworkIdentity,
              validationContext.preservesPaintabilityEvaluationLineage(
                of: paintabilityEvaluation.context.evaluationPassIdentity
            ),
              validationContext.preservesRefinedGeometryLineage(
                of: refinedGeometry.context.refinementPassIdentity
            ),
              validationContext.preservesRegionModelLineage(
                of: regionModel.context.constructionPassIdentity
              )
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Secondary Quality Validation decision context does not preserve admitted authority lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .missingRequiredFacet,
                    detail: "Secondary Quality Validation requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard paintabilityEvaluation.context.sourceIdentity == runSource,
                  paintabilityEvaluation.context.sourceIdentity == modelSource,
                  strategy.sourceIdentity == paintabilityEvaluation.context.sourceIdentity,
                  primary.sourceIdentity == paintabilityEvaluation.context.sourceIdentity,
                  refinedGeometry.context.sourceIdentity == paintabilityEvaluation.context.sourceIdentity,
                  regionModel.context.sourceIdentity == paintabilityEvaluation.context.sourceIdentity,
                  artworkRepresentation.context.sourceIdentity == paintabilityEvaluation.context.sourceIdentity,
                  validationContext.sourceIdentity == paintabilityEvaluation.context.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .ownershipViolation,
                    detail: "Secondary Quality Validation Source Identity does not match run, Canonical Artwork Model, Strategy, Primary, or admitted authorities."
                )
            }
        }

        if requiresNonEmptyPrimaryValidation, primary.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation requires non-empty Primary Quality Validation."
            )
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation requires non-empty Quality Validation Strategy."
            )
        }

        if requiresNonEmptyPaintabilityEvaluation, paintabilityEvaluation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Secondary Quality Validation requires non-empty Paintability Evaluation."
            )
        }

        if requiresNonEmptyRefinedGeometry, refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Secondary Quality Validation requires non-empty Refined Geometry."
            )
        }

        if requiresNonEmptyRegionModel, regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Secondary Quality Validation requires non-empty Region Model."
            )
        }

        if requiresNonEmptyArtworkRepresentation, artworkRepresentation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Secondary Quality Validation requires non-empty Artwork Representation."
            )
        }

        if requiresValidationReadyPaintabilityEvaluation {
            guard paintabilityEvaluation.evaluationState == .validationReady,
                  strategy.evaluationState == .validationReady,
                  primary.evaluationState == .validationReady
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Secondary Quality Validation requires validation-ready Paintability Evaluation grounding; found paintability \(paintabilityEvaluation.evaluationState.rawValue)."
                )
            }
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Secondary Quality Validation requires evaluation-ready Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }
        }

        if requiresRefinementReadyRegionModel {
            guard regionModel.constructionState == .refinementReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Secondary Quality Validation requires refinement-ready Region Model; found \(regionModel.constructionState.rawValue)."
                )
            }
        }

        if requiresConstructionReadyArtworkRepresentation {
            guard artworkRepresentation.authoringState == .constructionReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Secondary Quality Validation requires construction-ready Artwork Representation; found \(artworkRepresentation.authoringState.rawValue)."
                )
            }
        }

        switch paintabilityEvaluation.evaluationConfidence {
        case .strong, .moderate:
            break
        case .weak, .ambiguous, .conflicting:
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation requires authoritative Paintability Evaluation Confidence; found \(paintabilityEvaluation.evaluationConfidence.rawValue)."
            )
        }

        switch primary.validationConfidence {
        case .strong, .moderate, .weak:
            break
        case .ambiguous, .conflicting:
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation requires usable Primary Quality Validation Confidence; found \(primary.validationConfidence.rawValue)."
            )
        }

        if requiresPaletteRealisationForColourPalette,
           kinds.contains(.secondaryColourPaletteRelationship)
        {
            let hasPalette = regionModel.orderedDecisions.contains { $0.category == .paletteRealisation }
            guard hasPalette else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .missingRequiredFacet,
                    detail: "Secondary Quality Validation colour/palette relationship requires Region Model paletteRealisation evidence; Visual Analysis / imagery are forbidden substitutes."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Secondary Quality Validation Decision proposals.
    ///
    /// Performs complementary relationship validation against admitted authorities
    /// and Primary. Does not invent strategy content, rewrite Primary, assemble
    /// Quality Validation, plan annotation, or mutate upstream artefacts.
    func proposals(
        from primary: GenerationEngine3PrimaryQualityValidation,
        strategy: GenerationEngine3QualityValidationStrategy,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation
    ) throws -> [GenerationEngine3SecondaryQualityValidationDecisionProposal] {
        guard let anchorStrategy = strategy.strategyDecisions.first(where: {
            $0.kind == .qualityValidationReadiness
        }) ?? strategy.strategyDecisions.first
        else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation requires at least one Quality Validation Strategy Decision as strategy anchor."
            )
        }

        guard let anchorEvaluation = paintabilityEvaluation.orderedDecisions.first else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Secondary Quality Validation requires at least one Paintability Evaluation Decision for lineage."
            )
        }

        var proposals: [GenerationEngine3SecondaryQualityValidationDecisionProposal] = []

        for kind in kinds {
            switch kind {
            case .secondaryCrossRepresentationConsistency,
                 .secondaryRegionGeometryRelationship,
                 .secondaryGeometryPaintabilityRelationship,
                 .secondaryArtworkRegionRelationship,
                 .secondaryArtworkGeometryRelationship,
                 .secondaryPaintabilityPrimaryRelationship,
                 .secondaryCrossStageLineageIntegrity,
                 .secondaryCrossStageIdentityIntegrity,
                 .secondaryColourPaletteRelationship:
                guard let primaryAnchor = primaryLineageAnchor(
                    for: anchorStrategy,
                    preferredPrimaryKind: GenerationEngine3SecondaryQualityValidationDecision.preferredPrimaryKind(for: kind),
                    primary: primary
                )
                else {
                    throw GenerationEngine3ContractError(
                        domain: .qualityValidation,
                        kind: .contractUnmet,
                        detail: "Secondary Quality Validation requires a Primary Quality Validation Decision anchor for kind \(kind.rawValue)."
                    )
                }

                let evaluationDecision = evaluationDecision(
                    for: primaryAnchor,
                    in: paintabilityEvaluation
                ) ?? anchorEvaluation

                let outcome = Self.evaluateRelationship(
                    kind,
                    primary: primary,
                    strategy: strategy,
                    paintabilityEvaluation: paintabilityEvaluation,
                    refinedGeometry: refinedGeometry,
                    regionModel: regionModel,
                    artworkRepresentation: artworkRepresentation
                )

                proposals.append(
                    proposal(
                        kind: kind,
                        token: outcome.token,
                        strategyDecision: anchorStrategy,
                        evaluationDecision: evaluationDecision,
                        primaryDecision: primaryAnchor,
                        confidence: outcome.confidence
                    )
                )

            case .secondaryValidationOrdering:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .validationSequencing
                        || strategyDecision.kind == .validationOrder
                    else { continue }
                    guard let evaluation = evaluationDecision(
                        for: strategyDecision,
                        in: paintabilityEvaluation
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryValidationOrdering,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .secondaryValidationOrdering,
                            token: evaluation.category.rawValue,
                            strategyDecision: strategyDecision,
                            evaluationDecision: evaluation,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryValidationPriority:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .validationPriority else { continue }
                    guard let evaluation = evaluationDecision(
                        for: strategyDecision,
                        in: paintabilityEvaluation
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryValidationPriority,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .secondaryValidationPriority,
                            token: evaluation.category.rawValue,
                            strategyDecision: strategyDecision,
                            evaluationDecision: evaluation,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryValidationReadiness:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .qualityValidationReadiness else { continue }
                    guard let evaluation = evaluationDecision(
                        for: strategyDecision,
                        in: paintabilityEvaluation
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryValidationReadiness,
                        primary: primary
                    )
                    else { continue }

                    let readinessSatisfied = paintabilityEvaluation.evaluationState == .validationReady
                        && !primary.isEmpty
                        && primary.validationState == .coherent
                        && !refinedGeometry.isEmpty
                        && !regionModel.isEmpty
                        && !artworkRepresentation.isEmpty
                    proposals.append(
                        proposal(
                            kind: .secondaryValidationReadiness,
                            token: readinessSatisfied ? "readyForValidation" : "incomplete",
                            strategyDecision: strategyDecision,
                            evaluationDecision: evaluation,
                            primaryDecision: primaryAnchor,
                            confidence: readinessSatisfied
                                ? Self.weaker(strategyDecision.confidence, primaryAnchor.confidence)
                                : .weak
                        )
                    )
                }

            case .secondaryValidationConfidence:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .validationConfidence else { continue }
                    guard let evaluation = evaluationDecision(
                        for: strategyDecision,
                        in: paintabilityEvaluation
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryValidationConfidence,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .secondaryValidationConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            evaluationDecision: evaluation,
                            primaryDecision: primaryAnchor
                        )
                    )
                }
            }
        }

        if requiresNonEmptySecondaryDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation requires at least one strategy-supported Secondary Quality Validation Decision."
            )
        }

        return proposals
    }

    /// Aggregates Secondary Quality Validation Confidence as the weakest secondary decision confidence.
    ///
    /// Fail-closed when decisions are empty. Does not modify Primary or upstream confidence.
    static func validationConfidence(
        from decisions: [GenerationEngine3SecondaryQualityValidationDecision]
    ) throws -> GenerationEngine3QualityValidationConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation cannot derive Quality Validation Confidence from an empty decision set."
            )
        }

        return decisions.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    /// Maps Paintability Evaluation Confidence onto Quality Validation Confidence without upgrade.
    static func validationConfidence(
        from evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence
    ) -> GenerationEngine3QualityValidationConfidence {
        switch evaluationConfidence {
        case .strong: return .strong
        case .moderate: return .moderate
        case .weak: return .weak
        case .ambiguous: return .ambiguous
        case .conflicting: return .conflicting
        }
    }

    /// Intermediate Secondary state — never domain `validationReady`.
    static func intermediateValidationState(
        from confidence: GenerationEngine3QualityValidationConfidence
    ) -> GenerationEngine3QualityValidationState {
        switch confidence {
        case .strong, .moderate, .weak:
            return .coherent
        case .ambiguous, .conflicting:
            return .incomplete
        }
    }

    // MARK: - Relationship evaluation

    private struct RelationshipOutcome {
        let token: String
        let confidence: GenerationEngine3QualityValidationConfidence
    }

    /// Deterministic complementary relationship evaluation against admitted authorities and Primary.
    private static func evaluateRelationship(
        _ kind: GenerationEngine3SecondaryQualityValidationKind,
        primary: GenerationEngine3PrimaryQualityValidation,
        strategy: GenerationEngine3QualityValidationStrategy,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation
    ) -> RelationshipOutcome {
        let peMapped = validationConfidence(from: paintabilityEvaluation.evaluationConfidence)
        let strategyConfidence = strategy.strategyDecisions
            .map(\.confidence)
            .min(by: confidenceIsWeaker) ?? peMapped
        let grounded = weaker(weaker(peMapped, strategyConfidence), primary.validationConfidence)

        let satisfied: Bool
        switch kind {
        case .secondaryCrossRepresentationConsistency:
            // Relationship among all four authorities — not Primary's per-authority emptiness checks alone.
            satisfied = !artworkRepresentation.isEmpty
                && !regionModel.isEmpty
                && !refinedGeometry.isEmpty
                && !paintabilityEvaluation.isEmpty
                && regionModel.preservesArtworkRepresentationLineage(
                    of: artworkRepresentation.context.authoringPassIdentity
                )
                && refinedGeometry.preservesRegionModelLineage(
                    of: regionModel.context.constructionPassIdentity
                )
                && paintabilityEvaluation.preservesRefinedGeometryLineage(
                    of: refinedGeometry.context.refinementPassIdentity
                )
                && !primary.isEmpty

        case .secondaryRegionGeometryRelationship:
            satisfied = refinedGeometry.preservesRegionModelLineage(
                of: regionModel.context.constructionPassIdentity
            )
                && regionModel.orderedDecisions.contains { $0.category == .regionIdentity }
                && refinedGeometry.orderedDecisions.contains {
                    $0.category == .geometryForm || $0.category == .boundaryQuality
                }
                && refinedGeometry.context.sourceIdentity == regionModel.context.sourceIdentity
                && refinedGeometry.context.runIdentity == regionModel.context.runIdentity

        case .secondaryGeometryPaintabilityRelationship:
            let peSourceIDs = Set(
                paintabilityEvaluation.orderedDecisions.compactMap(\.sourceGeometryRefinementDecisionIdentifier)
            )
            let geometryIDs = Set(refinedGeometry.orderedDecisions.map(\.identifier))
            satisfied = paintabilityEvaluation.preservesRefinedGeometryLineage(
                of: refinedGeometry.context.refinementPassIdentity
            )
                && !peSourceIDs.isEmpty
                && peSourceIDs.isSubset(of: geometryIDs)
                && paintabilityEvaluation.context.sourceIdentity == refinedGeometry.context.sourceIdentity

        case .secondaryArtworkRegionRelationship:
            satisfied = regionModel.preservesArtworkRepresentationLineage(
                of: artworkRepresentation.context.authoringPassIdentity
            )
                && regionModel.context.sourceIdentity == artworkRepresentation.context.sourceIdentity
                && regionModel.context.runIdentity == artworkRepresentation.context.runIdentity
                && regionModel.context.configurationIdentity == artworkRepresentation.context.configurationIdentity
                && regionModel.orderedDecisions.contains { $0.category == .regionIdentity }

        case .secondaryArtworkGeometryRelationship:
            // Traceable Artwork → Region → Geometry association (transitive), not Geometry alone.
            satisfied = regionModel.preservesArtworkRepresentationLineage(
                of: artworkRepresentation.context.authoringPassIdentity
            )
                && refinedGeometry.preservesRegionModelLineage(
                    of: regionModel.context.constructionPassIdentity
                )
                && refinedGeometry.context.sourceIdentity == artworkRepresentation.context.sourceIdentity
                && refinedGeometry.context.runIdentity == artworkRepresentation.context.runIdentity

        case .secondaryPaintabilityPrimaryRelationship:
            let peIDs = Set(paintabilityEvaluation.orderedDecisions.map(\.identifier))
            let primarySources = primary.primaryDecisions.compactMap(\.sourcePaintabilityEvaluationDecisionIdentifier)
            satisfied = primary.evaluationPassIdentity == paintabilityEvaluation.context.evaluationPassIdentity
                && strategy.evaluationPassIdentity == paintabilityEvaluation.context.evaluationPassIdentity
                && !primarySources.isEmpty
                && Set(primarySources).isSubset(of: peIDs)
                && primary.evaluationState == paintabilityEvaluation.evaluationState

        case .secondaryCrossStageLineageIntegrity:
            satisfied = strategy.authoringPassIdentity == artworkRepresentation.context.authoringPassIdentity
                && strategy.constructionPassIdentity == regionModel.context.constructionPassIdentity
                && strategy.refinementPassIdentity == refinedGeometry.context.refinementPassIdentity
                && strategy.evaluationPassIdentity == paintabilityEvaluation.context.evaluationPassIdentity
                && primary.authoringPassIdentity == strategy.authoringPassIdentity
                && primary.constructionPassIdentity == strategy.constructionPassIdentity
                && primary.refinementPassIdentity == strategy.refinementPassIdentity
                && primary.evaluationPassIdentity == strategy.evaluationPassIdentity
                && primary.validationPassIdentity == strategy.validationPassIdentity
                && regionModel.preservesArtworkRepresentationLineage(
                    of: artworkRepresentation.context.authoringPassIdentity
                )
                && refinedGeometry.preservesRegionModelLineage(
                    of: regionModel.context.constructionPassIdentity
                )
                && paintabilityEvaluation.preservesRefinedGeometryLineage(
                    of: refinedGeometry.context.refinementPassIdentity
                )

        case .secondaryCrossStageIdentityIntegrity:
            satisfied = strategy.sourceIdentity == primary.sourceIdentity
                && strategy.sourceIdentity == paintabilityEvaluation.context.sourceIdentity
                && strategy.sourceIdentity == refinedGeometry.context.sourceIdentity
                && strategy.sourceIdentity == regionModel.context.sourceIdentity
                && strategy.sourceIdentity == artworkRepresentation.context.sourceIdentity
                && strategy.runIdentity == primary.runIdentity
                && strategy.runIdentity == paintabilityEvaluation.context.runIdentity
                && strategy.runIdentity == refinedGeometry.context.runIdentity
                && strategy.runIdentity == regionModel.context.runIdentity
                && strategy.runIdentity == artworkRepresentation.context.runIdentity
                && strategy.configurationIdentity == primary.configurationIdentity
                && strategy.configurationIdentity == paintabilityEvaluation.context.configurationIdentity
                && strategy.configurationIdentity == refinedGeometry.context.configurationIdentity
                && strategy.configurationIdentity == regionModel.context.configurationIdentity
                && strategy.configurationIdentity == artworkRepresentation.context.configurationIdentity

        case .secondaryColourPaletteRelationship:
            // Palette relationship: Region Model palette realisation tied to Artwork Representation lineage.
            satisfied = regionModel.orderedDecisions.contains { $0.category == .paletteRealisation }
                && !artworkRepresentation.isEmpty
                && regionModel.preservesArtworkRepresentationLineage(
                    of: artworkRepresentation.context.authoringPassIdentity
                )

        case .secondaryValidationOrdering, .secondaryValidationPriority,
             .secondaryValidationReadiness, .secondaryValidationConfidence:
            satisfied = true
        }

        if satisfied {
            return RelationshipOutcome(token: "satisfied", confidence: grounded)
        }
        return RelationshipOutcome(token: "unsatisfied", confidence: weaker(grounded, .weak))
    }

    // MARK: - Private

    private func evaluationDecision(
        for strategyDecision: GenerationEngine3QualityValidationStrategyDecision,
        in paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
    ) -> GenerationEngine3PaintabilityEvaluationDecision? {
        guard let evaluationID = strategyDecision.sourcePaintabilityEvaluationDecisionIdentifier else {
            return nil
        }
        return paintabilityEvaluation.orderedDecisions.first { $0.identifier == evaluationID }
    }

    private func evaluationDecision(
        for primaryDecision: GenerationEngine3PrimaryQualityValidationDecision,
        in paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
    ) -> GenerationEngine3PaintabilityEvaluationDecision? {
        guard let evaluationID = primaryDecision.sourcePaintabilityEvaluationDecisionIdentifier else {
            return nil
        }
        return paintabilityEvaluation.orderedDecisions.first { $0.identifier == evaluationID }
    }

    /// Deterministic Primary Quality Validation lineage anchor for a Strategy Decision.
    ///
    /// Prefers a primary decision sharing the same Strategy Decision identity,
    /// then a preferred primary kind, then primary readiness, then the first
    /// primary decision.
    private func primaryLineageAnchor(
        for strategyDecision: GenerationEngine3QualityValidationStrategyDecision,
        preferredPrimaryKind: GenerationEngine3PrimaryQualityValidationKind?,
        primary: GenerationEngine3PrimaryQualityValidation
    ) -> GenerationEngine3PrimaryQualityValidationDecision? {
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
            $0.kind == .primaryValidationReadiness
        }) {
            return readiness
        }

        return primary.primaryDecisions.first
    }

    private func proposal(
        kind: GenerationEngine3SecondaryQualityValidationKind,
        token: String,
        strategyDecision: GenerationEngine3QualityValidationStrategyDecision,
        evaluationDecision: GenerationEngine3PaintabilityEvaluationDecision,
        primaryDecision: GenerationEngine3PrimaryQualityValidationDecision,
        confidence: GenerationEngine3QualityValidationConfidence? = nil
    ) -> GenerationEngine3SecondaryQualityValidationDecisionProposal {
        let category = GenerationEngine3SecondaryQualityValidationDecision.category(for: kind)
        let evaluationMapped = Self.validationConfidence(from: evaluationDecision.confidence)
        let resolved = confidence ?? Self.weaker(
            Self.weaker(strategyDecision.confidence, evaluationMapped),
            primaryDecision.confidence
        )

        return GenerationEngine3SecondaryQualityValidationDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "secondaryQualityValidation.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: resolved,
            descriptor: "secondaryQualityValidation.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourcePaintabilityEvaluationDecisionIdentifier: evaluationDecision.identifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier,
            sourcePrimaryDecisionIdentifier: primaryDecision.identifier
        )
    }

    private static func weaker(
        _ lhs: GenerationEngine3QualityValidationConfidence,
        _ rhs: GenerationEngine3QualityValidationConfidence
    ) -> GenerationEngine3QualityValidationConfidence {
        confidenceIsWeaker(lhs, rhs) ? lhs : rhs
    }

    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3QualityValidationConfidence,
        _ rhs: GenerationEngine3QualityValidationConfidence
    ) -> Bool {
        confidenceRank(lhs) > confidenceRank(rhs)
    }

    private static func confidenceRank(
        _ confidence: GenerationEngine3QualityValidationConfidence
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
