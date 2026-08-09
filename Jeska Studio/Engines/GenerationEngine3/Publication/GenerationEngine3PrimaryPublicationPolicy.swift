//
//  GenerationEngine3PrimaryPublicationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Primary Publication policy.
//
//  Declares how Publication Strategy and admitted Annotation & Label Planning /
//  completed-generation authorities become Primary Publication Decisions. Does
//  not perform Secondary publication, assemble Publication, publish
//  publicationReady, export, render, or mutate upstream artefacts.
//

import Foundation

/// Deterministic proposal for one Primary Publication Decision before recording.
///
/// Proposal material only — not Secondary Publication and not Publication Assembly.
nonisolated struct GenerationEngine3PrimaryPublicationDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3PrimaryPublicationKind
    let identifier: GenerationEngine3PublicationDecisionIdentifier
    let category: GenerationEngine3PublicationDecisionCategory
    let confidence: GenerationEngine3PublicationConfidence
    let descriptor: String
    let sourceAnnotationAndLabelPlanningDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    let sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier?
    let sourceStrategyDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier

    init(
        kind: GenerationEngine3PrimaryPublicationKind,
        identifier: GenerationEngine3PublicationDecisionIdentifier,
        category: GenerationEngine3PublicationDecisionCategory,
        confidence: GenerationEngine3PublicationConfidence,
        descriptor: String,
        sourceAnnotationAndLabelPlanningDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier,
        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier? = nil,
        sourceStrategyDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceAnnotationAndLabelPlanningDecisionIdentifier = sourceAnnotationAndLabelPlanningDecisionIdentifier
        self.sourceQualityValidationDecisionIdentifier = sourceQualityValidationDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }
}

/// Deterministic Primary Publication posture.
///
/// Same Strategy, Annotation & Label Planning, Quality Validation, Paintability
/// Evaluation, Refined Geometry, Region Model, Artwork Representation, run
/// binding, configuration, and policy produce the same primary publication
/// decision proposals. Reads only E3.54-admitted Strategy and E3.52-admitted
/// authorities — not Intent, Plan, Visual Evidence, Export bytes, Secondary
/// publication, Assembly, or rendering.
nonisolated struct GenerationEngine3PrimaryPublicationPolicy: Sendable, Hashable, Codable {
    /// Primary publication kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3PrimaryPublicationKind]

    /// When true, at least one Primary Decision must be proposed.
    let requiresNonEmptyPrimaryDecisions: Bool

    /// When true, Publication Strategy must contain at least one decision.
    let requiresNonEmptyStrategy: Bool

    /// When true, Annotation & Label Planning must contain at least one decision.
    let requiresNonEmptyAnnotationAndLabelPlanning: Bool

    /// When true, Quality Validation must contain at least one decision.
    let requiresNonEmptyQualityValidation: Bool

    /// When true, Paintability Evaluation must contain at least one decision.
    let requiresNonEmptyPaintabilityEvaluation: Bool

    /// When true, Refined Geometry must contain at least one decision.
    let requiresNonEmptyRefinedGeometry: Bool

    /// When true, Region Model must contain at least one decision.
    let requiresNonEmptyRegionModel: Bool

    /// When true, Artwork Representation must contain at least one decision.
    let requiresNonEmptyArtworkRepresentation: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Source Identity must match across run / CAM / admitted authorities.
    let requiresMatchingSourceIdentity: Bool

    /// When true, Annotation & Label Planning Confidence must be strong or moderate.
    let requiresSufficientPlanningConfidence: Bool

    /// When true, Annotation & Label Planning State must be `.planningReady`.
    let requiresPlanningReadyAnnotationAndLabelPlanning: Bool

    /// When true, Quality Validation State must be `.validationReady`.
    let requiresValidationReadyQualityValidation: Bool

    /// When true, Paintability Evaluation State must be `.validationReady`.
    let requiresValidationReadyPaintabilityEvaluation: Bool

    /// When true, Refined Geometry State must be `.evaluationReady`.
    let requiresEvaluationReadyRefinedGeometry: Bool

    /// When true, Region Model State must be `.refinementReady`.
    let requiresRefinementReadyRegionModel: Bool

    /// When true, Artwork Representation State must be `.constructionReady`.
    let requiresConstructionReadyArtworkRepresentation: Bool

    /// Default policy producing the full Primary Publication kind catalogue.
    static let `default` = GenerationEngine3PrimaryPublicationPolicy(
        kinds: GenerationEngine3PrimaryPublicationKind.allCases,
        requiresNonEmptyPrimaryDecisions: true,
        requiresNonEmptyStrategy: true,
        requiresNonEmptyAnnotationAndLabelPlanning: true,
        requiresNonEmptyQualityValidation: true,
        requiresNonEmptyPaintabilityEvaluation: true,
        requiresNonEmptyRefinedGeometry: true,
        requiresNonEmptyRegionModel: true,
        requiresNonEmptyArtworkRepresentation: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresSufficientPlanningConfidence: true,
        requiresPlanningReadyAnnotationAndLabelPlanning: true,
        requiresValidationReadyQualityValidation: true,
        requiresValidationReadyPaintabilityEvaluation: true,
        requiresEvaluationReadyRefinedGeometry: true,
        requiresRefinementReadyRegionModel: true,
        requiresConstructionReadyArtworkRepresentation: true
    )

    init(
        kinds: [GenerationEngine3PrimaryPublicationKind],
        requiresNonEmptyPrimaryDecisions: Bool = true,
        requiresNonEmptyStrategy: Bool = true,
        requiresNonEmptyAnnotationAndLabelPlanning: Bool = true,
        requiresNonEmptyQualityValidation: Bool = true,
        requiresNonEmptyPaintabilityEvaluation: Bool = true,
        requiresNonEmptyRefinedGeometry: Bool = true,
        requiresNonEmptyRegionModel: Bool = true,
        requiresNonEmptyArtworkRepresentation: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresSufficientPlanningConfidence: Bool = true,
        requiresPlanningReadyAnnotationAndLabelPlanning: Bool = true,
        requiresValidationReadyQualityValidation: Bool = true,
        requiresValidationReadyPaintabilityEvaluation: Bool = true,
        requiresEvaluationReadyRefinedGeometry: Bool = true,
        requiresRefinementReadyRegionModel: Bool = true,
        requiresConstructionReadyArtworkRepresentation: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyPrimaryDecisions = requiresNonEmptyPrimaryDecisions
        self.requiresNonEmptyStrategy = requiresNonEmptyStrategy
        self.requiresNonEmptyAnnotationAndLabelPlanning = requiresNonEmptyAnnotationAndLabelPlanning
        self.requiresNonEmptyQualityValidation = requiresNonEmptyQualityValidation
        self.requiresNonEmptyPaintabilityEvaluation = requiresNonEmptyPaintabilityEvaluation
        self.requiresNonEmptyRefinedGeometry = requiresNonEmptyRefinedGeometry
        self.requiresNonEmptyRegionModel = requiresNonEmptyRegionModel
        self.requiresNonEmptyArtworkRepresentation = requiresNonEmptyArtworkRepresentation
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresSufficientPlanningConfidence = requiresSufficientPlanningConfidence
        self.requiresPlanningReadyAnnotationAndLabelPlanning = requiresPlanningReadyAnnotationAndLabelPlanning
        self.requiresValidationReadyQualityValidation = requiresValidationReadyQualityValidation
        self.requiresValidationReadyPaintabilityEvaluation = requiresValidationReadyPaintabilityEvaluation
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
        self.requiresRefinementReadyRegionModel = requiresRefinementReadyRegionModel
        self.requiresConstructionReadyArtworkRepresentation = requiresConstructionReadyArtworkRepresentation
    }

    /// Evaluates whether Primary Publication may proceed.
    func evaluateEligibility(
        strategy: GenerationEngine3PublicationStrategy,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        publicationContext: GenerationEngine3PublicationDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication policy declares no primary publication kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication policy declares duplicate primary publication kinds."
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
                    domain: .publication,
                    kind: .missingRequiredFacet,
                    detail: "Primary Publication requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        guard strategy.runIdentity == run.runIdentity,
              strategy.configurationIdentity == run.configuration.identity,
              strategy.publicationPassIdentity == publicationContext.publicationPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Primary Publication Strategy identity does not match Generation Run or publication pass."
            )
        }

        guard strategy.planningPassIdentity == annotationAndLabelPlanning.context.planningPassIdentity,
              strategy.validationPassIdentity == qualityValidation.context.validationPassIdentity,
              strategy.evaluationPassIdentity == paintabilityEvaluation.context.evaluationPassIdentity,
              strategy.refinementPassIdentity == refinedGeometry.context.refinementPassIdentity,
              strategy.constructionPassIdentity == regionModel.context.constructionPassIdentity,
              strategy.authoringPassIdentity == artworkRepresentation.context.authoringPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Primary Publication Strategy does not preserve admitted completed-generation pass lineage."
            )
        }

        for (label, runIdentity, configurationIdentity, artworkIdentity) in [
            ("Annotation & Label Planning", annotationAndLabelPlanning.context.runIdentity, annotationAndLabelPlanning.context.configurationIdentity, annotationAndLabelPlanning.context.artworkIdentity),
            ("Quality Validation", qualityValidation.context.runIdentity, qualityValidation.context.configurationIdentity, qualityValidation.context.artworkIdentity),
            ("Paintability Evaluation", paintabilityEvaluation.context.runIdentity, paintabilityEvaluation.context.configurationIdentity, paintabilityEvaluation.context.artworkIdentity),
            ("Refined Geometry", refinedGeometry.context.runIdentity, refinedGeometry.context.configurationIdentity, refinedGeometry.context.artworkIdentity),
            ("Region Model", regionModel.context.runIdentity, regionModel.context.configurationIdentity, regionModel.context.artworkIdentity),
            ("Artwork Representation", artworkRepresentation.context.runIdentity, artworkRepresentation.context.configurationIdentity, artworkRepresentation.context.artworkIdentity),
            ("Publication Decision context", publicationContext.runIdentity, publicationContext.configurationIdentity, publicationContext.artworkIdentity),
        ] as [(String, GenerationEngine3RunIdentity, GenerationEngine3ConfigurationIdentity, GenerationEngine3ArtworkIdentity)] {
            guard runIdentity == run.runIdentity else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .ownershipViolation,
                    detail: "Primary Publication \(label) run identity does not match Generation Run identity."
                )
            }
            guard configurationIdentity == run.configuration.identity else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .ownershipViolation,
                    detail: "Primary Publication \(label) configuration identity does not match Generation Run configuration."
                )
            }
            guard artworkIdentity == run.provenance.artworkIdentity else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .ownershipViolation,
                    detail: "Primary Publication \(label) artwork identity does not match Generation Run provenance."
                )
            }
        }

        guard publicationContext.preservesArtworkRepresentationLineage(
            of: artworkRepresentation.context.authoringPassIdentity
        ),
            publicationContext.preservesRegionModelLineage(
                of: regionModel.context.constructionPassIdentity
            ),
            publicationContext.preservesRefinedGeometryLineage(
                of: refinedGeometry.context.refinementPassIdentity
            ),
            publicationContext.preservesPaintabilityEvaluationLineage(
                of: paintabilityEvaluation.context.evaluationPassIdentity
            ),
            publicationContext.preservesQualityValidationLineage(
                of: qualityValidation.context.validationPassIdentity
            ),
            publicationContext.preservesAnnotationAndLabelPlanningLineage(
                of: annotationAndLabelPlanning.context.planningPassIdentity
            ),
            annotationAndLabelPlanning.context.preservesQualityValidationLineage(
                of: qualityValidation.context.validationPassIdentity
            ),
            qualityValidation.preservesPaintabilityEvaluationLineage(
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
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Primary Publication does not preserve additive completed-generation lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .missingRequiredFacet,
                    detail: "Primary Publication requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            let sources = [
                strategy.sourceIdentity,
                annotationAndLabelPlanning.context.sourceIdentity,
                qualityValidation.context.sourceIdentity,
                paintabilityEvaluation.context.sourceIdentity,
                refinedGeometry.context.sourceIdentity,
                regionModel.context.sourceIdentity,
                artworkRepresentation.context.sourceIdentity,
                publicationContext.sourceIdentity,
            ]
            guard sources.allSatisfy({ $0 == runSource && $0 == modelSource }) else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .ownershipViolation,
                    detail: "Primary Publication Source Identity does not match run, Canonical Artwork Model, Strategy, or admitted authorities."
                )
            }
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication requires non-empty Publication Strategy."
            )
        }

        let unsupportedStrategyKinds = Set(strategy.kinds).subtracting(
            GenerationEngine3PrimaryPublicationDecision.supportedStrategyKinds
        )
        if !unsupportedStrategyKinds.isEmpty {
            let listed = unsupportedStrategyKinds.map(\.rawValue).sorted().joined(separator: ",")
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication rejects unsupported Publication Strategy kinds: \(listed)."
            )
        }

        // Reject Strategy that is not grounded in planning-ready Annotation & Label Planning.
        if strategy.planningState != .planningReady {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication requires admitted Publication Strategy grounded in planning-ready Annotation & Label Planning; found strategy planning state \(strategy.planningState.rawValue)."
            )
        }

        if requiresNonEmptyAnnotationAndLabelPlanning, annotationAndLabelPlanning.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Primary Publication requires non-empty Annotation & Label Planning."
            )
        }

        if requiresNonEmptyQualityValidation, qualityValidation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Primary Publication requires non-empty Quality Validation."
            )
        }

        if requiresNonEmptyPaintabilityEvaluation, paintabilityEvaluation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Primary Publication requires non-empty Paintability Evaluation."
            )
        }

        if requiresNonEmptyRefinedGeometry, refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Primary Publication requires non-empty Refined Geometry."
            )
        }

        if requiresNonEmptyRegionModel, regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Primary Publication requires non-empty Region Model."
            )
        }

        if requiresNonEmptyArtworkRepresentation, artworkRepresentation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Primary Publication requires non-empty Artwork Representation."
            )
        }

        if requiresSufficientPlanningConfidence {
            switch annotationAndLabelPlanning.planningConfidence {
            case .strong, .moderate:
                break
            case .weak, .ambiguous, .conflicting:
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Primary Publication requires sufficient Annotation & Label Planning Confidence; found \(annotationAndLabelPlanning.planningConfidence.rawValue)."
                )
            }

            switch strategy.planningConfidence {
            case .strong, .moderate:
                break
            case .weak, .ambiguous, .conflicting:
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Primary Publication requires sufficient Strategy-grounded Annotation & Label Planning Confidence; found \(strategy.planningConfidence.rawValue)."
                )
            }
        }

        if requiresPlanningReadyAnnotationAndLabelPlanning {
            guard annotationAndLabelPlanning.planningState == .planningReady,
                  strategy.planningState == .planningReady
            else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Primary Publication requires planning-ready Annotation & Label Planning; found planning \(annotationAndLabelPlanning.planningState.rawValue), strategy \(strategy.planningState.rawValue)."
                )
            }
        }

        if requiresValidationReadyQualityValidation {
            guard qualityValidation.validationState == .validationReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Primary Publication requires validation-ready Quality Validation; found \(qualityValidation.validationState.rawValue)."
                )
            }
        }

        if requiresValidationReadyPaintabilityEvaluation {
            guard paintabilityEvaluation.evaluationState == .validationReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Primary Publication requires validation-ready Paintability Evaluation; found \(paintabilityEvaluation.evaluationState.rawValue)."
                )
            }
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Primary Publication requires evaluation-ready Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }
        }

        if requiresRefinementReadyRegionModel {
            guard regionModel.constructionState == .refinementReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Primary Publication requires refinement-ready Region Model; found \(regionModel.constructionState.rawValue)."
                )
            }
        }

        if requiresConstructionReadyArtworkRepresentation {
            guard artworkRepresentation.authoringState == .constructionReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Primary Publication requires construction-ready Artwork Representation; found \(artworkRepresentation.authoringState.rawValue)."
                )
            }
        }

        // Contradictory evidence: Strategy vs planning confidence/state disagreement.
        if strategy.planningConfidence != annotationAndLabelPlanning.planningConfidence
            || strategy.planningState != annotationAndLabelPlanning.planningState
        {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication rejects contradictory Strategy and Annotation & Label Planning confidence/state evidence."
            )
        }

        if let missing = missingRequiredStrategyDecision(in: strategy) {
            return missing
        }

        return nil
    }

    /// Produces deterministic Primary Publication Decision proposals.
    func proposals(
        from strategy: GenerationEngine3PublicationStrategy,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation
    ) throws -> [GenerationEngine3PrimaryPublicationDecisionProposal] {
        guard let anchorStrategy = strategy.strategyDecisions.first(where: {
            $0.kind == .publicationReadiness
        }) ?? strategy.strategyDecisions.first
        else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication requires at least one Publication Strategy Decision as strategy anchor."
            )
        }

        guard let anchorPlanning = annotationAndLabelPlanning.orderedDecisions.first else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Primary Publication requires at least one Annotation & Label Planning Decision for lineage."
            )
        }

        var proposals: [GenerationEngine3PrimaryPublicationDecisionProposal] = []

        for kind in kinds {
            switch kind {
            case .primaryPublicationEligibility,
                 .primaryPublicationCompleteness,
                 .primaryPublicationStructure,
                 .primaryPublicationRepresentationIntegrity,
                 .primaryPublicationComponentIntegrity,
                 .primaryPublicationProjectionReadiness:
                let outcome = Self.evaluatePublicationDimension(
                    kind,
                    strategy: strategy,
                    annotationAndLabelPlanning: annotationAndLabelPlanning,
                    qualityValidation: qualityValidation,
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
                        planningDecision: anchorPlanning,
                        confidence: outcome.confidence
                    )
                )

            case .primaryPublicationOrdering:
                let orderingDecisions = strategy.strategyDecisions.filter {
                    $0.kind == .publicationSequencing || $0.kind == .publicationOrder
                }
                guard !orderingDecisions.isEmpty else {
                    throw GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Primary Publication ordering requires Publication Strategy sequencing or order decisions."
                    )
                }
                for strategyDecision in orderingDecisions {
                    guard let planning = planningDecision(for: strategyDecision, in: annotationAndLabelPlanning)
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .publication,
                            kind: .contractUnmet,
                            detail: "Primary Publication ordering is missing Annotation & Label Planning Decision for Strategy Decision \(strategyDecision.descriptor)."
                        )
                    }
                    proposals.append(
                        proposal(
                            kind: .primaryPublicationOrdering,
                            token: planning.category.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning
                        )
                    )
                }

            case .primaryPublicationPriority:
                let priorityDecisions = strategy.strategyDecisions.filter {
                    $0.kind == .publicationPriority
                }
                guard !priorityDecisions.isEmpty else {
                    throw GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Primary Publication priority requires Publication Strategy priority decisions."
                    )
                }
                for strategyDecision in priorityDecisions {
                    guard let planning = planningDecision(for: strategyDecision, in: annotationAndLabelPlanning)
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .publication,
                            kind: .contractUnmet,
                            detail: "Primary Publication priority is missing Annotation & Label Planning Decision for Strategy Decision \(strategyDecision.descriptor)."
                        )
                    }
                    proposals.append(
                        proposal(
                            kind: .primaryPublicationPriority,
                            token: planning.category.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning
                        )
                    )
                }

            case .primaryPublicationReadiness:
                let readinessDecisions = strategy.strategyDecisions.filter {
                    $0.kind == .publicationReadiness
                }
                guard !readinessDecisions.isEmpty else {
                    throw GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Primary Publication readiness requires Publication Strategy readiness decisions."
                    )
                }
                for strategyDecision in readinessDecisions {
                    guard let planning = planningDecision(for: strategyDecision, in: annotationAndLabelPlanning)
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .publication,
                            kind: .contractUnmet,
                            detail: "Primary Publication readiness is missing Annotation & Label Planning Decision for Strategy Decision \(strategyDecision.descriptor)."
                        )
                    }

                    let readinessSatisfied = annotationAndLabelPlanning.planningState == .planningReady
                        && !annotationAndLabelPlanning.isEmpty
                        && !qualityValidation.isEmpty
                        && !paintabilityEvaluation.isEmpty
                        && !refinedGeometry.isEmpty
                        && !regionModel.isEmpty
                        && !artworkRepresentation.isEmpty
                        && !strategy.isEmpty
                    proposals.append(
                        proposal(
                            kind: .primaryPublicationReadiness,
                            token: readinessSatisfied ? "readyForProjection" : "incomplete",
                            strategyDecision: strategyDecision,
                            planningDecision: planning,
                            confidence: readinessSatisfied
                                ? strategyDecision.confidence
                                : .weak
                        )
                    )
                }

            case .primaryPublicationConfidence:
                let confidenceDecisions = strategy.strategyDecisions.filter {
                    $0.kind == .publicationConfidence
                }
                guard !confidenceDecisions.isEmpty else {
                    throw GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Primary Publication confidence requires Publication Strategy confidence decisions."
                    )
                }
                for strategyDecision in confidenceDecisions {
                    guard let planning = planningDecision(for: strategyDecision, in: annotationAndLabelPlanning)
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .publication,
                            kind: .contractUnmet,
                            detail: "Primary Publication confidence is missing Annotation & Label Planning Decision for Strategy Decision \(strategyDecision.descriptor)."
                        )
                    }
                    proposals.append(
                        proposal(
                            kind: .primaryPublicationConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning
                        )
                    )
                }
            }
        }

        if requiresNonEmptyPrimaryDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication requires at least one strategy-supported Primary Publication Decision."
            )
        }

        return proposals
    }

    /// Aggregates Primary Publication Confidence as the weakest decision confidence.
    static func publicationConfidence(
        from decisions: [GenerationEngine3PrimaryPublicationDecision]
    ) throws -> GenerationEngine3PublicationConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication cannot derive publication Confidence from an empty decision set."
            )
        }

        return decisions.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    /// Maps Annotation & Label Planning Confidence onto Publication Confidence without upgrade.
    static func publicationConfidence(
        from planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
    ) -> GenerationEngine3PublicationConfidence {
        GenerationEngine3PublicationStrategyPolicy.publicationConfidence(from: planningConfidence)
    }

    /// Intermediate Primary state — never domain `publicationReady`.
    static func intermediatePublicationState(
        from confidence: GenerationEngine3PublicationConfidence
    ) -> GenerationEngine3PublicationState {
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
        let confidence: GenerationEngine3PublicationConfidence
    }

    private static func evaluatePublicationDimension(
        _ kind: GenerationEngine3PrimaryPublicationKind,
        strategy: GenerationEngine3PublicationStrategy,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation
    ) -> DimensionOutcome {
        let base = publicationConfidence(from: annotationAndLabelPlanning.planningConfidence)
        let strategyConfidence = strategy.strategyDecisions
            .map(\.confidence)
            .min(by: confidenceIsWeaker) ?? base
        let grounded = weaker(base, strategyConfidence)

        let orderedPlanning = annotationAndLabelPlanning.orderedDecisions
        let hasAnnotationEvidence = orderedPlanning.contains {
            $0.category == .annotationEligibility
                || $0.category == .annotationAssociation
                || $0.category == .annotationOrdering
                || $0.category == .annotationPriority
        }
        let hasLabelAssociationEvidence = orderedPlanning.contains {
            $0.category == .labelAssociation
                || $0.labelAssociation != nil
        }
        let hasLabelPlacementEvidence = orderedPlanning.contains {
            $0.category == .labelPlacement
                || $0.labelPlacement != nil
        }
        let hasLabelEvidence = orderedPlanning.contains {
            $0.category == .labelEligibility
                || $0.category == .labelAssociation
                || $0.category == .labelPlacement
                || $0.category == .labelReadability
                || $0.category == .labelOrdering
                || $0.category == .labelPriority
                || $0.labelAssociation != nil
                || $0.labelPlacement != nil
        }
        let planningLineageOK = orderedPlanning.allSatisfy {
            $0.sourceQualityValidationDecisionIdentifier != nil
                && $0.context == annotationAndLabelPlanning.context
        }
        let strategyLineageOK = strategy.strategyDecisions.allSatisfy {
            $0.sourceAnnotationAndLabelPlanningDecisionIdentifier != nil
        }
        let structurePresent = !annotationAndLabelPlanning.groups.isEmpty
            || !orderedPlanning.isEmpty

        let satisfied: Bool
        switch kind {
        case .primaryPublicationEligibility:
            satisfied = annotationAndLabelPlanning.planningState == .planningReady
                && !annotationAndLabelPlanning.isEmpty
                && !strategy.isEmpty
                && (annotationAndLabelPlanning.planningConfidence == .strong
                    || annotationAndLabelPlanning.planningConfidence == .moderate)

        case .primaryPublicationCompleteness:
            satisfied = !annotationAndLabelPlanning.isEmpty
                && hasAnnotationEvidence
                && hasLabelEvidence
                && (hasLabelAssociationEvidence || hasLabelPlacementEvidence)
                && !qualityValidation.isEmpty
                && !paintabilityEvaluation.isEmpty
                && !refinedGeometry.isEmpty
                && !regionModel.isEmpty
                && !artworkRepresentation.isEmpty

        case .primaryPublicationStructure:
                satisfied = structurePresent
                && orderedPlanning.allSatisfy { !$0.descriptor.isEmpty }

        case .primaryPublicationRepresentationIntegrity:
            satisfied = planningLineageOK
                && annotationAndLabelPlanning.planningState == .planningReady
                && annotationAndLabelPlanning.context.planningPassIdentity
                    == strategy.planningPassIdentity

        case .primaryPublicationComponentIntegrity:
            satisfied = planningLineageOK
                && strategyLineageOK
                && !qualityValidation.isEmpty
                && !paintabilityEvaluation.isEmpty
                && !refinedGeometry.isEmpty
                && !regionModel.isEmpty
                && !artworkRepresentation.isEmpty

        case .primaryPublicationProjectionReadiness:
            satisfied = annotationAndLabelPlanning.planningState == .planningReady
                && !annotationAndLabelPlanning.isEmpty
                && !strategy.isEmpty
                && hasAnnotationEvidence
                && hasLabelEvidence
                && structurePresent
                && planningLineageOK
                && strategyLineageOK
                && qualityValidation.validationState == .validationReady
                && paintabilityEvaluation.evaluationState == .validationReady
                && refinedGeometry.refinementState == .evaluationReady
                && regionModel.constructionState == .refinementReady
                && artworkRepresentation.authoringState == .constructionReady

        default:
            satisfied = true
        }

        if satisfied {
            return DimensionOutcome(token: "satisfied", confidence: grounded)
        }
        return DimensionOutcome(token: "unsatisfied", confidence: weaker(grounded, .weak))
    }

    // MARK: - Private

    private func missingRequiredStrategyDecision(
        in strategy: GenerationEngine3PublicationStrategy
    ) -> GenerationEngine3ContractError? {
        let strategyKinds = Set(strategy.kinds)

        for kind in kinds {
            switch kind {
            case .primaryPublicationOrdering:
                if !strategyKinds.contains(.publicationSequencing)
                    && !strategyKinds.contains(.publicationOrder)
                {
                    return GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Primary Publication is missing Publication Strategy Decision for ordering (sequencing/order)."
                    )
                }
            case .primaryPublicationPriority:
                if !strategyKinds.contains(.publicationPriority) {
                    return GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Primary Publication is missing Publication Strategy Decision for priority."
                    )
                }
            case .primaryPublicationReadiness:
                if !strategyKinds.contains(.publicationReadiness) {
                    return GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Primary Publication is missing Publication Strategy Decision for readiness."
                    )
                }
            case .primaryPublicationConfidence:
                if !strategyKinds.contains(.publicationConfidence) {
                    return GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Primary Publication is missing Publication Strategy Decision for confidence."
                    )
                }
            case .primaryPublicationEligibility,
                 .primaryPublicationCompleteness,
                 .primaryPublicationStructure,
                 .primaryPublicationRepresentationIntegrity,
                 .primaryPublicationComponentIntegrity,
                 .primaryPublicationProjectionReadiness:
                continue
            }
        }

        return nil
    }

    private func planningDecision(
        for strategyDecision: GenerationEngine3PublicationStrategyDecision,
        in annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning
    ) -> GenerationEngine3AnnotationAndLabelPlanningDecision? {
        guard let planningID = strategyDecision.sourceAnnotationAndLabelPlanningDecisionIdentifier else {
            return nil
        }
        return annotationAndLabelPlanning.orderedDecisions.first { $0.identifier == planningID }
    }

    private func proposal(
        kind: GenerationEngine3PrimaryPublicationKind,
        token: String,
        strategyDecision: GenerationEngine3PublicationStrategyDecision,
        planningDecision: GenerationEngine3AnnotationAndLabelPlanningDecision,
        confidence: GenerationEngine3PublicationConfidence? = nil
    ) -> GenerationEngine3PrimaryPublicationDecisionProposal {
        let category = GenerationEngine3PrimaryPublicationDecision.category(for: kind)
        let planningMapped = Self.publicationConfidence(from: planningDecision.confidence)
        let resolved = confidence ?? Self.weaker(strategyDecision.confidence, planningMapped)

        return GenerationEngine3PrimaryPublicationDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3PublicationDecisionIdentifier(
                "primaryPublication.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: resolved,
            descriptor: "primaryPublication.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourceAnnotationAndLabelPlanningDecisionIdentifier: planningDecision.identifier,
            sourceQualityValidationDecisionIdentifier: planningDecision.sourceQualityValidationDecisionIdentifier
                ?? strategyDecision.sourceQualityValidationDecisionIdentifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier
        )
    }

    private static func weaker(
        _ lhs: GenerationEngine3PublicationConfidence,
        _ rhs: GenerationEngine3PublicationConfidence
    ) -> GenerationEngine3PublicationConfidence {
        confidenceIsWeaker(lhs, rhs) ? lhs : rhs
    }

    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3PublicationConfidence,
        _ rhs: GenerationEngine3PublicationConfidence
    ) -> Bool {
        confidenceRank(lhs) > confidenceRank(rhs)
    }

    private static func confidenceRank(
        _ confidence: GenerationEngine3PublicationConfidence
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
