//
//  GenerationEngine3ArtisticFindingsFrameworkTests.swift
//  Jeska StudioTests
//
//  Unit tests for the Generation Engine 3 Artistic Findings Framework.
//  No interpretation algorithms, Artistic Intent assembly, Artwork Planning,
//  or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ArtisticFindingsFrameworkTests: XCTestCase {

    // MARK: - Fixtures

    private func makeContext(
        artworkID: String = "artwork-1",
        runID: String = "run-1",
        sourceID: String = "source-1",
        configID: String = "config-1",
        evidencePassID: String = "evidence-pass-1",
        interpretationPassID: String = "interpretation-pass-1"
    ) -> GenerationEngine3ArtisticFindingContext {
        GenerationEngine3ArtisticFindingContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            sourceIdentity: GenerationEngine3SourceIdentity(sourceID),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configID),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity(evidencePassID),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)
        )
    }

    private func makeFinding(
        id: String = "finding-1",
        category: GenerationEngine3ArtisticFindingCategory = .significance,
        confidence: GenerationEngine3ArtisticFindingConfidence = .strong,
        context: GenerationEngine3ArtisticFindingContext? = nil,
        ordinal: UInt64 = 0,
        descriptor: String = "preserve-major-form",
        sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier? = nil
    ) -> GenerationEngine3ArtisticFinding {
        GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier(id),
            category: category,
            confidence: confidence,
            context: context ?? makeContext(),
            ordinal: ordinal,
            descriptor: descriptor,
            sourceEvidenceIdentifier: sourceEvidenceIdentifier
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Artistic Finding creation

    func testArtisticFindingCreation() {
        let context = makeContext()
        let sourceEvidence = GenerationEngine3VisualEvidenceIdentifier("evidence-1")
        let finding = makeFinding(
            context: context,
            ordinal: 3,
            sourceEvidenceIdentifier: sourceEvidence
        )

        XCTAssertEqual(finding.identifier, GenerationEngine3ArtisticFindingIdentifier("finding-1"))
        XCTAssertEqual(finding.category, .significance)
        XCTAssertEqual(finding.confidence, .strong)
        XCTAssertEqual(finding.context, context)
        XCTAssertEqual(finding.ordinal, 3)
        XCTAssertEqual(finding.descriptor, "preserve-major-form")
        XCTAssertEqual(finding.sourceEvidenceIdentifier, sourceEvidence)
        XCTAssertEqual(
            GenerationEngine3ArtisticFinding.owningDomain,
            .artisticInterpretation
        )
    }

    func testArtisticFindingCategoryCatalogueMatchesArchitecture() {
        let expected: [GenerationEngine3ArtisticFindingCategory] = [
            .significance,
            .preservation,
            .simplification,
            .detail,
            .structuralImportance,
            .emphasis,
            .fidelity,
            .confidence,
        ]

        XCTAssertEqual(GenerationEngine3ArtisticFindingCategory.allCases, expected)
    }

    func testArtisticFindingConfidenceCatalogue() {
        let expected: [GenerationEngine3ArtisticFindingConfidence] = [
            .strong,
            .moderate,
            .weak,
            .ambiguous,
            .conflicting,
        ]

        XCTAssertEqual(GenerationEngine3ArtisticFindingConfidence.allCases, expected)
    }

    // MARK: - Finding identity

    func testArtisticFindingIdentifierEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3ArtisticFindingIdentifier("finding-a"),
            GenerationEngine3ArtisticFindingIdentifier("finding-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3ArtisticFindingIdentifier("finding-a"),
            GenerationEngine3ArtisticFindingIdentifier("finding-b")
        )
    }

    func testArtisticInterpretationPassIdentityEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3ArtisticInterpretationPassIdentity("pass-a"),
            GenerationEngine3ArtisticInterpretationPassIdentity("pass-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3ArtisticInterpretationPassIdentity("pass-a"),
            GenerationEngine3ArtisticInterpretationPassIdentity("pass-b")
        )
    }

    func testArtisticFindingIdentityDistinguishesRecords() {
        let left = makeFinding(id: "finding-a")
        let right = makeFinding(id: "finding-b")

        XCTAssertNotEqual(left, right)
        XCTAssertNotEqual(left.identifier, right.identifier)
    }

    func testArtisticFindingContextFromCoreArtworkIdentity() throws {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-cam")
        )

        let context = try GenerationEngine3ArtisticFindingContext(
            coreIdentity: core,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cam"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-cam")
        )

        XCTAssertEqual(context.artworkIdentity, core.artworkIdentity)
        XCTAssertEqual(context.runIdentity, core.runIdentity)
        XCTAssertEqual(context.sourceIdentity, GenerationEngine3SourceIdentity("source-cam"))
        XCTAssertTrue(context.isOwnedBy(runIdentity: core.runIdentity))
        XCTAssertTrue(context.isLinked(to: GenerationEngine3SourceIdentity("source-cam")))
        XCTAssertTrue(
            context.preservesEvidenceLineage(
                of: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cam")
            )
        )
        XCTAssertTrue(
            context.belongs(
                to: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-cam")
            )
        )
        XCTAssertEqual(
            GenerationEngine3ArtisticFindingContext.owningDomain,
            .artisticInterpretation
        )
    }

    func testArtisticFindingContextFromCoreArtworkIdentityRequiresSource() {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam")
        )

        XCTAssertThrowsError(
            try GenerationEngine3ArtisticFindingContext(
                coreIdentity: core,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
                evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cam"),
                interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-cam")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artisticInterpretation)
            XCTAssertEqual(contract?.kind, .missingRequiredFacet)
        }
    }

    // MARK: - Collection behaviour

    func testEmptyCollectionCreation() {
        let context = makeContext()
        let collection = GenerationEngine3ArtisticFindingCollection(context: context)

        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(collection.count, 0)
        XCTAssertEqual(collection.context, context)
        XCTAssertEqual(
            GenerationEngine3ArtisticFindingCollection.owningDomain,
            .artisticInterpretation
        )
    }

    func testCollectionRecordCreatesFinding() throws {
        var collection = GenerationEngine3ArtisticFindingCollection(context: makeContext())
        let sourceEvidence = GenerationEngine3VisualEvidenceIdentifier("evidence-structural-1")

        let first = try collection.record(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "preserve-mass-a",
            sourceEvidenceIdentifier: sourceEvidence
        )
        let second = try collection.record(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding-2"),
            category: .simplification,
            confidence: .moderate,
            descriptor: "calm-noise-b"
        )

        XCTAssertEqual(collection.count, 2)
        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(first.sourceEvidenceIdentifier, sourceEvidence)
        XCTAssertNil(second.sourceEvidenceIdentifier)
        XCTAssertEqual(collection.finding(for: first.identifier), first)
        XCTAssertTrue(collection.contains(identifier: second.identifier))
        XCTAssertEqual(collection.findings(in: .simplification), [second])
    }

    func testCollectionRejectsMismatchedContext() {
        var collection = GenerationEngine3ArtisticFindingCollection(
            context: makeContext(interpretationPassID: "interpretation-pass-1")
        )
        let foreign = makeFinding(context: makeContext(interpretationPassID: "interpretation-pass-2"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artisticInterpretation)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertTrue(collection.isEmpty)
    }

    func testCollectionRejectsDuplicateIdentifier() throws {
        var collection = GenerationEngine3ArtisticFindingCollection(context: makeContext())
        try collection.record(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding-dup"),
            category: .detail,
            confidence: .weak,
            descriptor: "detail-a"
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3ArtisticFindingIdentifier("finding-dup"),
                category: .emphasis,
                confidence: .strong,
                descriptor: "emphasis-a"
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(collection.count, 1)
    }

    // MARK: - Deterministic ordering

    func testArtisticFindingComparableOrdersByOrdinalThenIdentifier() {
        let context = makeContext()
        let a = makeFinding(id: "finding-b", context: context, ordinal: 1)
        let b = makeFinding(id: "finding-a", context: context, ordinal: 1)
        let c = makeFinding(id: "finding-z", context: context, ordinal: 0)

        XCTAssertTrue(c < a)
        XCTAssertTrue(c < b)
        XCTAssertTrue(b < a)
    }

    func testCollectionOrdersDeterministicallyRegardlessOfAppendOrder() throws {
        let context = makeContext()
        var collection = GenerationEngine3ArtisticFindingCollection(context: context)

        try collection.append(makeFinding(id: "finding-c", context: context, ordinal: 2))
        try collection.append(makeFinding(id: "finding-a", context: context, ordinal: 0))
        try collection.append(makeFinding(id: "finding-b", context: context, ordinal: 1))

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3ArtisticFindingIdentifier("finding-a"),
                GenerationEngine3ArtisticFindingIdentifier("finding-b"),
                GenerationEngine3ArtisticFindingIdentifier("finding-c"),
            ]
        )
    }

    func testCollectionInitFromFindingsOrdersDeterministically() throws {
        let context = makeContext()
        let collection = try GenerationEngine3ArtisticFindingCollection(
            context: context,
            findings: [
                makeFinding(id: "finding-2", context: context, ordinal: 5),
                makeFinding(id: "finding-1", context: context, ordinal: 1),
            ]
        )

        XCTAssertEqual(
            collection.ordered.map(\.ordinal),
            [1, 5]
        )
    }

    // MARK: - Codable round-tripping

    func testArtisticFindingCodableRoundTrip() throws {
        let original = makeFinding(
            id: "finding-rt",
            category: .structuralImportance,
            confidence: .ambiguous,
            ordinal: 9,
            descriptor: "structure-priority",
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence-rt")
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testArtisticFindingContextCodableRoundTrip() throws {
        let original = makeContext(interpretationPassID: "interpretation-pass-rt")
        XCTAssertEqual(try roundTrip(original), original)
    }

    func testArtisticFindingIdentifierCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3ArtisticFindingIdentifier("finding-rt")),
            GenerationEngine3ArtisticFindingIdentifier("finding-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-rt")),
            GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-rt")
        )
    }

    func testArtisticFindingCategoryAndConfidenceCodableRoundTrip() throws {
        for category in GenerationEngine3ArtisticFindingCategory.allCases {
            XCTAssertEqual(try roundTrip(category), category)
        }
        for confidence in GenerationEngine3ArtisticFindingConfidence.allCases {
            XCTAssertEqual(try roundTrip(confidence), confidence)
        }
    }

    func testArtisticFindingCollectionCodableRoundTrip() throws {
        var original = GenerationEngine3ArtisticFindingCollection(context: makeContext())
        try original.record(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding-1"),
            category: .fidelity,
            confidence: .moderate,
            descriptor: "fidelity-a"
        )
        try original.record(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding-2"),
            category: .confidence,
            confidence: .weak,
            descriptor: "confidence-b",
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence-2")
        )

        let decoded = try roundTrip(original)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.ordered.map(\.identifier), original.ordered.map(\.identifier))
    }

    func testArtisticFindingEncodingIsDeterministic() throws {
        let finding = makeFinding(category: .emphasis, confidence: .conflicting)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        let first = try encoder.encode(finding)
        let second = try encoder.encode(finding)

        XCTAssertEqual(first, second)
    }

    func testCollectionEncodingIsDeterministicForSameMembership() throws {
        let context = makeContext()
        var firstCollection = GenerationEngine3ArtisticFindingCollection(context: context)
        try firstCollection.append(makeFinding(id: "finding-b", context: context, ordinal: 1))
        try firstCollection.append(makeFinding(id: "finding-a", context: context, ordinal: 0))

        var secondCollection = GenerationEngine3ArtisticFindingCollection(context: context)
        try secondCollection.append(makeFinding(id: "finding-a", context: context, ordinal: 0))
        try secondCollection.append(makeFinding(id: "finding-b", context: context, ordinal: 1))

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        XCTAssertEqual(try encoder.encode(firstCollection), try encoder.encode(secondCollection))
    }

    // MARK: - Equality and hashing

    func testArtisticFindingEqualityAndHashing() {
        let left = makeFinding(id: "finding-hash", ordinal: 2, descriptor: "same")
        let right = makeFinding(id: "finding-hash", ordinal: 2, descriptor: "same")
        let different = makeFinding(id: "finding-hash", ordinal: 2, descriptor: "other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3ArtisticFinding>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testArtisticFindingContextEqualityAndHashing() {
        let left = makeContext()
        let right = makeContext()
        let different = makeContext(interpretationPassID: "interpretation-pass-other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3ArtisticFindingContext>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testArtisticFindingCollectionEqualityAndHashing() throws {
        let context = makeContext()

        var left = GenerationEngine3ArtisticFindingCollection(context: context)
        try left.record(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "preserve-a"
        )

        var right = GenerationEngine3ArtisticFindingCollection(context: context)
        try right.record(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "preserve-a"
        )

        var different = GenerationEngine3ArtisticFindingCollection(context: context)
        try different.record(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding-2"),
            category: .simplification,
            confidence: .weak,
            descriptor: "simplify-b"
        )

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3ArtisticFindingCollection>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testIdentifierHashingIsConsistentWithEquality() {
        var findingIDs = Set<GenerationEngine3ArtisticFindingIdentifier>()
        findingIDs.insert(GenerationEngine3ArtisticFindingIdentifier("finding-1"))
        findingIDs.insert(GenerationEngine3ArtisticFindingIdentifier("finding-1"))
        findingIDs.insert(GenerationEngine3ArtisticFindingIdentifier("finding-2"))
        XCTAssertEqual(findingIDs.count, 2)

        var passes = Set<GenerationEngine3ArtisticInterpretationPassIdentity>()
        passes.insert(GenerationEngine3ArtisticInterpretationPassIdentity("pass-1"))
        passes.insert(GenerationEngine3ArtisticInterpretationPassIdentity("pass-1"))
        passes.insert(GenerationEngine3ArtisticInterpretationPassIdentity("pass-2"))
        XCTAssertEqual(passes.count, 2)
    }

    // MARK: - Visual Evidence lineage preservation

    func testArtisticFindingContextPreservesVisualEvidencePassLineage() {
        let evidenceContext = GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage")
        )
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage")

        let context = GenerationEngine3ArtisticFindingContext(
            evidenceContext: evidenceContext,
            interpretationPassIdentity: interpretationPass
        )

        XCTAssertEqual(context.artworkIdentity, evidenceContext.artworkIdentity)
        XCTAssertEqual(context.runIdentity, evidenceContext.runIdentity)
        XCTAssertEqual(context.sourceIdentity, evidenceContext.sourceIdentity)
        XCTAssertEqual(context.configurationIdentity, evidenceContext.configurationIdentity)
        XCTAssertTrue(
            context.preservesEvidenceLineage(of: evidenceContext.evidencePassIdentity)
        )
        XCTAssertTrue(context.belongs(to: interpretationPass))
    }

    func testArtisticFindingPreservesSourceEvidenceIdentifierLineage() throws {
        let context = makeContext(evidencePassID: "evidence-pass-source")
        var collection = GenerationEngine3ArtisticFindingCollection(context: context)
        let evidenceID = GenerationEngine3VisualEvidenceIdentifier("evidence.structural.mass-a")

        let finding = try collection.record(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding.preservation.mass-a"),
            category: .preservation,
            confidence: .moderate,
            descriptor: "preservation.mass-a",
            sourceEvidenceIdentifier: evidenceID
        )

        XCTAssertEqual(finding.sourceEvidenceIdentifier, evidenceID)
        XCTAssertTrue(
            finding.context.preservesEvidenceLineage(
                of: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-source")
            )
        )
        XCTAssertEqual(
            try roundTrip(finding).sourceEvidenceIdentifier,
            evidenceID
        )
    }
}
