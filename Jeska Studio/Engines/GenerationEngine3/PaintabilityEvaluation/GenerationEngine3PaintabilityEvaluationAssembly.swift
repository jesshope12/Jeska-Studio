//
//  GenerationEngine3PaintabilityEvaluationAssembly.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Assembly record.
//
//  Durable organised Paintability Evaluation ready for Quality Validation.
//  Does not create Paintability Evaluation Decisions, evaluate paintability,
//  validate quality, annotate, publish, or advance Canonical Artwork Model lifecycle.
//

import Foundation

/// Organised Paintability Evaluation assembled for one evaluation pass.
///
/// Answers only how Paintability Evaluation Decisions are consolidated into one
/// coherent Paintability Evaluation. Preserves Strategy / Primary / Secondary
/// decision lineage and Canonical Artwork Model provenance identities without
/// writing facets.
nonisolated struct GenerationEngine3PaintabilityEvaluationAssembly: Sendable, Hashable, Codable {
    /// Domain that owns Paintability Evaluation Assembly.
    static let owningDomain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Admitted Source Identity providing provenance for the Paintability Evaluation.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Region Construction pass whose Region Model grounded the refined geometry.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Geometry Refinement pass whose Refined Geometry was evaluated.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Evaluation pass that owns the source Paintability Evaluation Decision Collection.
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this assembly pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Shared lineage context preserved from the Paintability Evaluation Decision Collection.
    let context: GenerationEngine3PaintabilityEvaluationDecisionContext

    /// Organised Paintability Evaluation produced by this assembly.
    let evaluation: GenerationEngine3PaintabilityEvaluation

    /// Paintability Evaluation subsystem lineages consolidated, in assembly order.
    let lineageGroups: [GenerationEngine3PaintabilityEvaluationAssemblyLineageGroup]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        context: GenerationEngine3PaintabilityEvaluationDecisionContext,
        evaluation: GenerationEngine3PaintabilityEvaluation,
        lineageGroups: [GenerationEngine3PaintabilityEvaluationAssemblyLineageGroup]
    ) {
        self.sourceIdentity = sourceIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.context = context
        self.evaluation = evaluation
        self.lineageGroups = lineageGroups
    }

    /// Assembly lineage kinds present, in consolidation order.
    var kinds: [GenerationEngine3PaintabilityEvaluationAssemblyLineageKind] {
        lineageGroups.map(\.kind)
    }

    /// All assembled decisions flattened in lineage-group order.
    var orderedDecisions: [GenerationEngine3PaintabilityEvaluationDecision] {
        if lineageGroups.isEmpty {
            return evaluation.orderedDecisions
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

    /// Aggregate Paintability Evaluation Confidence from the assembled evaluation.
    var evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence {
        evaluation.evaluationConfidence
    }

    /// Paintability Evaluation State from the assembled evaluation.
    var evaluationState: GenerationEngine3PaintabilityEvaluationState {
        evaluation.evaluationState
    }
}
