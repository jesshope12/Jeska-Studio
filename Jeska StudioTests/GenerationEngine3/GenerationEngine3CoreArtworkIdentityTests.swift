//
//  GenerationEngine3CoreArtworkIdentityTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Core Artwork Identity.
//  No generation behaviour is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3CoreArtworkIdentityTests: XCTestCase {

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

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Creation

    func testIdentityCreationWithoutSource() {
        let identity = makeIdentity()

        XCTAssertEqual(identity.artworkIdentity, GenerationEngine3ArtworkIdentity("artwork-1"))
        XCTAssertEqual(identity.runIdentity, GenerationEngine3RunIdentity("run-1"))
        XCTAssertEqual(
            identity.enginePostureIdentity,
            GenerationEngine3EnginePostureIdentity("posture-1")
        )
        XCTAssertNil(identity.sourceIdentity)
        XCTAssertFalse(identity.hasSourceIdentity)
    }

    func testIdentityCreationWithSource() {
        let identity = makeIdentity(sourceID: "source-1")

        XCTAssertEqual(identity.sourceIdentity, GenerationEngine3SourceIdentity("source-1"))
        XCTAssertTrue(identity.hasSourceIdentity)
    }

    func testAtomicIdentityCreation() {
        let artwork = GenerationEngine3ArtworkIdentity("artwork-a")
        let run = GenerationEngine3RunIdentity("run-a")
        let posture = GenerationEngine3EnginePostureIdentity("posture-a")
        let source = GenerationEngine3SourceIdentity("source-a")
        let linkage = GenerationEngine3SourceIdentityLinkage(source)

        XCTAssertEqual(artwork, GenerationEngine3ArtworkIdentity("artwork-a"))
        XCTAssertEqual(run, GenerationEngine3RunIdentity("run-a"))
        XCTAssertEqual(posture, GenerationEngine3EnginePostureIdentity("posture-a"))
        XCTAssertEqual(source, GenerationEngine3SourceIdentity("source-a"))
        XCTAssertEqual(linkage.sourceIdentity, source)
    }

    // MARK: - Equality

    func testEqualityMatchesEquivalentIdentities() {
        let left = makeIdentity(sourceID: "source-1")
        let right = makeIdentity(sourceID: "source-1")

        XCTAssertEqual(left, right)
    }

    func testEqualityDistinguishesArtworkIdentity() {
        let left = makeIdentity(artworkID: "artwork-a")
        let right = makeIdentity(artworkID: "artwork-b")

        XCTAssertNotEqual(left, right)
    }

    func testEqualityDistinguishesRunIdentity() {
        let left = makeIdentity(runID: "run-a")
        let right = makeIdentity(runID: "run-b")

        XCTAssertNotEqual(left, right)
    }

    func testEqualityDistinguishesEnginePostureIdentity() {
        let left = makeIdentity(postureID: "posture-a")
        let right = makeIdentity(postureID: "posture-b")

        XCTAssertNotEqual(left, right)
    }

    func testEqualityDistinguishesSourceIdentity() {
        let unbound = makeIdentity()
        let bound = makeIdentity(sourceID: "source-1")
        let other = makeIdentity(sourceID: "source-2")

        XCTAssertNotEqual(unbound, bound)
        XCTAssertNotEqual(bound, other)
    }

    func testAtomicIdentityEquality() {
        XCTAssertEqual(
            GenerationEngine3ArtworkIdentity("same"),
            GenerationEngine3ArtworkIdentity("same")
        )
        XCTAssertNotEqual(
            GenerationEngine3ArtworkIdentity("a"),
            GenerationEngine3ArtworkIdentity("b")
        )
        XCTAssertEqual(
            GenerationEngine3SourceIdentity("same"),
            GenerationEngine3SourceIdentity("same")
        )
        XCTAssertNotEqual(
            GenerationEngine3SourceIdentity("a"),
            GenerationEngine3SourceIdentity("b")
        )
        XCTAssertEqual(
            GenerationEngine3SourceIdentityLinkage(GenerationEngine3SourceIdentity("same")),
            GenerationEngine3SourceIdentityLinkage(GenerationEngine3SourceIdentity("same"))
        )
    }

    // MARK: - Hashing

    func testHashingIsConsistentWithEquality() {
        let left = makeIdentity(sourceID: "source-1")
        let right = makeIdentity(sourceID: "source-1")
        let different = makeIdentity(sourceID: "source-2")

        var set = Set<GenerationEngine3CoreArtworkIdentity>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
        XCTAssertTrue(set.contains(left))
        XCTAssertTrue(set.contains(different))
    }

    func testAtomicIdentityHashing() {
        var artworks = Set<GenerationEngine3ArtworkIdentity>()
        artworks.insert(GenerationEngine3ArtworkIdentity("artwork-1"))
        artworks.insert(GenerationEngine3ArtworkIdentity("artwork-1"))
        artworks.insert(GenerationEngine3ArtworkIdentity("artwork-2"))
        XCTAssertEqual(artworks.count, 2)

        var sources = Set<GenerationEngine3SourceIdentity>()
        sources.insert(GenerationEngine3SourceIdentity("source-1"))
        sources.insert(GenerationEngine3SourceIdentity("source-1"))
        sources.insert(GenerationEngine3SourceIdentity("source-2"))
        XCTAssertEqual(sources.count, 2)

        var runs = Set<GenerationEngine3RunIdentity>()
        runs.insert(GenerationEngine3RunIdentity("run-1"))
        runs.insert(GenerationEngine3RunIdentity("run-1"))
        XCTAssertEqual(runs.count, 1)
    }

    // MARK: - Codable

    func testCoreArtworkIdentityCodableRoundTripWithoutSource() throws {
        let original = makeIdentity()
        let decoded = try roundTrip(original)

        XCTAssertEqual(decoded, original)
        XCTAssertNil(decoded.sourceIdentity)
    }

    func testCoreArtworkIdentityCodableRoundTripWithSource() throws {
        let original = makeIdentity(
            artworkID: "artwork-persist",
            runID: "run-persist",
            postureID: "posture-persist",
            sourceID: "source-persist"
        )
        let decoded = try roundTrip(original)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.sourceIdentity, GenerationEngine3SourceIdentity("source-persist"))
    }

    func testAtomicIdentityCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3ArtworkIdentity("artwork-rt")),
            GenerationEngine3ArtworkIdentity("artwork-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3RunIdentity("run-rt")),
            GenerationEngine3RunIdentity("run-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3EnginePostureIdentity("posture-rt")),
            GenerationEngine3EnginePostureIdentity("posture-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3ConfigurationIdentity("config-rt")),
            GenerationEngine3ConfigurationIdentity("config-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3SourceIdentity("source-rt")),
            GenerationEngine3SourceIdentity("source-rt")
        )

        let linkage = GenerationEngine3SourceIdentityLinkage(
            GenerationEngine3SourceIdentity("source-rt")
        )
        XCTAssertEqual(try roundTrip(linkage), linkage)
    }

    func testProvenanceCodableRoundTrip() throws {
        let original = GenerationEngine3Provenance(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-p"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-p"),
            sourceIdentityLinkage: GenerationEngine3SourceIdentityLinkage(
                GenerationEngine3SourceIdentity("source-p")
            )
        )
        let decoded = try roundTrip(original)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.sourceIdentity, GenerationEngine3SourceIdentity("source-p"))
    }

    func testCodableEncodingIsDeterministic() throws {
        let identity = makeIdentity(sourceID: "source-1")
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        let first = try encoder.encode(identity)
        let second = try encoder.encode(identity)

        XCTAssertEqual(first, second)
    }

    // MARK: - Relationship integrity

    func testBindingSourceIdentityReturnsNewValueAndPreservesOwnership() {
        let original = makeIdentity()
        let source = GenerationEngine3SourceIdentity("source-bound")

        let bound = original.binding(sourceIdentity: source)

        XCTAssertFalse(original.hasSourceIdentity)
        XCTAssertTrue(bound.hasSourceIdentity)
        XCTAssertEqual(bound.sourceIdentity, source)
        XCTAssertEqual(bound.artworkIdentity, original.artworkIdentity)
        XCTAssertEqual(bound.runIdentity, original.runIdentity)
        XCTAssertEqual(bound.enginePostureIdentity, original.enginePostureIdentity)
        XCTAssertNotEqual(original, bound)
    }

    func testOwnershipRelationshipIntegrity() {
        let identity = makeIdentity(artworkID: "artwork-own", runID: "run-own")

        XCTAssertTrue(identity.isOwnedBy(runIdentity: GenerationEngine3RunIdentity("run-own")))
        XCTAssertFalse(identity.isOwnedBy(runIdentity: GenerationEngine3RunIdentity("run-other")))
        XCTAssertTrue(identity.authors(artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-own")))
        XCTAssertFalse(identity.authors(artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-other")))
    }

    func testSourceLinkageRelationshipIntegrity() {
        let source = GenerationEngine3SourceIdentity("source-link")
        let identity = makeIdentity(sourceID: "source-link")
        let linkage = GenerationEngine3SourceIdentityLinkage(source)

        XCTAssertTrue(identity.isLinked(to: source))
        XCTAssertFalse(identity.isLinked(to: GenerationEngine3SourceIdentity("source-other")))
        XCTAssertEqual(linkage.sourceIdentity, source)
        XCTAssertTrue(makeIdentity().isLinked(to: source) == false)
    }

    func testDistinctRunsDoNotShareModelIdentity() {
        let runA = makeIdentity(runID: "run-a")
        let runB = makeIdentity(runID: "run-b")

        XCTAssertNotEqual(runA, runB)
        XCTAssertFalse(runA.isOwnedBy(runIdentity: runB.runIdentity))
        XCTAssertTrue(runA.authors(artworkIdentity: runB.artworkIdentity))
    }

    func testRunIntegrationPreservesCoreArtworkIdentityRelationships() throws {
        var run = GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("run-integration"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("config-integration")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-integration"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-integration")
            )
        )

        XCTAssertTrue(run.coreArtworkIdentity.isOwnedBy(runIdentity: run.runIdentity))
        XCTAssertFalse(run.coreArtworkIdentity.hasSourceIdentity)

        let source = GenerationEngine3SourceIdentity("source-integration")
        try run.bindSourceIdentity(source)

        XCTAssertTrue(run.coreArtworkIdentity.hasSourceIdentity)
        XCTAssertTrue(run.coreArtworkIdentity.isLinked(to: source))
        XCTAssertEqual(run.provenance.sourceIdentity, source)
        XCTAssertEqual(
            run.coreArtworkIdentity,
            GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-integration"),
                runIdentity: GenerationEngine3RunIdentity("run-integration"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-integration"),
                sourceIdentity: source
            )
        )
    }
}
