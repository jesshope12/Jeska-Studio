//
//  GenerationEngine3SecondaryQualityValidation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Quality Validation record.
//
//  Durable intermediate result of complementary relationship validation around
//  Primary Quality Validation. Does not assemble final Quality Validation,
//  rewrite Primary decisions, plan annotation, or decide publication.
//

import Foundation

/// Durable intermediate record of successful Secondary Quality Validation for one validation pass.
///
/// Answers only complementary relationship judgement around Primary. Preserves
/// Paintability Evaluation, Strategy, and Primary lineage. Primary remains
/// authoritative for everything it already evaluated; Assembly consolidates later.
nonisolated struct GenerationEngine3SecondaryQualityValidation: Sendable, Hashable, Codable {
    /// Domain that owns Secondary Quality Validation.
    static let owningDomain: GenerationEngine3Domain = .qualityValidation

    /// Admitted Source Identity providing provenance for the secondary decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Authoring pass whose Artwork Representation participated in validation.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Region Construction pass whose Region Model participated in validation.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry participated in validation.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Paintability Evaluation pass whose evaluation participated in validation.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Validation pass that owns the produced Secondary Quality Validation Decisions.
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this validation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Paintability Evaluation Confidence that grounded this Secondary Quality Validation.
    let evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence

    /// Paintability Evaluation State that grounded this Secondary Quality Validation.
    let evaluationState: GenerationEngine3PaintabilityEvaluationState

    /// Primary Quality Validation Confidence preserved from the Primary input.
    ///
    /// Never overwritten by Secondary. Assembly consolidates later.
    let primaryValidationConfidence: GenerationEngine3QualityValidationConfidence

    /// Aggregate Quality Validation Confidence produced by Secondary validation only.
    ///
    /// Derived from Secondary decisions. Never upgrades Primary or Paintability
    /// confidence and never represents Annotation or Publication confidence.
    let validationConfidence: GenerationEngine3QualityValidationConfidence

    /// Intermediate Quality Validation State for this Secondary result.
    ///
    /// Always intermediate (`.coherent` / `.incomplete` on success). Never
    /// `.validationReady` — Assembly alone publishes domain validation readiness.
    let validationState: GenerationEngine3QualityValidationState

    /// Secondary Quality Validation Decisions produced in deterministic order.
    let secondaryDecisions: [GenerationEngine3SecondaryQualityValidationDecision]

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
        primaryValidationConfidence: GenerationEngine3QualityValidationConfidence,
        validationConfidence: GenerationEngine3QualityValidationConfidence,
        validationState: GenerationEngine3QualityValidationState,
        secondaryDecisions: [GenerationEngine3SecondaryQualityValidationDecision]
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
        self.primaryValidationConfidence = primaryValidationConfidence
        self.validationConfidence = validationConfidence
        self.validationState = validationState
        self.secondaryDecisions = secondaryDecisions
    }

    /// Underlying Quality Validation Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3QualityValidationDecision] {
        secondaryDecisions.map(\.decision)
    }

    /// Number of secondary quality validation decisions produced.
    var count: Int { secondaryDecisions.count }

    /// Whether no secondary quality validation decisions were produced.
    var isEmpty: Bool { secondaryDecisions.isEmpty }

    /// Secondary Quality Validation kinds present, in production order.
    var kinds: [GenerationEngine3SecondaryQualityValidationKind] {
        secondaryDecisions.map(\.kind)
    }
}
