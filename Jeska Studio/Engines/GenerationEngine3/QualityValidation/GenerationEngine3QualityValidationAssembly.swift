//
//  GenerationEngine3QualityValidationAssembly.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Assembly record.
//
//  Durable organised Quality Validation ready for Annotation & Label Planning.
//  Does not create Quality Validation Decisions, evaluate quality, plan
//  annotation, decide publication, or advance Canonical Artwork Model lifecycle.
//

import Foundation

/// Organised Quality Validation assembled for one validation pass.
///
/// Answers only how Quality Validation Decisions are consolidated into one
/// coherent Quality Validation. Preserves Strategy / Primary / Secondary
/// decision lineage and Canonical Artwork Model provenance identities without
/// writing facets.
nonisolated struct GenerationEngine3QualityValidationAssembly: Sendable, Hashable, Codable {
    /// Domain that owns Quality Validation Assembly.
    static let owningDomain: GenerationEngine3Domain = .qualityValidation

    /// Admitted Source Identity providing provenance for the Quality Validation.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Authoring pass whose Artwork Representation participated in validation.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Region Construction pass whose Region Model participated in validation.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry participated in validation.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Paintability Evaluation pass whose evaluation participated in validation.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Validation pass that owns the source Quality Validation Decision Collection.
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this assembly pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Shared lineage context preserved from the Quality Validation Decision Collection.
    let context: GenerationEngine3QualityValidationDecisionContext

    /// Organised Quality Validation produced by this assembly.
    let validation: GenerationEngine3QualityValidation

    /// Quality Validation subsystem lineages consolidated, in assembly order.
    let lineageGroups: [GenerationEngine3QualityValidationAssemblyLineageGroup]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        context: GenerationEngine3QualityValidationDecisionContext,
        validation: GenerationEngine3QualityValidation,
        lineageGroups: [GenerationEngine3QualityValidationAssemblyLineageGroup]
    ) {
        self.sourceIdentity = sourceIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.validationPassIdentity = validationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.context = context
        self.validation = validation
        self.lineageGroups = lineageGroups
    }

    /// Assembly lineage kinds present, in consolidation order.
    var kinds: [GenerationEngine3QualityValidationAssemblyLineageKind] {
        lineageGroups.map(\.kind)
    }

    /// All assembled decisions flattened in lineage-group order.
    var orderedDecisions: [GenerationEngine3QualityValidationDecision] {
        if lineageGroups.isEmpty {
            return validation.orderedDecisions
        }
        return lineageGroups.flatMap(\.decisions)
    }

    /// Total number of assembled decisions.
    var decisionCount: Int {
        orderedDecisions.count
    }

    /// Number of non-empty assembly lineage groups.
    var groupCount: Int {
        lineageGroups.count
    }

    /// Aggregate Quality Validation Confidence from the assembled validation.
    var validationConfidence: GenerationEngine3QualityValidationConfidence {
        validation.validationConfidence
    }

    /// Quality Validation State from the assembled validation.
    var validationState: GenerationEngine3QualityValidationState {
        validation.validationState
    }
}
