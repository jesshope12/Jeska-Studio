//
//  GenerationEngine3RunTests.swift
//  Jeska StudioTests
//
//  Lightweight unit tests for Generation Engine 3 Generation Run execution state.
//  No generation behaviour is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3RunTests: XCTestCase {
    private func makeRun(
        runID: String = "run-1",
        configurationID: String = "config-1",
        artworkID: String = "artwork-1",
        postureID: String = "engine3-posture-1"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configurationID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(postureID)
            )
        )
    }

    func testRunCreationStartsInSourcedLifecycleWithEmptyExecutionState() {
        let run = makeRun()

        XCTAssertEqual(run.lifecycleStage, .sourced)
        XCTAssertEqual(run.cancellation, .notCancelled)
        XCTAssertFalse(run.isCancelled)
        XCTAssertTrue(run.diagnostics.isEmpty)
        XCTAssertTrue(run.progressReports.isEmpty)
        XCTAssertNil(run.currentProgress)
        XCTAssertNil(run.timing.startedAt)
        XCTAssertNil(run.timing.endedAt)
        XCTAssertNil(run.provenance.sourceIdentityLinkage)
    }

    func testRunPreservesIdentityAndConfiguration() {
        let run = makeRun(runID: "run-abc", configurationID: "config-xyz")

        XCTAssertEqual(run.runIdentity, GenerationEngine3RunIdentity("run-abc"))
        XCTAssertEqual(
            run.configuration.identity,
            GenerationEngine3ConfigurationIdentity("config-xyz")
        )
        XCTAssertEqual(run.provenance.artworkIdentity, GenerationEngine3ArtworkIdentity("artwork-1"))
        XCTAssertEqual(
            run.provenance.enginePostureIdentity,
            GenerationEngine3EnginePostureIdentity("engine3-posture-1")
        )
    }

    func testLifecycleTransitionsRecordArchitectureStages() throws {
        var run = makeRun()

        try run.transitionLifecycle(to: .admitted)
        XCTAssertEqual(run.lifecycleStage, .admitted)

        try run.transitionLifecycle(to: .understood)
        XCTAssertEqual(run.lifecycleStage, .understood)

        // Intentional re-entry remains representable as execution state.
        try run.transitionLifecycle(to: .admitted)
        XCTAssertEqual(run.lifecycleStage, .admitted)
    }

    func testProgressOwnershipAggregatesSubsystemReports() {
        var run = makeRun()
        let first = GenerationEngine3ProgressSnapshot(
            domain: .import,
            lifecycleStage: .admitted,
            isStageComplete: true
        )
        let second = GenerationEngine3ProgressSnapshot(
            domain: .sceneUnderstanding,
            lifecycleStage: .understood,
            isStageComplete: false
        )

        run.recordProgress(first)
        run.recordProgress(second)

        XCTAssertEqual(run.progressReports.count, 2)
        XCTAssertEqual(run.currentProgress, second)
        XCTAssertEqual(run.progressReports.first, first)
    }

    func testDiagnosticsOwnershipAcceptsMatchingRunIdentity() throws {
        var run = makeRun(runID: "run-diagnostics")
        let diagnostic = GenerationEngine3DiagnosticRecord(
            domain: .import,
            runIdentity: GenerationEngine3RunIdentity("run-diagnostics"),
            detail: "admission note"
        )

        try run.appendDiagnostic(diagnostic)

        XCTAssertEqual(run.diagnostics.count, 1)
        XCTAssertEqual(run.diagnostics[0].detail, "admission note")
        XCTAssertEqual(run.diagnostics[0].domain, .import)
    }

    func testDiagnosticsOwnershipRejectsMismatchedRunIdentity() {
        var run = makeRun(runID: "run-owner")
        let diagnostic = GenerationEngine3DiagnosticRecord(
            domain: .import,
            runIdentity: GenerationEngine3RunIdentity("run-other"),
            detail: "foreign diagnostic"
        )

        XCTAssertThrowsError(try run.appendDiagnostic(diagnostic)) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .ownershipViolation)
            XCTAssertTrue(run.diagnostics.isEmpty)
        }
    }

    func testCancellationAndTimingAreExecutionStateOnly() throws {
        var run = makeRun()
        let start = Date(timeIntervalSince1970: 100)
        let end = Date(timeIntervalSince1970: 130)

        run.recordTimingStart(at: start)
        run.recordTimingEnd(at: end)
        run.markCancelled()
        try run.bindSourceIdentity(GenerationEngine3SourceIdentity("source-1"))

        XCTAssertEqual(run.timing.startedAt, start)
        XCTAssertEqual(run.timing.endedAt, end)
        XCTAssertEqual(run.timing.elapsedSeconds, 30)
        XCTAssertTrue(run.isCancelled)
        XCTAssertEqual(
            run.provenance.sourceIdentityLinkage,
            GenerationEngine3SourceIdentityLinkage(GenerationEngine3SourceIdentity("source-1"))
        )
        XCTAssertEqual(
            run.coreArtworkIdentity.sourceIdentity,
            GenerationEngine3SourceIdentity("source-1")
        )
    }

    func testCoreArtworkIdentityReflectsRunOwnership() {
        let run = makeRun(runID: "run-core", artworkID: "artwork-core", postureID: "posture-core")

        let identity = run.coreArtworkIdentity

        XCTAssertEqual(identity.runIdentity, GenerationEngine3RunIdentity("run-core"))
        XCTAssertEqual(identity.artworkIdentity, GenerationEngine3ArtworkIdentity("artwork-core"))
        XCTAssertEqual(
            identity.enginePostureIdentity,
            GenerationEngine3EnginePostureIdentity("posture-core")
        )
        XCTAssertNil(identity.sourceIdentity)
        XCTAssertTrue(identity.isOwnedBy(runIdentity: run.runIdentity))
        XCTAssertTrue(identity.authors(artworkIdentity: run.provenance.artworkIdentity))
    }
}
