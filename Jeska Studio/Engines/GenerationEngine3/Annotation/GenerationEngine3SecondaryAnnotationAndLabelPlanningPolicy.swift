//
//  GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Secondary Annotation & Label Planning policy.
//
//  Declares how Primary Annotation & Label Planning becomes complementary Secondary
//  planning Decisions. Does not assemble final plans, rewrite Primary decisions,
//  publish planningReady, render labels, or mutate upstream artefacts.
//

import Foundation

/// Deterministic proposal for one Secondary Annotation & Label Planning Decision before recording.
///
/// Proposal material only — not Annotation & Label Planning Assembly and not rendering.
nonisolated struct GenerationEngine3SecondaryAnnotationAndLabelPlanningDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3SecondaryAnnotationAndLabelPlanningKind
    let identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    let category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory
    let confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
    let descriptor: String
    let sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier
    let sourceStrategyDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    let sourcePrimaryDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier

    init(
        kind: GenerationEngine3SecondaryAnnotationAndLabelPlanningKind,
        identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier,
        category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        descriptor: String,
        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier,
        sourceStrategyDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier,
        sourcePrimaryDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceQualityValidationDecisionIdentifier = sourceQualityValidationDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourcePrimaryDecisionIdentifier = sourcePrimaryDecisionIdentifier
    }
}

/// Deterministic Secondary Annotation & Label Planning posture.
///
/// Same Primary, Strategy, Quality Validation, Paintability Evaluation, Refined Geometry,
/// Region Model, Artwork Representation, run binding, configuration, and policy produce the
/// same secondary planning decision proposals. Reads only E3.45-admitted authorities,
/// Strategy, and Primary — not Intent, Plan, Visual Evidence, Publication, Assembly, or rendering.
nonisolated struct GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy: Sendable, Hashable, Codable {
    /// Secondary planning kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3SecondaryAnnotationAndLabelPlanningKind]

    /// When true, at least one Secondary Decision must be proposed.
    let requiresNonEmptySecondaryDecisions: Bool

    /// When true, Primary Annotation & Label Planning must contain at least one decision.
    let requiresNonEmptyPrimaryPlanning: Bool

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

    /// When true, Primary must contain required planning-dimension decisions for enabled relationship kinds.
    let requiresRequiredPrimaryDecisions: Bool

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

    /// Default policy producing the full Secondary Annotation & Label Planning kind catalogue.
    static let `default` = GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy(
        kinds: GenerationEngine3SecondaryAnnotationAndLabelPlanningKind.allCases,
        requiresNonEmptySecondaryDecisions: true,
        requiresNonEmptyPrimaryPlanning: true,
        requiresNonEmptyStrategy: true,
        requiresNonEmptyQualityValidation: true,
        requiresNonEmptyPaintabilityEvaluation: true,
        requiresNonEmptyRefinedGeometry: true,
        requiresNonEmptyRegionModel: true,
        requiresNonEmptyArtworkRepresentation: true,
        requiresRequiredPrimaryDecisions: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresValidationReadyQualityValidation: true,
        requiresValidationReadyPaintabilityEvaluation: true,
        requiresEvaluationReadyRefinedGeometry: true,
        requiresRefinementReadyRegionModel: true,
        requiresConstructionReadyArtworkRepresentation: true
    )

    init(
        kinds: [GenerationEngine3SecondaryAnnotationAndLabelPlanningKind],
        requiresNonEmptySecondaryDecisions: Bool = true,
        requiresNonEmptyPrimaryPlanning: Bool = true,
        requiresNonEmptyStrategy: Bool = true,
        requiresNonEmptyQualityValidation: Bool = true,
        requiresNonEmptyPaintabilityEvaluation: Bool = true,
        requiresNonEmptyRefinedGeometry: Bool = true,
        requiresNonEmptyRegionModel: Bool = true,
        requiresNonEmptyArtworkRepresentation: Bool = true,
        requiresRequiredPrimaryDecisions: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresValidationReadyQualityValidation: Bool = true,
        requiresValidationReadyPaintabilityEvaluation: Bool = true,
        requiresEvaluationReadyRefinedGeometry: Bool = true,
        requiresRefinementReadyRegionModel: Bool = true,
        requiresConstructionReadyArtworkRepresentation: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptySecondaryDecisions = requiresNonEmptySecondaryDecisions
        self.requiresNonEmptyPrimaryPlanning = requiresNonEmptyPrimaryPlanning
        self.requiresNonEmptyStrategy = requiresNonEmptyStrategy
        self.requiresNonEmptyQualityValidation = requiresNonEmptyQualityValidation
        self.requiresNonEmptyPaintabilityEvaluation = requiresNonEmptyPaintabilityEvaluation
        self.requiresNonEmptyRefinedGeometry = requiresNonEmptyRefinedGeometry
        self.requiresNonEmptyRegionModel = requiresNonEmptyRegionModel
        self.requiresNonEmptyArtworkRepresentation = requiresNonEmptyArtworkRepresentation
        self.requiresRequiredPrimaryDecisions = requiresRequiredPrimaryDecisions
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresValidationReadyQualityValidation = requiresValidationReadyQualityValidation
        self.requiresValidationReadyPaintabilityEvaluation = requiresValidationReadyPaintabilityEvaluation
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
        self.requiresRefinementReadyRegionModel = requiresRefinementReadyRegionModel
        self.requiresConstructionReadyArtworkRepresentation = requiresConstructionReadyArtworkRepresentation
    }

    /// Evaluates whether Secondary Annotation & Label Planning may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, Primary, or upstream authorities.
    func evaluateEligibility(
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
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
                detail: "Secondary Annotation & Label Planning policy declares no secondary planning kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning policy declares duplicate secondary planning kinds."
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
                    detail: "Secondary Annotation & Label Planning requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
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
                detail: "Secondary Annotation & Label Planning Strategy identity does not match Generation Run or planning pass."
            )
        }

        guard primary.runIdentity == run.runIdentity,
              primary.configurationIdentity == run.configuration.identity,
              primary.planningPassIdentity == planningContext.planningPassIdentity,
              primary.planningPassIdentity == strategy.planningPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Secondary Annotation & Label Planning Primary identity does not match Generation Run, Strategy, or planning pass."
            )
        }

        guard primary.authoringPassIdentity == strategy.authoringPassIdentity,
              primary.constructionPassIdentity == strategy.constructionPassIdentity,
              primary.refinementPassIdentity == strategy.refinementPassIdentity,
              primary.evaluationPassIdentity == strategy.evaluationPassIdentity,
              primary.validationPassIdentity == strategy.validationPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Secondary Annotation & Label Planning Primary does not preserve Strategy pass lineage."
            )
        }

        guard primary.planningState != .planningReady else {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning rejects Primary that already claims planningReady; Assembly owns domain readiness."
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
                detail: "Secondary Annotation & Label Planning Strategy does not preserve admitted completed-generation pass lineage."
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
                    detail: "Secondary Annotation & Label Planning \(label) run identity does not match Generation Run identity."
                )
            }
            guard configurationIdentity == run.configuration.identity else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .ownershipViolation,
                    detail: "Secondary Annotation & Label Planning \(label) configuration identity does not match Generation Run configuration."
                )
            }
            guard artworkIdentity == run.provenance.artworkIdentity else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .ownershipViolation,
                    detail: "Secondary Annotation & Label Planning \(label) artwork identity does not match Generation Run provenance."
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
                detail: "Secondary Annotation & Label Planning does not preserve additive completed-generation lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Secondary Annotation & Label Planning requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            let sources = [
                strategy.sourceIdentity,
                primary.sourceIdentity,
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
                    detail: "Secondary Annotation & Label Planning Source Identity does not match run, Canonical Artwork Model, Strategy, Primary, or admitted authorities."
                )
            }
        }

        if requiresNonEmptyPrimaryPlanning, primary.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning requires non-empty Primary Annotation & Label Planning."
            )
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning requires non-empty Annotation & Label Planning Strategy."
            )
        }

        if requiresNonEmptyQualityValidation, qualityValidation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Secondary Annotation & Label Planning requires non-empty Quality Validation."
            )
        }

        if requiresNonEmptyPaintabilityEvaluation, paintabilityEvaluation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Secondary Annotation & Label Planning requires non-empty Paintability Evaluation."
            )
        }

        if requiresNonEmptyRefinedGeometry, refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Secondary Annotation & Label Planning requires non-empty Refined Geometry."
            )
        }

        if requiresNonEmptyRegionModel, regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Secondary Annotation & Label Planning requires non-empty Region Model."
            )
        }

        if requiresNonEmptyArtworkRepresentation, artworkRepresentation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Secondary Annotation & Label Planning requires non-empty Artwork Representation."
            )
        }

        if requiresValidationReadyQualityValidation {
            guard qualityValidation.validationState == .validationReady,
                  strategy.validationState == .validationReady,
                  primary.validationState == .validationReady
            else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Secondary Annotation & Label Planning requires validation-ready Quality Validation grounding; found validation \(qualityValidation.validationState.rawValue)."
                )
            }
        }

        if requiresValidationReadyPaintabilityEvaluation {
            guard paintabilityEvaluation.evaluationState == .validationReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Secondary Annotation & Label Planning requires validation-ready Paintability Evaluation; found \(paintabilityEvaluation.evaluationState.rawValue)."
                )
            }
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Secondary Annotation & Label Planning requires evaluation-ready Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }
        }

        if requiresRefinementReadyRegionModel {
            guard regionModel.constructionState == .refinementReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Secondary Annotation & Label Planning requires refinement-ready Region Model; found \(regionModel.constructionState.rawValue)."
                )
            }
        }

        if requiresConstructionReadyArtworkRepresentation {
            guard artworkRepresentation.authoringState == .constructionReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Secondary Annotation & Label Planning requires construction-ready Artwork Representation; found \(artworkRepresentation.authoringState.rawValue)."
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
                detail: "Secondary Annotation & Label Planning requires authoritative Quality Validation Confidence; found \(qualityValidation.validationConfidence.rawValue)."
            )
        }

        switch primary.planningConfidence {
        case .strong, .moderate, .weak:
            break
        case .ambiguous, .conflicting:
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning requires usable Primary planning Confidence; found \(primary.planningConfidence.rawValue)."
            )
        }

        if requiresRequiredPrimaryDecisions {
            for kind in kinds where GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision.relationshipDimensionKinds.contains(kind) {
                guard let preferred = GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision.preferredPrimaryKind(for: kind),
                      primary.primaryDecisions.contains(where: { $0.kind == preferred })
                else {
                    return GenerationEngine3ContractError(
                        domain: .labelPlanning,
                        kind: .contractUnmet,
                        detail: "Secondary Annotation & Label Planning requires a Primary planning Decision anchor for kind \(kind.rawValue)."
                    )
                }
            }
        }

        return nil
    }

    /// Produces deterministic Secondary Annotation & Label Planning Decision proposals.
    ///
    /// Performs complementary relationship planning against admitted authorities
    /// and Primary. Does not invent strategy content, rewrite Primary, assemble
    /// final plans, render labels, or mutate upstream artefacts.
    func proposals(
        from primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation
    ) throws -> [GenerationEngine3SecondaryAnnotationAndLabelPlanningDecisionProposal] {
        guard let anchorStrategy = strategy.strategyDecisions.first(where: {
            $0.kind == .annotationPlanningReadiness
        }) ?? strategy.strategyDecisions.first
        else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning requires at least one Annotation & Label Planning Strategy Decision as strategy anchor."
            )
        }

        guard let anchorValidation = qualityValidation.orderedDecisions.first else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Secondary Annotation & Label Planning requires at least one Quality Validation Decision for lineage."
            )
        }

        var proposals: [GenerationEngine3SecondaryAnnotationAndLabelPlanningDecisionProposal] = []
        var seenRelationshipKeys = Set<String>()

        for kind in kinds {
            switch kind {
            case .secondaryAnnotationRelationship,
                 .secondaryAnnotationNeighbourhood,
                 .secondaryAnnotationLayout,
                 .secondaryLabelLayout,
                 .secondaryLabelOrdering,
                 .secondaryLabelPriority:
                guard let primaryAnchor = primaryLineageAnchor(
                    for: anchorStrategy,
                    preferredPrimaryKind: GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision.preferredPrimaryKind(for: kind),
                    primary: primary
                )
                else {
                    throw GenerationEngine3ContractError(
                        domain: .labelPlanning,
                        kind: .contractUnmet,
                        detail: "Secondary Annotation & Label Planning requires a Primary planning Decision anchor for kind \(kind.rawValue)."
                    )
                }

                let validationDecision = validationDecision(
                    for: primaryAnchor,
                    in: qualityValidation
                ) ?? anchorValidation

                let outcome = Self.evaluateRelationship(
                    kind,
                    primary: primary,
                    strategy: strategy,
                    qualityValidation: qualityValidation,
                    paintabilityEvaluation: paintabilityEvaluation,
                    refinedGeometry: refinedGeometry,
                    regionModel: regionModel,
                    artworkRepresentation: artworkRepresentation
                )

                let relationshipKey = "\(kind.rawValue)|\(outcome.token)"
                guard seenRelationshipKeys.insert(relationshipKey).inserted else {
                    throw GenerationEngine3ContractError(
                        domain: .labelPlanning,
                        kind: .contractUnmet,
                        detail: "Secondary Annotation & Label Planning detected duplicate relationship \(relationshipKey)."
                    )
                }

                proposals.append(
                    proposal(
                        kind: kind,
                        token: outcome.token,
                        strategyDecision: anchorStrategy,
                        validationDecision: validationDecision,
                        primaryDecision: primaryAnchor,
                        confidence: outcome.confidence
                    )
                )

            case .secondaryLabelRelationship,
                 .secondaryLabelCollision,
                 .secondaryLabelNeighbourhood,
                 .secondaryLabelReadability:
                let pairSourceKind: GenerationEngine3PrimaryAnnotationAndLabelPlanningKind
                switch kind {
                case .secondaryLabelRelationship:
                    pairSourceKind = .primaryLabelAssociation
                case .secondaryLabelCollision, .secondaryLabelNeighbourhood:
                    pairSourceKind = .primaryLabelPlacement
                case .secondaryLabelReadability:
                    pairSourceKind = .primaryLabelReadability
                default:
                    pairSourceKind = .primaryLabelPlacement
                }

                let pairSources = primary.primaryDecisions
                    .filter { $0.kind == pairSourceKind }
                    .sorted { $0.identifier < $1.identifier }

                guard let fallbackAnchor = primaryLineageAnchor(
                    for: anchorStrategy,
                    preferredPrimaryKind: GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision.preferredPrimaryKind(for: kind),
                    primary: primary
                )
                else {
                    throw GenerationEngine3ContractError(
                        domain: .labelPlanning,
                        kind: .contractUnmet,
                        detail: "Secondary Annotation & Label Planning requires a Primary planning Decision anchor for kind \(kind.rawValue)."
                    )
                }

                let pairs = Self.canonicalPairs(from: pairSources)
                if pairs.isEmpty {
                    let validationDecision = validationDecision(
                        for: fallbackAnchor,
                        in: qualityValidation
                    ) ?? anchorValidation
                    let token = pairSources.isEmpty ? "missingPairSource" : "singletonNoPair"
                    let confidence = Self.weaker(
                        Self.weaker(anchorStrategy.confidence, fallbackAnchor.confidence),
                        Self.planningConfidence(from: qualityValidation.validationConfidence)
                    )
                    let relationshipKey = "\(kind.rawValue)|\(token)"
                    guard seenRelationshipKeys.insert(relationshipKey).inserted else {
                        throw GenerationEngine3ContractError(
                            domain: .labelPlanning,
                            kind: .contractUnmet,
                            detail: "Secondary Annotation & Label Planning detected duplicate relationship \(relationshipKey)."
                        )
                    }
                    proposals.append(
                        proposal(
                            kind: kind,
                            token: token,
                            strategyDecision: anchorStrategy,
                            validationDecision: validationDecision,
                            primaryDecision: fallbackAnchor,
                            confidence: confidence
                        )
                    )
                } else {
                    for (lhs, rhs) in pairs {
                        if lhs.identifier == rhs.identifier {
                            throw GenerationEngine3ContractError(
                                domain: .labelPlanning,
                                kind: .contractUnmet,
                                detail: "Secondary Annotation & Label Planning prohibits self-relationships for kind \(kind.rawValue)."
                            )
                        }

                        let pairToken = Self.pairToken(kind: kind, lhs: lhs, rhs: rhs, regionModel: regionModel)
                        let relationshipKey = "\(kind.rawValue)|\(pairToken)"
                        guard seenRelationshipKeys.insert(relationshipKey).inserted else {
                            throw GenerationEngine3ContractError(
                                domain: .labelPlanning,
                                kind: .contractUnmet,
                                detail: "Secondary Annotation & Label Planning detected duplicate relationship \(relationshipKey)."
                            )
                        }

                        let validationDecision = validationDecision(
                            for: lhs,
                            in: qualityValidation
                        ) ?? anchorValidation
                        let pairConfidence = Self.weaker(
                            Self.weaker(anchorStrategy.confidence, Self.weaker(lhs.confidence, rhs.confidence)),
                            Self.planningConfidence(from: qualityValidation.validationConfidence)
                        )
                        proposals.append(
                            proposal(
                                kind: kind,
                                token: pairToken,
                                strategyDecision: anchorStrategy,
                                validationDecision: validationDecision,
                                primaryDecision: lhs,
                                confidence: pairConfidence
                            )
                        )
                    }
                }

            case .secondaryPlanningOrdering:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .planningSequencing
                        || strategyDecision.kind == .planningOrder
                    else { continue }
                    guard let validation = validationDecision(
                        for: strategyDecision,
                        in: qualityValidation
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryPlanningOrdering,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .secondaryPlanningOrdering,
                            token: validation.category.rawValue,
                            strategyDecision: strategyDecision,
                            validationDecision: validation,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryPlanningPriority:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .planningPriority else { continue }
                    guard let validation = validationDecision(
                        for: strategyDecision,
                        in: qualityValidation
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryPlanningPriority,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .secondaryPlanningPriority,
                            token: validation.category.rawValue,
                            strategyDecision: strategyDecision,
                            validationDecision: validation,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryPlanningReadiness:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .annotationPlanningReadiness else { continue }
                    guard let validation = validationDecision(
                        for: strategyDecision,
                        in: qualityValidation
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryPlanningReadiness,
                        primary: primary
                    )
                    else { continue }

                    let readinessSatisfied = qualityValidation.validationState == .validationReady
                        && !primary.isEmpty
                        && primary.planningState == .coherent
                        && !paintabilityEvaluation.isEmpty
                        && !refinedGeometry.isEmpty
                        && !regionModel.isEmpty
                        && !artworkRepresentation.isEmpty
                    proposals.append(
                        proposal(
                            kind: .secondaryPlanningReadiness,
                            token: readinessSatisfied ? "readyForPlanning" : "incomplete",
                            strategyDecision: strategyDecision,
                            validationDecision: validation,
                            primaryDecision: primaryAnchor,
                            confidence: readinessSatisfied
                                ? Self.weaker(strategyDecision.confidence, primaryAnchor.confidence)
                                : .weak
                        )
                    )
                }

            case .secondaryPlanningConfidence:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .planningConfidence else { continue }
                    guard let validation = validationDecision(
                        for: strategyDecision,
                        in: qualityValidation
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryPlanningConfidence,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        proposal(
                            kind: .secondaryPlanningConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            validationDecision: validation,
                            primaryDecision: primaryAnchor
                        )
                    )
                }
            }
        }

        if requiresNonEmptySecondaryDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning requires at least one strategy-supported Secondary planning Decision."
            )
        }

        return proposals
    }

    /// Aggregates Secondary planning Confidence as the weakest secondary decision confidence.
    ///
    /// Fail-closed when decisions are empty. Does not modify Primary or upstream confidence.
    static func planningConfidence(
        from decisions: [GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision]
    ) throws -> GenerationEngine3AnnotationAndLabelPlanningConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning cannot derive planning Confidence from an empty decision set."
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

    /// Intermediate Secondary state — never domain `planningReady`.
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

    // MARK: - Relationship evaluation

    private struct RelationshipOutcome {
        let token: String
        let confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
    }

    /// Deterministic complementary relationship evaluation against admitted authorities and Primary.
    private static func evaluateRelationship(
        _ kind: GenerationEngine3SecondaryAnnotationAndLabelPlanningKind,
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation
    ) -> RelationshipOutcome {
        let qvMapped = planningConfidence(from: qualityValidation.validationConfidence)
        let strategyConfidence = strategy.strategyDecisions
            .map(\.confidence)
            .min(by: confidenceIsWeaker) ?? qvMapped
        let grounded = weaker(weaker(qvMapped, strategyConfidence), primary.planningConfidence)

        let regionIdentities = regionModel.orderedDecisions.filter { $0.category == .regionIdentity }
        let hasBoundary = regionModel.orderedDecisions.contains { $0.category == .boundaryParticipation }
        let hasPrimaryAnnotation = primary.primaryDecisions.contains {
            $0.kind == .primaryAnnotationAssociation || $0.kind == .primaryAnnotationEligibility
        }
        let hasPrimaryPlacement = primary.primaryDecisions.contains { $0.kind == .primaryLabelPlacement }
        let hasPrimaryOrdering = primary.primaryDecisions.contains { $0.kind == .primaryLabelOrdering }
        let hasPrimaryPriority = primary.primaryDecisions.contains { $0.kind == .primaryLabelPriority }

        let satisfied: Bool
        switch kind {
        case .secondaryAnnotationRelationship:
            satisfied = hasPrimaryAnnotation
                && !regionIdentities.isEmpty
                && qualityValidation.validationState == .validationReady
                && regionModel.preservesArtworkRepresentationLineage(
                    of: artworkRepresentation.context.authoringPassIdentity
                )

        case .secondaryAnnotationNeighbourhood:
            satisfied = hasPrimaryAnnotation
                && hasBoundary
                && !regionIdentities.isEmpty
                && refinedGeometry.preservesRegionModelLineage(
                    of: regionModel.context.constructionPassIdentity
                )

        case .secondaryAnnotationLayout:
            satisfied = hasPrimaryAnnotation
                && !regionIdentities.isEmpty
                && !strategy.isEmpty
                && primary.planningState == .coherent

        case .secondaryLabelLayout:
            satisfied = hasPrimaryPlacement
                && refinedGeometry.refinementState == .evaluationReady
                && paintabilityEvaluation.evaluationState == .validationReady

        case .secondaryLabelOrdering:
            satisfied = hasPrimaryOrdering && !strategy.isEmpty

        case .secondaryLabelPriority:
            satisfied = hasPrimaryPriority && !strategy.isEmpty

        case .secondaryLabelRelationship,
             .secondaryLabelCollision,
             .secondaryLabelNeighbourhood,
             .secondaryLabelReadability,
             .secondaryPlanningOrdering,
             .secondaryPlanningPriority,
             .secondaryPlanningReadiness,
             .secondaryPlanningConfidence:
            satisfied = true
        }

        if satisfied {
            return RelationshipOutcome(token: "satisfied", confidence: grounded)
        }
        return RelationshipOutcome(token: "unsatisfied", confidence: weaker(grounded, .weak))
    }

    // MARK: - Pair helpers

    private static func canonicalPairs(
        from decisions: [GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision]
    ) -> [(GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision, GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision)] {
        let sorted = decisions.sorted { $0.identifier < $1.identifier }
        var pairs: [(GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision, GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision)] = []
        guard sorted.count >= 2 else { return pairs }
        for i in 0..<(sorted.count - 1) {
            for j in (i + 1)..<sorted.count {
                let left = sorted[i]
                let right = sorted[j]
                if left.identifier < right.identifier {
                    pairs.append((left, right))
                } else {
                    pairs.append((right, left))
                }
            }
        }
        return pairs
    }

    private static func pairToken(
        kind: GenerationEngine3SecondaryAnnotationAndLabelPlanningKind,
        lhs: GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision,
        rhs: GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision,
        regionModel: GenerationEngine3RegionModel
    ) -> String {
        let leftKey = relationshipKey(for: lhs)
        let rightKey = relationshipKey(for: rhs)
        let ordered = leftKey < rightKey ? (leftKey, rightKey) : (rightKey, leftKey)

        let status: String
        switch kind {
        case .secondaryLabelCollision:
            status = collisionStatus(lhs: lhs, rhs: rhs)
        case .secondaryLabelNeighbourhood:
            status = neighbourhoodStatus(lhs: lhs, rhs: rhs, regionModel: regionModel)
        case .secondaryLabelReadability:
            status = readabilityStatus(lhs: lhs, rhs: rhs)
        case .secondaryLabelRelationship:
            status = "related"
        default:
            status = "related"
        }

        return "pair.\(ordered.0).\(ordered.1).\(status)"
    }

    private static func relationshipKey(
        for decision: GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision
    ) -> String {
        if let region = decision.labelAssociation?.regionIdentityDescriptor, !region.isEmpty {
            return region
        }
        if let label = decision.labelAssociation?.labelIdentityDescriptor, !label.isEmpty {
            return label
        }
        return "ordinal-\(decision.ordinal)"
    }

    /// Passive collision classification from Primary placement descriptors only — never renders.
    private static func collisionStatus(
        lhs: GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision,
        rhs: GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision
    ) -> String {
        let leftPosition = lhs.labelPlacement?.positionDescriptor ?? ""
        let rightPosition = rhs.labelPlacement?.positionDescriptor ?? ""
        if !leftPosition.isEmpty, leftPosition == rightPosition {
            return "overlapping"
        }
        let leftRegion = lhs.labelAssociation?.regionIdentityDescriptor
            ?? lhs.labelPlacement.map { _ in relationshipKey(for: lhs) }
        let rightRegion = rhs.labelAssociation?.regionIdentityDescriptor
            ?? rhs.labelPlacement.map { _ in relationshipKey(for: rhs) }
        if let leftRegion, let rightRegion, leftRegion == rightRegion {
            return "sameRegion"
        }
        return "clear"
    }

    private static func neighbourhoodStatus(
        lhs: GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision,
        rhs: GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision,
        regionModel: GenerationEngine3RegionModel
    ) -> String {
        let leftKey = relationshipKey(for: lhs)
        let rightKey = relationshipKey(for: rhs)
        let boundaries = regionModel.orderedDecisions.filter { $0.category == .boundaryParticipation }
        let neighbouring = boundaries.contains { decision in
            let descriptor = decision.descriptor
            return descriptor.contains(leftKey) && descriptor.contains(rightKey)
        }
        return neighbouring ? "neighbouring" : "distant"
    }

    private static func readabilityStatus(
        lhs: GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision,
        rhs: GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision
    ) -> String {
        switch collisionStatus(lhs: lhs, rhs: rhs) {
        case "overlapping", "sameRegion":
            return "readabilityConflict"
        default:
            return "readabilityClear"
        }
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

    private func validationDecision(
        for primaryDecision: GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision,
        in qualityValidation: GenerationEngine3QualityValidation
    ) -> GenerationEngine3QualityValidationDecision? {
        guard let validationID = primaryDecision.sourceQualityValidationDecisionIdentifier else {
            return nil
        }
        return qualityValidation.orderedDecisions.first { $0.identifier == validationID }
    }

    /// Deterministic Primary planning lineage anchor for a Strategy Decision.
    ///
    /// Prefers a primary decision sharing the same Strategy Decision identity,
    /// then a preferred primary kind, then primary readiness, then the first
    /// primary decision.
    private func primaryLineageAnchor(
        for strategyDecision: GenerationEngine3AnnotationAndLabelPlanningStrategyDecision,
        preferredPrimaryKind: GenerationEngine3PrimaryAnnotationAndLabelPlanningKind?,
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning
    ) -> GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision? {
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
            $0.kind == .primaryPlanningReadiness
        }) {
            return readiness
        }

        return primary.primaryDecisions.first
    }

    private func proposal(
        kind: GenerationEngine3SecondaryAnnotationAndLabelPlanningKind,
        token: String,
        strategyDecision: GenerationEngine3AnnotationAndLabelPlanningStrategyDecision,
        validationDecision: GenerationEngine3QualityValidationDecision,
        primaryDecision: GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence? = nil
    ) -> GenerationEngine3SecondaryAnnotationAndLabelPlanningDecisionProposal {
        let category = GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision.category(for: kind)
        let validationMapped = Self.planningConfidence(from: validationDecision.confidence)
        let resolved = confidence ?? Self.weaker(
            Self.weaker(strategyDecision.confidence, validationMapped),
            primaryDecision.confidence
        )

        return GenerationEngine3SecondaryAnnotationAndLabelPlanningDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                "secondaryAnnotationAndLabelPlanning.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: resolved,
            descriptor: "secondaryAnnotationAndLabelPlanning.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourceQualityValidationDecisionIdentifier: validationDecision.identifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier,
            sourcePrimaryDecisionIdentifier: primaryDecision.identifier
        )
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
