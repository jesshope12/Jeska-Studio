//
//  GenerationEngine3PublicationStrategyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Publication Strategy policy.
//
//  Declares how admitted Annotation & Label Planning and completed-generation
//  authorities become Publication Strategy Decisions. Does not perform
//  primary/secondary publication, assemble Publication, export, render, or
//  publish publicationReady.
//

import Foundation

/// Deterministic proposal for one Publication Strategy Decision before recording.
///
/// Proposal material only — not primary publication and not Publication Assembly.
nonisolated struct GenerationEngine3PublicationStrategyDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3PublicationStrategyKind
    let identifier: GenerationEngine3PublicationDecisionIdentifier
    let category: GenerationEngine3PublicationDecisionCategory
    let confidence: GenerationEngine3PublicationConfidence
    let descriptor: String
    let sourceAnnotationAndLabelPlanningDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    let sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier?

    init(
        kind: GenerationEngine3PublicationStrategyKind,
        identifier: GenerationEngine3PublicationDecisionIdentifier,
        category: GenerationEngine3PublicationDecisionCategory,
        confidence: GenerationEngine3PublicationConfidence,
        descriptor: String,
        sourceAnnotationAndLabelPlanningDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier,
        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier? = nil
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceAnnotationAndLabelPlanningDecisionIdentifier = sourceAnnotationAndLabelPlanningDecisionIdentifier
        self.sourceQualityValidationDecisionIdentifier = sourceQualityValidationDecisionIdentifier
    }
}

/// Deterministic Publication Strategy posture.
///
/// Same Annotation & Label Planning, Quality Validation, Paintability Evaluation,
/// Refined Geometry, Region Model, Artwork Representation, run binding,
/// configuration, and policy produce the same publication strategy decision
/// proposals. Reads only E3.52-admitted authorities — not Intent, Plan, Visual
/// Evidence, Export bytes, or commercial artefacts.
nonisolated struct GenerationEngine3PublicationStrategyPolicy: Sendable, Hashable, Codable {
    /// Publication Strategy kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3PublicationStrategyKind]

    /// When true, at least one Publication Strategy Decision must be proposed.
    let requiresNonEmptyPublicationDecisions: Bool

    /// When true, Annotation & Label Planning must contain at least one planning Decision.
    let requiresNonEmptyAnnotationAndLabelPlanning: Bool

    /// When true, Quality Validation must contain at least one Quality Validation Decision.
    let requiresNonEmptyQualityValidation: Bool

    /// When true, Paintability Evaluation must contain at least one Paintability Evaluation Decision.
    let requiresNonEmptyPaintabilityEvaluation: Bool

    /// When true, Refined Geometry must contain at least one Geometry Refinement Decision.
    let requiresNonEmptyRefinedGeometry: Bool

    /// When true, Region Model must contain at least one Region Construction Decision.
    let requiresNonEmptyRegionModel: Bool

    /// When true, Artwork Representation must contain at least one Authoring Decision.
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

    /// Default policy producing the full Publication Strategy kind catalogue.
    static let `default` = GenerationEngine3PublicationStrategyPolicy(
        kinds: GenerationEngine3PublicationStrategyKind.allCases,
        requiresNonEmptyPublicationDecisions: true,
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
        kinds: [GenerationEngine3PublicationStrategyKind],
        requiresNonEmptyPublicationDecisions: Bool = true,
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
        self.requiresNonEmptyPublicationDecisions = requiresNonEmptyPublicationDecisions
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

    /// Evaluates whether Publication Strategy may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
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
                detail: "Publication Strategy policy declares no publication strategy kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication Strategy policy declares duplicate publication strategy kinds."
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
                    detail: "Publication Strategy requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let planningContext = annotationAndLabelPlanning.context
        let validationContext = qualityValidation.context
        let evaluationContext = paintabilityEvaluation.context
        let geometryContext = refinedGeometry.context
        let regionContext = regionModel.context
        let representationContext = artworkRepresentation.context

        // Run / artwork / configuration agreement across all admitted authorities.
        for (label, runIdentity, configurationIdentity, artworkIdentity) in [
            ("Annotation & Label Planning", planningContext.runIdentity, planningContext.configurationIdentity, planningContext.artworkIdentity),
            ("Quality Validation", validationContext.runIdentity, validationContext.configurationIdentity, validationContext.artworkIdentity),
            ("Paintability Evaluation", evaluationContext.runIdentity, evaluationContext.configurationIdentity, evaluationContext.artworkIdentity),
            ("Refined Geometry", geometryContext.runIdentity, geometryContext.configurationIdentity, geometryContext.artworkIdentity),
            ("Region Model", regionContext.runIdentity, regionContext.configurationIdentity, regionContext.artworkIdentity),
            ("Artwork Representation", representationContext.runIdentity, representationContext.configurationIdentity, representationContext.artworkIdentity),
            ("Publication Decision context", publicationContext.runIdentity, publicationContext.configurationIdentity, publicationContext.artworkIdentity),
        ] as [(String, GenerationEngine3RunIdentity, GenerationEngine3ConfigurationIdentity, GenerationEngine3ArtworkIdentity)] {
            guard runIdentity == run.runIdentity else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .ownershipViolation,
                    detail: "Publication Strategy \(label) run identity does not match Generation Run identity."
                )
            }
            guard configurationIdentity == run.configuration.identity else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .ownershipViolation,
                    detail: "Publication Strategy \(label) configuration identity does not match Generation Run configuration."
                )
            }
            guard artworkIdentity == run.provenance.artworkIdentity else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .ownershipViolation,
                    detail: "Publication Strategy \(label) artwork identity does not match Generation Run provenance."
                )
            }
        }

        // Additive lineage agreement across the completed-generation chain through planning.
        guard publicationContext.preservesArtworkRepresentationLineage(
            of: representationContext.authoringPassIdentity
        ),
            planningContext.preservesArtworkRepresentationLineage(
                of: representationContext.authoringPassIdentity
            ),
            validationContext.preservesArtworkRepresentationLineage(
                of: representationContext.authoringPassIdentity
            ),
            regionContext.preservesArtworkRepresentationLineage(
                of: representationContext.authoringPassIdentity
            )
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Publication Strategy does not preserve Artwork Authoring pass lineage."
            )
        }

        guard publicationContext.preservesRegionModelLineage(
            of: regionContext.constructionPassIdentity
        ),
            planningContext.preservesRegionModelLineage(
                of: regionContext.constructionPassIdentity
            ),
            validationContext.preservesRegionModelLineage(
                of: regionContext.constructionPassIdentity
            ),
            geometryContext.preservesRegionModelLineage(
                of: regionContext.constructionPassIdentity
            ),
            evaluationContext.preservesRegionModelLineage(
                of: regionContext.constructionPassIdentity
            )
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Publication Strategy does not preserve Region Model pass lineage."
            )
        }

        guard publicationContext.preservesRefinedGeometryLineage(
            of: geometryContext.refinementPassIdentity
        ),
            planningContext.preservesRefinedGeometryLineage(
                of: geometryContext.refinementPassIdentity
            ),
            validationContext.preservesRefinedGeometryLineage(
                of: geometryContext.refinementPassIdentity
            ),
            evaluationContext.preservesRefinedGeometryLineage(
                of: geometryContext.refinementPassIdentity
            )
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Publication Strategy does not preserve Refined Geometry pass lineage."
            )
        }

        guard publicationContext.preservesPaintabilityEvaluationLineage(
            of: evaluationContext.evaluationPassIdentity
        ),
            planningContext.preservesPaintabilityEvaluationLineage(
                of: evaluationContext.evaluationPassIdentity
            ),
            validationContext.preservesPaintabilityEvaluationLineage(
                of: evaluationContext.evaluationPassIdentity
            )
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Publication Strategy does not preserve Paintability Evaluation pass lineage."
            )
        }

        guard publicationContext.preservesQualityValidationLineage(
            of: validationContext.validationPassIdentity
        ),
            planningContext.preservesQualityValidationLineage(
                of: validationContext.validationPassIdentity
            )
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Publication Strategy does not preserve Quality Validation pass lineage."
            )
        }

        guard publicationContext.preservesAnnotationAndLabelPlanningLineage(
            of: planningContext.planningPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Publication Strategy does not preserve Annotation & Label Planning pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .missingRequiredFacet,
                    detail: "Publication Strategy requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            let sources = [
                planningContext.sourceIdentity,
                validationContext.sourceIdentity,
                evaluationContext.sourceIdentity,
                geometryContext.sourceIdentity,
                regionContext.sourceIdentity,
                representationContext.sourceIdentity,
                publicationContext.sourceIdentity,
            ]
            guard sources.allSatisfy({ $0 == runSource && $0 == modelSource }) else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .ownershipViolation,
                    detail: "Publication Strategy Source Identity does not match run, Canonical Artwork Model, or admitted authorities."
                )
            }
        }

        if requiresNonEmptyAnnotationAndLabelPlanning, annotationAndLabelPlanning.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Publication Strategy requires non-empty Annotation & Label Planning."
            )
        }

        if requiresNonEmptyQualityValidation, qualityValidation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Publication Strategy requires non-empty Quality Validation."
            )
        }

        if requiresNonEmptyPaintabilityEvaluation, paintabilityEvaluation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Publication Strategy requires non-empty Paintability Evaluation."
            )
        }

        if requiresNonEmptyRefinedGeometry, refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Publication Strategy requires non-empty Refined Geometry."
            )
        }

        if requiresNonEmptyRegionModel, regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Publication Strategy requires non-empty Region Model."
            )
        }

        if requiresNonEmptyArtworkRepresentation, artworkRepresentation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Publication Strategy requires non-empty Artwork Representation."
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
                    detail: "Publication Strategy requires sufficient Annotation & Label Planning Confidence; found \(annotationAndLabelPlanning.planningConfidence.rawValue)."
                )
            }
        }

        if requiresPlanningReadyAnnotationAndLabelPlanning {
            guard annotationAndLabelPlanning.planningState == .planningReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication Strategy requires planning-ready Annotation & Label Planning; found \(annotationAndLabelPlanning.planningState.rawValue)."
                )
            }
        }

        if requiresValidationReadyQualityValidation {
            guard qualityValidation.validationState == .validationReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication Strategy requires validation-ready Quality Validation; found \(qualityValidation.validationState.rawValue)."
                )
            }
        }

        if requiresValidationReadyPaintabilityEvaluation {
            guard paintabilityEvaluation.evaluationState == .validationReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication Strategy requires validation-ready Paintability Evaluation; found \(paintabilityEvaluation.evaluationState.rawValue)."
                )
            }
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication Strategy requires evaluation-ready Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }
        }

        if requiresRefinementReadyRegionModel {
            guard regionModel.constructionState == .refinementReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication Strategy requires refinement-ready Region Model; found \(regionModel.constructionState.rawValue)."
                )
            }
        }

        if requiresConstructionReadyArtworkRepresentation {
            guard artworkRepresentation.authoringState == .constructionReady else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication Strategy requires construction-ready Artwork Representation; found \(artworkRepresentation.authoringState.rawValue)."
                )
            }
        }

        return nil
    }

    /// Produces deterministic local Publication proposals from compact planning authority.
    ///
    /// Emits at most one proposal per enabled kind and consumes only the explicit
    /// finding-first anchor rather than upstream orchestration decisions.
    func proposals(
        from compactAuthority: GenerationEngine3AnnotationAndLabelPlanningBoundaryCompactAuthority
    ) throws -> [GenerationEngine3PublicationStrategyDecisionProposal] {
        var proposals: [GenerationEngine3PublicationStrategyDecisionProposal] = []
        let strategy = compactAuthority.strategy
        let anchor = strategy.lineageAnchor

        guard case let .labelPlanning(pass, sourceIdentifier) = anchor.identityKey,
              pass == strategy.sourcePassIdentity,
              compactAuthority.integrityDecisionIdentifierSet.contains(sourceIdentifier)
        else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication Strategy compact authority has an invalid Annotation & Label Planning finding-first anchor."
            )
        }
        let sourceQualityValidationIdentifier: GenerationEngine3QualityValidationDecisionIdentifier?
        if case let .qualityValidation(identifier)? = anchor.upstreamSourceDecisionIdentifier {
            sourceQualityValidationIdentifier = identifier
        } else {
            sourceQualityValidationIdentifier = nil
        }

        for kind in kinds {
            let token: String
            switch kind {
            case .publicationSequencing:
                token = "annotationAndLabelPlanning.findingFirst"
            case .publicationPriority:
                token = "annotationAndLabelPlanning.authority"
            case .publicationOrder:
                token = "annotationAndLabelPlanning.findingFirst"
            case .publicationReadiness:
                token = Self.readinessToken(
                    for: strategy.confidence,
                    planningState: strategy.state
                )
            case .publicationConfidence:
                token = strategy.confidence.rawValue
            }
            proposals.append(
                proposal(
                    kind: kind,
                    token: token,
                    anchor: anchor,
                    sourceIdentifier: sourceIdentifier,
                    sourceQualityValidationIdentifier:
                        sourceQualityValidationIdentifier,
                    confidence: Self.publicationConfidence(from: strategy.confidence)
                )
            )
        }

        if requiresNonEmptyPublicationDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication Strategy requires at least one Annotation & Label Planning–supported Publication Strategy Decision."
            )
        }

        return proposals
    }

    // MARK: - Mapping

    /// Maps Annotation & Label Planning Confidence onto Publication Confidence without upgrade.
    static func publicationConfidence(
        from planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
    ) -> GenerationEngine3PublicationConfidence {
        switch planningConfidence {
        case .strong: return .strong
        case .moderate: return .moderate
        case .weak: return .weak
        case .ambiguous: return .ambiguous
        case .conflicting: return .conflicting
        }
    }

    /// Deterministic readiness token derived from Annotation & Label Planning Confidence and State.
    ///
    /// Signals expected readiness for Primary Publication.
    /// Does not advance Publication State — Assembly owns lifecycle completion.
    /// Does not claim authoritative `publicationReady`.
    static func readinessToken(
        for planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState
    ) -> String {
        switch planningState {
        case .planningReady:
            switch planningConfidence {
            case .strong, .moderate:
                return "readyForPrimaryPublication"
            case .weak:
                return "coherent"
            case .ambiguous, .conflicting:
                return "incomplete"
            }
        case .coherent:
            return "coherent"
        case .incomplete, .invalidated:
            return "incomplete"
        }
    }

    // MARK: - Private

    private func proposal(
        kind: GenerationEngine3PublicationStrategyKind,
        token: String,
        anchor: GenerationEngine3LateStageLineageAnchor,
        sourceIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier,
        sourceQualityValidationIdentifier: GenerationEngine3QualityValidationDecisionIdentifier?,
        confidence: GenerationEngine3PublicationConfidence
    ) -> GenerationEngine3PublicationStrategyDecisionProposal {
        return GenerationEngine3PublicationStrategyDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3PublicationDecisionIdentifier(
                "publicationStrategy.\(kind.rawValue).\(token).\(anchor.ordinal).\(anchor.descriptor)"
            ),
            category: GenerationEngine3PublicationStrategyDecision.category(for: kind),
            confidence: confidence,
            descriptor: "publicationStrategy.\(kind.rawValue):\(token):\(anchor.descriptor)",
            sourceAnnotationAndLabelPlanningDecisionIdentifier: sourceIdentifier,
            sourceQualityValidationDecisionIdentifier: sourceQualityValidationIdentifier
        )
    }
}
