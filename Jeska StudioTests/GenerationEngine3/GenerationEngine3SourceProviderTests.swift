//
//  GenerationEngine3SourceProviderTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Source Providers.
//  No decoding, pixel access, or generation behaviour is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SourceProviderTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRasterProvider(
        reference: String = "fixture-raster-1",
        identity: String = "rasterImage:fixture-raster-1"
    ) -> GenerationEngine3RasterSourceProvider {
        GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity(identity),
            sourceReference: reference
        )
    }

    private func makeAdmissionRecord(
        reference: String = "fixture-raster-1",
        kind: GenerationEngine3SourceKind = .rasterImage,
        suitability: GenerationEngine3SourceSuitability = .suitable
    ) -> GenerationEngine3SourceAdmissionRecord {
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: reference,
            sourceKind: kind,
            suitability: suitability
        )
        return GenerationEngine3SourceAdmissionRecord(
            sourceIdentity: descriptor.derivedSourceIdentity,
            descriptor: descriptor,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-provider"),
            runIdentity: GenerationEngine3RunIdentity("run-provider")
        )
    }

    /// Future-family stub used only to prove protocol extensibility.
    private struct StubVectorSourceProvider: GenerationEngine3SourceProvider, Hashable {
        let sourceIdentity: GenerationEngine3SourceIdentity
        let sourceType: GenerationEngine3SourceType
        let metadata: GenerationEngine3SourceMetadata
        let characteristics: GenerationEngine3SourceCharacteristics
        let capabilities: GenerationEngine3SourceCapabilities
        let content: GenerationEngine3SourceContent

        init(reference: String) {
            let identity = GenerationEngine3SourceIdentity("vector:\(reference)")
            let type = GenerationEngine3SourceType.vector
            self.sourceIdentity = identity
            self.sourceType = type
            self.metadata = GenerationEngine3SourceMetadata(
                sourceIdentity: identity,
                sourceReference: reference,
                sourceType: type
            )
            self.characteristics = .none
            self.capabilities = .vector
            self.content = .declared(sourceReference: reference, sourceType: type)
        }
    }

    private struct StubRawSourceProvider: GenerationEngine3SourceProvider, Hashable {
        let sourceIdentity: GenerationEngine3SourceIdentity
        let sourceType: GenerationEngine3SourceType = .raw
        let metadata: GenerationEngine3SourceMetadata
        let characteristics: GenerationEngine3SourceCharacteristics
        let capabilities: GenerationEngine3SourceCapabilities
        let content: GenerationEngine3SourceContent

        init(reference: String) {
            let identity = GenerationEngine3SourceIdentity("raw:\(reference)")
            self.sourceIdentity = identity
            self.metadata = GenerationEngine3SourceMetadata(
                sourceIdentity: identity,
                sourceReference: reference,
                sourceType: .raw
            )
            self.characteristics = .none
            self.capabilities = .raw
            self.content = .declared(sourceReference: reference, sourceType: .raw)
        }
    }

    private struct StubLayeredSourceProvider: GenerationEngine3SourceProvider, Hashable {
        let sourceIdentity: GenerationEngine3SourceIdentity
        let sourceType: GenerationEngine3SourceType = .layered
        let metadata: GenerationEngine3SourceMetadata
        let characteristics: GenerationEngine3SourceCharacteristics
        let capabilities: GenerationEngine3SourceCapabilities
        let content: GenerationEngine3SourceContent

        init(reference: String) {
            let identity = GenerationEngine3SourceIdentity("layered:\(reference)")
            self.sourceIdentity = identity
            self.metadata = GenerationEngine3SourceMetadata(
                sourceIdentity: identity,
                sourceReference: reference,
                sourceType: .layered
            )
            self.characteristics = .none
            self.capabilities = .layered
            self.content = .declared(sourceReference: reference, sourceType: .layered)
        }
    }

    private struct StubMultiPageSourceProvider: GenerationEngine3SourceProvider, Hashable {
        let sourceIdentity: GenerationEngine3SourceIdentity
        let sourceType: GenerationEngine3SourceType = .multiPage
        let metadata: GenerationEngine3SourceMetadata
        let characteristics: GenerationEngine3SourceCharacteristics
        let capabilities: GenerationEngine3SourceCapabilities
        let content: GenerationEngine3SourceContent

        init(reference: String) {
            let identity = GenerationEngine3SourceIdentity("multiPage:\(reference)")
            self.sourceIdentity = identity
            self.metadata = GenerationEngine3SourceMetadata(
                sourceIdentity: identity,
                sourceReference: reference,
                sourceType: .multiPage
            )
            self.characteristics = .none
            self.capabilities = .multiPage
            self.content = .declared(sourceReference: reference, sourceType: .multiPage)
        }
    }

    // MARK: - Provider creation

    func testRasterProviderCreation() {
        let provider = makeRasterProvider()

        XCTAssertEqual(provider.sourceType, .raster)
        XCTAssertEqual(provider.sourceIdentity, GenerationEngine3SourceIdentity("rasterImage:fixture-raster-1"))
        XCTAssertEqual(provider.metadata.sourceReference, "fixture-raster-1")
        XCTAssertEqual(provider.capabilities, .raster)
        XCTAssertTrue(provider.capabilities.declaresRasterPlane)
        XCTAssertFalse(provider.capabilities.declaresLayers)
        XCTAssertFalse(provider.capabilities.declaresMultiplePages)
        XCTAssertFalse(provider.capabilities.declaresVectorPrimitives)
        XCTAssertEqual(
            provider.content,
            .declared(sourceReference: "fixture-raster-1", sourceType: .raster)
        )
    }

    func testRasterProviderCreationFromAdmissionRecord() throws {
        let record = makeAdmissionRecord(reference: "admitted-raster", suitability: .suitable)
        let provider = try GenerationEngine3RasterSourceProvider(admittedRecord: record)

        XCTAssertEqual(provider.sourceIdentity, record.sourceIdentity)
        XCTAssertEqual(provider.metadata.sourceReference, "admitted-raster")
        XCTAssertEqual(provider.characteristics.suitability, .suitable)
        XCTAssertEqual(provider.sourceType, .raster)
    }

    func testRasterProviderRejectsNonRasterAdmissionRecord() {
        let record = makeAdmissionRecord(kind: .unsupported)

        XCTAssertThrowsError(
            try GenerationEngine3RasterSourceProvider(admittedRecord: record)
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.domain, .import)
            XCTAssertEqual(contractError?.kind, .contractUnmet)
        }
    }

    // MARK: - Provider identity

    func testProviderIdentityMatchesMetadataAndContentFamily() {
        let provider = makeRasterProvider(reference: "identity-check", identity: "id-identity-check")

        XCTAssertEqual(provider.sourceIdentity, provider.metadata.sourceIdentity)
        XCTAssertEqual(provider.sourceType, provider.metadata.sourceType)
        XCTAssertEqual(provider.sourceType, provider.content.sourceType)
        XCTAssertEqual(provider.metadata.sourceReference, "identity-check")
    }

    func testDistinctReferencesYieldDistinctProviderIdentities() {
        let left = makeRasterProvider(reference: "a", identity: "id-a")
        let right = makeRasterProvider(reference: "b", identity: "id-b")

        XCTAssertNotEqual(left.sourceIdentity, right.sourceIdentity)
        XCTAssertNotEqual(left.content, right.content)
        XCTAssertNotEqual(left, right)
    }

    // MARK: - Source type

    func testRasterProviderSourceTypeIsRaster() {
        let provider: any GenerationEngine3SourceProvider = makeRasterProvider()
        XCTAssertEqual(provider.sourceType, .raster)
    }

    func testSourceTypeCasesCoverFutureFamilies() {
        let expected: Set<GenerationEngine3SourceType> = [
            .raster, .raw, .vector, .layered, .multiPage
        ]
        XCTAssertEqual(Set(GenerationEngine3SourceType.allCases), expected)
    }

    // MARK: - Metadata ownership

    func testMetadataIsOwnedByImport() {
        let provider = makeRasterProvider()
        XCTAssertEqual(provider.metadata.owningDomain, .import)
    }

    func testMetadataHasValueSemantics() {
        let original = makeRasterProvider(reference: "owned", identity: "id-owned")
        var copy = original.metadata

        // Mutating a local binding cannot reach into the provider (value type).
        copy = GenerationEngine3SourceMetadata(
            sourceIdentity: GenerationEngine3SourceIdentity("other"),
            sourceReference: "mutated",
            sourceType: .vector
        )

        XCTAssertEqual(original.metadata.sourceReference, "owned")
        XCTAssertEqual(original.metadata.sourceIdentity, GenerationEngine3SourceIdentity("id-owned"))
        XCTAssertEqual(original.metadata.sourceType, .raster)
        XCTAssertEqual(copy.sourceReference, "mutated")
    }

    func testProviderDoesNotMutateCanonicalArtworkModel() throws {
        var run = GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("config-cam")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam")
            )
        )
        var diagnostics = GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: "cam-source",
            sourceKind: .rasterImage
        )

        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = result else {
            return XCTFail("Expected admission success")
        }

        let modelBefore = run.canonicalArtwork
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets

        _ = try GenerationEngine3RasterSourceProvider(admittedRecord: record)

        XCTAssertEqual(run.canonicalArtwork, modelBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
    }

    // MARK: - Future provider compatibility

    func testFutureProvidersConformWithoutChangingContract() {
        let providers: [any GenerationEngine3SourceProvider] = [
            makeRasterProvider(reference: "r", identity: "id-r"),
            StubRawSourceProvider(reference: "raw-1"),
            StubVectorSourceProvider(reference: "vector-1"),
            StubLayeredSourceProvider(reference: "layered-1"),
            StubMultiPageSourceProvider(reference: "page-1"),
        ]

        let types = providers.map(\.sourceType)
        XCTAssertEqual(types, [.raster, .raw, .vector, .layered, .multiPage])

        XCTAssertTrue(providers[0].capabilities.declaresRasterPlane)
        XCTAssertTrue(providers[1].capabilities.declaresRasterPlane)
        XCTAssertTrue(providers[2].capabilities.declaresVectorPrimitives)
        XCTAssertTrue(providers[3].capabilities.declaresLayers)
        XCTAssertTrue(providers[4].capabilities.declaresMultiplePages)

        for provider in providers {
            XCTAssertEqual(provider.metadata.owningDomain, .import)
            XCTAssertEqual(provider.metadata.sourceType, provider.sourceType)
            XCTAssertEqual(provider.content.sourceType, provider.sourceType)
            XCTAssertFalse(provider.content.token.isEmpty)
        }
    }

    func testDownstreamContractAcceptsAnySourceProvider() {
        func consume(_ provider: some GenerationEngine3SourceProvider) -> GenerationEngine3SourceType {
            provider.sourceType
        }

        XCTAssertEqual(consume(makeRasterProvider()), .raster)
        XCTAssertEqual(consume(StubVectorSourceProvider(reference: "v")), .vector)
        XCTAssertEqual(consume(StubMultiPageSourceProvider(reference: "m")), .multiPage)
    }

    // MARK: - Deterministic behaviour

    func testProviderCreationIsDeterministic() {
        let left = makeRasterProvider(reference: "same", identity: "id-same")
        let right = makeRasterProvider(reference: "same", identity: "id-same")

        XCTAssertEqual(left, right)
        XCTAssertEqual(left.sourceIdentity, right.sourceIdentity)
        XCTAssertEqual(left.metadata, right.metadata)
        XCTAssertEqual(left.characteristics, right.characteristics)
        XCTAssertEqual(left.capabilities, right.capabilities)
        XCTAssertEqual(left.content, right.content)
    }

    func testContentTokenDerivationIsDeterministic() {
        let first = GenerationEngine3SourceContent.declared(
            sourceReference: "token-source",
            sourceType: .raster
        )
        let second = GenerationEngine3SourceContent.declared(
            sourceReference: "token-source",
            sourceType: .raster
        )
        let otherType = GenerationEngine3SourceContent.declared(
            sourceReference: "token-source",
            sourceType: .vector
        )

        XCTAssertEqual(first, second)
        XCTAssertEqual(first.token, "raster:token-source")
        XCTAssertNotEqual(first, otherType)
    }

    func testProviderCreationFromAdmissionIsDeterministic() throws {
        let record = makeAdmissionRecord(reference: "deterministic-admitted")
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            try GenerationEngine3RasterSourceProvider(admittedRecord: record)
        }

        XCTAssertTrue(results.isDeterministic)
    }
}
