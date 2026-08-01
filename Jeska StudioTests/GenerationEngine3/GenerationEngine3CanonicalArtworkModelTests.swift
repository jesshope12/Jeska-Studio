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

    func testModelCreationStartsSourcedWithArchitecturalPlaceholders() {
        let model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())

        XCTAssertEqual(model.lifecycleStage, .sourced)
        XCTAssertNil(model.provenanceLinkage)
        XCTAssertEqual(model.facets.all.count, GenerationEngine3FacetSlot.allCases.count)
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

    func testSourceBindingUpdatesIdentityAndProvenanceLinkage() {
        var model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())
        let source = GenerationEngine3SourceIdentity("source-1")

        model.bindSourceIdentity(source)

        XCTAssertEqual(model.identity.sourceIdentity, source)
        XCTAssertEqual(
            model.provenanceLinkage,
            GenerationEngine3SourceIdentityLinkage(source)
        )
        XCTAssertTrue(model.identity.isLinked(to: source))
    }

    // MARK: - Lifecycle storage

    func testLifecycleStorageRecordsArchitectureStages() {
        var model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())

        model.updateLifecycle(to: .admitted)
        XCTAssertEqual(model.lifecycleStage, .admitted)

        model.updateLifecycle(to: .planned)
        XCTAssertEqual(model.lifecycleStage, .planned)

        model.updateLifecycle(to: .validated)
        XCTAssertEqual(model.lifecycleStage, .validated)
    }

    func testRunLifecycleUpdateKeepsModelInSync() {
        var run = makeRun()

        run.updateLifecycle(to: .admitted)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .admitted)

        run.updateLifecycle(to: .understood)
        XCTAssertEqual(run.lifecycleStage, .understood)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .understood)
    }

    // MARK: - Placeholder ownership

    func testNamedPlaceholdersMatchArchitecturalOwnership() {
        let model = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())

        XCTAssertEqual(model.artworkPlan.slot, .artworkPlan)
        XCTAssertEqual(model.artworkPlan.owningDomain, .artworkPlanning)

        XCTAssertEqual(model.qualityRecord.slot, .qualityRecord)
        XCTAssertEqual(model.qualityRecord.owningDomain, .qualityValidation)

        XCTAssertEqual(model.regionModel.slot, .regionDesign)
        XCTAssertEqual(model.regionModel.owningDomain, .regionConstruction)

        XCTAssertEqual(model.annotation.slot, .labelPlan)
        XCTAssertEqual(model.annotation.owningDomain, .labelPlanning)

        XCTAssertEqual(model.publication.slot, .publicationReadiness)
        XCTAssertEqual(model.publication.owningDomain, .publication)
    }

    func testFacetCatalogueCoversEveryArchitecturalSlotExactlyOnce() {
        let placeholders = GenerationEngine3CanonicalArtworkFacetPlaceholders.architecturalDefaults()
        let slots = placeholders.all.map(\.slot)

        XCTAssertEqual(Set(slots).count, GenerationEngine3FacetSlot.allCases.count)
        XCTAssertEqual(slots, GenerationEngine3FacetSlot.allCases)
    }

    func testPlaceholderLookupBySlotAndOwner() {
        let placeholders = GenerationEngine3CanonicalArtworkFacetPlaceholders.architecturalDefaults()

        XCTAssertEqual(
            placeholders.placeholder(for: .sourceIdentity).owningDomain,
            .import
        )
        XCTAssertEqual(
            placeholders.placeholder(ownedBy: .sceneUnderstanding)?.slot,
            .sceneUnderstanding
        )
        XCTAssertEqual(
            placeholders.placeholder(ownedBy: .geometryRefinement)?.slot,
            .geometry
        )
        XCTAssertNil(placeholders.placeholder(ownedBy: .visualAnalysis))
        XCTAssertNil(placeholders.placeholder(ownedBy: .artworkAuthoring))
    }

    // MARK: - Equality

    func testEqualityMatchesEquivalentModels() {
        let identity = makeIdentity(sourceID: "source-1")
        let left = GenerationEngine3CanonicalArtworkModel(identity: identity)
        let right = GenerationEngine3CanonicalArtworkModel(identity: identity)

        XCTAssertEqual(left, right)
    }

    func testEqualityDistinguishesLifecycleAndProvenance() {
        var left = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())
        var right = GenerationEngine3CanonicalArtworkModel(identity: makeIdentity())

        left.updateLifecycle(to: .admitted)
        XCTAssertNotEqual(left, right)

        right.updateLifecycle(to: .admitted)
        XCTAssertEqual(left, right)

        left.bindSourceIdentity(GenerationEngine3SourceIdentity("source-a"))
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

    // MARK: - Codable

    func testModelCodableRoundTrip() throws {
        var model = GenerationEngine3CanonicalArtworkModel(
            identity: makeIdentity(
                artworkID: "artwork-persist",
                runID: "run-persist",
                postureID: "posture-persist"
            )
        )
        model.updateLifecycle(to: .planned)
        model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-persist"))

        let decoded = try roundTrip(model)

        XCTAssertEqual(decoded, model)
        XCTAssertEqual(decoded.lifecycleStage, .planned)
        XCTAssertEqual(decoded.identity.sourceIdentity, GenerationEngine3SourceIdentity("source-persist"))
        XCTAssertEqual(decoded.artworkPlan.owningDomain, .artworkPlanning)
        XCTAssertEqual(decoded.qualityRecord.owningDomain, .qualityValidation)
        XCTAssertEqual(decoded.regionModel.owningDomain, .regionConstruction)
        XCTAssertEqual(decoded.annotation.owningDomain, .labelPlanning)
        XCTAssertEqual(decoded.publication.owningDomain, .publication)
    }

    func testFacetPlaceholdersCodableRoundTrip() throws {
        let original = GenerationEngine3CanonicalArtworkFacetPlaceholders.architecturalDefaults()
        let decoded = try roundTrip(original)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.all.count, GenerationEngine3FacetSlot.allCases.count)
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

    func testRunSourceBindingKeepsModelProvenanceInSync() {
        var run = makeRun()
        let source = GenerationEngine3SourceIdentity("source-sync")

        run.bindSourceIdentity(source)

        XCTAssertEqual(run.provenance.sourceIdentity, source)
        XCTAssertEqual(run.canonicalArtwork.identity.sourceIdentity, source)
        XCTAssertEqual(
            run.canonicalArtwork.provenanceLinkage,
            GenerationEngine3SourceIdentityLinkage(source)
        )
        XCTAssertEqual(run.coreArtworkIdentity, run.canonicalArtwork.identity)
    }
}
