//
//  GenerationEngine3AnnotationAndLabelPlanningAssembly.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Assembly record.
//

import Foundation

/// Organised authoritative Annotation & Label Planning for one planning pass.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningAssembly: Sendable, Hashable, Codable {
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    let sourceIdentity: GenerationEngine3SourceIdentity
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity
    let planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    let configurationIdentity: GenerationEngine3ConfigurationIdentity
    let runIdentity: GenerationEngine3RunIdentity
    let context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext
    let planning: GenerationEngine3AnnotationAndLabelPlanning
    let lineageGroups: [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageGroup]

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
        context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        planning: GenerationEngine3AnnotationAndLabelPlanning,
        lineageGroups: [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageGroup]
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
        self.context = context
        self.planning = planning
        self.lineageGroups = lineageGroups
    }

    var kinds: [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind] {
        lineageGroups.map(\.kind)
    }

    var orderedDecisions: [GenerationEngine3AnnotationAndLabelPlanningDecision] {
        lineageGroups.isEmpty ? planning.orderedDecisions : lineageGroups.flatMap(\.decisions)
    }

    var decisionCount: Int { orderedDecisions.count }
    var groupCount: Int { lineageGroups.count }
    var planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence {
        planning.planningConfidence
    }
    var planningState: GenerationEngine3AnnotationAndLabelPlanningState {
        planning.planningState
    }
}
