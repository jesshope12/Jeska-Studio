//
//  GenerationEngine3CanonicalArtworkInitialisationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Canonical Artwork Initialisation.
//  No Scene Understanding, decoding, or generation behaviour is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3CanonicalArtworkInitialisationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-init",
        artworkID: String = "artwork-init",
        configID: String = "config-init"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-init")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admitValidate(
        reference: String = "fixture-init-1",
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> (
        provider: GenerationEngine3RasterSourceProvider,
        validation: GenerationEngine3SourceValidationRecord
    ) {
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: reference,
            sourceKind: .rasterImage
        )
        let admission = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(admissionRecord) = admission else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Expected admission success for initialisation fixture."
            )
        }

        let provider = try GenerationEngine3RasterSourceProvider(admittedRecord: admissionRecord)
        let validation = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )
        guard case let .validated(validationRecord) = validation else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Expected validation success for initialisation fixture."
            )
        }

        return (provider, validationRecord)
    }

    // MARK: - Successful initialisation

    func testSuccessfulInitialisation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let (_, validation) = try admitValidate(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .initialised(record) = result else {
            return XCTFail("Expected successful initialisation")
        }

        XCTAssertTrue(result.isInitialised)
        XCTAssertTrue(record.readyForSceneUnderstanding)
        XCTAssertEqual(record.sourceIdentity, validation.sourceIdentity)
        XCTAssertEqual(record.lifecycleStage, .admitted)
        XCTAssertEqual(record.runIdentity, run.runIdentity)
        XCTAssertEqual(record.configurationIdentity, run.configuration.identity)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
    }

    // MARK: - Failed initialisation

    func testFailedInitialisationWhenRunNotAdmitted() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let validation = GenerationEngine3SourceValidationRecord(
            sourceIdentity: GenerationEngine3SourceIdentity("unbound"),
            sourceType: .raster,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity
        )

        let result = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(result.isInitialised)
        XCTAssertEqual(result.error?.kind, .contractUnmet)
        XCTAssertEqual(run.lifecycleStage, .sourced)
        XCTAssertNil(run.provenance.sourceIdentity)
    }

    func testFailedInitialisationWhenValidationIdentityMismatches() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admitValidate(reference: "bound-init", into: &run, diagnostics: &diagnostics)

        let mismatched = GenerationEngine3SourceValidationRecord(
            sourceIdentity: GenerationEngine3SourceIdentity("other-identity"),
            sourceType: .raster,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity
        )

        let result = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: mismatched,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(result.isInitialised)
        XCTAssertEqual(result.error?.kind, .contractUnmet)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(
            run.provenance.sourceIdentity,
            GenerationEngine3SourceIdentity("rasterImage:bound-init")
        )
    }

    func testFailedInitialisationWhenDownstreamFacetPresent() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let (_, validation) = try admitValidate(into: &run, diagnostics: &diagnostics)

        try run.transitionFacetPresence(
            .sceneUnderstanding,
            to: .current,
            by: .sceneUnderstanding
        )

        let result = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(result.isInitialised)
        XCTAssertEqual(result.error?.kind, .ownershipViolation)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .current)
    }

    func testFailedInitialisationWhenSourceIdentityFacetIllegal() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let (_, validation) = try admitValidate(into: &run, diagnostics: &diagnostics)

        try run.transitionFacetPresence(
            .sourceIdentity,
            to: .supersededWithinRun,
            by: .import
        )

        let result = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(result.isInitialised)
        XCTAssertEqual(result.error?.kind, .illegalMutation)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .supersededWithinRun)
    }

    // MARK: - Provenance preservation

    func testInitialisationPreservesProvenance() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let (_, validation) = try admitValidate(reference: "prov-init", into: &run, diagnostics: &diagnostics)

        let provenanceBefore = run.provenance
        let linkageBefore = run.canonicalArtwork.provenanceLinkage

        let result = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(result.isInitialised)
        XCTAssertEqual(run.provenance, provenanceBefore)
        XCTAssertEqual(run.canonicalArtwork.provenanceLinkage, linkageBefore)
        XCTAssertEqual(run.provenance.sourceIdentity, validation.sourceIdentity)
    }

    // MARK: - Identity preservation

    func testInitialisationPreservesIdentity() throws {
        var run = makeRun(runID: "run-id-pres", artworkID: "artwork-id-pres")
        var diagnostics = makeCollector(for: run)
        let (_, validation) = try admitValidate(into: &run, diagnostics: &diagnostics)

        let coreBefore = run.coreArtworkIdentity
        let modelIdentityBefore = run.canonicalArtwork.identity
        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity

        _ = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.runIdentity, GenerationEngine3RunIdentity("run-id-pres"))
        XCTAssertEqual(run.coreArtworkIdentity, coreBefore)
        XCTAssertEqual(run.canonicalArtwork.identity, modelIdentityBefore)
        XCTAssertEqual(run.provenance.artworkIdentity, artworkBefore)
        XCTAssertEqual(run.provenance.enginePostureIdentity, postureBefore)
        XCTAssertEqual(run.provenance.sourceIdentity, validation.sourceIdentity)
    }

    // MARK: - Lifecycle progression

    func testLifecycleRemainsAdmittedPerImportArchitecture() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let (_, validation) = try admitValidate(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(run.lifecycleStage, .admitted)

        let result = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(result.isInitialised)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .admitted)
        XCTAssertEqual(result.record?.lifecycleStage, .admitted)
        XCTAssertNotEqual(run.lifecycleStage, .understood)
    }

    func testPolicyRejectsNonAdmittedTargetLifecycle() {
        let policy = GenerationEngine3InitialisationPolicy(targetLifecycleStage: .understood)
        var run = makeRun()
        // Force admitted-looking validation identities without full pipeline.
        // Preconditions fail because run is still sourced AND target is unlawful.
        let validation = GenerationEngine3SourceValidationRecord(
            sourceIdentity: GenerationEngine3SourceIdentity("x"),
            sourceType: .raster,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity
        )

        let error = policy.evaluatePreconditions(validation: validation, against: run)
        XCTAssertNotNil(error)
    }

    // MARK: - Canonical Artwork Model ownership

    func testInitialisationConfirmsCanonicalArtworkModelOwnership() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let (_, validation) = try admitValidate(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(result.isInitialised)
        XCTAssertTrue(run.canonicalArtwork.isOwnedBy(runIdentity: run.runIdentity))
        XCTAssertEqual(run.coreArtworkIdentity, run.canonicalArtwork.identity)
        XCTAssertEqual(type(of: run.canonicalArtwork.facets.sourceIdentity).owningDomain, .import)
        XCTAssertEqual(GenerationEngine3CanonicalArtworkInitialiser.domain, .import)
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .sourceIdentity),
            [.import]
        )
    }

    // MARK: - Diagnostics recording

    func testSuccessfulInitialisationRecordsLifecycleDiagnostic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let (_, validation) = try admitValidate(into: &run, diagnostics: &diagnostics)
        let countBefore = run.diagnostics.count

        _ = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, countBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .import)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(last.category, .lifecycle)
        XCTAssertEqual(last.metadata["lifecycleStage"], "admitted")
        XCTAssertEqual(last.metadata["readyForSceneUnderstanding"], "true")
        XCTAssertEqual(last.metadata["sourceIdentityFacet"], "current")
    }

    func testFailedInitialisationRecordsContractDiagnostic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let validation = GenerationEngine3SourceValidationRecord(
            sourceIdentity: GenerationEngine3SourceIdentity("fail"),
            sourceType: .raster,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity
        )

        _ = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, 1)
        XCTAssertEqual(run.diagnostics[0].domain, .import)
        XCTAssertEqual(run.diagnostics[0].severity, .error)
        XCTAssertEqual(run.diagnostics[0].category, .contract)
        XCTAssertEqual(run.diagnostics[0].metadata["failureKind"], "contractUnmet")
    }

    func testMismatchedDiagnosticCollectorFailsClosed() throws {
        var run = makeRun(runID: "run-a")
        var diagnostics = GenerationEngine3DiagnosticCollector(
            runIdentity: GenerationEngine3RunIdentity("run-other")
        )
        let validation = GenerationEngine3SourceValidationRecord(
            sourceIdentity: GenerationEngine3SourceIdentity("x"),
            sourceType: .raster,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity
        )

        XCTAssertThrowsError(
            try GenerationEngine3CanonicalArtworkInitialiser.initialise(
                from: validation,
                into: &run,
                diagnostics: &diagnostics
            )
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .ownershipViolation)
        }
        XCTAssertTrue(run.diagnostics.isEmpty)
    }

    // MARK: - Deterministic repeatability

    func testInitialisationIsDeterministic() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det", configID: "config-det")
            var diagnostics = self.makeCollector(for: run)
            let (_, validation) = try self.admitValidate(
                reference: "deterministic-init",
                into: &run,
                diagnostics: &diagnostics
            )
            let result = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
                from: validation,
                into: &run,
                diagnostics: &diagnostics
            )
            guard case let .initialised(record) = result else {
                throw GenerationEngine3ContractError(
                    domain: .import,
                    kind: .contractUnmet,
                    detail: "Expected initialisation success in determinism test."
                )
            }
            XCTAssertEqual(run.lifecycleStage, .admitted)
            XCTAssertTrue(record.readyForSceneUnderstanding)
            return record
        }

        XCTAssertTrue(results.isDeterministic)
    }

    func testInitialisationIsIdempotentWhenAlreadyReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let (_, validation) = try admitValidate(into: &run, diagnostics: &diagnostics)

        let first = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )
        let identityAfterFirst = run.canonicalArtwork.identity
        let facetsAfterFirst = run.canonicalArtwork.facets

        let second = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(first.isInitialised)
        XCTAssertTrue(second.isInitialised)
        XCTAssertEqual(first.record?.sourceIdentity, second.record?.sourceIdentity)
        XCTAssertEqual(run.canonicalArtwork.identity, identityAfterFirst)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsAfterFirst)
        XCTAssertEqual(run.lifecycleStage, .admitted)
    }
}
