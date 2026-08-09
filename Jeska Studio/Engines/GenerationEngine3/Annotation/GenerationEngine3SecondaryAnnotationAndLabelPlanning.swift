//
//  GenerationEngine3SecondaryAnnotationAndLabelPlanning.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Annotation & Label Planning record.
//
//  Durable intermediate result of complementary relationship planning around
//  Primary Annotation & Label Planning. Does not assemble final Annotation / Label
//  Plans, rewrite Primary decisions, publish planningReady, render labels, or
//  mutate upstream artefacts.
//

import Foundation

/// Durable intermediate record of successful Secondary Annotation & Label Planning for one planning pass.
///
/// Answers only complementary relationship judgement around Primary. Preserves
/// Quality Validation, Strategy, and Primary lineage. Primary remains
/// authoritative for everything it already planned; Assembly consolidates later.
nonisolated struct GenerationEngine3SecondaryAnnotationAndLabelPlanning: Sendable, Hashable, Codable {
    /// Domain that owns Secondary Annotation & Label Planning.
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    /// Admitted Source Identity providing provenance for the secondary decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Authoring pass whose Artwork Representation participated in planning.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Region Construction pass whose Region Model participated in planning.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry participated in planning.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Paintability Evaluation pass whose evaluation participated in planning.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Quality Validation pass whose validation participated in planning.
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity

    /// Annotation & Label Planning pass that owns the produced Secondary Decisions.
    let planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this planning pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Quality Validation Confidence that grounded this Secondary planning.
    let validationConfidence: GenerationEngine3QualityValidationConfidence

    /// Quality Validation State that grounded this Secondary planning.
    let validationState: GenerationEngine3QualityValidationState

    /// Primary Annotation & Label Planning Confidence preserved from the Primary input.
    ///
    /// Never overwritten by Secondary. Assembly consolidates later.
    let primaryPlanningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence

    /// Aggregate Annotation & Label Planning Confidence produced by Secondary planning only.
    ///
    /// Derived from Secondary decisions. Never upgrades Primary or upstream
    /// confidence and never represents Publication confidence.
    let planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence

    /// Intermediate Annotation & Label Planning State for this Secondary result.
    ///
    /// Always intermediate (`.coherent` / `.incomplete` on success). Never
    /// `.planningReady` — Assembly alone publishes domain planning readiness.
    let planningState: GenerationEngine3AnnotationAndLabelPlanningState

    /// Secondary Annotation & Label Planning Decisions produced in deterministic order.
    let secondaryDecisions: [GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision]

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
        primaryPlanningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState,
        secondaryDecisions: [GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision]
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
        self.primaryPlanningConfidence = primaryPlanningConfidence
        self.planningConfidence = planningConfidence
        self.planningState = planningState
        self.secondaryDecisions = secondaryDecisions
    }

    /// Underlying Annotation & Label Planning Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision] {
        secondaryDecisions.map(\.decision)
    }

    /// Number of secondary planning decisions produced.
    var count: Int { secondaryDecisions.count }

    /// Whether no secondary planning decisions were produced.
    var isEmpty: Bool { secondaryDecisions.isEmpty }

    /// Secondary Annotation & Label Planning kinds present, in production order.
    var kinds: [GenerationEngine3SecondaryAnnotationAndLabelPlanningKind] {
        secondaryDecisions.map(\.kind)
    }
}
