//
//  GenerationEngine3PublicationExportSource.swift
//  Jeska Studio
//
//  Generation Engine 3 — immutable Publication → Export source surface (E3.59 R4).
//
//  Identifies the authoritative Publication available to Export.
//  Does not admit readiness, write packages, mutate Publication, write CAM,
//  or advance lifecycle.
//

import Foundation

/// Immutable reference to one Publication made available at the Export boundary.
///
/// Establishes which Publication result Export may consider. Admission of
/// `publicationReady` is owned by `GenerationEngine3PublicationExportContract`.
/// This type does not create package bytes, render, mutate Publication, write
/// CAM facets, or advance lifecycle to `.published`.
nonisolated struct GenerationEngine3PublicationExportSource: Sendable, Hashable, Codable {
    /// Domain that owns the Publication → Export boundary.
    static let owningDomain: GenerationEngine3Domain = .publication

    /// Authoritative Publication representation for this Export source.
    let publication: GenerationEngine3Publication

    /// Creates an Export source from an existing Publication value.
    ///
    /// Does not validate `publicationReady`. Callers must admit through
    /// `GenerationEngine3PublicationExportContract` before treating the source
    /// as Export-eligible authority.
    init(publication: GenerationEngine3Publication) {
        self.publication = publication
    }

    /// Shared Publication lineage context.
    var context: GenerationEngine3PublicationDecisionContext {
        publication.context
    }

    var artworkIdentity: GenerationEngine3ArtworkIdentity {
        publication.context.artworkIdentity
    }

    var runIdentity: GenerationEngine3RunIdentity {
        publication.context.runIdentity
    }

    var sourceIdentity: GenerationEngine3SourceIdentity {
        publication.context.sourceIdentity
    }

    var configurationIdentity: GenerationEngine3ConfigurationIdentity {
        publication.context.configurationIdentity
    }

    var authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity {
        publication.context.authoringPassIdentity
    }

    var constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity {
        publication.context.constructionPassIdentity
    }

    var refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity {
        publication.context.refinementPassIdentity
    }

    var evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity {
        publication.context.evaluationPassIdentity
    }

    var validationPassIdentity: GenerationEngine3QualityValidationPassIdentity {
        publication.context.validationPassIdentity
    }

    var planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity {
        publication.context.planningPassIdentity
    }

    var publicationPassIdentity: GenerationEngine3PublicationPassIdentity {
        publication.context.publicationPassIdentity
    }

    var publicationState: GenerationEngine3PublicationState {
        publication.publicationState
    }

    var publicationConfidence: GenerationEngine3PublicationConfidence {
        publication.publicationConfidence
    }

    var isEmpty: Bool {
        publication.isEmpty
    }
}
