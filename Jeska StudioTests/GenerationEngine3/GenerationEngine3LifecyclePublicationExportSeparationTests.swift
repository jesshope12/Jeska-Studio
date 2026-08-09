//
//  GenerationEngine3LifecyclePublicationExportSeparationTests.swift
//  Jeska StudioTests
//
//  E3.59 R3 — focused tests separating Publication readiness from Export /
//  lifecycle `.published`. No Export implementation, package generation, or
//  domain redesign is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3LifecyclePublicationExportSeparationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeIdentity(
        artworkID: String = "artwork-r3",
        runID: String = "run-r3"
    ) -> GenerationEngine3CoreArtworkIdentity {
        GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-r3")
        )
    }

    private func makePublicationReadyProduct() -> GenerationEngine3Publication {
        let context = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-r3"),
            runIdentity: GenerationEngine3RunIdentity("run-r3"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-r3"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-r3"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-r3"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-r3"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-r3"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-r3"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-r3"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-r3"),
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-r3")
        )
        return GenerationEngine3Publication(
            context: context,
            publicationConfidence: .strong,
            publicationState: .publicationReady
        )
    }

    // MARK: - 1. Publication readiness is distinct from `.published`

    func testPublicationReadyDoesNotImplyLifecyclePublished() throws {
        var model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())
        let publication = makePublicationReadyProduct()

        XCTAssertEqual(publication.publicationState, .publicationReady)
        XCTAssertEqual(model.lifecycleStage, .sourced)
        XCTAssertNotEqual(model.lifecycleStage, .published)

        // Advancing through labelled authorship still leaves Export incomplete.
        for stage in [
            GenerationEngine3LifecycleStage.admitted,
            .understood,
            .interpreted,
            .planned,
            .constructed,
            .refined,
            .evaluated,
            .validated,
            .labelled,
        ] {
            try model.transitionLifecycle(to: stage)
        }

        XCTAssertEqual(model.lifecycleStage, .labelled)
        XCTAssertEqual(publication.publicationState, .publicationReady)
        XCTAssertNotEqual(model.lifecycleStage, .published)
    }

    func testPublicationStateCatalogueDoesNotIncludeLifecyclePublished() {
        let domainStates = Set(GenerationEngine3PublicationState.allCases.map(\.rawValue))
        XCTAssertTrue(domainStates.contains("publicationReady"))
        XCTAssertFalse(domainStates.contains("published"))
        XCTAssertNotEqual(
            GenerationEngine3PublicationState.publicationReady.rawValue,
            GenerationEngine3LifecycleStage.published.rawValue
        )
    }

    // MARK: - 2. Export boundary — readiness is eligibility, not package

    func testPublicationReadyMeansExportEligibilityNotPackageCompletion() throws {
        let publication = makePublicationReadyProduct()
        XCTAssertEqual(publication.publicationState, .publicationReady)

        // Domain readiness is Export eligibility only — no package / Export types
        // are produced by constructing a publication-ready Publication product.
        let encoded = try JSONEncoder().encode(publication)
        let json = String(decoding: encoded, as: UTF8.self)
        XCTAssertFalse(json.contains("ExportPackage"))
        XCTAssertFalse(json.contains("JeskaExportPackage"))
        XCTAssertFalse(json.contains(".jeska"))
        XCTAssertFalse(json.contains("packageBytes"))
    }

    // MARK: - 3. `.published` semantics — Export projection marker, not domain readiness

    func testPublishedLifecycleFollowsLabelledAndIsNotPublicationReady() throws {
        let stages = GenerationEngine3LifecycleTransitionPolicy.orderedStages
        let labelledIndex = try XCTUnwrap(stages.firstIndex(of: .labelled))
        let publishedIndex = try XCTUnwrap(stages.firstIndex(of: .published))
        XCTAssertEqual(publishedIndex, labelledIndex + 1)

        var model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())
        for stage in stages[1...labelledIndex] {
            try model.transitionLifecycle(to: stage)
        }
        XCTAssertEqual(model.lifecycleStage, .labelled)

        try model.transitionLifecycle(to: .published)
        XCTAssertEqual(model.lifecycleStage, .published)

        // Lifecycle `.published` is not a GenerationEngine3PublicationState value.
        XCTAssertNil(GenerationEngine3PublicationState(rawValue: model.lifecycleStage.rawValue))
    }

    func testPublishedDoesNotReplacePublicationReadyAuthority() throws {
        let publication = makePublicationReadyProduct()
        var model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())

        for stage in GenerationEngine3LifecycleTransitionPolicy.orderedStages.dropFirst()
            where stage != .consumed
        {
            try model.transitionLifecycle(to: stage)
        }

        XCTAssertEqual(model.lifecycleStage, .published)
        XCTAssertEqual(publication.publicationState, .publicationReady)
        // Domain readiness remains the Publication authority even if lifecycle
        // later reaches Export-projection completion.
        XCTAssertNotEqual(
            publication.publicationState.rawValue,
            GenerationEngine3LifecycleStage.published.rawValue
        )
    }

    // MARK: - 4. No premature publication / Export completion claim

    func testPublicationReadyProductDoesNotAdvanceLifecycleToPublished() throws {
        var model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())
        let lifecycleBefore = model.lifecycleStage
        _ = makePublicationReadyProduct()

        XCTAssertEqual(model.lifecycleStage, lifecycleBefore)
        XCTAssertNotEqual(model.lifecycleStage, .published)
    }

    // MARK: - 5. No reverse dependency — package/lifecycle is not Publication authority

    func testLifecyclePublishedDoesNotEstablishDomainPublicationReady() throws {
        var model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())
        for stage in GenerationEngine3LifecycleTransitionPolicy.orderedStages.dropFirst()
            where stage != .consumed
        {
            try model.transitionLifecycle(to: stage)
        }

        XCTAssertEqual(model.lifecycleStage, .published)
        XCTAssertEqual(model.facetPresence(for: .publicationReadiness), .absent)
        // Reaching `.published` without Publication Assembly does not invent
        // domain publicationReady — that remains Publication Assembly authority.
        XCTAssertNil(GenerationEngine3PublicationState(rawValue: "published"))
    }

    // MARK: - 6. CAM readiness ownership (R2 unchanged)

    func testPublicationReadinessRemainsPublicationOwned() {
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .publicationReadiness),
            [.publication]
        )
        XCTAssertEqual(
            GenerationEngine3PublicationFacet.owningDomain,
            .publication
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .publicationReadiness,
                by: .qualityValidation
            )
        )
    }

    // MARK: - 7. Lifecycle ordering (R1 unchanged)

    func testLifecycleOrderingFromR1RemainsUnchanged() {
        XCTAssertEqual(
            GenerationEngine3LifecycleTransitionPolicy.orderedStages,
            [
                .sourced, .admitted, .understood, .interpreted, .planned, .constructed,
                .refined, .evaluated, .validated, .labelled, .published, .consumed,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3LifecycleStage.allCases,
            GenerationEngine3LifecycleTransitionPolicy.orderedStages
        )
    }

    func testDomainProgressionStillEndsAtPublicationNotExport() {
        XCTAssertEqual(GenerationEngine3DomainProgression.primary.last, .publication)
        XCTAssertFalse(GenerationEngine3Domain.allCases.map(\.rawValue).contains("export"))
    }

    // MARK: - 8. Non-mutation of readiness ownership chain

    func testReadinessOwnershipChainUnchanged() {
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .qualityRecord),
            [.qualityValidation]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .labelPlan),
            [.labelPlanning]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .publicationReadiness),
            [.publication]
        )
        XCTAssertEqual(
            GenerationEngine3PublicationState.allCases,
            [.incomplete, .coherent, .publicationReady, .invalidated]
        )
    }
}
