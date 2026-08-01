//
//  GenerationEngine3SourceAdmissionTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Source Identity & Admission.
//  No image decoding or generation behaviour is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SourceAdmissionTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-admission",
        artworkID: String = "artwork-admission",
        configID: String = "config-admission"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-admission")
            )
        )
    }

    private func makeDescriptor(
        reference: String = "fixture-source-1",
        kind: GenerationEngine3SourceKind = .rasterImage,
        suitability: GenerationEngine3SourceSuitability = .suitable
    ) -> GenerationEngine3SourceDescriptor {
        GenerationEngine3SourceDescriptor(
            sourceReference: reference,
            sourceKind: kind,
            suitability: suitability
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    // MARK: - Successful admission

    func testSuccessfulAdmissionBindsSourceAndAdvancesLifecycle() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let descriptor = makeDescriptor()

        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .admitted(record) = result else {
            return XCTFail("Expected successful admission")
        }

        XCTAssertEqual(record.sourceIdentity, descriptor.derivedSourceIdentity)
        XCTAssertEqual(record.descriptor, descriptor)
        XCTAssertEqual(record.runIdentity, run.runIdentity)
        XCTAssertEqual(record.configurationIdentity, run.configuration.identity)

        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .admitted)
        XCTAssertEqual(run.provenance.sourceIdentity, descriptor.derivedSourceIdentity)
        XCTAssertEqual(run.canonicalArtwork.identity.sourceIdentity, descriptor.derivedSourceIdentity)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        XCTAssertEqual(
            run.canonicalArtwork.provenanceLinkage,
            GenerationEngine3SourceIdentityLinkage(descriptor.derivedSourceIdentity)
        )
    }

    func testSuccessfulAdmissionDoesNotPopulateDownstreamFacets() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        _ = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(),
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artisticIntent), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    // MARK: - Failed admission

    func testFailedAdmissionForUnsupportedSourceKind() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(kind: .unsupported),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection")
        }

        XCTAssertEqual(error.kind, .admissionRejected)
        XCTAssertEqual(error.domain, .import)
        XCTAssertEqual(run.lifecycleStage, .sourced)
        XCTAssertNil(run.provenance.sourceIdentity)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .absent)
    }

    func testFailedAdmissionForUnsuitableSource() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(suitability: .unsuitable),
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(result.isAdmitted)
        XCTAssertEqual(result.error?.kind, .admissionRejected)
        XCTAssertEqual(run.lifecycleStage, .sourced)
        XCTAssertFalse(run.canonicalArtwork.identity.hasSourceIdentity)
    }

    func testFailedAdmissionForEmptySourceReference() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(reference: "   "),
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(result.error?.kind, .admissionRejected)
        XCTAssertEqual(run.lifecycleStage, .sourced)
    }

    // MARK: - Duplicate source binding

    func testDuplicateSourceBindingIsRejected() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let descriptor = makeDescriptor()

        let first = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isAdmitted)

        let identityBefore = run.canonicalArtwork.identity
        let lifecycleBefore = run.lifecycleStage

        let second = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(reference: "fixture-source-2"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = second else {
            return XCTFail("Expected duplicate binding rejection")
        }

        XCTAssertEqual(error.kind, .illegalMutation)
        XCTAssertEqual(run.canonicalArtwork.identity, identityBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.provenance.sourceIdentity, descriptor.derivedSourceIdentity)
    }

    // MARK: - Deterministic admission

    func testAdmissionIsDeterministicForSameDescriptorAndConfiguration() throws {
        let descriptor = makeDescriptor(reference: "deterministic-source")
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det", configID: "config-det")
            var diagnostics = self.makeCollector(for: run)
            let result = try GenerationEngine3SourceAdmission.admit(
                descriptor: descriptor,
                into: &run,
                diagnostics: &diagnostics
            )
            guard case let .admitted(record) = result else {
                throw GenerationEngine3ContractError(
                    domain: .import,
                    kind: .contractUnmet,
                    detail: "Expected admission success in determinism test."
                )
            }
            XCTAssertEqual(run.lifecycleStage, .admitted)
            XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
            return record
        }

        XCTAssertTrue(results.isDeterministic)
    }

    func testSourceIdentityDerivationIsDeterministic() {
        let left = makeDescriptor(reference: "same", kind: .rasterImage)
        let right = makeDescriptor(reference: "same", kind: .rasterImage)
        XCTAssertEqual(left.derivedSourceIdentity, right.derivedSourceIdentity)
        XCTAssertNotEqual(
            left.derivedSourceIdentity,
            makeDescriptor(reference: "other").derivedSourceIdentity
        )
    }

    func testPolicyEvaluationIsDeterministic() {
        let policy = GenerationEngine3AdmissionPolicy.default
        let descriptor = makeDescriptor()
        let configuration = GenerationEngine3RunConfiguration(
            identity: GenerationEngine3ConfigurationIdentity("config-policy")
        )

        let first = policy.evaluate(descriptor: descriptor, configuration: configuration)
        let second = policy.evaluate(descriptor: descriptor, configuration: configuration)
        XCTAssertEqual(first, second)
        XCTAssertTrue(first.isAccepted)
    }

    // MARK: - Provenance preservation

    func testAdmissionPreservesImmutableIdentityElements() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)
        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity

        _ = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(),
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.runIdentity, runIdentityBefore)
        XCTAssertEqual(run.provenance.artworkIdentity, artworkBefore)
        XCTAssertEqual(run.provenance.enginePostureIdentity, postureBefore)
        XCTAssertEqual(run.canonicalArtwork.identity.artworkIdentity, artworkBefore)
        XCTAssertEqual(run.canonicalArtwork.identity.runIdentity, runIdentityBefore)
        XCTAssertEqual(run.canonicalArtwork.identity.enginePostureIdentity, postureBefore)
    }

    // MARK: - Canonical Artwork Model integration

    func testAdmissionIntegratesWithCanonicalArtworkModelOwnership() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(reference: "model-integration"),
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(result.isAdmitted)
        XCTAssertTrue(run.canonicalArtwork.isOwnedBy(runIdentity: run.runIdentity))
        XCTAssertEqual(run.coreArtworkIdentity, run.canonicalArtwork.identity)
        XCTAssertEqual(type(of: run.canonicalArtwork.facets.sourceIdentity).owningDomain, .import)
        XCTAssertEqual(GenerationEngine3SourceAdmission.domain, .import)
    }

    // MARK: - Diagnostics recording

    func testSuccessfulAdmissionRecordsLifecycleDiagnostic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        _ = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(reference: "diag-success"),
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(diagnostics.count, 1)
        XCTAssertEqual(run.diagnostics.count, 1)
        XCTAssertEqual(run.diagnostics[0].domain, .import)
        XCTAssertEqual(run.diagnostics[0].severity, .info)
        XCTAssertEqual(run.diagnostics[0].category, .lifecycle)
        XCTAssertEqual(run.diagnostics[0].metadata["sourceReference"], "diag-success")
    }

    func testFailedAdmissionRecordsContractDiagnostic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        _ = try GenerationEngine3SourceAdmission.admit(
            descriptor: makeDescriptor(kind: .unsupported),
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, 1)
        XCTAssertEqual(run.diagnostics[0].domain, .import)
        XCTAssertEqual(run.diagnostics[0].severity, .error)
        XCTAssertEqual(run.diagnostics[0].category, .contract)
        XCTAssertEqual(run.diagnostics[0].metadata["failureKind"], "admissionRejected")
    }

    func testMismatchedDiagnosticCollectorFailsClosed() {
        var run = makeRun(runID: "run-a")
        var diagnostics = GenerationEngine3DiagnosticCollector(
            runIdentity: GenerationEngine3RunIdentity("run-other")
        )

        XCTAssertThrowsError(
            try GenerationEngine3SourceAdmission.admit(
                descriptor: makeDescriptor(),
                into: &run,
                diagnostics: &diagnostics
            )
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .ownershipViolation)
        }
        XCTAssertEqual(run.lifecycleStage, .sourced)
        XCTAssertTrue(run.diagnostics.isEmpty)
    }
}
