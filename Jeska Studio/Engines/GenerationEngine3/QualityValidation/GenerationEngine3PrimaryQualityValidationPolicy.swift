//
//  GenerationEngine3PrimaryQualityValidationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Primary Quality Validation policy.
//
//  Declares how Quality Validation Strategy and admitted completed-generation
//  authorities become Primary Quality Validation Decisions. Does not perform
//  secondary validation, assemble Quality Validation, plan annotation, decide
//  publication, or mutate upstream artefacts.
//

import Foundation

/// Deterministic proposal for one Primary Quality Validation Decision before recording.
///
/// Proposal material only — not Secondary Quality Validation and not Quality Validation Assembly.
nonisolated struct GenerationEngine3PrimaryQualityValidationDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3PrimaryQualityValidationKind
    let identifier: GenerationEngine3QualityValidationDecisionIdentifier
    let category: GenerationEngine3QualityValidationDecisionCategory
    let confidence: GenerationEngine3QualityValidationConfidence
    let descriptor: String
    let sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    let sourceStrategyDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier

    init(
        kind: GenerationEngine3PrimaryQualityValidationKind,
        identifier: GenerationEngine3QualityValidationDecisionIdentifier,
        category: GenerationEngine3QualityValidationDecisionCategory,
        confidence: GenerationEngine3QualityValidationConfidence,
        descriptor: String,
        sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier,
        sourceStrategyDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourcePaintabilityEvaluationDecisionIdentifier = sourcePaintabilityEvaluationDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }
}

/// Deterministic Primary Quality Validation posture for Quality Validation.
///
/// Same Strategy, Paintability Evaluation, Refined Geometry, Region Model,
/// Artwork Representation, run binding, configuration, and policy produce the
/// same primary quality validation decision proposals. Reads only E3.38-admitted
/// authorities and Strategy — not Intent, Plan, Visual Evidence, Labels, Annotation,
/// Publication, Secondary Quality Validation, or Assembly.
nonisolated struct GenerationEngine3PrimaryQualityValidationPolicy: Sendable, Hashable, Codable {
    /// Primary Quality Validation kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3PrimaryQualityValidationKind]

    /// When true, at least one Primary Quality Validation Decision must be proposed.
    let requiresNonEmptyPrimaryDecisions: Bool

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

    /// Default policy producing the full Primary Quality Validation kind catalogue.
    static let `default` = GenerationEngine3PrimaryQualityValidationPolicy(
        kinds: GenerationEngine3PrimaryQualityValidationKind.allCases,
        requiresNonEmptyPrimaryDecisions: true,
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
        kinds: [GenerationEngine3PrimaryQualityValidationKind],
        requiresNonEmptyPrimaryDecisions: Bool = true,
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
        self.requiresNonEmptyPrimaryDecisions = requiresNonEmptyPrimaryDecisions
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

    /// Evaluates whether Primary Quality Validation may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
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
                detail: "Primary Quality Validation policy declares no primary quality validation kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Primary Quality Validation policy declares duplicate primary quality validation kinds."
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
                    detail: "Primary Quality Validation requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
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
                detail: "Primary Quality Validation Strategy identity does not match Generation Run or validation pass."
            )
        }

        guard strategy.evaluationPassIdentity == paintabilityEvaluation.context.evaluationPassIdentity,
              strategy.refinementPassIdentity == refinedGeometry.context.refinementPassIdentity,
              strategy.constructionPassIdentity == regionModel.context.constructionPassIdentity,
              strategy.authoringPassIdentity == artworkRepresentation.context.authoringPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Primary Quality Validation Strategy does not preserve admitted completed-generation pass lineage."
            )
        }

        for (label, runIdentity, configurationIdentity, artworkIdentity) in [
            ("Paintability Evaluation", paintabilityEvaluation.context.runIdentity, paintabilityEvaluation.context.configurationIdentity, paintabilityEvaluation.context.artworkIdentity),
            ("Refined Geometry", refinedGeometry.context.runIdentity, refinedGeometry.context.configurationIdentity, refinedGeometry.context.artworkIdentity),
            ("Region Model", regionModel.context.runIdentity, regionModel.context.configurationIdentity, regionModel.context.artworkIdentity),
            ("Artwork Representation", artworkRepresentation.context.runIdentity, artworkRepresentation.context.configurationIdentity, artworkRepresentation.context.artworkIdentity),
            ("Quality Validation Decision context", validationContext.runIdentity, validationContext.configurationIdentity, validationContext.artworkIdentity),
        ] as [(String, GenerationEngine3RunIdentity, GenerationEngine3ConfigurationIdentity, GenerationEngine3ArtworkIdentity)] {
            guard runIdentity == run.runIdentity else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .ownershipViolation,
                    detail: "Primary Quality Validation \(label) run identity does not match Generation Run identity."
                )
            }
            guard configurationIdentity == run.configuration.identity else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .ownershipViolation,
                    detail: "Primary Quality Validation \(label) configuration identity does not match Generation Run configuration."
                )
            }
            guard artworkIdentity == run.provenance.artworkIdentity else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .ownershipViolation,
                    detail: "Primary Quality Validation \(label) artwork identity does not match Generation Run provenance."
                )
            }
        }

        guard validationContext.preservesArtworkRepresentationLineage(
            of: artworkRepresentation.context.authoringPassIdentity
        ),
            validationContext.preservesRegionModelLineage(
                of: regionModel.context.constructionPassIdentity
            ),
            validationContext.preservesRefinedGeometryLineage(
                of: refinedGeometry.context.refinementPassIdentity
            ),
            validationContext.preservesPaintabilityEvaluationLineage(
                of: paintabilityEvaluation.context.evaluationPassIdentity
            ),
            paintabilityEvaluation.preservesRefinedGeometryLineage(
                of: refinedGeometry.context.refinementPassIdentity
            ),
            refinedGeometry.preservesRegionModelLineage(
                of: regionModel.context.constructionPassIdentity
            ),
            regionModel.preservesArtworkRepresentationLineage(
                of: artworkRepresentation.context.authoringPassIdentity
            )
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Primary Quality Validation does not preserve additive completed-generation lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .missingRequiredFacet,
                    detail: "Primary Quality Validation requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            let sources = [
                strategy.sourceIdentity,
                paintabilityEvaluation.context.sourceIdentity,
                refinedGeometry.context.sourceIdentity,
                regionModel.context.sourceIdentity,
                artworkRepresentation.context.sourceIdentity,
                validationContext.sourceIdentity,
            ]
            guard sources.allSatisfy({ $0 == runSource && $0 == modelSource }) else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .ownershipViolation,
                    detail: "Primary Quality Validation Source Identity does not match run, Canonical Artwork Model, Strategy, or admitted authorities."
                )
            }
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Primary Quality Validation requires non-empty Quality Validation Strategy."
            )
        }

        if requiresNonEmptyPaintabilityEvaluation, paintabilityEvaluation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Primary Quality Validation requires non-empty Paintability Evaluation."
            )
        }

        if requiresNonEmptyRefinedGeometry, refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Primary Quality Validation requires non-empty Refined Geometry."
            )
        }

        if requiresNonEmptyRegionModel, regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Primary Quality Validation requires non-empty Region Model."
            )
        }

        if requiresNonEmptyArtworkRepresentation, artworkRepresentation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Primary Quality Validation requires non-empty Artwork Representation."
            )
        }

        if requiresValidationReadyPaintabilityEvaluation {
            guard paintabilityEvaluation.evaluationState == .validationReady,
                  strategy.evaluationState == .validationReady
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Primary Quality Validation requires validation-ready Paintability Evaluation; found evaluation \(paintabilityEvaluation.evaluationState.rawValue), strategy \(strategy.evaluationState.rawValue)."
                )
            }
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Primary Quality Validation requires evaluation-ready Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }
        }

        if requiresRefinementReadyRegionModel {
            guard regionModel.constructionState == .refinementReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Primary Quality Validation requires refinement-ready Region Model; found \(regionModel.constructionState.rawValue)."
                )
            }
        }

        if requiresConstructionReadyArtworkRepresentation {
            guard artworkRepresentation.authoringState == .constructionReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Primary Quality Validation requires construction-ready Artwork Representation; found \(artworkRepresentation.authoringState.rawValue)."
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
                detail: "Primary Quality Validation requires authoritative Paintability Evaluation Confidence; found \(paintabilityEvaluation.evaluationConfidence.rawValue)."
            )
        }

        if requiresPaletteRealisationForColourPalette,
           kinds.contains(.primaryColourPaletteConsistency)
        {
            let hasPalette = regionModel.orderedDecisions.contains { $0.category == .paletteRealisation }
            guard hasPalette else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .missingRequiredFacet,
                    detail: "Primary Quality Validation colour/palette consistency requires Region Model paletteRealisation evidence; Visual Analysis / imagery are forbidden substitutes."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Primary Quality Validation Decision proposals.
    ///
    /// Performs primary quality evaluation commitments against admitted authorities.
    /// Does not invent strategy content, perform secondary validation, assemble Quality
    /// Validation, plan annotation, or mutate upstream artefacts.
    func proposals(
        from strategy: GenerationEngine3QualityValidationStrategy,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation
    ) throws -> [GenerationEngine3PrimaryQualityValidationDecisionProposal] {
        guard let anchorStrategy = strategy.strategyDecisions.first(where: {
            $0.kind == .qualityValidationReadiness
        }) ?? strategy.strategyDecisions.first
        else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Primary Quality Validation requires at least one Quality Validation Strategy Decision as strategy anchor."
            )
        }

        guard let anchorEvaluation = paintabilityEvaluation.orderedDecisions.first else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Primary Quality Validation requires at least one Paintability Evaluation Decision for lineage."
            )
        }

        var proposals: [GenerationEngine3PrimaryQualityValidationDecisionProposal] = []

        for kind in kinds {
            switch kind {
            case .primaryOverallCoherence,
                 .primaryStructuralConsistency,
                 .primaryRegionCompleteness,
                 .primaryGeometryConsistency,
                 .primaryPaintabilityResultIntegrity,
                 .primaryArtworkCompleteness,
                 .primaryInternalConsistency,
                 .primaryGenerationIntegrity,
                 .primaryColourPaletteConsistency:
                let outcome = Self.evaluateDimension(
                    kind,
                    paintabilityEvaluation: paintabilityEvaluation,
                    refinedGeometry: refinedGeometry,
                    regionModel: regionModel,
                    artworkRepresentation: artworkRepresentation,
                    strategy: strategy
                )
                proposals.append(
                    proposal(
                        kind: kind,
                        token: outcome.token,
                        strategyDecision: anchorStrategy,
                        evaluationDecision: anchorEvaluation,
                        confidence: outcome.confidence
                    )
                )

            case .primaryValidationOrdering:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .validationSequencing
                        || strategyDecision.kind == .validationOrder
                    else { continue }
                    guard let evaluation = evaluationDecision(
                        for: strategyDecision,
                        in: paintabilityEvaluation
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .primaryValidationOrdering,
                            token: evaluation.category.rawValue,
                            strategyDecision: strategyDecision,
                            evaluationDecision: evaluation
                        )
                    )
                }

            case .primaryValidationPriority:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .validationPriority else { continue }
                    guard let evaluation = evaluationDecision(
                        for: strategyDecision,
                        in: paintabilityEvaluation
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .primaryValidationPriority,
                            token: evaluation.category.rawValue,
                            strategyDecision: strategyDecision,
                            evaluationDecision: evaluation
                        )
                    )
                }

            case .primaryValidationReadiness:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .qualityValidationReadiness else { continue }
                    guard let evaluation = evaluationDecision(
                        for: strategyDecision,
                        in: paintabilityEvaluation
                    )
                    else { continue }

                    let readinessSatisfied = paintabilityEvaluation.evaluationState == .validationReady
                        && !paintabilityEvaluation.isEmpty
                        && !refinedGeometry.isEmpty
                        && !regionModel.isEmpty
                        && !artworkRepresentation.isEmpty
                    proposals.append(
                        proposal(
                            kind: .primaryValidationReadiness,
                            token: readinessSatisfied ? "readyForValidation" : "incomplete",
                            strategyDecision: strategyDecision,
                            evaluationDecision: evaluation,
                            confidence: readinessSatisfied
                                ? strategyDecision.confidence
                                : .weak
                        )
                    )
                }

            case .primaryValidationConfidence:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .validationConfidence else { continue }
                    guard let evaluation = evaluationDecision(
                        for: strategyDecision,
                        in: paintabilityEvaluation
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .primaryValidationConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            evaluationDecision: evaluation
                        )
                    )
                }
            }
        }

        if requiresNonEmptyPrimaryDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Primary Quality Validation requires at least one strategy-supported Primary Quality Validation Decision."
            )
        }

        return proposals
    }

    /// Aggregates Primary Quality Validation Confidence as the weakest decision confidence.
    ///
    /// Fail-closed when decisions are empty. Does not modify upstream confidence.
    static func validationConfidence(
        from decisions: [GenerationEngine3PrimaryQualityValidationDecision]
    ) throws -> GenerationEngine3QualityValidationConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Primary Quality Validation cannot derive Quality Validation Confidence from an empty decision set."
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

    /// Intermediate Primary state — never domain `validationReady`.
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

    // MARK: - Dimension evaluation

    private struct DimensionOutcome {
        let token: String
        let confidence: GenerationEngine3QualityValidationConfidence
    }

    /// Deterministic Primary dimension evaluation against admitted authorities only.
    private static func evaluateDimension(
        _ kind: GenerationEngine3PrimaryQualityValidationKind,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        strategy: GenerationEngine3QualityValidationStrategy
    ) -> DimensionOutcome {
        let base = validationConfidence(from: paintabilityEvaluation.evaluationConfidence)
        let strategyConfidence = strategy.strategyDecisions
            .map(\.confidence)
            .min(by: confidenceIsWeaker) ?? base
        let grounded = weaker(base, strategyConfidence)

        let satisfied: Bool
        switch kind {
        case .primaryOverallCoherence:
            satisfied = !paintabilityEvaluation.isEmpty
                && !refinedGeometry.isEmpty
                && !regionModel.isEmpty
                && !artworkRepresentation.isEmpty
                && paintabilityEvaluation.evaluationState == .validationReady
                && refinedGeometry.refinementState == .evaluationReady
                && regionModel.constructionState == .refinementReady
                && artworkRepresentation.authoringState == .constructionReady

        case .primaryStructuralConsistency:
            let hasIdentity = regionModel.orderedDecisions.contains { $0.category == .regionIdentity }
            let hasStructure = regionModel.orderedDecisions.contains {
                $0.category == .structuralRelationship || $0.category == .boundaryParticipation
            }
            satisfied = hasIdentity && hasStructure
                && regionModel.constructionState == .refinementReady
                && refinedGeometry.preservesRegionModelLineage(
                    of: regionModel.context.constructionPassIdentity
                )

        case .primaryRegionCompleteness:
            satisfied = !regionModel.isEmpty
                && regionModel.constructionState == .refinementReady
                && regionModel.orderedDecisions.contains { $0.category == .regionIdentity }

        case .primaryGeometryConsistency:
            satisfied = !refinedGeometry.isEmpty
                && refinedGeometry.refinementState == .evaluationReady
                && refinedGeometry.preservesRegionModelLineage(
                    of: regionModel.context.constructionPassIdentity
                )
                && paintabilityEvaluation.preservesRefinedGeometryLineage(
                    of: refinedGeometry.context.refinementPassIdentity
                )
                && refinedGeometry.orderedDecisions.contains {
                    $0.category == .geometryForm || $0.category == .boundaryQuality
                }

        case .primaryPaintabilityResultIntegrity:
            let hasPaintabilityContent = paintabilityEvaluation.orderedDecisions.contains {
                GenerationEngine3PaintabilityEvaluationGroupKind.classifying($0) != nil
            }
            satisfied = !paintabilityEvaluation.isEmpty
                && paintabilityEvaluation.evaluationState == .validationReady
                && hasPaintabilityContent
                && paintabilityEvaluation.preservesRefinedGeometryLineage(
                    of: refinedGeometry.context.refinementPassIdentity
                )

        case .primaryArtworkCompleteness:
            satisfied = !artworkRepresentation.isEmpty
                && artworkRepresentation.authoringState == .constructionReady

        case .primaryInternalConsistency:
            satisfied = strategy.authoringPassIdentity == artworkRepresentation.context.authoringPassIdentity
                && strategy.constructionPassIdentity == regionModel.context.constructionPassIdentity
                && strategy.refinementPassIdentity == refinedGeometry.context.refinementPassIdentity
                && strategy.evaluationPassIdentity == paintabilityEvaluation.context.evaluationPassIdentity
                && regionModel.preservesArtworkRepresentationLineage(
                    of: artworkRepresentation.context.authoringPassIdentity
                )
                && refinedGeometry.preservesRegionModelLineage(
                    of: regionModel.context.constructionPassIdentity
                )
                && paintabilityEvaluation.preservesRefinedGeometryLineage(
                    of: refinedGeometry.context.refinementPassIdentity
                )

        case .primaryGenerationIntegrity:
            satisfied = strategy.runIdentity == paintabilityEvaluation.context.runIdentity
                && strategy.configurationIdentity == paintabilityEvaluation.context.configurationIdentity
                && strategy.sourceIdentity == paintabilityEvaluation.context.sourceIdentity
                && strategy.sourceIdentity == refinedGeometry.context.sourceIdentity
                && strategy.sourceIdentity == regionModel.context.sourceIdentity
                && strategy.sourceIdentity == artworkRepresentation.context.sourceIdentity

        case .primaryColourPaletteConsistency:
            satisfied = regionModel.orderedDecisions.contains { $0.category == .paletteRealisation }
                && !artworkRepresentation.isEmpty

        case .primaryValidationOrdering, .primaryValidationPriority,
             .primaryValidationReadiness, .primaryValidationConfidence:
            satisfied = true
        }

        if satisfied {
            return DimensionOutcome(token: "satisfied", confidence: grounded)
        }
        return DimensionOutcome(token: "unsatisfied", confidence: weaker(grounded, .weak))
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

    private func proposal(
        kind: GenerationEngine3PrimaryQualityValidationKind,
        token: String,
        strategyDecision: GenerationEngine3QualityValidationStrategyDecision,
        evaluationDecision: GenerationEngine3PaintabilityEvaluationDecision,
        confidence: GenerationEngine3QualityValidationConfidence? = nil
    ) -> GenerationEngine3PrimaryQualityValidationDecisionProposal {
        let category = GenerationEngine3PrimaryQualityValidationDecision.category(for: kind)
        let evaluationMapped = Self.validationConfidence(from: evaluationDecision.confidence)
        let resolved = confidence ?? Self.weaker(strategyDecision.confidence, evaluationMapped)

        return GenerationEngine3PrimaryQualityValidationDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "primaryQualityValidation.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: resolved,
            descriptor: "primaryQualityValidation.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourcePaintabilityEvaluationDecisionIdentifier: evaluationDecision.identifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier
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
