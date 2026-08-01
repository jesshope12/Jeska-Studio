//
//  GenerationEngine3VisualEvidenceFrameworkTests.swift
//  Jeska StudioTests
//
//  Unit tests for the Generation Engine 3 Visual Evidence Framework.
//  No analysis algorithms, Artistic Interpretation, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3VisualEvidenceFrameworkTests: XCTestCase {

    // MARK: - Fixtures

    private func makeContext(
        artworkID: String = "artwork-1",
        runID: String = "run-1",
        sourceID: String = "source-1",
        configID: String = "config-1",
        observationPassID: String = "obs-pass-1",
        evidencePassID: String = "evidence-pass-1"
    ) -> GenerationEngine3VisualEvidenceContext {
        GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            sourceIdentity: GenerationEngine3SourceIdentity(sourceID),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configID),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity(observationPassID),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity(evidencePassID)
        )
    }

    private func makeEvidence(
        id: String = "evidence-1",
        category: GenerationEngine3VisualEvidenceCategory = .structural,
        confidence: GenerationEngine3VisualEvidenceConfidence = .strong,
        context: GenerationEngine3VisualEvidenceContext? = nil,
        ordinal: UInt64 = 0,
        descriptor: String = "major-form-a",
        sourceObservationIdentifier: GenerationEngine3ObservationIdentifier? = nil
    ) -> GenerationEngine3VisualEvidence {
        GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier(id),
            category: category,
            confidence: confidence,
            context: context ?? makeContext(),
            ordinal: ordinal,
            descriptor: descriptor,
            sourceObservationIdentifier: sourceObservationIdentifier
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Visual Evidence creation

    func testVisualEvidenceCreation() {
        let context = makeContext()
        let sourceObservation = GenerationEngine3ObservationIdentifier("obs-1")
        let evidence = makeEvidence(
            context: context,
            ordinal: 3,
            sourceObservationIdentifier: sourceObservation
        )

        XCTAssertEqual(evidence.identifier, GenerationEngine3VisualEvidenceIdentifier("evidence-1"))
        XCTAssertEqual(evidence.category, .structural)
        XCTAssertEqual(evidence.confidence, .strong)
        XCTAssertEqual(evidence.context, context)
        XCTAssertEqual(evidence.ordinal, 3)
        XCTAssertEqual(evidence.descriptor, "major-form-a")
        XCTAssertEqual(evidence.sourceObservationIdentifier, sourceObservation)
        XCTAssertEqual(
            GenerationEngine3VisualEvidence.owningDomain,
            .visualAnalysis
        )
    }

    func testVisualEvidenceCategoryCatalogueMatchesVisualEvidenceModel() {
        let expected: [GenerationEngine3VisualEvidenceCategory] = [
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

        XCTAssertEqual(GenerationEngine3VisualEvidenceCategory.allCases, expected)
    }

    func testVisualEvidenceConfidenceCatalogue() {
        let expected: [GenerationEngine3VisualEvidenceConfidence] = [
            .strong,
            .moderate,
            .weak,
            .ambiguous,
            .conflicting,
        ]

        XCTAssertEqual(GenerationEngine3VisualEvidenceConfidence.allCases, expected)
    }

    // MARK: - Evidence identity

    func testVisualEvidenceIdentifierEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3VisualEvidenceIdentifier("evidence-a"),
            GenerationEngine3VisualEvidenceIdentifier("evidence-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3VisualEvidenceIdentifier("evidence-a"),
            GenerationEngine3VisualEvidenceIdentifier("evidence-b")
        )
    }

    func testVisualEvidencePassIdentityEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3VisualEvidencePassIdentity("pass-a"),
            GenerationEngine3VisualEvidencePassIdentity("pass-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3VisualEvidencePassIdentity("pass-a"),
            GenerationEngine3VisualEvidencePassIdentity("pass-b")
        )
    }

    func testVisualEvidenceIdentityDistinguishesRecords() {
        let left = makeEvidence(id: "evidence-a")
        let right = makeEvidence(id: "evidence-b")

        XCTAssertNotEqual(left, right)
        XCTAssertNotEqual(left.identifier, right.identifier)
    }

    func testVisualEvidenceContextFromCoreArtworkIdentity() throws {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-cam")
        )

        let context = try GenerationEngine3VisualEvidenceContext(
            coreIdentity: core,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-cam"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cam")
        )

        XCTAssertEqual(context.artworkIdentity, core.artworkIdentity)
        XCTAssertEqual(context.runIdentity, core.runIdentity)
        XCTAssertEqual(context.sourceIdentity, GenerationEngine3SourceIdentity("source-cam"))
        XCTAssertTrue(context.isOwnedBy(runIdentity: core.runIdentity))
        XCTAssertTrue(context.isLinked(to: GenerationEngine3SourceIdentity("source-cam")))
        XCTAssertTrue(
            context.preservesObservationLineage(
                of: GenerationEngine3ObservationPassIdentity("obs-pass-cam")
            )
        )
        XCTAssertTrue(
            context.belongs(to: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cam"))
        )
        XCTAssertEqual(
            GenerationEngine3VisualEvidenceContext.owningDomain,
            .visualAnalysis
        )
    }

    func testVisualEvidenceContextFromCoreArtworkIdentityRequiresSource() {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam")
        )

        XCTAssertThrowsError(
            try GenerationEngine3VisualEvidenceContext(
                coreIdentity: core,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
                observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-cam"),
                evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cam")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .missingRequiredFacet)
        }
    }

    // MARK: - Collection behaviour

    func testEmptyCollectionCreation() {
        let context = makeContext()
        let collection = GenerationEngine3VisualEvidenceCollection(context: context)

        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(collection.count, 0)
        XCTAssertEqual(collection.context, context)
        XCTAssertEqual(
            GenerationEngine3VisualEvidenceCollection.owningDomain,
            .visualAnalysis
        )
    }

    func testCollectionRecordCreatesEvidence() throws {
        var collection = GenerationEngine3VisualEvidenceCollection(context: makeContext())
        let sourceObservation = GenerationEngine3ObservationIdentifier("obs-structural-1")

        let first = try collection.record(
            identifier: GenerationEngine3VisualEvidenceIdentifier("evidence-1"),
            category: .structural,
            confidence: .strong,
            descriptor: "mass-a",
            sourceObservationIdentifier: sourceObservation
        )
        let second = try collection.record(
            identifier: GenerationEngine3VisualEvidenceIdentifier("evidence-2"),
            category: .colour,
            confidence: .moderate,
            descriptor: "colour-mass-b"
        )

        XCTAssertEqual(collection.count, 2)
        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(first.sourceObservationIdentifier, sourceObservation)
        XCTAssertNil(second.sourceObservationIdentifier)
        XCTAssertEqual(collection.evidence(for: first.identifier), first)
        XCTAssertTrue(collection.contains(identifier: second.identifier))
        XCTAssertEqual(collection.evidence(in: .colour), [second])
    }

    func testCollectionRejectsMismatchedContext() {
        var collection = GenerationEngine3VisualEvidenceCollection(
            context: makeContext(evidencePassID: "evidence-pass-1")
        )
        let foreign = makeEvidence(context: makeContext(evidencePassID: "evidence-pass-2"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertTrue(collection.isEmpty)
    }

    func testCollectionRejectsDuplicateIdentifier() throws {
        var collection = GenerationEngine3VisualEvidenceCollection(context: makeContext())
        try collection.record(
            identifier: GenerationEngine3VisualEvidenceIdentifier("evidence-dup"),
            category: .spatial,
            confidence: .weak,
            descriptor: "layer-a"
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3VisualEvidenceIdentifier("evidence-dup"),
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

    func testVisualEvidenceComparableOrdersByOrdinalThenIdentifier() {
        let context = makeContext()
        let a = makeEvidence(id: "evidence-b", context: context, ordinal: 1)
        let b = makeEvidence(id: "evidence-a", context: context, ordinal: 1)
        let c = makeEvidence(id: "evidence-z", context: context, ordinal: 0)

        XCTAssertTrue(c < a)
        XCTAssertTrue(c < b)
        XCTAssertTrue(b < a)
    }

    func testCollectionOrdersDeterministicallyRegardlessOfAppendOrder() throws {
        let context = makeContext()
        var collection = GenerationEngine3VisualEvidenceCollection(context: context)

        try collection.append(makeEvidence(id: "evidence-c", context: context, ordinal: 2))
        try collection.append(makeEvidence(id: "evidence-a", context: context, ordinal: 0))
        try collection.append(makeEvidence(id: "evidence-b", context: context, ordinal: 1))

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3VisualEvidenceIdentifier("evidence-a"),
                GenerationEngine3VisualEvidenceIdentifier("evidence-b"),
                GenerationEngine3VisualEvidenceIdentifier("evidence-c"),
            ]
        )
    }

    func testCollectionInitFromEvidenceOrdersDeterministically() throws {
        let context = makeContext()
        let collection = try GenerationEngine3VisualEvidenceCollection(
            context: context,
            evidence: [
                makeEvidence(id: "evidence-2", context: context, ordinal: 5),
                makeEvidence(id: "evidence-1", context: context, ordinal: 1),
            ]
        )

        XCTAssertEqual(
            collection.ordered.map(\.ordinal),
            [1, 5]
        )
    }

    // MARK: - Codable round-tripping

    func testVisualEvidenceCodableRoundTrip() throws {
        let original = makeEvidence(
            id: "evidence-rt",
            category: .similarity,
            confidence: .ambiguous,
            ordinal: 9,
            descriptor: "affinity-cluster",
            sourceObservationIdentifier: GenerationEngine3ObservationIdentifier("obs-rt")
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testVisualEvidenceContextCodableRoundTrip() throws {
        let original = makeContext(evidencePassID: "evidence-pass-rt")
        XCTAssertEqual(try roundTrip(original), original)
    }

    func testVisualEvidenceIdentifierCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3VisualEvidenceIdentifier("evidence-rt")),
            GenerationEngine3VisualEvidenceIdentifier("evidence-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3VisualEvidencePassIdentity("evidence-pass-rt")),
            GenerationEngine3VisualEvidencePassIdentity("evidence-pass-rt")
        )
    }

    func testVisualEvidenceCategoryAndConfidenceCodableRoundTrip() throws {
        for category in GenerationEngine3VisualEvidenceCategory.allCases {
            XCTAssertEqual(try roundTrip(category), category)
        }
        for confidence in GenerationEngine3VisualEvidenceConfidence.allCases {
            XCTAssertEqual(try roundTrip(confidence), confidence)
        }
    }

    func testVisualEvidenceCollectionCodableRoundTrip() throws {
        var original = GenerationEngine3VisualEvidenceCollection(context: makeContext())
        try original.record(
            identifier: GenerationEngine3VisualEvidenceIdentifier("evidence-1"),
            category: .texture,
            confidence: .moderate,
            descriptor: "surface-a"
        )
        try original.record(
            identifier: GenerationEngine3VisualEvidenceIdentifier("evidence-2"),
            category: .gradient,
            confidence: .weak,
            descriptor: "ramp-b",
            sourceObservationIdentifier: GenerationEngine3ObservationIdentifier("obs-2")
        )

        let decoded = try roundTrip(original)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.ordered.map(\.identifier), original.ordered.map(\.identifier))
    }

    func testVisualEvidenceEncodingIsDeterministic() throws {
        let evidence = makeEvidence(category: .integrity, confidence: .conflicting)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        let first = try encoder.encode(evidence)
        let second = try encoder.encode(evidence)

        XCTAssertEqual(first, second)
    }

    func testCollectionEncodingIsDeterministicForSameMembership() throws {
        let context = makeContext()
        var firstCollection = GenerationEngine3VisualEvidenceCollection(context: context)
        try firstCollection.append(makeEvidence(id: "evidence-b", context: context, ordinal: 1))
        try firstCollection.append(makeEvidence(id: "evidence-a", context: context, ordinal: 0))

        var secondCollection = GenerationEngine3VisualEvidenceCollection(context: context)
        try secondCollection.append(makeEvidence(id: "evidence-a", context: context, ordinal: 0))
        try secondCollection.append(makeEvidence(id: "evidence-b", context: context, ordinal: 1))

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        XCTAssertEqual(try encoder.encode(firstCollection), try encoder.encode(secondCollection))
    }

    // MARK: - Equality and hashing

    func testVisualEvidenceEqualityAndHashing() {
        let left = makeEvidence(id: "evidence-hash", ordinal: 2, descriptor: "same")
        let right = makeEvidence(id: "evidence-hash", ordinal: 2, descriptor: "same")
        let different = makeEvidence(id: "evidence-hash", ordinal: 2, descriptor: "other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3VisualEvidence>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testVisualEvidenceContextEqualityAndHashing() {
        let left = makeContext()
        let right = makeContext()
        let different = makeContext(evidencePassID: "evidence-pass-other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3VisualEvidenceContext>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testVisualEvidenceCollectionEqualityAndHashing() throws {
        let context = makeContext()

        var left = GenerationEngine3VisualEvidenceCollection(context: context)
        try left.record(
            identifier: GenerationEngine3VisualEvidenceIdentifier("evidence-1"),
            category: .hierarchical,
            confidence: .strong,
            descriptor: "nest-a"
        )

        var right = GenerationEngine3VisualEvidenceCollection(context: context)
        try right.record(
            identifier: GenerationEngine3VisualEvidenceIdentifier("evidence-1"),
            category: .hierarchical,
            confidence: .strong,
            descriptor: "nest-a"
        )

        var different = GenerationEngine3VisualEvidenceCollection(context: context)
        try different.record(
            identifier: GenerationEngine3VisualEvidenceIdentifier("evidence-2"),
            category: .scale,
            confidence: .weak,
            descriptor: "scale-band"
        )

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3VisualEvidenceCollection>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testIdentifierHashingIsConsistentWithEquality() {
        var evidenceIDs = Set<GenerationEngine3VisualEvidenceIdentifier>()
        evidenceIDs.insert(GenerationEngine3VisualEvidenceIdentifier("evidence-1"))
        evidenceIDs.insert(GenerationEngine3VisualEvidenceIdentifier("evidence-1"))
        evidenceIDs.insert(GenerationEngine3VisualEvidenceIdentifier("evidence-2"))
        XCTAssertEqual(evidenceIDs.count, 2)

        var passes = Set<GenerationEngine3VisualEvidencePassIdentity>()
        passes.insert(GenerationEngine3VisualEvidencePassIdentity("pass-1"))
        passes.insert(GenerationEngine3VisualEvidencePassIdentity("pass-1"))
        passes.insert(GenerationEngine3VisualEvidencePassIdentity("pass-2"))
        XCTAssertEqual(passes.count, 2)
    }

    // MARK: - Observation lineage preservation

    func testVisualEvidenceContextPreservesObservationPassLineage() {
        let observationContext = GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-lineage")
        )
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage")

        let context = GenerationEngine3VisualEvidenceContext(
            observationContext: observationContext,
            evidencePassIdentity: evidencePass
        )

        XCTAssertEqual(context.artworkIdentity, observationContext.artworkIdentity)
        XCTAssertEqual(context.runIdentity, observationContext.runIdentity)
        XCTAssertEqual(context.sourceIdentity, observationContext.sourceIdentity)
        XCTAssertEqual(context.configurationIdentity, observationContext.configurationIdentity)
        XCTAssertTrue(
            context.preservesObservationLineage(of: observationContext.observationPassIdentity)
        )
        XCTAssertTrue(context.belongs(to: evidencePass))
    }

    func testVisualEvidencePreservesSourceObservationIdentifierLineage() throws {
        let context = makeContext(observationPassID: "obs-pass-source")
        var collection = GenerationEngine3VisualEvidenceCollection(context: context)
        let observationID = GenerationEngine3ObservationIdentifier("obs.structural.mass-a")

        let evidence = try collection.record(
            identifier: GenerationEngine3VisualEvidenceIdentifier("evidence.structural.mass-a"),
            category: .structural,
            confidence: .moderate,
            descriptor: "structural.mass-a",
            sourceObservationIdentifier: observationID
        )

        XCTAssertEqual(evidence.sourceObservationIdentifier, observationID)
        XCTAssertTrue(
            evidence.context.preservesObservationLineage(
                of: GenerationEngine3ObservationPassIdentity("obs-pass-source")
            )
        )
        XCTAssertEqual(
            try roundTrip(evidence).sourceObservationIdentifier,
            observationID
        )
    }
}
