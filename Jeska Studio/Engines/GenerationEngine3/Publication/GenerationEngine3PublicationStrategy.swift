//
//  GenerationEngine3PublicationStrategy.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Strategy record.
//
//  Durable result of transforming admitted Annotation & Label Planning and
//  completed-generation authorities into Publication Strategy Decisions.
//  Does not perform primary/secondary publication, assemble Publication,
//  export, render, or publish publicationReady.
//

import Foundation

/// Durable record of successful Publication Strategy for one publication pass.
///
/// Answers only how admitted upstream authorities should be executed to produce
/// Publication. Preserves Annotation & Label Planning lineage through
/// Decision source-planning identifiers and publication-pass context.
nonisolated struct GenerationEngine3PublicationStrategy: Sendable, Hashable, Codable {
    /// Domain that owns Publication Strategy.
    static let owningDomain: GenerationEngine3Domain = .publication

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

    /// Quality Validation pass whose validation participates in admission.
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity

    /// Annotation & Label Planning pass whose planning grounded these decisions.
    let planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity

    /// Publication pass that owns the produced Strategy Decisions.
    let publicationPassIdentity: GenerationEngine3PublicationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this publication pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Annotation & Label Planning Confidence that grounded this Publication Strategy.
    let planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence

    /// Annotation & Label Planning State that grounded this Publication Strategy.
    let planningState: GenerationEngine3AnnotationAndLabelPlanningState

    /// Publication Strategy Decisions produced in deterministic order.
    let strategyDecisions: [GenerationEngine3PublicationStrategyDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity,
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        publicationPassIdentity: GenerationEngine3PublicationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState,
        strategyDecisions: [GenerationEngine3PublicationStrategyDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.validationPassIdentity = validationPassIdentity
        self.planningPassIdentity = planningPassIdentity
        self.publicationPassIdentity = publicationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.planningConfidence = planningConfidence
        self.planningState = planningState
        self.strategyDecisions = strategyDecisions
    }

    /// Underlying Publication Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3PublicationDecision] {
        strategyDecisions.map(\.decision)
    }

    /// Number of publication strategy decisions produced.
    var count: Int { strategyDecisions.count }

    /// Whether no publication strategy decisions were produced.
    var isEmpty: Bool { strategyDecisions.isEmpty }

    /// Publication Strategy kinds present, in production order.
    var kinds: [GenerationEngine3PublicationStrategyKind] {
        strategyDecisions.map(\.kind)
    }
}
