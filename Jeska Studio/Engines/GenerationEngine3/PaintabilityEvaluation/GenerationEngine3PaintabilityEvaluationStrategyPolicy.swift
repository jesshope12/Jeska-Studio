//
//  GenerationEngine3PaintabilityEvaluationStrategyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Paintability Evaluation Strategy policy.
//
//  Declares how Refined Geometry becomes Paintability Evaluation Strategy Decisions.
//  Does not perform primary/secondary evaluation, assemble Paintability Evaluation,
//  validate quality, or perform generation.
//

import Foundation

/// Deterministic proposal for one Paintability Evaluation Strategy Decision before recording.
///
/// Proposal material only — not primary paintability evaluation and not Paintability Evaluation Assembly.
nonisolated struct GenerationEngine3PaintabilityEvaluationStrategyDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3PaintabilityEvaluationStrategyKind
    let identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    let category: GenerationEngine3PaintabilityEvaluationDecisionCategory
    let confidence: GenerationEngine3PaintabilityEvaluationConfidence
    let descriptor: String
    let sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier

    init(
        kind: GenerationEngine3PaintabilityEvaluationStrategyKind,
        identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier,
        category: GenerationEngine3PaintabilityEvaluationDecisionCategory,
        confidence: GenerationEngine3PaintabilityEvaluationConfidence,
        descriptor: String,
        sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceGeometryRefinementDecisionIdentifier = sourceGeometryRefinementDecisionIdentifier
    }
}

/// Deterministic Paintability Evaluation Strategy posture for Paintability Evaluation.
///
/// Same Refined Geometry, Geometry Refinement Confidence, run binding, configuration,
/// and policy produce the same paintability evaluation strategy decision proposals. Reads
/// Refined Geometry only — not Artwork Representation, Artwork Plan, Artistic Intent,
/// Visual Evidence, or observations.
nonisolated struct GenerationEngine3PaintabilityEvaluationStrategyPolicy: Sendable, Hashable, Codable {
    /// Paintability Evaluation Strategy kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3PaintabilityEvaluationStrategyKind]

    /// When true, at least one Paintability Evaluation Strategy Decision must be proposed.
    let requiresNonEmptyEvaluationDecisions: Bool

    /// When true, Refined Geometry must contain at least one Geometry Refinement Decision.
    let requiresNonEmptyRefinedGeometry: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Refined Geometry Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, Geometry Refinement Confidence must be strong or moderate.
    let requiresSufficientRefinementConfidence: Bool

    /// When true, Geometry Refinement State must be `.evaluationReady`.
    let requiresEvaluationReadyRefinedGeometry: Bool

    /// Default policy producing the full Paintability Evaluation Strategy kind catalogue.
    static let `default` = GenerationEngine3PaintabilityEvaluationStrategyPolicy(
        kinds: GenerationEngine3PaintabilityEvaluationStrategyKind.allCases,
        requiresNonEmptyEvaluationDecisions: true,
        requiresNonEmptyRefinedGeometry: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresSufficientRefinementConfidence: true,
        requiresEvaluationReadyRefinedGeometry: true
    )

    init(
        kinds: [GenerationEngine3PaintabilityEvaluationStrategyKind],
        requiresNonEmptyEvaluationDecisions: Bool = true,
        requiresNonEmptyRefinedGeometry: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresSufficientRefinementConfidence: Bool = true,
        requiresEvaluationReadyRefinedGeometry: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyEvaluationDecisions = requiresNonEmptyEvaluationDecisions
        self.requiresNonEmptyRefinedGeometry = requiresNonEmptyRefinedGeometry
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresSufficientRefinementConfidence = requiresSufficientRefinementConfidence
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
    }

    /// Evaluates whether Paintability Evaluation Strategy may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        refinedGeometry: GenerationEngine3RefinedGeometry,
        evaluationContext: GenerationEngine3PaintabilityEvaluationDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation Strategy policy declares no paintability evaluation strategy kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation Strategy policy declares duplicate paintability evaluation strategy kinds."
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
                    detail: "Paintability Evaluation Strategy requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let geometryContext = refinedGeometry.context

        guard geometryContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation Strategy Refined Geometry context run identity does not match Generation Run identity."
            )
        }

        guard geometryContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation Strategy Refined Geometry context configuration identity does not match Generation Run configuration."
            )
        }

        guard geometryContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation Strategy Refined Geometry context artwork identity does not match Generation Run provenance."
            )
        }

        guard evaluationContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation Strategy decision context run identity does not match Generation Run identity."
            )
        }

        guard evaluationContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation Strategy decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard evaluationContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation Strategy decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard evaluationContext.preservesRegionModelLineage(
            of: geometryContext.constructionPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation Strategy decision context does not preserve Region Model pass lineage."
            )
        }

        guard evaluationContext.preservesRefinedGeometryLineage(
            of: geometryContext.refinementPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation Strategy decision context does not preserve Refined Geometry pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .missingRequiredFacet,
                    detail: "Paintability Evaluation Strategy requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard geometryContext.sourceIdentity == runSource,
                  geometryContext.sourceIdentity == modelSource,
                  evaluationContext.sourceIdentity == geometryContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .ownershipViolation,
                    detail: "Paintability Evaluation Strategy Source Identity does not match run, Canonical Artwork Model, or decision context."
                )
            }
        }

        if requiresNonEmptyRefinedGeometry, refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation Strategy requires non-empty Refined Geometry."
            )
        }

        if requiresSufficientRefinementConfidence {
            switch refinedGeometry.refinementConfidence {
            case .strong, .moderate:
                break
            case .weak, .ambiguous, .conflicting:
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation Strategy requires sufficient Geometry Refinement Confidence; found \(refinedGeometry.refinementConfidence.rawValue)."
                )
            }
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation Strategy requires evaluation-ready Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Paintability Evaluation Strategy Decision proposals from `refinedGeometry`.
    ///
    /// Uses Refined Geometry decisions and groups only. Does not invent Refined Geometry
    /// content, evaluate paintability, or assemble Paintability Evaluation.
    func proposals(
        from refinedGeometry: GenerationEngine3RefinedGeometry
    ) throws -> [GenerationEngine3PaintabilityEvaluationStrategyDecisionProposal] {
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3PaintabilityEvaluationStrategyDecisionProposal] = []

        try GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationStrategy.proposals.enumerate"
        ) {
        // Emit kinds in policy kind order for deterministic proposal shape.
        for kind in kinds {
            guard enabledKinds.contains(kind) else { continue }

            switch kind {
            case .evaluationSequencing:
                for unit in Self.sequencingUnits(from: refinedGeometry) {
                    proposals.append(
                        proposal(
                            kind: .evaluationSequencing,
                            token: unit.token,
                            refinementDecision: unit.anchor
                        )
                    )
                }

            case .evaluationPriority:
                for decision in refinedGeometry.orderedDecisions {
                    proposals.append(
                        proposal(
                            kind: .evaluationPriority,
                            token: decision.category.rawValue,
                            refinementDecision: decision
                        )
                    )
                }

            case .evaluationOrder:
                for unit in Self.sequencingUnits(from: refinedGeometry) {
                    proposals.append(
                        proposal(
                            kind: .evaluationOrder,
                            token: unit.token,
                            refinementDecision: unit.anchor
                        )
                    )
                }

            case .paintabilityEvaluationReadiness:
                guard let anchor = refinedGeometry.orderedDecisions.first else { break }
                proposals.append(
                    proposal(
                        kind: .paintabilityEvaluationReadiness,
                        token: Self.readinessToken(
                            for: refinedGeometry.refinementConfidence,
                            refinementState: refinedGeometry.refinementState
                        ),
                        refinementDecision: anchor,
                        confidence: Self.evaluationConfidence(from: refinedGeometry.refinementConfidence)
                    )
                )

            case .evaluationConfidence:
                guard let anchor = refinedGeometry.orderedDecisions.first else { break }
                proposals.append(
                    proposal(
                        kind: .evaluationConfidence,
                        token: refinedGeometry.refinementConfidence.rawValue,
                        refinementDecision: anchor,
                        confidence: Self.evaluationConfidence(from: refinedGeometry.refinementConfidence)
                    )
                )
            }
        }
        }

        if requiresNonEmptyEvaluationDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation Strategy requires at least one Refined Geometry–supported Paintability Evaluation Strategy Decision."
            )
        }

        return proposals
    }

    // MARK: - Mapping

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

    /// Deterministic readiness token derived from Geometry Refinement Confidence and State.
    ///
    /// Signals expected eventual Paintability Evaluation readiness for Quality Validation.
    /// Does not advance Paintability Evaluation State — Assembly owns lifecycle completion.
    static func readinessToken(
        for refinementConfidence: GenerationEngine3GeometryRefinementConfidence,
        refinementState: GenerationEngine3GeometryRefinementState
    ) -> String {
        switch refinementState {
        case .evaluationReady:
            switch refinementConfidence {
            case .strong, .moderate:
                return "validationReady"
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
        let anchor: GenerationEngine3GeometryRefinementDecision
    }

    /// Deterministic sequencing / order units from Refined Geometry groups, or
    /// ordered decisions when groups are absent (flat Refined Geometry).
    private static func sequencingUnits(
        from refinedGeometry: GenerationEngine3RefinedGeometry
    ) -> [SequencingUnit] {
        if !refinedGeometry.groups.isEmpty {
            return refinedGeometry.groups.compactMap { group in
                guard let anchor = group.decisions.first else { return nil }
                return SequencingUnit(token: group.kind.rawValue, anchor: anchor)
            }
        }

        return refinedGeometry.orderedDecisions.map { decision in
            SequencingUnit(token: decision.category.rawValue, anchor: decision)
        }
    }

    private func proposal(
        kind: GenerationEngine3PaintabilityEvaluationStrategyKind,
        token: String,
        refinementDecision: GenerationEngine3GeometryRefinementDecision,
        confidence: GenerationEngine3PaintabilityEvaluationConfidence? = nil
    ) -> GenerationEngine3PaintabilityEvaluationStrategyDecisionProposal {
        let resolvedConfidence = confidence
            ?? Self.evaluationConfidence(from: refinementDecision.confidence)

        return GenerationEngine3PaintabilityEvaluationStrategyDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "paintabilityEvaluationStrategy.\(kind.rawValue).\(token).\(refinementDecision.ordinal).\(refinementDecision.descriptor)"
            ),
            category: GenerationEngine3PaintabilityEvaluationStrategyDecision.category(for: kind),
            confidence: resolvedConfidence,
            descriptor: "paintabilityEvaluationStrategy.\(kind.rawValue):\(token):\(refinementDecision.descriptor)",
            sourceGeometryRefinementDecisionIdentifier: refinementDecision.identifier
        )
    }
}
