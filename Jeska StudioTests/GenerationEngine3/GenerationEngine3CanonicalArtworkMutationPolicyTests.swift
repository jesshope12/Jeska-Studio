//
//  GenerationEngine3CanonicalArtworkMutationPolicyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Canonical Artwork Model mutation and lifecycle policy.
//  No generation behaviour is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3CanonicalArtworkMutationPolicyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeModel(
        runID: String = "run-1",
        artworkID: String = "artwork-1"
    ) -> GenerationEngine3CanonicalArtworkModel {
        GenerationEngine3CanonicalArtworkModel(
            identity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                runIdentity: GenerationEngine3RunIdentity(runID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-1")
            )
        )
    }

    private func makeRun() -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("config-1")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-1")
            )
        )
    }

    // MARK: - Valid lifecycle transitions

    func testValidForwardLifecycleTransitions() throws {
        var model = makeModel()

        try model.transitionLifecycle(to: .admitted)
        XCTAssertEqual(model.lifecycleStage, .admitted)

        try model.transitionLifecycle(to: .understood)
        XCTAssertEqual(model.lifecycleStage, .understood)

        try model.transitionLifecycle(to: .interpreted)
        try model.transitionLifecycle(to: .planned)
        try model.transitionLifecycle(to: .constructed)
        try model.transitionLifecycle(to: .refined)
        try model.transitionLifecycle(to: .evaluated)
        try model.transitionLifecycle(to: .validated)
        try model.transitionLifecycle(to: .labelled)
        try model.transitionLifecycle(to: .published)
        try model.transitionLifecycle(to: .consumed)
        XCTAssertEqual(model.lifecycleStage, .consumed)
    }

    func testValidLifecycleReentry() throws {
        var model = makeModel()

        try model.transitionLifecycle(to: .admitted)
        try model.transitionLifecycle(to: .understood)
        try model.transitionLifecycle(to: .interpreted)

        try model.transitionLifecycle(to: .admitted)
        XCTAssertEqual(model.lifecycleStage, .admitted)
    }

    func testIdempotentLifecycleTransitionIsAllowed() throws {
        var model = makeModel()
        try model.transitionLifecycle(to: .admitted)
        try model.transitionLifecycle(to: .admitted)
        XCTAssertEqual(model.lifecycleStage, .admitted)
    }

    // MARK: - Invalid lifecycle transitions

    func testInvalidLifecycleSkipFailsClosed() {
        var model = makeModel()

        XCTAssertThrowsError(try model.transitionLifecycle(to: .understood)) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .illegalMutation)
        }
        XCTAssertEqual(model.lifecycleStage, .sourced)
    }

    func testInvalidLifecycleJumpFailsClosed() throws {
        var model = makeModel()
        try model.transitionLifecycle(to: .admitted)

        XCTAssertThrowsError(try model.transitionLifecycle(to: .planned)) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .illegalMutation)
        }
        XCTAssertEqual(model.lifecycleStage, .admitted)
    }

    func testConsumedLifecycleIsTerminal() throws {
        var model = makeModel()
        for stage in GenerationEngine3LifecycleTransitionPolicy.orderedStages.dropFirst() {
            try model.transitionLifecycle(to: stage)
        }
        XCTAssertEqual(model.lifecycleStage, .consumed)

        XCTAssertThrowsError(try model.transitionLifecycle(to: .published)) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .illegalMutation)
        }
        XCTAssertThrowsError(try model.transitionLifecycle(to: .sourced)) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .illegalMutation)
        }
    }

    // MARK: - Valid facet transitions

    func testValidFacetPresenceTransitions() throws {
        var model = makeModel()

        try model.transitionFacetPresence(.sceneUnderstanding, to: .provisional, by: .sceneUnderstanding)
        XCTAssertEqual(model.facetPresence(for: .sceneUnderstanding), .provisional)

        try model.transitionFacetPresence(.sceneUnderstanding, to: .current, by: .sceneUnderstanding)
        XCTAssertEqual(model.facetPresence(for: .sceneUnderstanding), .current)

        try model.transitionFacetPresence(.geometry, to: .provisional, by: .regionConstruction)
        try model.transitionFacetPresence(.geometry, to: .current, by: .geometryRefinement)
        try model.transitionFacetPresence(.geometry, to: .supersededWithinRun, by: .geometryRefinement)
        try model.transitionFacetPresence(.geometry, to: .current, by: .geometryRefinement)
        XCTAssertEqual(model.facetPresence(for: .geometry), .current)
    }

    func testValidFacetWriteBySecondaryOwner() throws {
        var model = makeModel()

        try model.transitionFacetPresence(.paletteDesign, to: .provisional, by: .artworkPlanning)
        try model.transitionFacetPresence(.paletteDesign, to: .current, by: .regionConstruction)
        XCTAssertEqual(model.facetPresence(for: .paletteDesign), .current)
    }

    // MARK: - Invalid facet transitions

    func testInvalidFacetPresenceTransitionFailsClosed() {
        var model = makeModel()

        XCTAssertThrowsError(
            try model.transitionFacetPresence(.artworkPlan, to: .supersededWithinRun, by: .artworkPlanning)
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .illegalMutation)
        }
        XCTAssertEqual(model.facetPresence(for: .artworkPlan), .absent)
    }

    func testInvalidFacetOwnershipFailsClosed() {
        var model = makeModel()

        XCTAssertThrowsError(
            try model.transitionFacetPresence(.sceneUnderstanding, to: .current, by: .artworkPlanning)
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .ownershipViolation)
        }
        XCTAssertEqual(model.facetPresence(for: .sceneUnderstanding), .absent)
    }

    func testAbsentCannotTransitionToInvalidated() {
        var model = makeModel()

        XCTAssertThrowsError(
            try model.transitionFacetPresence(
                .artisticIntent,
                to: .invalidatedByReentry,
                by: .artisticInterpretation
            )
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .illegalMutation)
        }
    }

    // MARK: - Re-entry invalidation

    func testLifecycleReentryInvalidatesDependentFacets() throws {
        var model = makeModel()

        try model.transitionFacetPresence(.sceneUnderstanding, to: .current, by: .sceneUnderstanding)
        try model.transitionFacetPresence(.artisticIntent, to: .current, by: .artisticInterpretation)
        try model.transitionFacetPresence(.artworkPlan, to: .current, by: .artworkPlanning)

        try model.transitionLifecycle(to: .admitted)
        try model.transitionLifecycle(to: .understood)
        try model.transitionLifecycle(to: .interpreted)
        try model.transitionLifecycle(to: .planned)

        try model.transitionLifecycle(to: .understood)

        XCTAssertEqual(model.lifecycleStage, .understood)
        XCTAssertEqual(model.facetPresence(for: .sceneUnderstanding), .current)
        XCTAssertEqual(model.facetPresence(for: .artisticIntent), .invalidatedByReentry)
        XCTAssertEqual(model.facetPresence(for: .artworkPlan), .invalidatedByReentry)
    }

    // MARK: - Identity immutability

    func testSourceBindingPreservesImmutableIdentityElements() throws {
        var model = makeModel(runID: "run-immutable", artworkID: "artwork-immutable")
        let source = GenerationEngine3SourceIdentity("source-1")

        try model.bindSourceIdentity(source)

        XCTAssertEqual(model.identity.artworkIdentity, GenerationEngine3ArtworkIdentity("artwork-immutable"))
        XCTAssertEqual(model.identity.runIdentity, GenerationEngine3RunIdentity("run-immutable"))
        XCTAssertEqual(
            model.identity.enginePostureIdentity,
            GenerationEngine3EnginePostureIdentity("posture-1")
        )
        XCTAssertEqual(model.identity.sourceIdentity, source)
        XCTAssertEqual(model.provenanceLinkage?.sourceIdentity, source)
    }

    func testSourceIdentityReplacementFailsClosed() throws {
        var model = makeModel()
        try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-1"))

        XCTAssertThrowsError(
            try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-2"))
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .illegalMutation)
            XCTAssertEqual(contractError?.domain, .import)
        }
        XCTAssertEqual(model.identity.sourceIdentity, GenerationEngine3SourceIdentity("source-1"))
        XCTAssertEqual(
            model.provenanceLinkage,
            GenerationEngine3SourceIdentityLinkage(GenerationEngine3SourceIdentity("source-1"))
        )
    }

    func testFacetMutationPreservesIdentityAndProvenance() throws {
        var model = makeModel()
        try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-1"))
        let identityBefore = model.identity
        let provenanceBefore = model.provenanceLinkage

        try model.transitionFacetPresence(.sourceIdentity, to: .current, by: .import)

        XCTAssertEqual(model.identity, identityBefore)
        XCTAssertEqual(model.provenanceLinkage, provenanceBefore)
        XCTAssertEqual(model.facetPresence(for: .sourceIdentity), .current)
    }

    // MARK: - Provenance preservation

    func testLifecycleTransitionPreservesProvenance() throws {
        var model = makeModel()
        try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-prov"))
        let provenance = model.provenanceLinkage

        try model.transitionLifecycle(to: .admitted)
        try model.transitionLifecycle(to: .understood)

        XCTAssertEqual(model.provenanceLinkage, provenance)
        XCTAssertEqual(model.identity.sourceIdentity, GenerationEngine3SourceIdentity("source-prov"))
    }

    func testRunLifecycleAndSourceBindingStayAlignedWithModel() throws {
        var run = makeRun()
        try run.bindSourceIdentity(GenerationEngine3SourceIdentity("source-run"))
        try run.transitionLifecycle(to: .admitted)
        try run.transitionLifecycle(to: .understood)

        XCTAssertEqual(run.lifecycleStage, .understood)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .understood)
        XCTAssertEqual(run.provenance.sourceIdentity, GenerationEngine3SourceIdentity("source-run"))
        XCTAssertEqual(run.canonicalArtwork.identity.sourceIdentity, GenerationEngine3SourceIdentity("source-run"))
    }

    // MARK: - Policy tables

    func testLifecyclePolicyRejectsForwardSkipInTable() {
        XCTAssertTrue(
            GenerationEngine3LifecycleTransitionPolicy.isAllowed(from: .sourced, to: .admitted)
        )
        XCTAssertFalse(
            GenerationEngine3LifecycleTransitionPolicy.isAllowed(from: .sourced, to: .planned)
        )
        XCTAssertTrue(
            GenerationEngine3LifecycleTransitionPolicy.isAllowed(from: .planned, to: .interpreted)
        )
        XCTAssertFalse(
            GenerationEngine3LifecycleTransitionPolicy.isAllowed(from: .consumed, to: .validated)
        )
    }

    func testFacetPresencePolicyTable() {
        XCTAssertTrue(
            GenerationEngine3FacetPresenceTransitionPolicy.isAllowed(from: .absent, to: .current)
        )
        XCTAssertFalse(
            GenerationEngine3FacetPresenceTransitionPolicy.isAllowed(from: .absent, to: .supersededWithinRun)
        )
        XCTAssertTrue(
            GenerationEngine3FacetPresenceTransitionPolicy.isAllowed(from: .current, to: .invalidatedByReentry)
        )
        XCTAssertFalse(
            GenerationEngine3FacetPresenceTransitionPolicy.isAllowed(from: .current, to: .absent)
        )
    }

    func testOwnershipPolicyMatchesArchitectureWriters() {
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .sourceIdentity),
            [.import]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .paletteDesign),
            [.artworkPlanning, .regionConstruction]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .geometry),
            [.regionConstruction, .geometryRefinement]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .publicationReadiness),
            [.publication]
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .publicationReadiness,
                by: .qualityValidation
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .paintabilityFindings,
                by: .geometryRefinement
            )
        )
    }

    func testInvalidatedFacetMayBeRewritten() throws {
        var model = makeModel()

        try model.transitionFacetPresence(.artworkPlan, to: .current, by: .artworkPlanning)
        try model.transitionLifecycle(to: .admitted)
        try model.transitionLifecycle(to: .understood)
        try model.transitionLifecycle(to: .interpreted)
        try model.transitionLifecycle(to: .planned)
        try model.transitionLifecycle(to: .interpreted)

        XCTAssertEqual(model.facetPresence(for: .artworkPlan), .invalidatedByReentry)

        try model.transitionFacetPresence(.artworkPlan, to: .current, by: .artworkPlanning)
        XCTAssertEqual(model.facetPresence(for: .artworkPlan), .current)
    }
}
