//
//  GenerationEngine3SecondaryPublication.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Publication record.
//
//  Durable intermediate result of complementary relationship publication around
//  Primary Publication. Does not assemble Publication, rewrite Primary
//  decisions, publish publicationReady, export, render, or mutate upstream
//  artefacts.
//

import Foundation

/// Durable intermediate record of successful Secondary Publication for one publication pass.
///
/// Answers only complementary relationship judgement around Primary. Preserves
/// Annotation & Label Planning, Strategy, and Primary lineage. Primary remains
/// authoritative for everything it already published; Assembly consolidates later.
nonisolated struct GenerationEngine3SecondaryPublication: Sendable, Hashable, Codable {
    /// Domain that owns Secondary Publication.
    static let owningDomain: GenerationEngine3Domain = .publication

    /// Admitted Source Identity providing provenance for the secondary decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Authoring pass whose Artwork Representation participated in publication.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Region Construction pass whose Region Model participated in publication.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry participated in publication.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Paintability Evaluation pass whose evaluation participated in publication.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Quality Validation pass whose validation participated in publication.
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity

    /// Annotation & Label Planning pass whose planning grounded these decisions.
    let planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity

    /// Publication pass that owns the produced Secondary Decisions.
    let publicationPassIdentity: GenerationEngine3PublicationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this publication pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Annotation & Label Planning Confidence that grounded this Secondary Publication.
    let planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence

    /// Annotation & Label Planning State that grounded this Secondary Publication.
    let planningState: GenerationEngine3AnnotationAndLabelPlanningState

    /// Primary Publication Confidence preserved from the Primary input.
    ///
    /// Never overwritten by Secondary. Assembly consolidates later.
    let primaryPublicationConfidence: GenerationEngine3PublicationConfidence

    /// Aggregate Publication Confidence produced by Secondary Publication only.
    ///
    /// Derived from Secondary decisions. Never upgrades Primary or upstream
    /// confidence and never represents final Publication / Export confidence.
    let publicationConfidence: GenerationEngine3PublicationConfidence

    /// Intermediate Publication State for this Secondary result.
    ///
    /// Always intermediate (`.coherent` / `.incomplete` on success). Never
    /// `.publicationReady` — Assembly alone publishes domain publication readiness.
    let publicationState: GenerationEngine3PublicationState

    /// Secondary Publication Decisions produced in deterministic order.
    let secondaryDecisions: [GenerationEngine3SecondaryPublicationDecision]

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
        primaryPublicationConfidence: GenerationEngine3PublicationConfidence,
        publicationConfidence: GenerationEngine3PublicationConfidence,
        publicationState: GenerationEngine3PublicationState,
        secondaryDecisions: [GenerationEngine3SecondaryPublicationDecision]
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
        self.primaryPublicationConfidence = primaryPublicationConfidence
        self.publicationConfidence = publicationConfidence
        self.publicationState = publicationState
        self.secondaryDecisions = secondaryDecisions
    }

    /// Underlying Publication Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3PublicationDecision] {
        secondaryDecisions.map(\.decision)
    }

    /// Number of secondary publication decisions produced.
    var count: Int { secondaryDecisions.count }

    /// Whether no secondary publication decisions were produced.
    var isEmpty: Bool { secondaryDecisions.isEmpty }

    /// Secondary Publication kinds present, in production order.
    var kinds: [GenerationEngine3SecondaryPublicationKind] {
        secondaryDecisions.map(\.kind)
    }
}
