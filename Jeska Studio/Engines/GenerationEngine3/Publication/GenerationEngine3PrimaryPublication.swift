//
//  GenerationEngine3PrimaryPublication.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Publication record.
//
//  Durable intermediate result of transforming Publication Strategy and
//  admitted Annotation & Label Planning / completed-generation authorities into
//  Primary Publication Decisions. Does not perform Secondary publication,
//  assemble Publication, publish publicationReady, export, render, or mutate
//  upstream artefacts.
//

import Foundation

/// Durable intermediate record of successful Primary Publication for one publication pass.
///
/// Answers only primary/direct publication of admitted authorities.
/// Preserves Annotation & Label Planning lineage through Decision
/// source-planning identifiers, and Strategy lineage through source strategy
/// decision identifiers.
///
/// This is the initial authoritative primary-publication result for the pass.
/// Completion, consolidation, and publicationReady publication are owned by
/// Publication Assembly.
nonisolated struct GenerationEngine3PrimaryPublication: Sendable, Hashable, Codable {
    /// Domain that owns Primary Publication.
    static let owningDomain: GenerationEngine3Domain = .publication

    /// Admitted Source Identity providing provenance for the primary decisions.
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

    /// Publication pass that owns the produced Primary Decisions.
    let publicationPassIdentity: GenerationEngine3PublicationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this publication pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Annotation & Label Planning Confidence that grounded this Primary Publication.
    let planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence

    /// Annotation & Label Planning State that grounded this Primary Publication.
    let planningState: GenerationEngine3AnnotationAndLabelPlanningState

    /// Aggregate Publication Confidence produced by Primary Publication.
    ///
    /// Derived from Primary Decisions. Never upgrades upstream confidence and never
    /// represents final domain confidence or Export eligibility.
    let publicationConfidence: GenerationEngine3PublicationConfidence

    /// Intermediate Publication State for this Primary result.
    ///
    /// Always intermediate (`.coherent` / `.incomplete`). Never `.publicationReady` —
    /// Assembly alone publishes domain publication readiness.
    let publicationState: GenerationEngine3PublicationState

    /// Primary Publication Decisions produced in deterministic order.
    let primaryDecisions: [GenerationEngine3PrimaryPublicationDecision]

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
        publicationConfidence: GenerationEngine3PublicationConfidence,
        publicationState: GenerationEngine3PublicationState,
        primaryDecisions: [GenerationEngine3PrimaryPublicationDecision]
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
        self.publicationConfidence = publicationConfidence
        self.publicationState = publicationState
        self.primaryDecisions = primaryDecisions
    }

    /// Underlying Publication Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3PublicationDecision] {
        primaryDecisions.map(\.decision)
    }

    /// Number of primary publication decisions produced.
    var count: Int { primaryDecisions.count }

    /// Whether no primary publication decisions were produced.
    var isEmpty: Bool { primaryDecisions.isEmpty }

    /// Primary Publication kinds present, in production order.
    var kinds: [GenerationEngine3PrimaryPublicationKind] {
        primaryDecisions.map(\.kind)
    }
}
