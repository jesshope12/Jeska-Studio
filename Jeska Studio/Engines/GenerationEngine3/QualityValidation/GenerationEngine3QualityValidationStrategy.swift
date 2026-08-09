//
//  GenerationEngine3QualityValidationStrategy.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Strategy record.
//
//  Durable result of transforming admitted completed-generation authorities into
//  Quality Validation Strategy Decisions. Does not perform primary/secondary
//  validation, assemble Quality Validation, plan annotation, or decide publication.
//

import Foundation

/// Durable record of successful Quality Validation Strategy for one validation pass.
///
/// Answers only how admitted upstream authorities should be executed to produce
/// Quality Validation. Preserves Paintability Evaluation lineage through Quality
/// Validation Decision source-evaluation identifiers and validation-pass context.
nonisolated struct GenerationEngine3QualityValidationStrategy: Sendable, Hashable, Codable {
    /// Domain that owns Quality Validation Strategy.
    static let owningDomain: GenerationEngine3Domain = .qualityValidation

    /// Admitted Source Identity providing provenance for the strategy decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Authoring pass whose Artwork Representation participates in admission.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Region Construction pass whose Region Model participates in admission.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry participates in admission.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Paintability Evaluation pass whose evaluation grounded these decisions.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Validation pass that owns the produced Quality Validation Strategy Decisions.
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this validation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Paintability Evaluation Confidence that grounded this Quality Validation Strategy.
    let evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence

    /// Paintability Evaluation State that grounded this Quality Validation Strategy.
    let evaluationState: GenerationEngine3PaintabilityEvaluationState

    /// Quality Validation Strategy Decisions produced in deterministic order.
    let strategyDecisions: [GenerationEngine3QualityValidationStrategyDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence,
        evaluationState: GenerationEngine3PaintabilityEvaluationState,
        strategyDecisions: [GenerationEngine3QualityValidationStrategyDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.validationPassIdentity = validationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.evaluationConfidence = evaluationConfidence
        self.evaluationState = evaluationState
        self.strategyDecisions = strategyDecisions
    }

    /// Underlying Quality Validation Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3QualityValidationDecision] {
        strategyDecisions.map(\.decision)
    }

    /// Number of quality validation strategy decisions produced.
    var count: Int { strategyDecisions.count }

    /// Whether no quality validation strategy decisions were produced.
    var isEmpty: Bool { strategyDecisions.isEmpty }

    /// Quality Validation Strategy kinds present, in production order.
    var kinds: [GenerationEngine3QualityValidationStrategyKind] {
        strategyDecisions.map(\.kind)
    }
}
