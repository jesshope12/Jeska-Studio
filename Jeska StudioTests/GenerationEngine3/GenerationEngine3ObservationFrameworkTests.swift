//
//  GenerationEngine3ObservationFrameworkTests.swift
//  Jeska StudioTests
//
//  Unit tests for the Generation Engine 3 Observation Framework.
//  No image analysis, observation algorithms, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ObservationFrameworkTests: XCTestCase {

    // MARK: - Fixtures

    private func makeContext(
        artworkID: String = "artwork-1",
        runID: String = "run-1",
        sourceID: String = "source-1",
        configID: String = "config-1",
        passID: String = "pass-1"
    ) -> GenerationEngine3ObservationContext {
        GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            sourceIdentity: GenerationEngine3SourceIdentity(sourceID),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configID),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity(passID)
        )
    }

    private func makeObservation(
        id: String = "obs-1",
        category: GenerationEngine3ObservationCategory = .structural,
        confidence: GenerationEngine3ObservationConfidence = .strong,
        context: GenerationEngine3ObservationContext? = nil,
        ordinal: UInt64 = 0,
        descriptor: String = "major-form-a"
    ) -> GenerationEngine3Observation {
        GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier(id),
            category: category,
            confidence: confidence,
            context: context ?? makeContext(),
            ordinal: ordinal,
            descriptor: descriptor
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Observation creation

    func testObservationCreation() {
        let context = makeContext()
        let observation = makeObservation(context: context, ordinal: 3)

        XCTAssertEqual(observation.identifier, GenerationEngine3ObservationIdentifier("obs-1"))
        XCTAssertEqual(observation.category, .structural)
        XCTAssertEqual(observation.confidence, .strong)
        XCTAssertEqual(observation.context, context)
        XCTAssertEqual(observation.ordinal, 3)
        XCTAssertEqual(observation.descriptor, "major-form-a")
        XCTAssertEqual(
            GenerationEngine3Observation.owningDomain,
            .sceneUnderstanding
        )
    }

    func testObservationCategoryCatalogueMatchesVisualEvidenceFamilies() {
        let expected: [GenerationEngine3ObservationCategory] = [
            .structural,
            .colour,
            .spatial,
            .boundary,
            .continuity,
            .texture,
            .gradient,
            .saliency,
            .similarity,
            .hierarchical,
            .scale,
            .confidence,
            .integrity,
        ]

        XCTAssertEqual(GenerationEngine3ObservationCategory.allCases, expected)
    }

    func testObservationConfidenceCatalogue() {
        let expected: [GenerationEngine3ObservationConfidence] = [
            .strong,
            .moderate,
            .weak,
            .ambiguous,
            .conflicting,
        ]

        XCTAssertEqual(GenerationEngine3ObservationConfidence.allCases, expected)
    }

    // MARK: - Observation identity

    func testObservationIdentifierEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3ObservationIdentifier("obs-a"),
            GenerationEngine3ObservationIdentifier("obs-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3ObservationIdentifier("obs-a"),
            GenerationEngine3ObservationIdentifier("obs-b")
        )
    }

    func testObservationPassIdentityEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3ObservationPassIdentity("pass-a"),
            GenerationEngine3ObservationPassIdentity("pass-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3ObservationPassIdentity("pass-a"),
            GenerationEngine3ObservationPassIdentity("pass-b")
        )
    }

    func testObservationIdentityDistinguishesRecords() {
        let left = makeObservation(id: "obs-a")
        let right = makeObservation(id: "obs-b")

        XCTAssertNotEqual(left, right)
        XCTAssertNotEqual(left.identifier, right.identifier)
    }

    func testObservationContextFromCoreArtworkIdentity() throws {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-cam")
        )

        let context = try GenerationEngine3ObservationContext(
            coreIdentity: core,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-cam")
        )

        XCTAssertEqual(context.artworkIdentity, core.artworkIdentity)
        XCTAssertEqual(context.runIdentity, core.runIdentity)
        XCTAssertEqual(context.sourceIdentity, GenerationEngine3SourceIdentity("source-cam"))
        XCTAssertTrue(context.isOwnedBy(runIdentity: core.runIdentity))
        XCTAssertTrue(context.isLinked(to: GenerationEngine3SourceIdentity("source-cam")))
        XCTAssertTrue(context.belongs(to: GenerationEngine3ObservationPassIdentity("pass-cam")))
        XCTAssertEqual(
            GenerationEngine3ObservationContext.owningDomain,
            .sceneUnderstanding
        )
    }

    func testObservationContextFromCoreArtworkIdentityRequiresSource() {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam")
        )

        XCTAssertThrowsError(
            try GenerationEngine3ObservationContext(
                coreIdentity: core,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
                observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-cam")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .sceneUnderstanding)
            XCTAssertEqual(contract?.kind, .missingRequiredFacet)
        }
    }

    // MARK: - Collection behaviour

    func testEmptyCollectionCreation() {
        let context = makeContext()
        let collection = GenerationEngine3ObservationCollection(context: context)

        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(collection.count, 0)
        XCTAssertEqual(collection.context, context)
        XCTAssertEqual(
            GenerationEngine3ObservationCollection.owningDomain,
            .sceneUnderstanding
        )
    }

    func testCollectionRecordCreatesObservations() throws {
        var collection = GenerationEngine3ObservationCollection(context: makeContext())

        let first = try collection.record(
            identifier: GenerationEngine3ObservationIdentifier("obs-1"),
            category: .structural,
            confidence: .strong,
            descriptor: "mass-a"
        )
        let second = try collection.record(
            identifier: GenerationEngine3ObservationIdentifier("obs-2"),
            category: .colour,
            confidence: .moderate,
            descriptor: "colour-mass-b"
        )

        XCTAssertEqual(collection.count, 2)
        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(collection.observation(for: first.identifier), first)
        XCTAssertTrue(collection.contains(identifier: second.identifier))
        XCTAssertEqual(collection.observations(in: .colour), [second])
    }

    func testCollectionRejectsMismatchedContext() {
        var collection = GenerationEngine3ObservationCollection(context: makeContext(passID: "pass-1"))
        let foreign = makeObservation(context: makeContext(passID: "pass-2"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .sceneUnderstanding)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertTrue(collection.isEmpty)
    }

    func testCollectionRejectsDuplicateIdentifier() throws {
        var collection = GenerationEngine3ObservationCollection(context: makeContext())
        try collection.record(
            identifier: GenerationEngine3ObservationIdentifier("obs-dup"),
            category: .spatial,
            confidence: .weak,
            descriptor: "layer-a"
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3ObservationIdentifier("obs-dup"),
                category: .boundary,
                confidence: .strong,
                descriptor: "edge-a"
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(collection.count, 1)
    }

    // MARK: - Deterministic ordering

    func testObservationComparableOrdersByOrdinalThenIdentifier() {
        let context = makeContext()
        let a = makeObservation(id: "obs-b", context: context, ordinal: 1)
        let b = makeObservation(id: "obs-a", context: context, ordinal: 1)
        let c = makeObservation(id: "obs-z", context: context, ordinal: 0)

        XCTAssertTrue(c < a)
        XCTAssertTrue(c < b)
        XCTAssertTrue(b < a)
    }

    func testCollectionOrdersDeterministicallyRegardlessOfAppendOrder() throws {
        let context = makeContext()
        var collection = GenerationEngine3ObservationCollection(context: context)

        try collection.append(makeObservation(id: "obs-c", context: context, ordinal: 2))
        try collection.append(makeObservation(id: "obs-a", context: context, ordinal: 0))
        try collection.append(makeObservation(id: "obs-b", context: context, ordinal: 1))

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3ObservationIdentifier("obs-a"),
                GenerationEngine3ObservationIdentifier("obs-b"),
                GenerationEngine3ObservationIdentifier("obs-c"),
            ]
        )
    }

    func testCollectionInitFromObservationsOrdersDeterministically() throws {
        let context = makeContext()
        let collection = try GenerationEngine3ObservationCollection(
            context: context,
            observations: [
                makeObservation(id: "obs-2", context: context, ordinal: 5),
                makeObservation(id: "obs-1", context: context, ordinal: 1),
            ]
        )

        XCTAssertEqual(
            collection.ordered.map(\.ordinal),
            [1, 5]
        )
    }

    // MARK: - Codable round-tripping

    func testObservationCodableRoundTrip() throws {
        let original = makeObservation(
            id: "obs-rt",
            category: .similarity,
            confidence: .ambiguous,
            ordinal: 9,
            descriptor: "affinity-cluster"
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testObservationContextCodableRoundTrip() throws {
        let original = makeContext(passID: "pass-rt")
        XCTAssertEqual(try roundTrip(original), original)
    }

    func testObservationIdentifierCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3ObservationIdentifier("obs-rt")),
            GenerationEngine3ObservationIdentifier("obs-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3ObservationPassIdentity("pass-rt")),
            GenerationEngine3ObservationPassIdentity("pass-rt")
        )
    }

    func testObservationCategoryAndConfidenceCodableRoundTrip() throws {
        for category in GenerationEngine3ObservationCategory.allCases {
            XCTAssertEqual(try roundTrip(category), category)
        }
        for confidence in GenerationEngine3ObservationConfidence.allCases {
            XCTAssertEqual(try roundTrip(confidence), confidence)
        }
    }

    func testObservationCollectionCodableRoundTrip() throws {
        var original = GenerationEngine3ObservationCollection(context: makeContext())
        try original.record(
            identifier: GenerationEngine3ObservationIdentifier("obs-1"),
            category: .texture,
            confidence: .moderate,
            descriptor: "surface-a"
        )
        try original.record(
            identifier: GenerationEngine3ObservationIdentifier("obs-2"),
            category: .gradient,
            confidence: .weak,
            descriptor: "ramp-b"
        )

        let decoded = try roundTrip(original)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.ordered.map(\.identifier), original.ordered.map(\.identifier))
    }

    func testObservationEncodingIsDeterministic() throws {
        let observation = makeObservation(category: .integrity, confidence: .conflicting)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        let first = try encoder.encode(observation)
        let second = try encoder.encode(observation)

        XCTAssertEqual(first, second)
    }

    func testCollectionEncodingIsDeterministicForSameMembership() throws {
        let context = makeContext()
        var firstCollection = GenerationEngine3ObservationCollection(context: context)
        try firstCollection.append(makeObservation(id: "obs-b", context: context, ordinal: 1))
        try firstCollection.append(makeObservation(id: "obs-a", context: context, ordinal: 0))

        var secondCollection = GenerationEngine3ObservationCollection(context: context)
        try secondCollection.append(makeObservation(id: "obs-a", context: context, ordinal: 0))
        try secondCollection.append(makeObservation(id: "obs-b", context: context, ordinal: 1))

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        XCTAssertEqual(try encoder.encode(firstCollection), try encoder.encode(secondCollection))
    }

    // MARK: - Equality and hashing

    func testObservationEqualityAndHashing() {
        let left = makeObservation(id: "obs-hash", ordinal: 2, descriptor: "same")
        let right = makeObservation(id: "obs-hash", ordinal: 2, descriptor: "same")
        let different = makeObservation(id: "obs-hash", ordinal: 2, descriptor: "other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3Observation>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testObservationContextEqualityAndHashing() {
        let left = makeContext()
        let right = makeContext()
        let different = makeContext(passID: "pass-other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3ObservationContext>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testObservationCollectionEqualityAndHashing() throws {
        let context = makeContext()

        var left = GenerationEngine3ObservationCollection(context: context)
        try left.record(
            identifier: GenerationEngine3ObservationIdentifier("obs-1"),
            category: .hierarchical,
            confidence: .strong,
            descriptor: "nest-a"
        )

        var right = GenerationEngine3ObservationCollection(context: context)
        try right.record(
            identifier: GenerationEngine3ObservationIdentifier("obs-1"),
            category: .hierarchical,
            confidence: .strong,
            descriptor: "nest-a"
        )

        var different = GenerationEngine3ObservationCollection(context: context)
        try different.record(
            identifier: GenerationEngine3ObservationIdentifier("obs-2"),
            category: .scale,
            confidence: .weak,
            descriptor: "scale-band"
        )

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3ObservationCollection>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testIdentifierHashingIsConsistentWithEquality() {
        var observations = Set<GenerationEngine3ObservationIdentifier>()
        observations.insert(GenerationEngine3ObservationIdentifier("obs-1"))
        observations.insert(GenerationEngine3ObservationIdentifier("obs-1"))
        observations.insert(GenerationEngine3ObservationIdentifier("obs-2"))
        XCTAssertEqual(observations.count, 2)

        var passes = Set<GenerationEngine3ObservationPassIdentity>()
        passes.insert(GenerationEngine3ObservationPassIdentity("pass-1"))
        passes.insert(GenerationEngine3ObservationPassIdentity("pass-1"))
        passes.insert(GenerationEngine3ObservationPassIdentity("pass-2"))
        XCTAssertEqual(passes.count, 2)
    }
}
