//
//  GenerationEngine3CanonicalArtworkModelTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Canonical Artwork Model core.
//  No generation behaviour is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3CanonicalArtworkModelTests: XCTestCase {

    // MARK: - Fixtures

    private func makeIdentity(
        artworkID: String = "artwork-1",
        runID: String = "run-1",
        postureID: String = "posture-1",
        sourceID: String? = nil
    ) -> GenerationEngine3CoreArtworkIdentity {
        GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity(postureID),
            sourceIdentity: sourceID.map(GenerationEngine3SourceIdentity.init)
        )
    }

    private func makeRun(
        runID: String = "run-1",
        artworkID: String = "artwork-1",
        postureID: String = "posture-1"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("config-1")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(postureID)
            )
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Model creation

    func testModelCreationStartsSourcedWithAbsentFacets() {
        let model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())

        XCTAssertEqual(model.lifecycleStage, .sourced)
        XCTAssertNil(model.provenanceLinkage)
        XCTAssertEqual(model.facets, GenerationEngine3CanonicalArtworkFacets())
        XCTAssertFalse(model.identity.hasSourceIdentity)
    }

    func testModelCreationFromRunOwnsMatchingIdentity() {
        let run = makeRun(runID: "run-owned", artworkID: "artwork-owned")
        let model = GenerationEngine3CanonicalArtworkModel(run: run)

        XCTAssertEqual(model.identity, run.coreArtworkIdentity)
        XCTAssertTrue(model.isOwnedBy(runIdentity: run.runIdentity))
        XCTAssertEqual(run.canonicalArtwork.identity, run.coreArtworkIdentity)
    }

    func testRunInitialisesOneCanonicalArtworkModel() {
        let run = makeRun()

        XCTAssertTrue(run.canonicalArtwork.isOwnedBy(runIdentity: run.runIdentity))
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .sourced)
        XCTAssertEqual(run.canonicalArtwork.identity, run.coreArtworkIdentity)
    }

    // MARK: - Identity ownership

    func testIdentityOwnershipIsStableAtCreation() {
        let identity = makeIdentity(artworkID: "artwork-stable", runID: "run-stable")
        let model = GenerationEngine3CanonicalArtworkModel(identity: identity)

        XCTAssertEqual(model.identity, identity)
        XCTAssertTrue(model.isOwnedBy(runIdentity: GenerationEngine3RunIdentity("run-stable")))
        XCTAssertFalse(model.isOwnedBy(runIdentity: GenerationEngine3RunIdentity("run-other")))
        XCTAssertTrue(model.identity.authors(artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-stable")))
    }

    func testSourceBindingUpdatesIdentityAndProvenanceLinkage() throws {
        var model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())
        let source = GenerationEngine3SourceIdentity("source-1")

        try model.bindSourceIdentity(source)

        XCTAssertEqual(model.identity.sourceIdentity, source)
        XCTAssertEqual(
            model.provenanceLinkage,
            GenerationEngine3SourceIdentityLinkage(source)
        )
        XCTAssertTrue(model.identity.isLinked(to: source))
        // Source Identity facet content remains unpopulated; presence stays absent.
        XCTAssertEqual(model.facets.sourceIdentity.presence, .absent)
    }

    // MARK: - Lifecycle storage

    func testLifecycleStorageRecordsArchitectureStages() throws {
        var model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())

        try model.transitionLifecycle(to: .admitted)
        XCTAssertEqual(model.lifecycleStage, .admitted)

        try model.transitionLifecycle(to: .understood)
        try model.transitionLifecycle(to: .interpreted)
        try model.transitionLifecycle(to: .planned)
        XCTAssertEqual(model.lifecycleStage, .planned)
    }

    func testRunLifecycleUpdateKeepsModelInSync() throws {
        var run = makeRun()

        try run.transitionLifecycle(to: .admitted)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .admitted)

        try run.transitionLifecycle(to: .understood)
        XCTAssertEqual(run.lifecycleStage, .understood)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .understood)
    }

    // MARK: - Typed facet ownership

    func testNamedFacetsMatchArchitecturalOwnership() {
        let model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())

        XCTAssertEqual(type(of: model.artworkPlan).slot, .artworkPlan)
        XCTAssertEqual(type(of: model.artworkPlan).owningDomain, .artworkPlanning)

        XCTAssertEqual(type(of: model.quality).slot, .qualityRecord)
        XCTAssertEqual(type(of: model.quality).owningDomain, .qualityValidation)

        XCTAssertEqual(type(of: model.region).slot, .regionDesign)
        XCTAssertEqual(type(of: model.region).owningDomain, .regionConstruction)

        XCTAssertEqual(type(of: model.annotation).slot, .labelPlan)
        XCTAssertEqual(type(of: model.annotation).owningDomain, .labelPlanning)

        XCTAssertEqual(type(of: model.publication).slot, .publicationReadiness)
        XCTAssertEqual(type(of: model.publication).owningDomain, .publication)

        XCTAssertEqual(type(of: model.sceneUnderstanding).owningDomain, .sceneUnderstanding)
        XCTAssertEqual(type(of: model.artisticIntent).owningDomain, .artisticInterpretation)
    }

    // MARK: - Equality

    func testEqualityMatchesEquivalentModels() {
        let identity = makeIdentity(sourceID: "source-1")
        let left = GenerationEngine3CanonicalArtworkModel(identity: identity)
        let right = GenerationEngine3CanonicalArtworkModel(identity: identity)

        XCTAssertEqual(left, right)
    }

    func testEqualityDistinguishesLifecycleAndProvenance() throws {
        var left = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())
        var right = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())

        try left.transitionLifecycle(to: .admitted)
        XCTAssertNotEqual(left, right)

        try right.transitionLifecycle(to: .admitted)
        XCTAssertEqual(left, right)

        try left.bindSourceIdentity(GenerationEngine3SourceIdentity("source-a"))
        XCTAssertNotEqual(left, right)
    }

    func testEqualityDistinguishesIdentityOwnership() {
        let left = GenerationEngine3CanonicalArtworkModel(
            identity: makeIdentity(runID: "run-a")
        )
        let right = GenerationEngine3CanonicalArtworkModel(
            identity: makeIdentity(runID: "run-b")
        )

        XCTAssertNotEqual(left, right)
    }

    // MARK: - Hashing

    func testHashingIsConsistentWithEquality() {
        let identity = makeIdentity(sourceID: "source-1")
        let left = GenerationEngine3CanonicalArtworkModel(identity: identity)
        let right = GenerationEngine3CanonicalArtworkModel(identity: identity)
        let different = GenerationEngine3CanonicalArtworkModel(
            identity: makeIdentity(runID: "run-other", sourceID: "source-1")
        )

        var set = Set<GenerationEngine3CanonicalArtworkModel>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
        XCTAssertTrue(set.contains(left))
        XCTAssertTrue(set.contains(different))
    }

    // MARK: - Codable

    func testModelCodableRoundTrip() throws {
        var model = GenerationEngine3CanonicalArtworkModel(
            identity: makeIdentity(
                artworkID: "artwork-persist",
                runID: "run-persist",
                postureID: "posture-persist"
            )
        )
        try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-persist"))
        try model.transitionLifecycle(to: .admitted)

        let decoded = try roundTrip(model)

        XCTAssertEqual(decoded, model)
        XCTAssertEqual(decoded.lifecycleStage, .admitted)
        XCTAssertEqual(decoded.identity.sourceIdentity, GenerationEngine3SourceIdentity("source-persist"))
        XCTAssertEqual(type(of: decoded.artworkPlan).owningDomain, .artworkPlanning)
        XCTAssertEqual(type(of: decoded.quality).owningDomain, .qualityValidation)
        XCTAssertEqual(type(of: decoded.region).owningDomain, .regionConstruction)
        XCTAssertEqual(type(of: decoded.annotation).owningDomain, .labelPlanning)
        XCTAssertEqual(type(of: decoded.publication).owningDomain, .publication)
        XCTAssertEqual(decoded.facets.artworkPlan.presence, .absent)
    }

    func testLifecycleStageCodableRoundTrip() throws {
        for stage in GenerationEngine3LifecycleStage.allCases {
            XCTAssertEqual(try roundTrip(stage), stage)
        }
    }

    func testCodableEncodingIsDeterministic() throws {
        let model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity(sourceID: "source-1"))
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        XCTAssertEqual(try encoder.encode(model), try encoder.encode(model))
    }

    // MARK: - Run integration

    func testRunSourceBindingKeepsModelProvenanceInSync() throws {
        var run = makeRun()
        let source = GenerationEngine3SourceIdentity("source-sync")

        try run.bindSourceIdentity(source)

        XCTAssertEqual(run.provenance.sourceIdentity, source)
        XCTAssertEqual(run.canonicalArtwork.identity.sourceIdentity, source)
        XCTAssertEqual(
            run.canonicalArtwork.provenanceLinkage,
            GenerationEngine3SourceIdentityLinkage(source)
        )
        XCTAssertEqual(run.coreArtworkIdentity, run.canonicalArtwork.identity)
    }
}
