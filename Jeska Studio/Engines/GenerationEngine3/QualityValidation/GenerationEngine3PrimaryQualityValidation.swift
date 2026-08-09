//
//  GenerationEngine3PrimaryQualityValidation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Quality Validation record.
//
//  Durable intermediate result of transforming Quality Validation Strategy and
//  admitted completed-generation authorities into Primary Quality Validation
//  Decisions. Does not perform secondary validation, assemble final Quality
//  Validation, plan annotation, decide publication, or mutate upstream artefacts.
//

import Foundation

/// Durable intermediate record of successful Primary Quality Validation for one validation pass.
///
/// Answers only primary overall-quality judgement of admitted completed-generation
/// authorities. Preserves Paintability Evaluation lineage through Quality Validation
/// Decision source-evaluation identifiers, and Quality Validation Strategy lineage
/// through source strategy decision identifiers.
///
/// This is the initial authoritative primary-validation result for the pass.
/// Completion, consolidation, and validation-ready publication are owned by
/// Quality Validation Assembly.
nonisolated struct GenerationEngine3PrimaryQualityValidation: Sendable, Hashable, Codable {
    /// Domain that owns Primary Quality Validation.
    static let owningDomain: GenerationEngine3Domain = .qualityValidation

    /// Admitted Source Identity providing provenance for the primary decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Authoring pass whose Artwork Representation participated in validation.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Region Construction pass whose Region Model participated in validation.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry participated in validation.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Paintability Evaluation pass whose evaluation participated in validation.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Validation pass that owns the produced Primary Quality Validation Decisions.
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this validation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Paintability Evaluation Confidence that grounded this Primary Quality Validation.
    let evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence

    /// Paintability Evaluation State that grounded this Primary Quality Validation.
    let evaluationState: GenerationEngine3PaintabilityEvaluationState

    /// Aggregate Quality Validation Confidence produced by Primary validation.
    ///
    /// Derived from Primary Quality Validation Decisions. Never upgrades upstream
    /// confidence and never represents Annotation or Publication confidence.
    let validationConfidence: GenerationEngine3QualityValidationConfidence

    /// Intermediate Quality Validation State for this Primary result.
    ///
    /// Always intermediate (`.coherent` on success). Never `.validationReady` —
    /// Assembly alone publishes domain validation readiness.
    let validationState: GenerationEngine3QualityValidationState

    /// Primary Quality Validation Decisions produced in deterministic order.
    let primaryDecisions: [GenerationEngine3PrimaryQualityValidationDecision]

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
        validationConfidence: GenerationEngine3QualityValidationConfidence,
        validationState: GenerationEngine3QualityValidationState,
        primaryDecisions: [GenerationEngine3PrimaryQualityValidationDecision]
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
        self.validationConfidence = validationConfidence
        self.validationState = validationState
        self.primaryDecisions = primaryDecisions
    }

    /// Underlying Quality Validation Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3QualityValidationDecision] {
        primaryDecisions.map(\.decision)
    }

    /// Number of primary quality validation decisions produced.
    var count: Int { primaryDecisions.count }

    /// Whether no primary quality validation decisions were produced.
    var isEmpty: Bool { primaryDecisions.isEmpty }

    /// Primary Quality Validation kinds present, in production order.
    var kinds: [GenerationEngine3PrimaryQualityValidationKind] {
        primaryDecisions.map(\.kind)
    }
}
