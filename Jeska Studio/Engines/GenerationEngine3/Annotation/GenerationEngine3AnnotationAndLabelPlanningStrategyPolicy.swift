//
//  GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Annotation & Label Planning Strategy policy.
//
//  Declares how admitted Quality Validation and completed-generation authorities
//  become Annotation & Label Planning Strategy Decisions. Does not perform
//  primary/secondary planning, place labels, assemble plans, or publish planningReady.
//

import Foundation

/// Deterministic proposal for one Annotation & Label Planning Strategy Decision before recording.
///
/// Proposal material only — not primary planning and not Annotation & Label Planning Assembly.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningStrategyDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3AnnotationAndLabelPlanningStrategyKind
    let identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    let category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory
    let confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
    let descriptor: String
    let sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier

    init(
        kind: GenerationEngine3AnnotationAndLabelPlanningStrategyKind,
        identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier,
        category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        descriptor: String,
        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceQualityValidationDecisionIdentifier = sourceQualityValidationDecisionIdentifier
    }
}

/// Deterministic Annotation & Label Planning Strategy posture.
///
/// Same Quality Validation, Paintability Evaluation, Refined Geometry, Region Model,
/// Artwork Representation, run binding, configuration, and policy produce the same
/// planning strategy decision proposals. Reads only E3.45-admitted authorities —
/// not Intent, Plan, Visual Evidence, Label Plans, or publication artefacts.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy: Sendable, Hashable, Codable {
    /// Annotation & Label Planning Strategy kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3AnnotationAndLabelPlanningStrategyKind]

    /// When true, at least one Annotation & Label Planning Strategy Decision must be proposed.
    let requiresNonEmptyPlanningDecisions: Bool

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

    /// When true, Quality Validation Confidence must be strong or moderate.
    let requiresSufficientValidationConfidence: Bool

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

    /// Default policy producing the full Annotation & Label Planning Strategy kind catalogue.
    static let `default` = GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy(
        kinds: GenerationEngine3AnnotationAndLabelPlanningStrategyKind.allCases,
        requiresNonEmptyPlanningDecisions: true,
        requiresNonEmptyQualityValidation: true,
        requiresNonEmptyPaintabilityEvaluation: true,
        requiresNonEmptyRefinedGeometry: true,
        requiresNonEmptyRegionModel: true,
        requiresNonEmptyArtworkRepresentation: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresSufficientValidationConfidence: true,
        requiresValidationReadyQualityValidation: true,
        requiresValidationReadyPaintabilityEvaluation: true,
        requiresEvaluationReadyRefinedGeometry: true,
        requiresRefinementReadyRegionModel: true,
        requiresConstructionReadyArtworkRepresentation: true
    )

    init(
        kinds: [GenerationEngine3AnnotationAndLabelPlanningStrategyKind],
        requiresNonEmptyPlanningDecisions: Bool = true,
        requiresNonEmptyQualityValidation: Bool = true,
        requiresNonEmptyPaintabilityEvaluation: Bool = true,
        requiresNonEmptyRefinedGeometry: Bool = true,
        requiresNonEmptyRegionModel: Bool = true,
        requiresNonEmptyArtworkRepresentation: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresSufficientValidationConfidence: Bool = true,
        requiresValidationReadyQualityValidation: Bool = true,
        requiresValidationReadyPaintabilityEvaluation: Bool = true,
        requiresEvaluationReadyRefinedGeometry: Bool = true,
        requiresRefinementReadyRegionModel: Bool = true,
        requiresConstructionReadyArtworkRepresentation: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyPlanningDecisions = requiresNonEmptyPlanningDecisions
        self.requiresNonEmptyQualityValidation = requiresNonEmptyQualityValidation
        self.requiresNonEmptyPaintabilityEvaluation = requiresNonEmptyPaintabilityEvaluation
        self.requiresNonEmptyRefinedGeometry = requiresNonEmptyRefinedGeometry
        self.requiresNonEmptyRegionModel = requiresNonEmptyRegionModel
        self.requiresNonEmptyArtworkRepresentation = requiresNonEmptyArtworkRepresentation
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresSufficientValidationConfidence = requiresSufficientValidationConfidence
        self.requiresValidationReadyQualityValidation = requiresValidationReadyQualityValidation
        self.requiresValidationReadyPaintabilityEvaluation = requiresValidationReadyPaintabilityEvaluation
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
        self.requiresRefinementReadyRegionModel = requiresRefinementReadyRegionModel
        self.requiresConstructionReadyArtworkRepresentation = requiresConstructionReadyArtworkRepresentation
    }

    /// Evaluates whether Annotation & Label Planning Strategy may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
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
                detail: "Annotation & Label Planning Strategy policy declares no annotation and label planning strategy kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning Strategy policy declares duplicate annotation and label planning strategy kinds."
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
                    detail: "Annotation & Label Planning Strategy requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let validationContext = qualityValidation.context
        let evaluationContext = paintabilityEvaluation.context
        let geometryContext = refinedGeometry.context
        let regionContext = regionModel.context
        let representationContext = artworkRepresentation.context

        // Run / artwork / configuration agreement across all admitted authorities.
        for (label, runIdentity, configurationIdentity, artworkIdentity) in [
            ("Quality Validation", validationContext.runIdentity, validationContext.configurationIdentity, validationContext.artworkIdentity),
            ("Paintability Evaluation", evaluationContext.runIdentity, evaluationContext.configurationIdentity, evaluationContext.artworkIdentity),
            ("Refined Geometry", geometryContext.runIdentity, geometryContext.configurationIdentity, geometryContext.artworkIdentity),
            ("Region Model", regionContext.runIdentity, regionContext.configurationIdentity, regionContext.artworkIdentity),
            ("Artwork Representation", representationContext.runIdentity, representationContext.configurationIdentity, representationContext.artworkIdentity),
            ("Annotation & Label Planning Decision context", planningContext.runIdentity, planningContext.configurationIdentity, planningContext.artworkIdentity),
        ] as [(String, GenerationEngine3RunIdentity, GenerationEngine3ConfigurationIdentity, GenerationEngine3ArtworkIdentity)] {
            guard runIdentity == run.runIdentity else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .ownershipViolation,
                    detail: "Annotation & Label Planning Strategy \(label) run identity does not match Generation Run identity."
                )
            }
            guard configurationIdentity == run.configuration.identity else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .ownershipViolation,
                    detail: "Annotation & Label Planning Strategy \(label) configuration identity does not match Generation Run configuration."
                )
            }
            guard artworkIdentity == run.provenance.artworkIdentity else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .ownershipViolation,
                    detail: "Annotation & Label Planning Strategy \(label) artwork identity does not match Generation Run provenance."
                )
            }
        }

        // Additive lineage agreement across the completed-generation chain through Quality Validation.
        guard planningContext.preservesArtworkRepresentationLineage(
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
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Annotation & Label Planning Strategy does not preserve Artwork Authoring pass lineage."
            )
        }

        guard planningContext.preservesRegionModelLineage(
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
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Annotation & Label Planning Strategy does not preserve Region Model pass lineage."
            )
        }

        guard planningContext.preservesRefinedGeometryLineage(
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
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Annotation & Label Planning Strategy does not preserve Refined Geometry pass lineage."
            )
        }

        guard planningContext.preservesPaintabilityEvaluationLineage(
            of: evaluationContext.evaluationPassIdentity
        ),
            validationContext.preservesPaintabilityEvaluationLineage(
                of: evaluationContext.evaluationPassIdentity
            )
        else {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Annotation & Label Planning Strategy does not preserve Paintability Evaluation pass lineage."
            )
        }

        guard planningContext.preservesQualityValidationLineage(
            of: validationContext.validationPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Annotation & Label Planning Strategy does not preserve Quality Validation pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Annotation & Label Planning Strategy requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            let sources = [
                validationContext.sourceIdentity,
                evaluationContext.sourceIdentity,
                geometryContext.sourceIdentity,
                regionContext.sourceIdentity,
                representationContext.sourceIdentity,
                planningContext.sourceIdentity,
            ]
            guard sources.allSatisfy({ $0 == runSource && $0 == modelSource }) else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .ownershipViolation,
                    detail: "Annotation & Label Planning Strategy Source Identity does not match run, Canonical Artwork Model, or admitted authorities."
                )
            }
        }

        if requiresNonEmptyQualityValidation, qualityValidation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Annotation & Label Planning Strategy requires non-empty Quality Validation."
            )
        }

        if requiresNonEmptyPaintabilityEvaluation, paintabilityEvaluation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Annotation & Label Planning Strategy requires non-empty Paintability Evaluation."
            )
        }

        if requiresNonEmptyRefinedGeometry, refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Annotation & Label Planning Strategy requires non-empty Refined Geometry."
            )
        }

        if requiresNonEmptyRegionModel, regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Annotation & Label Planning Strategy requires non-empty Region Model."
            )
        }

        if requiresNonEmptyArtworkRepresentation, artworkRepresentation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Annotation & Label Planning Strategy requires non-empty Artwork Representation."
            )
        }

        if requiresSufficientValidationConfidence {
            switch qualityValidation.validationConfidence {
            case .strong, .moderate:
                break
            case .weak, .ambiguous, .conflicting:
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Annotation & Label Planning Strategy requires sufficient Quality Validation Confidence; found \(qualityValidation.validationConfidence.rawValue)."
                )
            }
        }

        if requiresValidationReadyQualityValidation {
            guard qualityValidation.validationState == .validationReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Annotation & Label Planning Strategy requires validation-ready Quality Validation; found \(qualityValidation.validationState.rawValue)."
                )
            }
        }

        if requiresValidationReadyPaintabilityEvaluation {
            guard paintabilityEvaluation.evaluationState == .validationReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Annotation & Label Planning Strategy requires validation-ready Paintability Evaluation; found \(paintabilityEvaluation.evaluationState.rawValue)."
                )
            }
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Annotation & Label Planning Strategy requires evaluation-ready Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }
        }

        if requiresRefinementReadyRegionModel {
            guard regionModel.constructionState == .refinementReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Annotation & Label Planning Strategy requires refinement-ready Region Model; found \(regionModel.constructionState.rawValue)."
                )
            }
        }

        if requiresConstructionReadyArtworkRepresentation {
            guard artworkRepresentation.authoringState == .constructionReady else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Annotation & Label Planning Strategy requires construction-ready Artwork Representation; found \(artworkRepresentation.authoringState.rawValue)."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Annotation & Label Planning Strategy Decision proposals from `qualityValidation`.
    ///
    /// Uses Quality Validation decisions and groups only. Does not invent Quality Validation
    /// content, plan annotations, place labels, or assemble Annotation / Label Plans.
    func proposals(
        from qualityValidation: GenerationEngine3QualityValidation
    ) throws -> [GenerationEngine3AnnotationAndLabelPlanningStrategyDecisionProposal] {
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3AnnotationAndLabelPlanningStrategyDecisionProposal] = []

        for kind in kinds {
            guard enabledKinds.contains(kind) else { continue }

            switch kind {
            case .planningSequencing:
                for unit in Self.sequencingUnits(from: qualityValidation) {
                    proposals.append(
                        proposal(
                            kind: .planningSequencing,
                            token: unit.token,
                            validationDecision: unit.anchor
                        )
                    )
                }

            case .planningPriority:
                for decision in qualityValidation.orderedDecisions {
                    proposals.append(
                        proposal(
                            kind: .planningPriority,
                            token: decision.category.rawValue,
                            validationDecision: decision
                        )
                    )
                }

            case .planningOrder:
                for unit in Self.sequencingUnits(from: qualityValidation) {
                    proposals.append(
                        proposal(
                            kind: .planningOrder,
                            token: unit.token,
                            validationDecision: unit.anchor
                        )
                    )
                }

            case .annotationPlanningReadiness:
                guard let anchor = qualityValidation.orderedDecisions.first else { break }
                proposals.append(
                    proposal(
                        kind: .annotationPlanningReadiness,
                        token: Self.readinessToken(
                            for: qualityValidation.validationConfidence,
                            validationState: qualityValidation.validationState
                        ),
                        validationDecision: anchor,
                        confidence: Self.planningConfidence(from: qualityValidation.validationConfidence)
                    )
                )

            case .planningConfidence:
                guard let anchor = qualityValidation.orderedDecisions.first else { break }
                proposals.append(
                    proposal(
                        kind: .planningConfidence,
                        token: qualityValidation.validationConfidence.rawValue,
                        validationDecision: anchor,
                        confidence: Self.planningConfidence(from: qualityValidation.validationConfidence)
                    )
                )
            }
        }

        if requiresNonEmptyPlanningDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning Strategy requires at least one Quality Validation–supported Annotation & Label Planning Strategy Decision."
            )
        }

        return proposals
    }

    // MARK: - Mapping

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

    /// Deterministic readiness token derived from Quality Validation Confidence and State.
    ///
    /// Signals expected readiness for Primary Annotation & Label Planning.
    /// Does not advance Annotation & Label Planning State — Assembly owns lifecycle completion.
    /// Does not claim Publication Readiness.
    static func readinessToken(
        for validationConfidence: GenerationEngine3QualityValidationConfidence,
        validationState: GenerationEngine3QualityValidationState
    ) -> String {
        switch validationState {
        case .validationReady:
            switch validationConfidence {
            case .strong, .moderate:
                return "readyForPlanning"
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

    private struct SequencingUnit {
        let token: String
        let anchor: GenerationEngine3QualityValidationDecision
    }

    /// Deterministic sequencing / order units from Quality Validation groups, or
    /// ordered decisions when groups are absent (flat Quality Validation).
    private static func sequencingUnits(
        from qualityValidation: GenerationEngine3QualityValidation
    ) -> [SequencingUnit] {
        if !qualityValidation.groups.isEmpty {
            return qualityValidation.groups.compactMap { group in
                guard let anchor = group.decisions.first else { return nil }
                return SequencingUnit(token: group.kind.rawValue, anchor: anchor)
            }
        }

        return qualityValidation.orderedDecisions.map { decision in
            SequencingUnit(token: decision.category.rawValue, anchor: decision)
        }
    }

    private func proposal(
        kind: GenerationEngine3AnnotationAndLabelPlanningStrategyKind,
        token: String,
        validationDecision: GenerationEngine3QualityValidationDecision,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence? = nil
    ) -> GenerationEngine3AnnotationAndLabelPlanningStrategyDecisionProposal {
        let resolvedConfidence = confidence
            ?? Self.planningConfidence(from: validationDecision.confidence)

        return GenerationEngine3AnnotationAndLabelPlanningStrategyDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                "annotationAndLabelPlanningStrategy.\(kind.rawValue).\(token).\(validationDecision.ordinal).\(validationDecision.descriptor)"
            ),
            category: GenerationEngine3AnnotationAndLabelPlanningStrategyDecision.category(for: kind),
            confidence: resolvedConfidence,
            descriptor: "annotationAndLabelPlanningStrategy.\(kind.rawValue):\(token):\(validationDecision.descriptor)",
            sourceQualityValidationDecisionIdentifier: validationDecision.identifier
        )
    }
}
