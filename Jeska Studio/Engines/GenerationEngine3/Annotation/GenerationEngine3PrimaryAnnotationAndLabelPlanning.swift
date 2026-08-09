//
//  GenerationEngine3PrimaryAnnotationAndLabelPlanning.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Annotation & Label Planning record.
//
//  Durable intermediate result of transforming Annotation & Label Planning Strategy
//  and admitted completed-generation authorities into Primary planning Decisions.
//  Does not perform Secondary planning, assemble final Annotation / Label Plans,
//  publish planningReady, render labels, or mutate upstream artefacts.
//

import Foundation

/// Durable intermediate record of successful Primary Annotation & Label Planning for one planning pass.
///
/// Answers only primary/direct annotation and label planning of admitted authorities.
/// Preserves Quality Validation lineage through Decision source-validation identifiers,
/// and Strategy lineage through source strategy decision identifiers.
///
/// This is the initial authoritative primary-planning result for the pass.
/// Completion, consolidation, and planningReady publication are owned by
/// Annotation & Label Planning Assembly.
nonisolated struct GenerationEngine3PrimaryAnnotationAndLabelPlanning: Sendable, Hashable, Codable {
    /// Domain that owns Primary Annotation & Label Planning.
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    /// Admitted Source Identity providing provenance for the primary decisions.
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

    /// Annotation & Label Planning pass that owns the produced Primary Decisions.
    let planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this planning pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Quality Validation Confidence that grounded this Primary planning.
    let validationConfidence: GenerationEngine3QualityValidationConfidence

    /// Quality Validation State that grounded this Primary planning.
    let validationState: GenerationEngine3QualityValidationState

    /// Aggregate Annotation & Label Planning Confidence produced by Primary planning.
    ///
    /// Derived from Primary Decisions. Never upgrades upstream confidence and never
    /// represents final domain confidence or Publication confidence.
    let planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence

    /// Intermediate Annotation & Label Planning State for this Primary result.
    ///
    /// Always intermediate (`.coherent` / `.incomplete`). Never `.planningReady` —
    /// Assembly alone publishes domain planning readiness.
    let planningState: GenerationEngine3AnnotationAndLabelPlanningState

    /// Primary Annotation & Label Planning Decisions produced in deterministic order.
    let primaryDecisions: [GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision]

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
        planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState,
        primaryDecisions: [GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision]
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
        self.planningConfidence = planningConfidence
        self.planningState = planningState
        self.primaryDecisions = primaryDecisions
    }

    /// Underlying Annotation & Label Planning Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision] {
        primaryDecisions.map(\.decision)
    }

    /// Number of primary planning decisions produced.
    var count: Int { primaryDecisions.count }

    /// Whether no primary planning decisions were produced.
    var isEmpty: Bool { primaryDecisions.isEmpty }

    /// Primary Annotation & Label Planning kinds present, in production order.
    var kinds: [GenerationEngine3PrimaryAnnotationAndLabelPlanningKind] {
        primaryDecisions.map(\.kind)
    }
}
