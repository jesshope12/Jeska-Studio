//
//  GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Primary Annotation & Label Planning policy.
//
//  Declares how Annotation & Label Planning Strategy and admitted completed-generation
//  authorities become Primary planning Decisions. Does not perform Secondary planning,
//  assemble final plans, publish planningReady, render labels, or mutate upstream artefacts.
//

import Foundation

/// Deterministic proposal for one Primary Annotation & Label Planning Decision before recording.
///
/// Proposal material only — not Secondary planning and not Annotation & Label Planning Assembly.
nonisolated struct GenerationEngine3PrimaryAnnotationAndLabelPlanningDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3PrimaryAnnotationAndLabelPlanningKind
    let identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    let category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory
    let confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
    let descriptor: String
    let labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation?
    let labelPlacement: GenerationEngine3AnnotationAndLabelPlanningLabelPlacement?
    let sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier
    let sourceStrategyDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier

    init(
        kind: GenerationEngine3PrimaryAnnotationAndLabelPlanningKind,
        identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier,
        category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        descriptor: String,
        labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation? = nil,
        labelPlacement: GenerationEngine3AnnotationAndLabelPlanningLabelPlacement? = nil,
        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier,
        sourceStrategyDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.labelAssociation = labelAssociation
        self.labelPlacement = labelPlacement
        self.sourceQualityValidationDecisionIdentifier = sourceQualityValidationDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }
}

/// Deterministic Primary Annotation & Label Planning posture.
///
/// Same Strategy, Quality Validation, Paintability Evaluation, Refined Geometry,
/// Region Model, Artwork Representation, run binding, configuration, and policy
/// produce the same primary planning decision proposals. Reads only E3.45-admitted
/// authorities and Strategy — not Intent, Plan, Visual Evidence, Publication,
/// Secondary planning, Assembly, or rendering.
nonisolated struct GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy: Sendable, Hashable, Codable {
    /// Primary planning kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3PrimaryAnnotationAndLabelPlanningKind]

    /// When true, at least one Primary Decision must be proposed.
    let requiresNonEmptyPrimaryDecisions: Bool

    /// When true, Annotation & Label Planning Strategy must contain at least one decision.
    let requiresNonEmptyStrategy: Bool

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

    /// When true, Region Model must include at least one `regionIdentity` decision for label planning.
    let requiresRegionIdentityForLabelPlanning: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Source Identity must match across run / CAM / admitted authorities.
    let requiresMatchingSourceIdentity: Bool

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

    /// Default policy producing the full Primary Annotation & Label Planning kind catalogue.
    static let `default` = GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy(
        kinds: GenerationEngine3PrimaryAnnotationAndLabelPlanningKind.allCases,
        requiresNonEmptyPrimaryDecisions: true,
        requiresNonEmptyStrategy: true,
        requiresNonEmptyQualityValidation: true,
        requiresNonEmptyPaintabilityEvaluation: true,
        requiresNonEmptyRefinedGeometry: true,
        requiresNonEmptyRegionModel: true,
        requiresNonEmptyArtworkRepresentation: true,
        requiresRegionIdentityForLabelPlanning: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresValidationReadyQualityValidation: true,
        requiresValidationReadyPaintabilityEvaluation: true,
        requiresEvaluationReadyRefinedGeometry: true,
        requiresRefinementReadyRegionModel: true,
        requiresConstructionReadyArtworkRepresentation: true
    )

    init(
        kinds: [GenerationEngine3PrimaryAnnotationAndLabelPlanningKind],
        requiresNonEmptyPrimaryDecisions: Bool = true,
        requiresNonEmptyStrategy: Bool = true,
        requiresNonEmptyQualityValidation: Bool = true,
        requiresNonEmptyPaintabilityEvaluation: Bool = true,
        requiresNonEmptyRefinedGeometry: Bool = true,
        requiresNonEmptyRegionModel: Bool = true,
        requiresNonEmptyArtworkRepresentation: Bool = true,
        requiresRegionIdentityForLabelPlanning: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresValidationReadyQualityValidation: Bool = true,
        requiresValidationReadyPaintabilityEvaluation: Bool = true,
        requiresEvaluationReadyRefinedGeometry: Bool = true,
        requiresRefinementReadyRegionModel: Bool = true,
        requiresConstructionReadyArtworkRepresentation: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyPrimaryDecisions = requiresNonEmptyPrimaryDecisions
        self.requiresNonEmptyStrategy = requiresNonEmptyStrategy
        self.requiresNonEmptyQualityValidation = requiresNonEmptyQualityValidation
        self.requiresNonEmptyPaintabilityEvaluation = requiresNonEmptyPaintabilityEvaluation
        self.requiresNonEmptyRefinedGeometry = requiresNonEmptyRefinedGeometry
        self.requiresNonEmptyRegionModel = requiresNonEmptyRegionModel
        self.requiresNonEmptyArtworkRepresentation = requiresNonEmptyArtworkRepresentation
        self.requiresRegionIdentityForLabelPlanning = requiresRegionIdentityForLabelPlanning
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresValidationReadyQualityValidation = requiresValidationReadyQualityValidation
        self.requiresValidationReadyPaintabilityEvaluation = requiresValidationReadyPaintabilityEvaluation
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
        self.requiresRefinementReadyRegionModel = requiresRefinementReadyRegionModel
        self.requiresConstructionReadyArtworkRepresentation = requiresConstructionReadyArtworkRepresentation
    }

    /// Evaluates whether Primary Annotation & Label Planning may proceed.
    func evaluateEligibility(
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        planningContext: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning policy declares no primary planning kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning policy declares duplicate primary planning kinds."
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
                    domain: .labelPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Primary Annotation & Label Planning requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        guard strategy.runIdentity == run.runIdentity,
              strategy.configurationIdentity == run.configuration.identity,
              strategy.planningPassIdentity == planningContext.planningPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Primary Annotation & Label Planning Strategy identity does not match Generation Run or planning pass."
            )
        }

        guard strategy.validationPassIdentity == qualityValidation.context.validationPassIdentity,
              strategy.evaluationPassIdentity == paintabilityEvaluation.context.evaluationPassIdentity,
              strategy.refinementPassIdentity == refinedGeometry.context.refinementPassIdentity,
              strategy.constructionPassIdentity == regionModel.context.constructionPassIdentity,
              strategy.authoringPassIdentity == artworkRepresentation.context.authoringPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Primary Annotation & Label Planning Strategy does not preserve admitted completed-generation pass lineage."
            )
        }

        for (label, runIdentity, configurationIdentity, artworkIdentity) in [
            ("Quality Validation", qualityValidation.context.runIdentity, qualityValidation.context.configurationIdentity, qualityValidation.context.artworkIdentity),
            ("Paintability Evaluation", paintabilityEvaluation.context.runIdentity, paintabilityEvaluation.context.configurationIdentity, paintabilityEvaluation.context.artworkIdentity),
            ("Refined Geometry", refinedGeometry.context.runIdentity, refinedGeometry.context.configurationIdentity, refinedGeometry.context.artworkIdentity),
            ("Region Model", regionModel.context.runIdentity, regionModel.context.configurationIdentity, regionModel.context.artworkIdentity),
            ("Artwork Representation", artworkRepresentation.context.runIdentity, artworkRepresentation.context.configurationIdentity, artworkRepresentation.context.artworkIdentity),
            ("Annotation & Label Planning Decision context", planningContext.runIdentity, planningContext.configurationIdentity, planningContext.artworkIdentity),
        ] as [(String, GenerationEngine3RunIdentity, GenerationEngine3ConfigurationIdentity, GenerationEngine3ArtworkIdentity)] {
            guard runIdentity == run.runIdentity else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .ownershipViolation,
                    detail: "Primary Annotation & Label Planning \(label) run identity does not match Generation Run identity."
                )
            }
            guard configurationIdentity == run.configuration.identity else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .ownershipViolation,
                    detail: "Primary Annotation & Label Planning \(label) configuration identity does not match Generation Run configuration."
                )
            }
            guard artworkIdentity == run.provenance.artworkIdentity else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .ownershipViolation,
                    detail: "Primary Annotation & Label Planning \(label) artwork identity does not match Generation Run provenance."
                )
            }
        }

        guard planningContext.preservesArtworkRepresentationLineage(
            of: artworkRepresentation.context.authoringPassIdentity
        ),
            planningContext.preservesRegionModelLineage(
                of: regionModel.context.constructionPassIdentity
            ),
            planningContext.preservesRefinedGeometryLineage(
                of: refinedGeometry.context.refinementPassIdentity
            ),
            planningContext.preservesPaintabilityEvaluationLineage(
                of: paintabilityEvaluation.context.evaluationPassIdentity
            ),
            planningContext.preservesQualityValidationLineage(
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
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Primary Annotation & Label Planning does not preserve additive completed-generation lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Primary Annotation & Label Planning requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            let sources = [
                strategy.sourceIdentity,
                qualityValidation.context.sourceIdentity,
                paintabilityEvaluation.context.sourceIdentity,
                refinedGeometry.context.sourceIdentity,
                regionModel.context.sourceIdentity,
                artworkRepresentation.context.sourceIdentity,
                planningContext.sourceIdentity,
            ]
            guard sources.allSatisfy({ $0 == runSource && $0 == modelSource }) else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .ownershipViolation,
                    detail: "Primary Annotation & Label Planning Source Identity does not match run, Canonical Artwork Model, Strategy, or admitted authorities."
                )
            }
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning requires non-empty Annotation & Label Planning Strategy."
            )
        }

        if requiresNonEmptyQualityValidation, qualityValidation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Primary Annotation & Label Planning requires non-empty Quality Validation."
            )
        }

        if requiresNonEmptyPaintabilityEvaluation, paintabilityEvaluation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Primary Annotation & Label Planning requires non-empty Paintability Evaluation."
            )
        }

        if requiresNonEmptyRefinedGeometry, refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Primary Annotation & Label Planning requires non-empty Refined Geometry."
            )
        }

        if requiresNonEmptyRegionModel, regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Primary Annotation & Label Planning requires non-empty Region Model."
            )
        }

        if requiresNonEmptyArtworkRepresentation, artworkRepresentation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Primary Annotation & Label Planning requires non-empty Artwork Representation."
            )
        }

        if requiresValidationReadyQualityValidation {
            guard qualityValidation.validationState == .validationReady,
                  strategy.validationState == .validationReady
            else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Primary Annotation & Label Planning requires validation-ready Quality Validation; found validation \(qualityValidation.validationState.rawValue), strategy \(strategy.validationState.rawValue)."
                )
            }
        }

        if requiresValidationReadyPaintabilityEvaluation {
            guard paintabilityEvaluation.evaluationState == .validationReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Primary Annotation & Label Planning requires validation-ready Paintability Evaluation; found \(paintabilityEvaluation.evaluationState.rawValue)."
                )
            }
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Primary Annotation & Label Planning requires evaluation-ready Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }
        }

        if requiresRefinementReadyRegionModel {
            guard regionModel.constructionState == .refinementReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Primary Annotation & Label Planning requires refinement-ready Region Model; found \(regionModel.constructionState.rawValue)."
                )
            }
        }

        if requiresConstructionReadyArtworkRepresentation {
            guard artworkRepresentation.authoringState == .constructionReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Primary Annotation & Label Planning requires construction-ready Artwork Representation; found \(artworkRepresentation.authoringState.rawValue)."
                )
            }
        }

        switch qualityValidation.validationConfidence {
        case .strong, .moderate:
            break
        case .weak, .ambiguous, .conflicting:
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning requires authoritative Quality Validation Confidence; found \(qualityValidation.validationConfidence.rawValue)."
            )
        }

        if requiresRegionIdentityForLabelPlanning,
           kinds.contains(where: {
               $0 == .primaryLabelEligibility
                   || $0 == .primaryLabelAssociation
                   || $0 == .primaryLabelPlacement
                   || $0 == .primaryLabelReadability
                   || $0 == .primaryLabelOrdering
                   || $0 == .primaryLabelPriority
           })
        {
            let hasRegionIdentity = regionModel.orderedDecisions.contains { $0.category == .regionIdentity }
            guard hasRegionIdentity else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Primary Annotation & Label Planning label planning requires Region Model regionIdentity evidence; imagery rediscovery is forbidden."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Primary Annotation & Label Planning Decision proposals.
    func proposals(
        from strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation
    ) throws -> [GenerationEngine3PrimaryAnnotationAndLabelPlanningDecisionProposal] {
        guard let anchorStrategy = strategy.strategyDecisions.first(where: {
            $0.kind == .annotationPlanningReadiness
        }) ?? strategy.strategyDecisions.first
        else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning requires at least one Annotation & Label Planning Strategy Decision as strategy anchor."
            )
        }

        guard let anchorValidation = qualityValidation.orderedDecisions.first else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Primary Annotation & Label Planning requires at least one Quality Validation Decision for lineage."
            )
        }

        let regionIdentities = regionModel.orderedDecisions.filter { $0.category == .regionIdentity }
        var proposals: [GenerationEngine3PrimaryAnnotationAndLabelPlanningDecisionProposal] = []

        for kind in kinds {
            switch kind {
            case .primaryAnnotationEligibility,
                 .primaryAnnotationAssociation,
                 .primaryAnnotationOrdering,
                 .primaryAnnotationPriority:
                let outcome = Self.evaluateAnnotationDimension(
                    kind,
                    qualityValidation: qualityValidation,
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
                        validationDecision: anchorValidation,
                        confidence: outcome.confidence
                    )
                )

            case .primaryLabelEligibility,
                 .primaryLabelAssociation,
                 .primaryLabelPlacement,
                 .primaryLabelReadability,
                 .primaryLabelOrdering,
                 .primaryLabelPriority:
                for (index, regionDecision) in regionIdentities.enumerated() {
                    let regionToken = Self.regionToken(from: regionDecision)
                    let labelToken = "\(index + 1)"
                    let colourToken = Self.colourToken(from: regionModel, index: index)
                    let outcome = Self.evaluateLabelDimension(
                        kind,
                        regionDecision: regionDecision,
                        qualityValidation: qualityValidation,
                        paintabilityEvaluation: paintabilityEvaluation,
                        refinedGeometry: refinedGeometry,
                        regionModel: regionModel,
                        strategy: strategy
                    )

                    let association: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation?
                    let placement: GenerationEngine3AnnotationAndLabelPlanningLabelPlacement?
                    switch kind {
                    case .primaryLabelAssociation:
                        association = GenerationEngine3AnnotationAndLabelPlanningLabelAssociation(
                            regionIdentityDescriptor: regionToken,
                            labelIdentityDescriptor: labelToken,
                            colourIdentityDescriptor: colourToken
                        )
                        placement = nil
                    case .primaryLabelPlacement:
                        association = GenerationEngine3AnnotationAndLabelPlanningLabelAssociation(
                            regionIdentityDescriptor: regionToken,
                            labelIdentityDescriptor: labelToken,
                            colourIdentityDescriptor: colourToken
                        )
                        placement = GenerationEngine3AnnotationAndLabelPlanningLabelPlacement(
                            status: outcome.token == "satisfied" ? .planned : .candidate,
                            positionDescriptor: "region-interior:\(regionToken)",
                            orientationDescriptor: "upright",
                            rationaleDescriptor: "primary-direct-region-placement",
                            confidence: outcome.confidence
                        )
                    default:
                        association = nil
                        placement = nil
                    }

                    proposals.append(
                        proposal(
                            kind: kind,
                            token: "\(index).\(regionToken).\(outcome.token)",
                            strategyDecision: anchorStrategy,
                            validationDecision: anchorValidation,
                            confidence: outcome.confidence,
                            labelAssociation: association,
                            labelPlacement: placement
                        )
                    )
                }

            case .primaryPlanningOrdering:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .planningSequencing
                        || strategyDecision.kind == .planningOrder
                    else { continue }
                    guard let validation = validationDecision(
                        for: strategyDecision,
                        in: qualityValidation
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .primaryPlanningOrdering,
                            token: validation.category.rawValue,
                            strategyDecision: strategyDecision,
                            validationDecision: validation
                        )
                    )
                }

            case .primaryPlanningPriority:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .planningPriority else { continue }
                    guard let validation = validationDecision(
                        for: strategyDecision,
                        in: qualityValidation
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .primaryPlanningPriority,
                            token: validation.category.rawValue,
                            strategyDecision: strategyDecision,
                            validationDecision: validation
                        )
                    )
                }

            case .primaryPlanningReadiness:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .annotationPlanningReadiness else { continue }
                    guard let validation = validationDecision(
                        for: strategyDecision,
                        in: qualityValidation
                    )
                    else { continue }

                    let readinessSatisfied = qualityValidation.validationState == .validationReady
                        && !qualityValidation.isEmpty
                        && !paintabilityEvaluation.isEmpty
                        && !refinedGeometry.isEmpty
                        && !regionModel.isEmpty
                        && !artworkRepresentation.isEmpty
                        && !regionIdentities.isEmpty
                    proposals.append(
                        proposal(
                            kind: .primaryPlanningReadiness,
                            token: readinessSatisfied ? "readyForPlanning" : "incomplete",
                            strategyDecision: strategyDecision,
                            validationDecision: validation,
                            confidence: readinessSatisfied
                                ? strategyDecision.confidence
                                : .weak
                        )
                    )
                }

            case .primaryPlanningConfidence:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .planningConfidence else { continue }
                    guard let validation = validationDecision(
                        for: strategyDecision,
                        in: qualityValidation
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .primaryPlanningConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            validationDecision: validation
                        )
                    )
                }
            }
        }

        if requiresNonEmptyPrimaryDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning requires at least one strategy-supported Primary planning Decision."
            )
        }

        return proposals
    }

    /// Aggregates Primary planning Confidence as the weakest decision confidence.
    static func planningConfidence(
        from decisions: [GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision]
    ) throws -> GenerationEngine3AnnotationAndLabelPlanningConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning cannot derive planning Confidence from an empty decision set."
            )
        }

        return decisions.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    /// Maps Quality Validation Confidence onto Annotation & Label Planning Confidence without upgrade.
    static func planningConfidence(
        from validationConfidence: GenerationEngine3QualityValidationConfidence
    ) -> GenerationEngine3AnnotationAndLabelPlanningConfidence {
        switch validationConfidence {
        case .strong: return .strong
        case .moderate: return .moderate
        case .weak: return .weak
        case .ambiguous: return .ambiguous
        case .conflicting: return .conflicting
        }
    }

    /// Intermediate Primary state — never domain `planningReady`.
    static func intermediatePlanningState(
        from confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
    ) -> GenerationEngine3AnnotationAndLabelPlanningState {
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
        let confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
    }

    private static func evaluateAnnotationDimension(
        _ kind: GenerationEngine3PrimaryAnnotationAndLabelPlanningKind,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy
    ) -> DimensionOutcome {
        let base = planningConfidence(from: qualityValidation.validationConfidence)
        let strategyConfidence = strategy.strategyDecisions
            .map(\.confidence)
            .min(by: confidenceIsWeaker) ?? base
        let grounded = weaker(base, strategyConfidence)

        let hasRegionIdentity = regionModel.orderedDecisions.contains { $0.category == .regionIdentity }
        let satisfied: Bool
        switch kind {
        case .primaryAnnotationEligibility:
            satisfied = !qualityValidation.isEmpty
                && qualityValidation.validationState == .validationReady
                && hasRegionIdentity
                && !artworkRepresentation.isEmpty

        case .primaryAnnotationAssociation:
            satisfied = hasRegionIdentity
                && regionModel.constructionState == .refinementReady
                && refinedGeometry.preservesRegionModelLineage(
                    of: regionModel.context.constructionPassIdentity
                )

        case .primaryAnnotationOrdering, .primaryAnnotationPriority:
            satisfied = !strategy.isEmpty
                && hasRegionIdentity
                && qualityValidation.validationState == .validationReady

        default:
            satisfied = true
        }

        if satisfied {
            return DimensionOutcome(token: "satisfied", confidence: grounded)
        }
        return DimensionOutcome(token: "unsatisfied", confidence: weaker(grounded, .weak))
    }

    private static func evaluateLabelDimension(
        _ kind: GenerationEngine3PrimaryAnnotationAndLabelPlanningKind,
        regionDecision: GenerationEngine3RegionConstructionDecision,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy
    ) -> DimensionOutcome {
        let base = planningConfidence(from: qualityValidation.validationConfidence)
        let strategyConfidence = strategy.strategyDecisions
            .map(\.confidence)
            .min(by: confidenceIsWeaker) ?? base
        let regionMapped = planningConfidence(
            from: Self.mapRegionConfidence(regionDecision.confidence)
        )
        let grounded = weaker(weaker(base, strategyConfidence), regionMapped)

        let lineageOK = refinedGeometry.preservesRegionModelLineage(
            of: regionModel.context.constructionPassIdentity
        )
            && paintabilityEvaluation.preservesRefinedGeometryLineage(
                of: refinedGeometry.context.refinementPassIdentity
            )
            && qualityValidation.preservesPaintabilityEvaluationLineage(
                of: paintabilityEvaluation.context.evaluationPassIdentity
            )

        let satisfied: Bool
        switch kind {
        case .primaryLabelEligibility:
            satisfied = regionDecision.category == .regionIdentity
                && qualityValidation.validationState == .validationReady
                && lineageOK

        case .primaryLabelAssociation:
            satisfied = regionDecision.category == .regionIdentity && lineageOK

        case .primaryLabelPlacement:
            satisfied = regionDecision.category == .regionIdentity
                && refinedGeometry.refinementState == .evaluationReady
                && lineageOK

        case .primaryLabelReadability:
            // Direct readability planning evidence from authoritative paintability / geometry only.
            let hasReadabilitySupport = paintabilityEvaluation.orderedDecisions.contains {
                $0.category == .regionReadability || $0.category == .regionUsability
            }
            satisfied = hasReadabilitySupport
                && refinedGeometry.refinementState == .evaluationReady
                && lineageOK

        case .primaryLabelOrdering, .primaryLabelPriority:
            satisfied = regionDecision.category == .regionIdentity && !strategy.isEmpty && lineageOK

        default:
            satisfied = true
        }

        if satisfied {
            return DimensionOutcome(token: "satisfied", confidence: grounded)
        }
        return DimensionOutcome(token: "unsatisfied", confidence: weaker(grounded, .weak))
    }

    // MARK: - Private

    private func validationDecision(
        for strategyDecision: GenerationEngine3AnnotationAndLabelPlanningStrategyDecision,
        in qualityValidation: GenerationEngine3QualityValidation
    ) -> GenerationEngine3QualityValidationDecision? {
        guard let validationID = strategyDecision.sourceQualityValidationDecisionIdentifier else {
            return nil
        }
        return qualityValidation.orderedDecisions.first { $0.identifier == validationID }
    }

    private func proposal(
        kind: GenerationEngine3PrimaryAnnotationAndLabelPlanningKind,
        token: String,
        strategyDecision: GenerationEngine3AnnotationAndLabelPlanningStrategyDecision,
        validationDecision: GenerationEngine3QualityValidationDecision,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence? = nil,
        labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation? = nil,
        labelPlacement: GenerationEngine3AnnotationAndLabelPlanningLabelPlacement? = nil
    ) -> GenerationEngine3PrimaryAnnotationAndLabelPlanningDecisionProposal {
        let category = GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision.category(for: kind)
        let validationMapped = Self.planningConfidence(from: validationDecision.confidence)
        let resolved = confidence ?? Self.weaker(strategyDecision.confidence, validationMapped)

        return GenerationEngine3PrimaryAnnotationAndLabelPlanningDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                "primaryAnnotationAndLabelPlanning.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: resolved,
            descriptor: "primaryAnnotationAndLabelPlanning.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            labelAssociation: labelAssociation,
            labelPlacement: labelPlacement,
            sourceQualityValidationDecisionIdentifier: validationDecision.identifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier
        )
    }

    private static func regionToken(
        from regionDecision: GenerationEngine3RegionConstructionDecision
    ) -> String {
        let descriptor = regionDecision.descriptor
        if let separator = descriptor.lastIndex(of: ":") {
            let token = String(descriptor[descriptor.index(after: separator)...])
            if !token.isEmpty { return token }
        }
        return "region-\(regionDecision.ordinal)"
    }

    private static func colourToken(
        from regionModel: GenerationEngine3RegionModel,
        index: Int
    ) -> String? {
        let palette = regionModel.orderedDecisions.filter { $0.category == .paletteRealisation }
        guard !palette.isEmpty else { return nil }
        let decision = palette[index % palette.count]
        let descriptor = decision.descriptor
        if let separator = descriptor.lastIndex(of: ":") {
            let token = String(descriptor[descriptor.index(after: separator)...])
            if !token.isEmpty { return token }
        }
        return "colour-\(decision.ordinal)"
    }

    private static func mapRegionConfidence(
        _ confidence: GenerationEngine3RegionConstructionConfidence
    ) -> GenerationEngine3QualityValidationConfidence {
        switch confidence {
        case .strong: return .strong
        case .moderate: return .moderate
        case .weak: return .weak
        case .ambiguous: return .ambiguous
        case .conflicting: return .conflicting
        }
    }

    private static func weaker(
        _ lhs: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        _ rhs: GenerationEngine3AnnotationAndLabelPlanningConfidence
    ) -> GenerationEngine3AnnotationAndLabelPlanningConfidence {
        confidenceIsWeaker(lhs, rhs) ? lhs : rhs
    }

    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        _ rhs: GenerationEngine3AnnotationAndLabelPlanningConfidence
    ) -> Bool {
        confidenceRank(lhs) > confidenceRank(rhs)
    }

    private static func confidenceRank(
        _ confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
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
