//
//  GenerationEngine3QualityValidationStrategyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Quality Validation Strategy policy.
//
//  Declares how admitted completed-generation authorities become Quality Validation
//  Strategy Decisions. Does not perform primary/secondary validation, assemble
//  Quality Validation, plan annotation, or decide publication readiness.
//

import Foundation

/// Deterministic proposal for one Quality Validation Strategy Decision before recording.
///
/// Proposal material only — not primary quality validation and not Quality Validation Assembly.
nonisolated struct GenerationEngine3QualityValidationStrategyDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3QualityValidationStrategyKind
    let identifier: GenerationEngine3QualityValidationDecisionIdentifier
    let category: GenerationEngine3QualityValidationDecisionCategory
    let confidence: GenerationEngine3QualityValidationConfidence
    let descriptor: String
    let sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier

    init(
        kind: GenerationEngine3QualityValidationStrategyKind,
        identifier: GenerationEngine3QualityValidationDecisionIdentifier,
        category: GenerationEngine3QualityValidationDecisionCategory,
        confidence: GenerationEngine3QualityValidationConfidence,
        descriptor: String,
        sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourcePaintabilityEvaluationDecisionIdentifier = sourcePaintabilityEvaluationDecisionIdentifier
    }
}

/// Deterministic Quality Validation Strategy posture for Quality Validation.
///
/// Same Paintability Evaluation, Refined Geometry, Region Model, Artwork Representation,
/// run binding, configuration, and policy produce the same quality validation strategy
/// decision proposals. Reads only E3.38-admitted authorities — not Intent, Plan,
/// Visual Evidence, Label Plans, or publication artefacts.
nonisolated struct GenerationEngine3QualityValidationStrategyPolicy: Sendable, Hashable, Codable {
    /// Quality Validation Strategy kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3QualityValidationStrategyKind]

    /// When true, at least one Quality Validation Strategy Decision must be proposed.
    let requiresNonEmptyValidationDecisions: Bool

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

    /// When true, Paintability Evaluation Confidence must be strong or moderate.
    let requiresSufficientEvaluationConfidence: Bool

    /// When true, Paintability Evaluation State must be `.validationReady`.
    let requiresValidationReadyPaintabilityEvaluation: Bool

    /// When true, Refined Geometry State must be `.evaluationReady`.
    let requiresEvaluationReadyRefinedGeometry: Bool

    /// When true, Region Model State must be `.refinementReady`.
    let requiresRefinementReadyRegionModel: Bool

    /// When true, Artwork Representation State must be `.constructionReady`.
    let requiresConstructionReadyArtworkRepresentation: Bool

    /// Default policy producing the full Quality Validation Strategy kind catalogue.
    static let `default` = GenerationEngine3QualityValidationStrategyPolicy(
        kinds: GenerationEngine3QualityValidationStrategyKind.allCases,
        requiresNonEmptyValidationDecisions: true,
        requiresNonEmptyPaintabilityEvaluation: true,
        requiresNonEmptyRefinedGeometry: true,
        requiresNonEmptyRegionModel: true,
        requiresNonEmptyArtworkRepresentation: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresSufficientEvaluationConfidence: true,
        requiresValidationReadyPaintabilityEvaluation: true,
        requiresEvaluationReadyRefinedGeometry: true,
        requiresRefinementReadyRegionModel: true,
        requiresConstructionReadyArtworkRepresentation: true
    )

    init(
        kinds: [GenerationEngine3QualityValidationStrategyKind],
        requiresNonEmptyValidationDecisions: Bool = true,
        requiresNonEmptyPaintabilityEvaluation: Bool = true,
        requiresNonEmptyRefinedGeometry: Bool = true,
        requiresNonEmptyRegionModel: Bool = true,
        requiresNonEmptyArtworkRepresentation: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresSufficientEvaluationConfidence: Bool = true,
        requiresValidationReadyPaintabilityEvaluation: Bool = true,
        requiresEvaluationReadyRefinedGeometry: Bool = true,
        requiresRefinementReadyRegionModel: Bool = true,
        requiresConstructionReadyArtworkRepresentation: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyValidationDecisions = requiresNonEmptyValidationDecisions
        self.requiresNonEmptyPaintabilityEvaluation = requiresNonEmptyPaintabilityEvaluation
        self.requiresNonEmptyRefinedGeometry = requiresNonEmptyRefinedGeometry
        self.requiresNonEmptyRegionModel = requiresNonEmptyRegionModel
        self.requiresNonEmptyArtworkRepresentation = requiresNonEmptyArtworkRepresentation
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresSufficientEvaluationConfidence = requiresSufficientEvaluationConfidence
        self.requiresValidationReadyPaintabilityEvaluation = requiresValidationReadyPaintabilityEvaluation
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
        self.requiresRefinementReadyRegionModel = requiresRefinementReadyRegionModel
        self.requiresConstructionReadyArtworkRepresentation = requiresConstructionReadyArtworkRepresentation
    }

    /// Evaluates whether Quality Validation Strategy may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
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
                detail: "Quality Validation Strategy policy declares no quality validation strategy kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation Strategy policy declares duplicate quality validation strategy kinds."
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
                    detail: "Quality Validation Strategy requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let evaluationContext = paintabilityEvaluation.context
        let geometryContext = refinedGeometry.context
        let regionContext = regionModel.context
        let representationContext = artworkRepresentation.context

        // Run / artwork / configuration agreement across all admitted authorities.
        for (label, runIdentity, configurationIdentity, artworkIdentity) in [
            ("Paintability Evaluation", evaluationContext.runIdentity, evaluationContext.configurationIdentity, evaluationContext.artworkIdentity),
            ("Refined Geometry", geometryContext.runIdentity, geometryContext.configurationIdentity, geometryContext.artworkIdentity),
            ("Region Model", regionContext.runIdentity, regionContext.configurationIdentity, regionContext.artworkIdentity),
            ("Artwork Representation", representationContext.runIdentity, representationContext.configurationIdentity, representationContext.artworkIdentity),
            ("Quality Validation Decision context", validationContext.runIdentity, validationContext.configurationIdentity, validationContext.artworkIdentity),
        ] as [(String, GenerationEngine3RunIdentity, GenerationEngine3ConfigurationIdentity, GenerationEngine3ArtworkIdentity)] {
            guard runIdentity == run.runIdentity else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .ownershipViolation,
                    detail: "Quality Validation Strategy \(label) run identity does not match Generation Run identity."
                )
            }
            guard configurationIdentity == run.configuration.identity else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .ownershipViolation,
                    detail: "Quality Validation Strategy \(label) configuration identity does not match Generation Run configuration."
                )
            }
            guard artworkIdentity == run.provenance.artworkIdentity else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .ownershipViolation,
                    detail: "Quality Validation Strategy \(label) artwork identity does not match Generation Run provenance."
                )
            }
        }

        // Additive lineage agreement across the completed-generation chain.
        guard validationContext.preservesArtworkRepresentationLineage(
            of: representationContext.authoringPassIdentity
        ),
            regionContext.preservesArtworkRepresentationLineage(
                of: representationContext.authoringPassIdentity
            )
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation Strategy does not preserve Artwork Authoring pass lineage."
            )
        }

        guard validationContext.preservesRegionModelLineage(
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
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation Strategy does not preserve Region Model pass lineage."
            )
        }

        guard validationContext.preservesRefinedGeometryLineage(
            of: geometryContext.refinementPassIdentity
        ),
            evaluationContext.preservesRefinedGeometryLineage(
                of: geometryContext.refinementPassIdentity
            )
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation Strategy does not preserve Refined Geometry pass lineage."
            )
        }

        guard validationContext.preservesPaintabilityEvaluationLineage(
            of: evaluationContext.evaluationPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation Strategy does not preserve Paintability Evaluation pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .missingRequiredFacet,
                    detail: "Quality Validation Strategy requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            let sources = [
                evaluationContext.sourceIdentity,
                geometryContext.sourceIdentity,
                regionContext.sourceIdentity,
                representationContext.sourceIdentity,
                validationContext.sourceIdentity,
            ]
            guard sources.allSatisfy({ $0 == runSource && $0 == modelSource }) else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .ownershipViolation,
                    detail: "Quality Validation Strategy Source Identity does not match run, Canonical Artwork Model, or admitted authorities."
                )
            }
        }

        if requiresNonEmptyPaintabilityEvaluation, paintabilityEvaluation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Quality Validation Strategy requires non-empty Paintability Evaluation."
            )
        }

        if requiresNonEmptyRefinedGeometry, refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Quality Validation Strategy requires non-empty Refined Geometry."
            )
        }

        if requiresNonEmptyRegionModel, regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Quality Validation Strategy requires non-empty Region Model."
            )
        }

        if requiresNonEmptyArtworkRepresentation, artworkRepresentation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Quality Validation Strategy requires non-empty Artwork Representation."
            )
        }

        if requiresSufficientEvaluationConfidence {
            switch paintabilityEvaluation.evaluationConfidence {
            case .strong, .moderate:
                break
            case .weak, .ambiguous, .conflicting:
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation Strategy requires sufficient Paintability Evaluation Confidence; found \(paintabilityEvaluation.evaluationConfidence.rawValue)."
                )
            }
        }

        if requiresValidationReadyPaintabilityEvaluation {
            guard paintabilityEvaluation.evaluationState == .validationReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation Strategy requires validation-ready Paintability Evaluation; found \(paintabilityEvaluation.evaluationState.rawValue)."
                )
            }
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation Strategy requires evaluation-ready Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }
        }

        if requiresRefinementReadyRegionModel {
            guard regionModel.constructionState == .refinementReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation Strategy requires refinement-ready Region Model; found \(regionModel.constructionState.rawValue)."
                )
            }
        }

        if requiresConstructionReadyArtworkRepresentation {
            guard artworkRepresentation.authoringState == .constructionReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation Strategy requires construction-ready Artwork Representation; found \(artworkRepresentation.authoringState.rawValue)."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Quality Validation Strategy Decision proposals from `paintabilityEvaluation`.
    ///
    /// Uses Paintability Evaluation decisions and groups only. Does not invent Paintability
    /// Evaluation content, validate quality, assemble Quality Validation, or plan annotation.
    func proposals(
        from paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
    ) throws -> [GenerationEngine3QualityValidationStrategyDecisionProposal] {
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3QualityValidationStrategyDecisionProposal] = []

        for kind in kinds {
            guard enabledKinds.contains(kind) else { continue }

            switch kind {
            case .validationSequencing:
                for unit in Self.sequencingUnits(from: paintabilityEvaluation) {
                    proposals.append(
                        proposal(
                            kind: .validationSequencing,
                            token: unit.token,
                            evaluationDecision: unit.anchor
                        )
                    )
                }

            case .validationPriority:
                for decision in paintabilityEvaluation.orderedDecisions {
                    proposals.append(
                        proposal(
                            kind: .validationPriority,
                            token: decision.category.rawValue,
                            evaluationDecision: decision
                        )
                    )
                }

            case .validationOrder:
                for unit in Self.sequencingUnits(from: paintabilityEvaluation) {
                    proposals.append(
                        proposal(
                            kind: .validationOrder,
                            token: unit.token,
                            evaluationDecision: unit.anchor
                        )
                    )
                }

            case .qualityValidationReadiness:
                guard let anchor = paintabilityEvaluation.orderedDecisions.first else { break }
                proposals.append(
                    proposal(
                        kind: .qualityValidationReadiness,
                        token: Self.readinessToken(
                            for: paintabilityEvaluation.evaluationConfidence,
                            evaluationState: paintabilityEvaluation.evaluationState
                        ),
                        evaluationDecision: anchor,
                        confidence: Self.validationConfidence(from: paintabilityEvaluation.evaluationConfidence)
                    )
                )

            case .validationConfidence:
                guard let anchor = paintabilityEvaluation.orderedDecisions.first else { break }
                proposals.append(
                    proposal(
                        kind: .validationConfidence,
                        token: paintabilityEvaluation.evaluationConfidence.rawValue,
                        evaluationDecision: anchor,
                        confidence: Self.validationConfidence(from: paintabilityEvaluation.evaluationConfidence)
                    )
                )
            }
        }

        if requiresNonEmptyValidationDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation Strategy requires at least one Paintability Evaluation–supported Quality Validation Strategy Decision."
            )
        }

        return proposals
    }

    // MARK: - Mapping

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

    /// Deterministic readiness token derived from Paintability Evaluation Confidence and State.
    ///
    /// Signals expected readiness for Primary Quality Validation.
    /// Does not advance Quality Validation State — Assembly owns lifecycle completion.
    /// Does not claim Annotation completion or Publication Readiness.
    static func readinessToken(
        for evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence,
        evaluationState: GenerationEngine3PaintabilityEvaluationState
    ) -> String {
        switch evaluationState {
        case .validationReady:
            switch evaluationConfidence {
            case .strong, .moderate:
                return "readyForValidation"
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
        let anchor: GenerationEngine3PaintabilityEvaluationDecision
    }

    /// Deterministic sequencing / order units from Paintability Evaluation groups, or
    /// ordered decisions when groups are absent (flat Paintability Evaluation).
    private static func sequencingUnits(
        from paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
    ) -> [SequencingUnit] {
        if !paintabilityEvaluation.groups.isEmpty {
            return paintabilityEvaluation.groups.compactMap { group in
                guard let anchor = group.decisions.first else { return nil }
                return SequencingUnit(token: group.kind.rawValue, anchor: anchor)
            }
        }

        return paintabilityEvaluation.orderedDecisions.map { decision in
            SequencingUnit(token: decision.category.rawValue, anchor: decision)
        }
    }

    private func proposal(
        kind: GenerationEngine3QualityValidationStrategyKind,
        token: String,
        evaluationDecision: GenerationEngine3PaintabilityEvaluationDecision,
        confidence: GenerationEngine3QualityValidationConfidence? = nil
    ) -> GenerationEngine3QualityValidationStrategyDecisionProposal {
        let resolvedConfidence = confidence
            ?? Self.validationConfidence(from: evaluationDecision.confidence)

        return GenerationEngine3QualityValidationStrategyDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "qualityValidationStrategy.\(kind.rawValue).\(token).\(evaluationDecision.ordinal).\(evaluationDecision.descriptor)"
            ),
            category: GenerationEngine3QualityValidationStrategyDecision.category(for: kind),
            confidence: resolvedConfidence,
            descriptor: "qualityValidationStrategy.\(kind.rawValue):\(token):\(evaluationDecision.descriptor)",
            sourcePaintabilityEvaluationDecisionIdentifier: evaluationDecision.identifier
        )
    }
}
