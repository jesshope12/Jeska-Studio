//
//  GenerationEngine3PublicationAssembly.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Assembly record.
//

import Foundation

/// Organised authoritative Publication for one publication pass.
nonisolated struct GenerationEngine3PublicationAssembly: Sendable, Hashable, Codable {
    static let owningDomain: GenerationEngine3Domain = .publication

    let sourceIdentity: GenerationEngine3SourceIdentity
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity
    let evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity
    let validationPassIdentity: GenerationEngine3QualityValidationPassIdentity
    let planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    let publicationPassIdentity: GenerationEngine3PublicationPassIdentity
    let configurationIdentity: GenerationEngine3ConfigurationIdentity
    let runIdentity: GenerationEngine3RunIdentity
    let context: GenerationEngine3PublicationDecisionContext
    let publication: GenerationEngine3Publication
    let lineageGroups: [GenerationEngine3PublicationAssemblyLineageGroup]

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
        context: GenerationEngine3PublicationDecisionContext,
        publication: GenerationEngine3Publication,
        lineageGroups: [GenerationEngine3PublicationAssemblyLineageGroup]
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
        self.context = context
        self.publication = publication
        self.lineageGroups = lineageGroups
    }

    var kinds: [GenerationEngine3PublicationAssemblyLineageKind] {
        lineageGroups.map(\.kind)
    }

    var orderedDecisions: [GenerationEngine3PublicationDecision] {
        lineageGroups.isEmpty ? publication.orderedDecisions : lineageGroups.flatMap(\.decisions)
    }

    var decisionCount: Int { orderedDecisions.count }
    var groupCount: Int { lineageGroups.count }
    var publicationConfidence: GenerationEngine3PublicationConfidence {
        publication.publicationConfidence
    }
    var publicationState: GenerationEngine3PublicationState {
        publication.publicationState
    }
}
