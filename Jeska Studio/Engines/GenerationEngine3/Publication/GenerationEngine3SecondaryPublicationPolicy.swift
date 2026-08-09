//
//  GenerationEngine3SecondaryPublicationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Secondary Publication policy.
//
//  Declares how Primary Publication becomes complementary Secondary Publication
//  Decisions. Does not assemble Publication, rewrite Primary decisions, publish
//  publicationReady, export, render, or mutate upstream artefacts.
//

import Foundation

/// Deterministic proposal for one Secondary Publication Decision before recording.
///
/// Proposal material only — not Publication Assembly and not Export.
nonisolated struct GenerationEngine3SecondaryPublicationDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3SecondaryPublicationKind
    let identifier: GenerationEngine3PublicationDecisionIdentifier
    let category: GenerationEngine3PublicationDecisionCategory
    let confidence: GenerationEngine3PublicationConfidence
    let descriptor: String
    let sourceAnnotationAndLabelPlanningDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    let sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier?
    let sourceStrategyDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier
    let sourcePrimaryDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier

    init(
        kind: GenerationEngine3SecondaryPublicationKind,
        identifier: GenerationEngine3PublicationDecisionIdentifier,
        category: GenerationEngine3PublicationDecisionCategory,
        confidence: GenerationEngine3PublicationConfidence,
        descriptor: String,
        sourceAnnotationAndLabelPlanningDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier,
        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier? = nil,
        sourceStrategyDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier,
        sourcePrimaryDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceAnnotationAndLabelPlanningDecisionIdentifier = sourceAnnotationAndLabelPlanningDecisionIdentifier
        self.sourceQualityValidationDecisionIdentifier = sourceQualityValidationDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourcePrimaryDecisionIdentifier = sourcePrimaryDecisionIdentifier
    }
}

/// Deterministic Secondary Publication posture.
///
/// Same Primary, Strategy, Annotation & Label Planning, supporting authorities,
/// run binding, configuration, and policy produce the same secondary publication
/// decision proposals. Reads only E3.55 Primary, E3.54 Strategy, and
/// E3.52-admitted authorities — not Intent, Plan, Visual Evidence, Export,
/// Assembly, or rendering.
nonisolated struct GenerationEngine3SecondaryPublicationPolicy: Sendable, Hashable, Codable {
    /// Secondary publication kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3SecondaryPublicationKind]

    /// When true, at least one Secondary Decision must be proposed.
    let requiresNonEmptySecondaryDecisions: Bool

    /// When true, Primary Publication must contain at least one decision.
    let requiresNonEmptyPrimaryPublication: Bool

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

    /// Default policy producing the full Secondary Publication kind catalogue.
    static let `default` = GenerationEngine3SecondaryPublicationPolicy(
        kinds: GenerationEngine3SecondaryPublicationKind.allCases,
        requiresNonEmptySecondaryDecisions: true,
        requiresNonEmptyPrimaryPublication: true,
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
        kinds: [GenerationEngine3SecondaryPublicationKind],
        requiresNonEmptySecondaryDecisions: Bool = true,
        requiresNonEmptyPrimaryPublication: Bool = true,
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
        self.requiresNonEmptySecondaryDecisions = requiresNonEmptySecondaryDecisions
        self.requiresNonEmptyPrimaryPublication = requiresNonEmptyPrimaryPublication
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

    /// Evaluates whether Secondary Publication may proceed.
    func evaluateEligibility(
        primary: GenerationEngine3PrimaryPublication,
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
                detail: "Secondary Publication policy declares no secondary publication kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication policy declares duplicate secondary publication kinds."
            )
        }

        let unauthorized = uniqueKinds.subtracting(Set(GenerationEngine3SecondaryPublicationKind.allCases))
        if !unauthorized.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication policy declares unauthorized secondary publication kinds."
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
                    detail: "Secondary Publication requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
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
                detail: "Secondary Publication Strategy identity does not match Generation Run or publication pass."
            )
        }

        guard primary.runIdentity == run.runIdentity,
              primary.configurationIdentity == run.configuration.identity,
              primary.publicationPassIdentity == publicationContext.publicationPassIdentity,
              primary.publicationPassIdentity == strategy.publicationPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Secondary Publication Primary identity does not match Generation Run, Strategy, or publication pass."
            )
        }

        guard primary.authoringPassIdentity == strategy.authoringPassIdentity,
              primary.constructionPassIdentity == strategy.constructionPassIdentity,
              primary.refinementPassIdentity == strategy.refinementPassIdentity,
              primary.evaluationPassIdentity == strategy.evaluationPassIdentity,
              primary.validationPassIdentity == strategy.validationPassIdentity,
              primary.planningPassIdentity == strategy.planningPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Secondary Publication Primary does not preserve Strategy pass lineage."
            )
        }

        guard primary.publicationState != .publicationReady else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication rejects Primary that already claims publicationReady; Assembly owns domain readiness."
            )
        }

        let unsupportedStrategyKinds = Set(strategy.kinds).subtracting(
            GenerationEngine3SecondaryPublicationDecision.supportedStrategyKinds
        )
        if !unsupportedStrategyKinds.isEmpty {
            let listed = unsupportedStrategyKinds.map(\.rawValue).sorted().joined(separator: ",")
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication rejects unsupported Publication Strategy kinds: \(listed)."
            )
        }

        if let unauthorizedMeta = unauthorizedStrategyAuthorization(in: strategy) {
            return unauthorizedMeta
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
                    detail: "Secondary Publication \(label) run identity does not match Generation Run identity."
                )
            }
            guard configurationIdentity == run.configuration.identity else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .ownershipViolation,
                    detail: "Secondary Publication \(label) configuration identity does not match Generation Run configuration."
                )
            }
            guard artworkIdentity == run.provenance.artworkIdentity else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .ownershipViolation,
                    detail: "Secondary Publication \(label) artwork identity does not match Generation Run provenance."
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
            primary.authoringPassIdentity == artworkRepresentation.context.authoringPassIdentity,
            primary.constructionPassIdentity == regionModel.context.constructionPassIdentity,
            primary.refinementPassIdentity == refinedGeometry.context.refinementPassIdentity,
            primary.evaluationPassIdentity == paintabilityEvaluation.context.evaluationPassIdentity,
            primary.validationPassIdentity == qualityValidation.context.validationPassIdentity,
            primary.planningPassIdentity == annotationAndLabelPlanning.context.planningPassIdentity,
            refinedGeometry.preservesRegionModelLineage(
                of: regionModel.context.constructionPassIdentity
            ),
            paintabilityEvaluation.preservesRefinedGeometryLineage(
                of: refinedGeometry.context.refinementPassIdentity
            ),
            qualityValidation.preservesPaintabilityEvaluationLineage(
                of: paintabilityEvaluation.context.evaluationPassIdentity
            ),
            regionModel.preservesArtworkRepresentationLineage(
                of: artworkRepresentation.context.authoringPassIdentity
            )
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Secondary Publication does not preserve additive completed-generation lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .missingRequiredFacet,
                    detail: "Secondary Publication requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            let sources = [
                strategy.sourceIdentity,
                primary.sourceIdentity,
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
                    detail: "Secondary Publication Source Identity does not match run, Canonical Artwork Model, Strategy, Primary, or admitted authorities."
                )
            }
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication requires non-empty Publication Strategy."
            )
        }

        if requiresNonEmptyPrimaryPublication, primary.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication requires non-empty Primary Publication."
            )
        }

        if strategy.planningState != .planningReady {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication requires admitted Publication Strategy grounded in planning-ready Annotation & Label Planning; found strategy planning state \(strategy.planningState.rawValue)."
            )
        }

        if requiresNonEmptyAnnotationAndLabelPlanning, annotationAndLabelPlanning.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Secondary Publication requires non-empty Annotation & Label Planning."
            )
        }

        if requiresNonEmptyQualityValidation, qualityValidation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Secondary Publication requires non-empty Quality Validation."
            )
        }

        if requiresNonEmptyPaintabilityEvaluation, paintabilityEvaluation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Secondary Publication requires non-empty Paintability Evaluation."
            )
        }

        if requiresNonEmptyRefinedGeometry, refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Secondary Publication requires non-empty Refined Geometry."
            )
        }

        if requiresNonEmptyRegionModel, regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Secondary Publication requires non-empty Region Model."
            )
        }

        if requiresNonEmptyArtworkRepresentation, artworkRepresentation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Secondary Publication requires non-empty Artwork Representation."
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
                    detail: "Secondary Publication requires sufficient Annotation & Label Planning Confidence; found \(annotationAndLabelPlanning.planningConfidence.rawValue)."
                )
            }
        }

        if requiresPlanningReadyAnnotationAndLabelPlanning {
            guard annotationAndLabelPlanning.planningState == .planningReady,
                  strategy.planningState == .planningReady,
                  primary.planningState == .planningReady
            else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Secondary Publication requires planning-ready Annotation & Label Planning; found planning \(annotationAndLabelPlanning.planningState.rawValue), strategy \(strategy.planningState.rawValue), primary \(primary.planningState.rawValue)."
                )
            }
        }

        if requiresValidationReadyQualityValidation {
            guard qualityValidation.validationState == .validationReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Secondary Publication requires validation-ready Quality Validation; found \(qualityValidation.validationState.rawValue)."
                )
            }
        }

        if requiresValidationReadyPaintabilityEvaluation {
            guard paintabilityEvaluation.evaluationState == .validationReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Secondary Publication requires validation-ready Paintability Evaluation; found \(paintabilityEvaluation.evaluationState.rawValue)."
                )
            }
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Secondary Publication requires evaluation-ready Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }
        }

        if requiresRefinementReadyRegionModel {
            guard regionModel.constructionState == .refinementReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Secondary Publication requires refinement-ready Region Model; found \(regionModel.constructionState.rawValue)."
                )
            }
        }

        if requiresConstructionReadyArtworkRepresentation {
            guard artworkRepresentation.authoringState == .constructionReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Secondary Publication requires construction-ready Artwork Representation; found \(artworkRepresentation.authoringState.rawValue)."
                )
            }
        }

        switch primary.publicationConfidence {
        case .strong, .moderate, .weak:
            break
        case .ambiguous, .conflicting:
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication requires usable Primary Publication Confidence; found \(primary.publicationConfidence.rawValue)."
            )
        }

        if strategy.planningConfidence != annotationAndLabelPlanning.planningConfidence
            || strategy.planningState != annotationAndLabelPlanning.planningState
            || primary.planningConfidence != annotationAndLabelPlanning.planningConfidence
            || primary.planningState != annotationAndLabelPlanning.planningState
        {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication rejects contradictory Strategy, Primary, and Annotation & Label Planning confidence/state evidence."
            )
        }

        let primaryKinds = Set(primary.kinds)
        for kind in kinds where GenerationEngine3SecondaryPublicationDecision.relationshipDimensionKinds.contains(kind) {
            guard let preferred = GenerationEngine3SecondaryPublicationDecision.preferredPrimaryKind(for: kind),
                  primaryKinds.contains(preferred)
            else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Secondary Publication is missing Primary Publication Decision anchor for kind \(kind.rawValue)."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Secondary Publication Decision proposals.
    func proposals(
        from primary: GenerationEngine3PrimaryPublication,
        strategy: GenerationEngine3PublicationStrategy,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation
    ) throws -> [GenerationEngine3SecondaryPublicationDecisionProposal] {
        guard let anchorStrategy = strategy.strategyDecisions.first(where: {
            $0.kind == .publicationReadiness
        }) ?? strategy.strategyDecisions.first
        else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication requires at least one Publication Strategy Decision as strategy anchor."
            )
        }

        guard let anchorPlanning = annotationAndLabelPlanning.orderedDecisions.first else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Secondary Publication requires at least one Annotation & Label Planning Decision for lineage."
            )
        }

        var proposals: [GenerationEngine3SecondaryPublicationDecisionProposal] = []
        var seenRelationshipKeys = Set<String>()

        for kind in kinds {
            switch kind {
            case .secondaryCrossComponentConsistency,
                 .secondaryPublicationLayoutRelationship:
                try appendPairProposals(
                    kind: kind,
                    primary: primary,
                    strategy: strategy,
                    annotationAndLabelPlanning: annotationAndLabelPlanning,
                    qualityValidation: qualityValidation,
                    paintabilityEvaluation: paintabilityEvaluation,
                    refinedGeometry: refinedGeometry,
                    regionModel: regionModel,
                    artworkRepresentation: artworkRepresentation,
                    anchorStrategy: anchorStrategy,
                    anchorPlanning: anchorPlanning,
                    into: &proposals,
                    seenRelationshipKeys: &seenRelationshipKeys
                )

            case .secondaryCrossRepresentationConsistency,
                 .secondaryProjectionCompatibility,
                 .secondaryPackageConsistency,
                 .secondaryAnnotationPublicationRelationship,
                 .secondaryPublicationDependencyConsistency:
                guard let primaryAnchor = primaryLineageAnchor(
                    for: anchorStrategy,
                    preferredPrimaryKind: GenerationEngine3SecondaryPublicationDecision.preferredPrimaryKind(for: kind),
                    primary: primary
                )
                else {
                    throw GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Secondary Publication requires a Primary Publication Decision anchor for kind \(kind.rawValue)."
                    )
                }

                let planningDecision = planningDecision(
                    for: primaryAnchor,
                    in: annotationAndLabelPlanning
                ) ?? anchorPlanning

                let outcome = Self.evaluateRelationship(
                    kind,
                    primary: primary,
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
                        planningDecision: planningDecision,
                        primaryDecision: primaryAnchor,
                        confidence: outcome.confidence
                    )
                )

            case .secondaryPublicationOrdering:
                let orderingDecisions = strategy.strategyDecisions.filter {
                    $0.kind == .publicationSequencing || $0.kind == .publicationOrder
                }
                guard !orderingDecisions.isEmpty else {
                    throw GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Secondary Publication ordering requires Strategy-authorized sequencing or order decisions."
                    )
                }
                for strategyDecision in orderingDecisions {
                    guard let planning = planningDecision(for: strategyDecision, in: annotationAndLabelPlanning)
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .publication,
                            kind: .contractUnmet,
                            detail: "Secondary Publication ordering is missing Annotation & Label Planning Decision for Strategy Decision \(strategyDecision.descriptor)."
                        )
                    }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryPublicationOrdering,
                        primary: primary
                    )
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .publication,
                            kind: .contractUnmet,
                            detail: "Secondary Publication ordering is missing Primary Publication Decision anchor."
                        )
                    }
                    proposals.append(
                        proposal(
                            kind: .secondaryPublicationOrdering,
                            token: planning.category.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryPublicationPriority:
                let priorityDecisions = strategy.strategyDecisions.filter {
                    $0.kind == .publicationPriority
                }
                guard !priorityDecisions.isEmpty else {
                    throw GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Secondary Publication priority requires Strategy-authorized priority decisions."
                    )
                }
                for strategyDecision in priorityDecisions {
                    guard let planning = planningDecision(for: strategyDecision, in: annotationAndLabelPlanning)
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .publication,
                            kind: .contractUnmet,
                            detail: "Secondary Publication priority is missing Annotation & Label Planning Decision for Strategy Decision \(strategyDecision.descriptor)."
                        )
                    }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryPublicationPriority,
                        primary: primary
                    )
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .publication,
                            kind: .contractUnmet,
                            detail: "Secondary Publication priority is missing Primary Publication Decision anchor."
                        )
                    }
                    proposals.append(
                        proposal(
                            kind: .secondaryPublicationPriority,
                            token: planning.category.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryPublicationReadiness:
                let readinessDecisions = strategy.strategyDecisions.filter {
                    $0.kind == .publicationReadiness
                }
                guard !readinessDecisions.isEmpty else {
                    throw GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Secondary Publication readiness requires Strategy-authorized readiness decisions."
                    )
                }
                for strategyDecision in readinessDecisions {
                    guard let planning = planningDecision(for: strategyDecision, in: annotationAndLabelPlanning)
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .publication,
                            kind: .contractUnmet,
                            detail: "Secondary Publication readiness is missing Annotation & Label Planning Decision for Strategy Decision \(strategyDecision.descriptor)."
                        )
                    }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryPublicationReadiness,
                        primary: primary
                    )
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .publication,
                            kind: .contractUnmet,
                            detail: "Secondary Publication readiness is missing Primary Publication Decision anchor."
                        )
                    }

                    let readinessSatisfied = annotationAndLabelPlanning.planningState == .planningReady
                        && !primary.isEmpty
                        && primary.publicationState == .coherent
                        && !qualityValidation.isEmpty
                        && !paintabilityEvaluation.isEmpty
                        && !refinedGeometry.isEmpty
                        && !regionModel.isEmpty
                        && !artworkRepresentation.isEmpty
                    proposals.append(
                        proposal(
                            kind: .secondaryPublicationReadiness,
                            token: readinessSatisfied ? "readyForAssembly" : "incomplete",
                            strategyDecision: strategyDecision,
                            planningDecision: planning,
                            primaryDecision: primaryAnchor,
                            confidence: readinessSatisfied
                                ? Self.weaker(strategyDecision.confidence, primaryAnchor.confidence)
                                : .weak
                        )
                    )
                }

            case .secondaryPublicationConfidence:
                let confidenceDecisions = strategy.strategyDecisions.filter {
                    $0.kind == .publicationConfidence
                }
                guard !confidenceDecisions.isEmpty else {
                    throw GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Secondary Publication confidence requires Strategy-authorized confidence decisions."
                    )
                }
                for strategyDecision in confidenceDecisions {
                    guard let planning = planningDecision(for: strategyDecision, in: annotationAndLabelPlanning)
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .publication,
                            kind: .contractUnmet,
                            detail: "Secondary Publication confidence is missing Annotation & Label Planning Decision for Strategy Decision \(strategyDecision.descriptor)."
                        )
                    }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryPublicationConfidence,
                        primary: primary
                    )
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .publication,
                            kind: .contractUnmet,
                            detail: "Secondary Publication confidence is missing Primary Publication Decision anchor."
                        )
                    }
                    proposals.append(
                        proposal(
                            kind: .secondaryPublicationConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            planningDecision: planning,
                            primaryDecision: primaryAnchor
                        )
                    )
                }
            }
        }

        if requiresNonEmptySecondaryDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication requires at least one strategy-supported Secondary Publication Decision."
            )
        }

        return proposals
    }

    /// Aggregates Secondary Publication Confidence as the weakest secondary decision confidence.
    static func publicationConfidence(
        from decisions: [GenerationEngine3SecondaryPublicationDecision]
    ) throws -> GenerationEngine3PublicationConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication cannot derive publication Confidence from an empty decision set."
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

    /// Intermediate Secondary state — never domain `publicationReady`.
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

    // MARK: - Relationship evaluation

    private struct RelationshipOutcome {
        let token: String
        let confidence: GenerationEngine3PublicationConfidence
    }

    private static func evaluateRelationship(
        _ kind: GenerationEngine3SecondaryPublicationKind,
        primary: GenerationEngine3PrimaryPublication,
        strategy: GenerationEngine3PublicationStrategy,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation
    ) -> RelationshipOutcome {
        let planningMapped = publicationConfidence(from: annotationAndLabelPlanning.planningConfidence)
        let strategyConfidence = strategy.strategyDecisions
            .map(\.confidence)
            .min(by: confidenceIsWeaker) ?? planningMapped
        let grounded = weaker(weaker(planningMapped, strategyConfidence), primary.publicationConfidence)

        let orderedPlanning = annotationAndLabelPlanning.orderedDecisions
        let hasLabelEvidence = orderedPlanning.contains {
            $0.category == .labelAssociation
                || $0.category == .labelPlacement
                || $0.labelAssociation != nil
                || $0.labelPlacement != nil
        }

        let satisfied: Bool
        switch kind {
        case .secondaryCrossRepresentationConsistency:
            satisfied = !artworkRepresentation.isEmpty
                && !regionModel.isEmpty
                && !refinedGeometry.isEmpty
                && !paintabilityEvaluation.isEmpty
                && !qualityValidation.isEmpty
                && !annotationAndLabelPlanning.isEmpty
                && regionModel.preservesArtworkRepresentationLineage(
                    of: artworkRepresentation.context.authoringPassIdentity
                )
                && refinedGeometry.preservesRegionModelLineage(
                    of: regionModel.context.constructionPassIdentity
                )
                && paintabilityEvaluation.preservesRefinedGeometryLineage(
                    of: refinedGeometry.context.refinementPassIdentity
                )
                && qualityValidation.preservesPaintabilityEvaluationLineage(
                    of: paintabilityEvaluation.context.evaluationPassIdentity
                )
                && !primary.isEmpty

        case .secondaryProjectionCompatibility:
            satisfied = primary.primaryDecisions.contains {
                $0.kind == .primaryPublicationProjectionReadiness && $0.descriptor.contains("satisfied")
            }
                && primary.primaryDecisions.contains {
                    $0.kind == .primaryPublicationEligibility && $0.descriptor.contains("satisfied")
                }
                && annotationAndLabelPlanning.planningState == .planningReady
                && !strategy.isEmpty

        case .secondaryPackageConsistency:
            satisfied = primary.primaryDecisions.contains {
                $0.kind == .primaryPublicationComponentIntegrity && $0.descriptor.contains("satisfied")
            }
                && primary.primaryDecisions.contains {
                    $0.kind == .primaryPublicationCompleteness && $0.descriptor.contains("satisfied")
                }
                && !qualityValidation.isEmpty
                && !paintabilityEvaluation.isEmpty
                && !refinedGeometry.isEmpty
                && !regionModel.isEmpty
                && !artworkRepresentation.isEmpty

        case .secondaryAnnotationPublicationRelationship:
            satisfied = annotationAndLabelPlanning.planningState == .planningReady
                && hasLabelEvidence
                && primary.primaryDecisions.contains {
                    $0.kind == .primaryPublicationCompleteness && $0.descriptor.contains("satisfied")
                }
                && orderedPlanning.allSatisfy { $0.sourceQualityValidationDecisionIdentifier != nil }

        case .secondaryPublicationDependencyConsistency:
            satisfied = primary.primaryDecisions.contains {
                $0.kind == .primaryPublicationEligibility && $0.descriptor.contains("satisfied")
            }
                && primary.primaryDecisions.contains {
                    $0.kind == .primaryPublicationComponentIntegrity && $0.descriptor.contains("satisfied")
                }
                && primary.planningPassIdentity == annotationAndLabelPlanning.context.planningPassIdentity
                && strategy.planningPassIdentity == primary.planningPassIdentity

        default:
            satisfied = true
        }

        if satisfied {
            return RelationshipOutcome(token: "satisfied", confidence: grounded)
        }
        return RelationshipOutcome(token: "unsatisfied", confidence: weaker(grounded, .weak))
    }

    // MARK: - Pair proposals

    private func appendPairProposals(
        kind: GenerationEngine3SecondaryPublicationKind,
        primary: GenerationEngine3PrimaryPublication,
        strategy: GenerationEngine3PublicationStrategy,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        anchorStrategy: GenerationEngine3PublicationStrategyDecision,
        anchorPlanning: GenerationEngine3AnnotationAndLabelPlanningDecision,
        into proposals: inout [GenerationEngine3SecondaryPublicationDecisionProposal],
        seenRelationshipKeys: inout Set<String>
    ) throws {
        let pairSourceKinds: [GenerationEngine3PrimaryPublicationKind]
        switch kind {
        case .secondaryCrossComponentConsistency:
            pairSourceKinds = [
                .primaryPublicationEligibility,
                .primaryPublicationCompleteness,
                .primaryPublicationComponentIntegrity,
            ]
        case .secondaryPublicationLayoutRelationship:
            pairSourceKinds = [
                .primaryPublicationStructure,
                .primaryPublicationCompleteness,
                .primaryPublicationProjectionReadiness,
            ]
        default:
            pairSourceKinds = []
        }

        let pairSources = primary.primaryDecisions
            .filter { pairSourceKinds.contains($0.kind) }
            .sorted { $0.identifier < $1.identifier }

        guard let fallbackAnchor = primaryLineageAnchor(
            for: anchorStrategy,
            preferredPrimaryKind: GenerationEngine3SecondaryPublicationDecision.preferredPrimaryKind(for: kind),
            primary: primary
        )
        else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication requires a Primary Publication Decision anchor for kind \(kind.rawValue)."
            )
        }

        let pairs = Self.canonicalPairs(from: pairSources)
        if pairs.isEmpty {
            let planningDecision = planningDecision(for: fallbackAnchor, in: annotationAndLabelPlanning)
                ?? anchorPlanning
            let token = pairSources.isEmpty ? "missingPairSource" : "singletonNoPair"
            let relationshipKey = "\(kind.rawValue)|\(token)"
            guard seenRelationshipKeys.insert(relationshipKey).inserted else {
                throw GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Secondary Publication detected duplicate relationship \(relationshipKey)."
                )
            }
            let confidence = Self.weaker(
                Self.weaker(anchorStrategy.confidence, fallbackAnchor.confidence),
                Self.publicationConfidence(from: annotationAndLabelPlanning.planningConfidence)
            )
            proposals.append(
                proposal(
                    kind: kind,
                    token: token,
                    strategyDecision: anchorStrategy,
                    planningDecision: planningDecision,
                    primaryDecision: fallbackAnchor,
                    confidence: confidence
                )
            )
            return
        }

        for (lhs, rhs) in pairs {
            let pairToken = Self.pairToken(kind: kind, lhs: lhs, rhs: rhs)
            let relationshipKey = "\(kind.rawValue)|\(pairToken)"
            guard seenRelationshipKeys.insert(relationshipKey).inserted else {
                throw GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Secondary Publication detected duplicate relationship \(relationshipKey)."
                )
            }

            let planningDecision = planningDecision(for: lhs, in: annotationAndLabelPlanning)
                ?? anchorPlanning
            let pairConfidence = Self.weaker(
                Self.weaker(anchorStrategy.confidence, Self.weaker(lhs.confidence, rhs.confidence)),
                Self.publicationConfidence(from: annotationAndLabelPlanning.planningConfidence)
            )
            proposals.append(
                proposal(
                    kind: kind,
                    token: pairToken,
                    strategyDecision: anchorStrategy,
                    planningDecision: planningDecision,
                    primaryDecision: lhs,
                    confidence: pairConfidence
                )
            )
        }

        // Silence unused authorities for pair path — relationship evidence still checked at eligibility.
        _ = strategy
        _ = qualityValidation
        _ = paintabilityEvaluation
        _ = refinedGeometry
        _ = regionModel
        _ = artworkRepresentation
    }

    // MARK: - Private

    private func unauthorizedStrategyAuthorization(
        in strategy: GenerationEngine3PublicationStrategy
    ) -> GenerationEngine3ContractError? {
        let strategyKinds = Set(strategy.kinds)
        for kind in kinds {
            switch kind {
            case .secondaryPublicationOrdering:
                if !strategyKinds.contains(.publicationSequencing)
                    && !strategyKinds.contains(.publicationOrder)
                {
                    return GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Secondary Publication kind secondaryPublicationOrdering is not Strategy-authorized (missing sequencing/order)."
                    )
                }
            case .secondaryPublicationPriority:
                if !strategyKinds.contains(.publicationPriority) {
                    return GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Secondary Publication kind secondaryPublicationPriority is not Strategy-authorized (missing priority)."
                    )
                }
            case .secondaryPublicationReadiness:
                if !strategyKinds.contains(.publicationReadiness) {
                    return GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Secondary Publication kind secondaryPublicationReadiness is not Strategy-authorized (missing readiness)."
                    )
                }
            case .secondaryPublicationConfidence:
                if !strategyKinds.contains(.publicationConfidence) {
                    return GenerationEngine3ContractError(
                        domain: .publication,
                        kind: .contractUnmet,
                        detail: "Secondary Publication kind secondaryPublicationConfidence is not Strategy-authorized (missing confidence)."
                    )
                }
            default:
                continue
            }
        }
        return nil
    }

    private func primaryLineageAnchor(
        for strategyDecision: GenerationEngine3PublicationStrategyDecision,
        preferredPrimaryKind: GenerationEngine3PrimaryPublicationKind?,
        primary: GenerationEngine3PrimaryPublication
    ) -> GenerationEngine3PrimaryPublicationDecision? {
        if let matched = primary.primaryDecisions.first(where: {
            $0.sourceStrategyDecisionIdentifier == strategyDecision.identifier
        }) {
            return matched
        }
        if let preferredPrimaryKind,
           let preferred = primary.primaryDecisions.first(where: { $0.kind == preferredPrimaryKind })
        {
            return preferred
        }
        if let readiness = primary.primaryDecisions.first(where: { $0.kind == .primaryPublicationReadiness }) {
            return readiness
        }
        return primary.primaryDecisions.first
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

    private func planningDecision(
        for primaryDecision: GenerationEngine3PrimaryPublicationDecision,
        in annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning
    ) -> GenerationEngine3AnnotationAndLabelPlanningDecision? {
        guard let planningID = primaryDecision.sourceAnnotationAndLabelPlanningDecisionIdentifier else {
            return nil
        }
        return annotationAndLabelPlanning.orderedDecisions.first { $0.identifier == planningID }
    }

    private func proposal(
        kind: GenerationEngine3SecondaryPublicationKind,
        token: String,
        strategyDecision: GenerationEngine3PublicationStrategyDecision,
        planningDecision: GenerationEngine3AnnotationAndLabelPlanningDecision,
        primaryDecision: GenerationEngine3PrimaryPublicationDecision,
        confidence: GenerationEngine3PublicationConfidence? = nil
    ) -> GenerationEngine3SecondaryPublicationDecisionProposal {
        let category = GenerationEngine3SecondaryPublicationDecision.category(for: kind)
        let planningMapped = Self.publicationConfidence(from: planningDecision.confidence)
        let resolved = confidence
            ?? Self.weaker(
                Self.weaker(strategyDecision.confidence, primaryDecision.confidence),
                planningMapped
            )

        return GenerationEngine3SecondaryPublicationDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3PublicationDecisionIdentifier(
                "secondaryPublication.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: resolved,
            descriptor: "secondaryPublication.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourceAnnotationAndLabelPlanningDecisionIdentifier: planningDecision.identifier,
            sourceQualityValidationDecisionIdentifier: planningDecision.sourceQualityValidationDecisionIdentifier
                ?? primaryDecision.sourceQualityValidationDecisionIdentifier
                ?? strategyDecision.sourceQualityValidationDecisionIdentifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier,
            sourcePrimaryDecisionIdentifier: primaryDecision.identifier
        )
    }

    private static func canonicalPairs(
        from decisions: [GenerationEngine3PrimaryPublicationDecision]
    ) -> [(GenerationEngine3PrimaryPublicationDecision, GenerationEngine3PrimaryPublicationDecision)] {
        let sorted = decisions.sorted { $0.identifier < $1.identifier }
        var pairs: [(GenerationEngine3PrimaryPublicationDecision, GenerationEngine3PrimaryPublicationDecision)] = []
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
        kind: GenerationEngine3SecondaryPublicationKind,
        lhs: GenerationEngine3PrimaryPublicationDecision,
        rhs: GenerationEngine3PrimaryPublicationDecision
    ) -> String {
        let leftKey = lhs.kind.rawValue
        let rightKey = rhs.kind.rawValue
        let ordered = leftKey < rightKey ? (leftKey, rightKey) : (rightKey, leftKey)
        let leftSatisfied = lhs.descriptor.contains("satisfied")
        let rightSatisfied = rhs.descriptor.contains("satisfied")
        let status: String
        switch kind {
        case .secondaryCrossComponentConsistency:
            status = (leftSatisfied && rightSatisfied) ? "componentConsistent" : "componentInconsistent"
        case .secondaryPublicationLayoutRelationship:
            status = (leftSatisfied && rightSatisfied) ? "layoutAligned" : "layoutMisaligned"
        default:
            status = "related"
        }
        return "pair.\(ordered.0).\(ordered.1).\(status)"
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
