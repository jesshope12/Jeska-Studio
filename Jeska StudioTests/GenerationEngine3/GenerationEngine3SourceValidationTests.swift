//
//  GenerationEngine3SourceValidationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Source Validation.
//  No image decoding, artwork analysis, or generation behaviour is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SourceValidationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-validation",
        artworkID: String = "artwork-validation",
        configID: String = "config-validation"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-validation")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admitRaster(
        reference: String = "fixture-validated-1",
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3RasterSourceProvider {
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: reference,
            sourceKind: .rasterImage
        )
        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = result else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Expected admission success for validation fixture."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    /// Stub provider used to exercise consistency / metadata failure paths.
    private struct StubSourceProvider: GenerationEngine3SourceProvider, Hashable {
        var sourceIdentity: GenerationEngine3SourceIdentity
        var sourceType: GenerationEngine3SourceType
        var metadata: GenerationEngine3SourceMetadata
        var characteristics: GenerationEngine3SourceCharacteristics
        var capabilities: GenerationEngine3SourceCapabilities
        var content: GenerationEngine3SourceContent
    }

    // MARK: - Successful validation

    func testSuccessfulValidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admitRaster(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        guard case let .validated(record) = result else {
            return XCTFail("Expected successful validation")
        }

        XCTAssertTrue(result.isValidated)
        XCTAssertEqual(record.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(record.sourceType, .raster)
        XCTAssertEqual(record.runIdentity, run.runIdentity)
        XCTAssertEqual(record.configurationIdentity, run.configuration.identity)
        XCTAssertTrue(record.findings.isEmpty)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.provenance.sourceIdentity, provider.sourceIdentity)
    }

    // MARK: - Failed validation

    func testFailedValidationWhenRunNotAdmitted() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity("unbound"),
            sourceReference: "unbound-source"
        )

        let result = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(result.isValidated)
        XCTAssertEqual(result.error?.kind, .contractUnmet)
        XCTAssertTrue(result.blockingFindings.contains { $0.kind == .sourceStructure })
        XCTAssertEqual(run.lifecycleStage, .sourced)
        XCTAssertNil(run.provenance.sourceIdentity)
    }

    func testFailedValidationWhenProviderIdentityMismatchesRun() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admitRaster(reference: "bound-source", into: &run, diagnostics: &diagnostics)

        let mismatched = GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity("other-identity"),
            sourceReference: "bound-source"
        )

        let result = try GenerationEngine3SourceValidation.validate(
            provider: mismatched,
            against: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(result.isValidated)
        XCTAssertTrue(result.blockingFindings.contains { $0.kind == .sourceStructure })
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(
            run.provenance.sourceIdentity,
            GenerationEngine3SourceIdentity("rasterImage:bound-source")
        )
    }

    // MARK: - Missing required metadata

    func testFailedValidationForMissingRequiredMetadata() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let admitted = try admitRaster(reference: "meta-source", into: &run, diagnostics: &diagnostics)

        let provider = StubSourceProvider(
            sourceIdentity: admitted.sourceIdentity,
            sourceType: .raster,
            metadata: GenerationEngine3SourceMetadata(
                sourceIdentity: admitted.sourceIdentity,
                sourceReference: "   ",
                sourceType: .raster
            ),
            characteristics: .none,
            capabilities: .raster,
            content: GenerationEngine3SourceContent(token: "raster:meta-source", sourceType: .raster)
        )

        let result = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(result.isValidated)
        XCTAssertTrue(result.blockingFindings.contains { $0.kind == .requiredMetadata })
        XCTAssertEqual(result.error?.kind, .contractUnmet)
    }

    func testFailedValidationForEmptyContentToken() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let admitted = try admitRaster(reference: "token-source", into: &run, diagnostics: &diagnostics)

        let provider = StubSourceProvider(
            sourceIdentity: admitted.sourceIdentity,
            sourceType: .raster,
            metadata: admitted.metadata,
            characteristics: admitted.characteristics,
            capabilities: admitted.capabilities,
            content: GenerationEngine3SourceContent(token: "  ", sourceType: .raster)
        )

        let result = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(result.blockingFindings.contains { $0.kind == .requiredMetadata })
    }

    // MARK: - Unsupported provider capabilities

    func testFailedValidationForUnsupportedProviderCapabilities() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let admitted = try admitRaster(reference: "caps-source", into: &run, diagnostics: &diagnostics)

        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: admitted.sourceIdentity,
            sourceReference: admitted.metadata.sourceReference,
            capabilities: GenerationEngine3SourceCapabilities()
        )

        let result = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(result.isValidated)
        XCTAssertTrue(result.blockingFindings.contains { $0.kind == .requiredCapabilities })
        XCTAssertFalse(provider.capabilities.declaresRasterPlane)
    }

    func testFailedValidationForUnsupportedSourceType() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let admitted = try admitRaster(reference: "type-source", into: &run, diagnostics: &diagnostics)

        let provider = StubSourceProvider(
            sourceIdentity: admitted.sourceIdentity,
            sourceType: .vector,
            metadata: GenerationEngine3SourceMetadata(
                sourceIdentity: admitted.sourceIdentity,
                sourceReference: admitted.metadata.sourceReference,
                sourceType: .vector
            ),
            characteristics: .none,
            capabilities: .vector,
            content: .declared(
                sourceReference: admitted.metadata.sourceReference,
                sourceType: .vector
            )
        )

        let result = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(result.blockingFindings.contains { $0.kind == .requiredCapabilities })
    }

    func testFailedValidationForInconsistentProvider() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let admitted = try admitRaster(reference: "consistency-source", into: &run, diagnostics: &diagnostics)

        let provider = StubSourceProvider(
            sourceIdentity: admitted.sourceIdentity,
            sourceType: .raster,
            metadata: GenerationEngine3SourceMetadata(
                sourceIdentity: GenerationEngine3SourceIdentity("different"),
                sourceReference: admitted.metadata.sourceReference,
                sourceType: .raw
            ),
            characteristics: .none,
            capabilities: .raster,
            content: GenerationEngine3SourceContent(token: "token", sourceType: .vector)
        )

        let result = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        let consistencyFindings = result.blockingFindings.filter { $0.kind == .providerConsistency }
        XCTAssertGreaterThanOrEqual(consistencyFindings.count, 2)
    }

    // MARK: - Deterministic validation

    func testValidationIsDeterministic() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det", configID: "config-det")
            var diagnostics = self.makeCollector(for: run)
            let provider = try self.admitRaster(
                reference: "deterministic-source",
                into: &run,
                diagnostics: &diagnostics
            )
            let result = try GenerationEngine3SourceValidation.validate(
                provider: provider,
                against: &run,
                diagnostics: &diagnostics
            )
            guard case let .validated(record) = result else {
                throw GenerationEngine3ContractError(
                    domain: .import,
                    kind: .contractUnmet,
                    detail: "Expected validation success in determinism test."
                )
            }
            return record
        }

        XCTAssertTrue(results.isDeterministic)
    }

    func testPolicyEvaluationIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admitRaster(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3ValidationPolicy.default

        let first = policy.evaluate(provider: provider, against: run)
        let second = policy.evaluate(provider: provider, against: run)
        XCTAssertEqual(first, second)
        XCTAssertTrue(first.isEmpty)
    }

    // MARK: - Diagnostics recording

    func testSuccessfulValidationRecordsContractDiagnostic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admitRaster(reference: "diag-success", into: &run, diagnostics: &diagnostics)
        let countBefore = run.diagnostics.count

        _ = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, countBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .import)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(last.category, .contract)
        XCTAssertEqual(last.metadata["sourceReference"], "diag-success")
        XCTAssertEqual(last.metadata["sourceType"], "raster")
    }

    func testFailedValidationRecordsContractDiagnostic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity("fail-diag"),
            sourceReference: "fail-diag"
        )

        _ = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, 1)
        XCTAssertEqual(run.diagnostics[0].domain, .import)
        XCTAssertEqual(run.diagnostics[0].severity, .error)
        XCTAssertEqual(run.diagnostics[0].category, .contract)
        XCTAssertEqual(run.diagnostics[0].metadata["failureKind"], "contractUnmet")
        XCTAssertTrue(
            run.diagnostics[0].metadata["findingKinds"]?.contains("sourceStructure") == true
        )
        XCTAssertNotNil(run.diagnostics[0].metadata["blockingFindingCount"])
    }

    func testMismatchedDiagnosticCollectorFailsClosed() throws {
        var run = makeRun(runID: "run-a")
        var diagnostics = GenerationEngine3DiagnosticCollector(
            runIdentity: GenerationEngine3RunIdentity("run-other")
        )
        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity("x"),
            sourceReference: "x"
        )

        XCTAssertThrowsError(
            try GenerationEngine3SourceValidation.validate(
                provider: provider,
                against: &run,
                diagnostics: &diagnostics
            )
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .ownershipViolation)
        }
        XCTAssertTrue(run.diagnostics.isEmpty)
        XCTAssertEqual(run.lifecycleStage, .sourced)
    }

    // MARK: - Canonical Artwork Model integration

    func testValidationPreservesCanonicalArtworkModelAndSourceIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admitRaster(reference: "cam-source", into: &run, diagnostics: &diagnostics)

        let modelBefore = run.canonicalArtwork
        let identityBefore = run.provenance.sourceIdentity
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets

        let result = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(result.isValidated)
        XCTAssertEqual(run.canonicalArtwork.identity, modelBefore.identity)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.provenance.sourceIdentity, identityBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertTrue(run.canonicalArtwork.isOwnedBy(runIdentity: run.runIdentity))
        XCTAssertEqual(GenerationEngine3SourceValidation.domain, .import)
    }

    func testFailedValidationDoesNotMutateCanonicalArtworkModel() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let admitted = try admitRaster(reference: "fail-cam", into: &run, diagnostics: &diagnostics)

        let modelBefore = run.canonicalArtwork
        let identityBefore = run.provenance.sourceIdentity

        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: admitted.sourceIdentity,
            sourceReference: admitted.metadata.sourceReference,
            capabilities: GenerationEngine3SourceCapabilities()
        )

        let result = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(result.isValidated)
        XCTAssertEqual(run.canonicalArtwork.identity, modelBefore.identity)
        XCTAssertEqual(run.canonicalArtwork.facets, modelBefore.facets)
        XCTAssertEqual(run.provenance.sourceIdentity, identityBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
    }
}
