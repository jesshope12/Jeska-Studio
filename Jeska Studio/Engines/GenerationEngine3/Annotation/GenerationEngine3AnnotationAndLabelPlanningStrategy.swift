//
//  GenerationEngine3AnnotationAndLabelPlanningStrategy.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Strategy record.
//
//  Durable result of transforming admitted Quality Validation and completed-generation
//  authorities into Annotation & Label Planning Strategy Decisions. Does not perform
//  primary/secondary planning, assemble Annotation / Label Plans, place labels,
//  or publish planningReady.
//

import Foundation

/// Durable record of successful Annotation & Label Planning Strategy for one planning pass.
///
/// Answers only how admitted upstream authorities should be executed to produce
/// Annotation & Label Planning. Preserves Quality Validation lineage through
/// Decision source-validation identifiers and planning-pass context.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningStrategy: Sendable, Hashable, Codable {
    /// Domain that owns Annotation & Label Planning Strategy.
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    /// Admitted Source Identity providing provenance for the strategy decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Authoring pass whose Artwork Representation participates in admission.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Region Construction pass whose Region Model participates in admission.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry participates in admission.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Paintability Evaluation pass whose evaluation participates in admission.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Quality Validation pass whose validation grounded these decisions.
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity

    /// Annotation & Label Planning pass that owns the produced Strategy Decisions.
    let planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this planning pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Quality Validation Confidence that grounded this Annotation & Label Planning Strategy.
    let validationConfidence: GenerationEngine3QualityValidationConfidence

    /// Quality Validation State that grounded this Annotation & Label Planning Strategy.
    let validationState: GenerationEngine3QualityValidationState

    /// Annotation & Label Planning Strategy Decisions produced in deterministic order.
    let strategyDecisions: [GenerationEngine3AnnotationAndLabelPlanningStrategyDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity,
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        validationConfidence: GenerationEngine3QualityValidationConfidence,
        validationState: GenerationEngine3QualityValidationState,
        strategyDecisions: [GenerationEngine3AnnotationAndLabelPlanningStrategyDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.validationPassIdentity = validationPassIdentity
        self.planningPassIdentity = planningPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.validationConfidence = validationConfidence
        self.validationState = validationState
        self.strategyDecisions = strategyDecisions
    }

    /// Underlying Annotation & Label Planning Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision] {
        strategyDecisions.map(\.decision)
    }

    /// Number of annotation and label planning strategy decisions produced.
    var count: Int { strategyDecisions.count }

    /// Whether no annotation and label planning strategy decisions were produced.
    var isEmpty: Bool { strategyDecisions.isEmpty }

    /// Annotation & Label Planning Strategy kinds present, in production order.
    var kinds: [GenerationEngine3AnnotationAndLabelPlanningStrategyKind] {
        strategyDecisions.map(\.kind)
    }
}
