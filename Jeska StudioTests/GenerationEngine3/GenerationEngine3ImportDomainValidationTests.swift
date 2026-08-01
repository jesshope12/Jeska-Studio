//
//  GenerationEngine3ImportDomainValidationTests.swift
//  Jeska StudioTests
//
//  I3.3.5 — Import domain validation.
//
//  Proves the implemented Import pipeline (I3.3.1–I3.3.4) satisfies
//  IMPORT_ARCHITECTURE.md. No decoding, Scene Understanding, or generation
//  behaviour is exercised. No new Import functionality is introduced.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ImportDomainValidationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-import-domain",
        artworkID: String = "artwork-import-domain",
        configID: String = "config-import-domain"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-import-domain")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func makeDescriptor(
        reference: String = "import-domain-source",
        kind: GenerationEngine3SourceKind = .rasterImage,
        suitability: GenerationEngine3SourceSuitability = .suitable
    ) -> GenerationEngine3SourceDescriptor {
        GenerationEngine3SourceDescriptor(
            sourceReference: reference,
            sourceKind: kind,
            suitability: suitability
        )
    }

    /// Full Import pipeline: Admit → Provider → Validate → Initialise.
    private func runSuccessfulImport(
        reference: String = "import-domain-source",
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> (
        admission: GenerationEngine3SourceAdmissionRecord,
        provider: GenerationEngine3RasterSourceProvider,
        validation: GenerationEngine3SourceValidationRecord,
        initialisation: GenerationEngine3CanonicalArtworkInitialisationRecord
    ) {
        let admissionResult = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(reference: reference),
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(admission) = admissionResult else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Import domain validation expected admission success."
            )
        }

        let provider = try GenerationEngine3RasterSourceProvider(admittedRecord: admission)

        let validationResult = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )
        guard case let .validated(validation) = validationResult else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Import domain validation expected validation success."
            )
        }

        let initialisationResult = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validation,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .initialised(initialisation) = initialisationResult else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Import domain validation expected initialisation success."
            )
        }

        return (admission, provider, validation, initialisation)
    }

    private func assertDownstreamFacetsAbsent(on run: GenerationEngine3Run, file: StaticString = #filePath, line: UInt = #line) {
        for slot in GenerationEngine3InitialisationPolicy.downstreamFacetSlots {
            XCTAssertEqual(
                run.canonicalArtwork.facetPresence(for: slot),
                .absent,
                "Downstream facet \(slot.rawValue) must remain absent after Import.",
                file: file,
                line: line
            )
        }
    }

    // MARK: - Successful Import pipeline

    func testSuccessfulImportPipelineCompletesAtAdmitted() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        XCTAssertEqual(run.lifecycleStage, .sourced)

        let pipeline = try runSuccessfulImport(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .admitted)
        XCTAssertTrue(pipeline.initialisation.readyForSceneUnderstanding)
        XCTAssertEqual(pipeline.admission.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.provider.sourceIdentity, pipeline.validation.sourceIdentity)
        XCTAssertEqual(pipeline.validation.sourceIdentity, pipeline.initialisation.sourceIdentity)
        XCTAssertEqual(run.provenance.sourceIdentity, pipeline.initialisation.sourceIdentity)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertDownstreamFacetsAbsent(on: run)
    }

    func testSuccessfulImportPipelineLifecycleIsSourcedThenAdmittedOnly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        XCTAssertEqual(run.lifecycleStage, .sourced)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .sourced)

        let admission = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(),
            into: &run,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(admission.isAdmitted)
        XCTAssertEqual(run.lifecycleStage, .admitted)

        let provider = try GenerationEngine3RasterSourceProvider(
            admittedRecord: try XCTUnwrap(admission.record)
        )
        let validation = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(validation.isValidated)
        XCTAssertEqual(run.lifecycleStage, .admitted)

        let initialisation = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: try XCTUnwrap(validation.record),
            into: &run,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(initialisation.isInitialised)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertNotEqual(run.lifecycleStage, .understood)
        XCTAssertNotEqual(run.lifecycleStage, .interpreted)
        XCTAssertNotEqual(run.lifecycleStage, .planned)
    }

    // MARK: - Admission failure

    func testAdmissionFailureIsFailClosed() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(kind: .unsupported),
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(result.isAdmitted)
        XCTAssertEqual(result.error?.kind, .admissionRejected)
        XCTAssertEqual(run.lifecycleStage, .sourced)
        XCTAssertNil(run.provenance.sourceIdentity)
        XCTAssertFalse(run.canonicalArtwork.identity.hasSourceIdentity)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .absent)
        assertDownstreamFacetsAbsent(on: run)
    }

    // MARK: - Validation failure

    func testValidationFailureIsFailClosedAndPreservesAdmission() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let admission = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(reference: "validation-fail"),
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = admission else {
            return XCTFail("Expected admission success before validation failure")
        }

        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: record.sourceIdentity,
            sourceReference: record.descriptor.sourceReference,
            capabilities: GenerationEngine3SourceCapabilities()
        )

        let identityBefore = run.canonicalArtwork.identity
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets

        let validation = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(validation.isValidated)
        XCTAssertFalse(validation.blockingFindings.isEmpty)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.canonicalArtwork.identity, identityBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertNotEqual(run.lifecycleStage, .understood)
    }

    // MARK: - Initialisation failure

    func testInitialisationFailureIsFailClosedAndPreservesAdmission() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipelineAdmission = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(reference: "init-fail"),
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(admission) = pipelineAdmission else {
            return XCTFail("Expected admission success")
        }

        let provider = try GenerationEngine3RasterSourceProvider(admittedRecord: admission)
        let validation = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )
        guard case let .validated(validationRecord) = validation else {
            return XCTFail("Expected validation success before initialisation failure")
        }

        try run.transitionFacetPresence(
            .sceneUnderstanding,
            to: .current,
            by: .sceneUnderstanding
        )

        let identityBefore = run.canonicalArtwork.identity
        let provenanceBefore = run.provenance

        let initialisation = try GenerationEngine3CanonicalArtworkInitialiser.initialise(
            from: validationRecord,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(initialisation.isInitialised)
        XCTAssertEqual(initialisation.error?.kind, .ownershipViolation)
        XCTAssertEqual(run.canonicalArtwork.identity, identityBefore)
        XCTAssertEqual(run.provenance, provenanceBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .current)
    }

    // MARK: - Source Identity immutability / one-time binding

    func testSourceIdentityIsImmutableAfterSuccessfulImport() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulImport(reference: "immutable-source", into: &run, diagnostics: &diagnostics)
        let bound = pipeline.initialisation.sourceIdentity

        XCTAssertThrowsError(try run.bindSourceIdentity(GenerationEngine3SourceIdentity("replacement"))) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .illegalMutation)
        }
        XCTAssertEqual(run.provenance.sourceIdentity, bound)
        XCTAssertEqual(run.canonicalArtwork.identity.sourceIdentity, bound)

        let secondAdmission = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(reference: "second-source"),
            into: &run,
            diagnostics: &diagnostics
        )
        XCTAssertFalse(secondAdmission.isAdmitted)
        XCTAssertEqual(secondAdmission.error?.kind, .illegalMutation)
        XCTAssertEqual(run.provenance.sourceIdentity, bound)
    }

    // MARK: - Provenance preservation

    func testImportPreservesProvenanceAcrossPipeline() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)

        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity

        let pipeline = try runSuccessfulImport(reference: "prov-source", into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(run.runIdentity, runIdentityBefore)
        XCTAssertEqual(run.provenance.artworkIdentity, artworkBefore)
        XCTAssertEqual(run.provenance.enginePostureIdentity, postureBefore)
        XCTAssertEqual(run.provenance.sourceIdentity, pipeline.initialisation.sourceIdentity)
        XCTAssertEqual(
            run.canonicalArtwork.provenanceLinkage,
            GenerationEngine3SourceIdentityLinkage(pipeline.initialisation.sourceIdentity)
        )
    }

    // MARK: - Provider consistency & ownership

    func testProviderAbstractionAndOwnershipBoundaries() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulImport(into: &run, diagnostics: &diagnostics)

        let provider: any GenerationEngine3SourceProvider = pipeline.provider
        XCTAssertEqual(provider.sourceType, .raster)
        XCTAssertEqual(provider.metadata.owningDomain, .import)
        XCTAssertEqual(provider.metadata.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(provider.metadata.sourceType, provider.sourceType)
        XCTAssertEqual(provider.content.sourceType, provider.sourceType)
        XCTAssertTrue(provider.capabilities.declaresRasterPlane)
        XCTAssertFalse(provider.content.token.isEmpty)

        // Future families conform without changing the consumer contract.
        struct FutureVectorProvider: GenerationEngine3SourceProvider {
            let sourceIdentity = GenerationEngine3SourceIdentity("vector:fixture")
            let sourceType = GenerationEngine3SourceType.vector
            let metadata = GenerationEngine3SourceMetadata(
                sourceIdentity: GenerationEngine3SourceIdentity("vector:fixture"),
                sourceReference: "fixture",
                sourceType: .vector
            )
            let characteristics = GenerationEngine3SourceCharacteristics.none
            let capabilities = GenerationEngine3SourceCapabilities.vector
            let content = GenerationEngine3SourceContent.declared(
                sourceReference: "fixture",
                sourceType: .vector
            )
        }
        let vector: any GenerationEngine3SourceProvider = FutureVectorProvider()
        XCTAssertEqual(vector.sourceType, .vector)
        XCTAssertEqual(vector.metadata.owningDomain, .import)
    }

    // MARK: - Validation policy & findings

    func testValidationPolicyProducesStructuredFindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(reference: "findings-source"),
            into: &run,
            diagnostics: &diagnostics
        )

        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: try XCTUnwrap(run.provenance.sourceIdentity),
            sourceReference: "   ",
            capabilities: GenerationEngine3SourceCapabilities()
        )

        let findings = GenerationEngine3ValidationPolicy.default.evaluate(
            provider: provider,
            against: run
        )
        let kinds = Set(findings.filter(\.isBlocking).map(\.kind))

        XCTAssertTrue(kinds.contains(.requiredMetadata))
        XCTAssertTrue(kinds.contains(.requiredCapabilities))
        XCTAssertTrue(findings.allSatisfy(\.isBlocking))
    }

    // MARK: - Initialisation policy & CAM readiness

    func testInitialisationPolicyAndCanonicalArtworkReadiness() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulImport(into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(pipeline.initialisation.readyForSceneUnderstanding)
        XCTAssertEqual(pipeline.initialisation.lifecycleStage, .admitted)
        XCTAssertTrue(run.canonicalArtwork.isOwnedBy(runIdentity: run.runIdentity))
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertDownstreamFacetsAbsent(on: run)

        let preconditionError = GenerationEngine3InitialisationPolicy.default.evaluatePreconditions(
            validation: pipeline.validation,
            against: run
        )
        XCTAssertNil(preconditionError)
    }

    // MARK: - Import ownership boundaries

    func testImportSubsystemsShareImportOwnershipAndDoNotWriteDownstreamFacets() throws {
        XCTAssertEqual(GenerationEngine3SourceAdmission.domain, .import)
        XCTAssertEqual(GenerationEngine3SourceValidation.domain, .import)
        XCTAssertEqual(GenerationEngine3CanonicalArtworkInitialiser.domain, .import)
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .sourceIdentity),
            [.import]
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .sceneUnderstanding,
                by: .import
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .artworkPlan,
                by: .import
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .regionDesign,
                by: .import
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .qualityRecord,
                by: .import
            )
        )

        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulImport(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(type(of: run.canonicalArtwork.facets.sourceIdentity).owningDomain, .import)
        XCTAssertEqual(type(of: run.canonicalArtwork.facets.sceneUnderstanding).owningDomain, .sceneUnderstanding)
        assertDownstreamFacetsAbsent(on: run)
    }

    // MARK: - Diagnostics consistency

    func testImportPipelineRecordsConsistentDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulImport(reference: "diag-pipeline", into: &run, diagnostics: &diagnostics)

        let importDiagnostics = run.diagnostics.filter { $0.domain == .import }
        XCTAssertGreaterThanOrEqual(importDiagnostics.count, 3)

        XCTAssertTrue(importDiagnostics.contains { $0.category == .lifecycle && $0.severity == .info })
        XCTAssertTrue(importDiagnostics.contains { $0.category == .contract && $0.severity == .info })
        XCTAssertTrue(
            importDiagnostics.contains {
                $0.category == .lifecycle
                    && $0.metadata["readyForSceneUnderstanding"] == "true"
            }
        )
        XCTAssertTrue(importDiagnostics.allSatisfy { $0.runIdentity == run.runIdentity })
    }

    // MARK: - Deterministic Import

    func testDeterministicImportPipeline() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det-import", configID: "config-det-import")
            var diagnostics = self.makeCollector(for: run)
            let pipeline = try self.runSuccessfulImport(
                reference: "deterministic-import",
                into: &run,
                diagnostics: &diagnostics
            )
            XCTAssertEqual(run.lifecycleStage, .admitted)
            XCTAssertTrue(pipeline.initialisation.readyForSceneUnderstanding)
            return ImportDeterminismSnapshot(
                admission: pipeline.admission,
                provider: pipeline.provider,
                validation: pipeline.validation,
                initialisation: pipeline.initialisation,
                modelIdentity: run.canonicalArtwork.identity,
                lifecycleStage: run.lifecycleStage
            )
        }

        XCTAssertTrue(results.isDeterministic)
    }

    /// Equatable aggregate used only for Import pipeline determinism checks.
    nonisolated private struct ImportDeterminismSnapshot: Equatable, Sendable {
        let admission: GenerationEngine3SourceAdmissionRecord
        let provider: GenerationEngine3RasterSourceProvider
        let validation: GenerationEngine3SourceValidationRecord
        let initialisation: GenerationEngine3CanonicalArtworkInitialisationRecord
        let modelIdentity: GenerationEngine3CoreArtworkIdentity
        let lifecycleStage: GenerationEngine3LifecycleStage
    }

    // MARK: - Regression coverage I3.3.1 – I3.3.4

    func testRegressionI331SourceIdentityAndAdmission() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(reference: "i331"),
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(result.isAdmitted)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        XCTAssertEqual(
            run.provenance.sourceIdentity,
            GenerationEngine3SourceIdentity("rasterImage:i331")
        )
    }

    func testRegressionI332SourceProviders() throws {
        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity("rasterImage:i332"),
            sourceReference: "i332"
        )

        XCTAssertEqual(provider.sourceType, .raster)
        XCTAssertEqual(provider.metadata.owningDomain, .import)
        XCTAssertEqual(
            provider.content,
            .declared(sourceReference: "i332", sourceType: .raster)
        )
        XCTAssertEqual(provider.capabilities, .raster)
    }

    func testRegressionI333SourceValidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let admission = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(reference: "i333"),
            into: &run,
            diagnostics: &diagnostics
        )
        let provider = try GenerationEngine3RasterSourceProvider(
            admittedRecord: try XCTUnwrap(admission.record)
        )

        let validation = try GenerationEngine3SourceValidation.validate(
            provider: provider,
            against: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(validation.isValidated)
        XCTAssertEqual(validation.record?.sourceType, .raster)
        XCTAssertEqual(run.lifecycleStage, .admitted)
    }

    func testRegressionI334CanonicalArtworkInitialisation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulImport(reference: "i334", into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(pipeline.initialisation.readyForSceneUnderstanding)
        XCTAssertEqual(pipeline.initialisation.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertDownstreamFacetsAbsent(on: run)
    }
}
