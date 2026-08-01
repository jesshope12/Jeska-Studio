//
//  GenerationEngine3DiagnosticsInfrastructureTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 diagnostics infrastructure.
//  No subsystem or generation behaviour is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3DiagnosticsInfrastructureTests: XCTestCase {
    private let runIdentity = GenerationEngine3RunIdentity("diag-run-1")

    private func makeRecorder(
        domain: GenerationEngine3Domain = .import
    ) -> GenerationEngine3DiagnosticRecorder {
        GenerationEngine3DiagnosticRecorder(domain: domain, runIdentity: runIdentity)
    }

    private func makeRun() -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: runIdentity,
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("config-1")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("engine3-posture-1")
            )
        )
    }

    func testRecordingEventsAssignsMonotonicSequences() throws {
        var collector = GenerationEngine3DiagnosticCollector(runIdentity: runIdentity)
        let recorder = makeRecorder()

        let first = try collector.record(
            using: recorder,
            detail: "first",
            severity: .info,
            category: .lifecycle
        )
        let second = try collector.record(
            using: recorder,
            detail: "second",
            severity: .warning,
            category: .contract
        )

        XCTAssertEqual(first.timestamp.sequence, 0)
        XCTAssertEqual(second.timestamp.sequence, 1)
        XCTAssertEqual(collector.count, 2)
    }

    func testOrderingIsChronologicalAndAppendOnly() throws {
        var collector = GenerationEngine3DiagnosticCollector(runIdentity: runIdentity)
        let recorder = makeRecorder()

        try collector.record(
            using: recorder,
            detail: "a",
            severity: .debug,
            category: .general
        )
        try collector.record(
            using: recorder,
            detail: "b",
            severity: .info,
            category: .general
        )
        try collector.record(
            using: recorder,
            detail: "c",
            severity: .error,
            category: .general
        )

        let beforeMutation = collector.records
        XCTAssertEqual(collector.records.map(\.detail), ["a", "b", "c"])
        XCTAssertEqual(
            collector.records.map(\.timestamp.sequence),
            [0, 1, 2]
        )
        XCTAssertEqual(collector.records, beforeMutation)
    }

    func testMetadataPreservation() throws {
        var collector = GenerationEngine3DiagnosticCollector(runIdentity: runIdentity)
        let recorder = makeRecorder(domain: .sceneUnderstanding)
        let metadata = GenerationEngine3DiagnosticMetadata(entries: [
            "key": "value",
            "facet": "absent",
        ])

        let record = try collector.record(
            using: recorder,
            detail: "metadata note",
            severity: .info,
            category: .ownership,
            metadata: metadata
        )

        XCTAssertEqual(record.metadata["key"], "value")
        XCTAssertEqual(record.metadata["facet"], "absent")
        XCTAssertEqual(record.metadata.sortedKeys, ["facet", "key"])
        XCTAssertEqual(record.domain, .sceneUnderstanding)
    }

    func testSeverityAndCategoryArePreserved() throws {
        var collector = GenerationEngine3DiagnosticCollector(runIdentity: runIdentity)
        let recorder = makeRecorder()

        let record = try collector.record(
            using: recorder,
            detail: "severity note",
            severity: .error,
            category: .contract
        )

        XCTAssertEqual(record.severity, .error)
        XCTAssertEqual(record.category, .contract)
        XCTAssertEqual(record.event.severity, .error)
        XCTAssertEqual(record.event.category, .contract)
    }

    func testCollectorRejectsMismatchedRecorderOwnership() {
        var collector = GenerationEngine3DiagnosticCollector(runIdentity: runIdentity)
        let foreignRecorder = GenerationEngine3DiagnosticRecorder(
            domain: .import,
            runIdentity: GenerationEngine3RunIdentity("other-run")
        )

        XCTAssertThrowsError(
            try collector.record(
                using: foreignRecorder,
                detail: "foreign",
                severity: .warning,
                category: .ownership
            )
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .ownershipViolation)
            XCTAssertTrue(collector.records.isEmpty)
        }
    }

    func testCollectorAppendsToGenerationRunWithoutClearingHistory() throws {
        var collector = GenerationEngine3DiagnosticCollector(runIdentity: runIdentity)
        let recorder = makeRecorder()
        try collector.record(
            using: recorder,
            detail: "one",
            severity: .info,
            category: .timing,
            wallClock: Date(timeIntervalSince1970: 50)
        )
        try collector.record(
            using: recorder,
            detail: "two",
            severity: .info,
            category: .timing
        )

        var run = makeRun()
        try collector.append(to: &run)

        XCTAssertEqual(run.diagnostics.count, 2)
        XCTAssertEqual(run.diagnostics.map(\.detail), ["one", "two"])
        XCTAssertEqual(run.diagnostics[0].timestamp.wallClock, Date(timeIntervalSince1970: 50))
        XCTAssertEqual(collector.count, 2)
        XCTAssertEqual(collector.records.map(\.detail), ["one", "two"])
    }

    func testRecorderBakesSubsystemOwnershipIntoEvents() {
        let recorder = makeRecorder(domain: .qualityValidation)
        let event = recorder.makeEvent(
            detail: "owned",
            severity: .warning,
            category: .lifecycle,
            timestamp: GenerationEngine3DiagnosticTimestamp(sequence: 7)
        )

        XCTAssertEqual(event.domain, .qualityValidation)
        XCTAssertEqual(event.runIdentity, runIdentity)
        XCTAssertEqual(event.timestamp.sequence, 7)
        XCTAssertNil(event.timestamp.wallClock)
    }
}
