//
//  GenerationEngine3StudioHangTraceIsolationTests.swift
//  Jeska StudioTests
//
//  S1.0A — Engine 3 Studio generation must not inherit V1/V2 HangTrace
//  watchdog or DEBUG ColouringOptimiser verification.
//

import XCTest
@testable import Jeska_Studio

@MainActor
final class GenerationEngine3StudioHangTraceIsolationTests: XCTestCase {
    private var previousVersion: GenerationEngineVersion = .v3

    override func setUp() {
        super.setUp()
        previousVersion = GenerationEngineSelection.activeVersion
        GenerationEngineSelection.activeVersion = .v3
    }

    override func tearDown() {
        GenerationEngineSelection.activeVersion = previousVersion
        super.tearDown()
    }

    #if DEBUG
    func testLegacyVerificationGateIsOffForV3Only() {
        XCTAssertFalse(
            GeneratorViewModel.shouldLaunchLegacyPipelineVerification(engineVersion: .v3)
        )
        XCTAssertTrue(
            GeneratorViewModel.shouldLaunchLegacyPipelineVerification(engineVersion: .v1)
        )
        XCTAssertTrue(
            GeneratorViewModel.shouldLaunchLegacyPipelineVerification(engineVersion: .v2)
        )
    }
    #endif

    func testV3InitAndGenerationDoNotLaunchLegacyColouringOptimisationVerification() async throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let service = RecordingGenerationEngine3StudioService()
        let viewModel = GeneratorViewModel(
            artworkRepository: RecordingArtworkRepository(),
            engine3StudioService: service
        )

        #if DEBUG
        XCTAssertFalse(
            viewModel.didLaunchLegacyPipelineVerification,
            "V3 Studio runtime must not launch ColouringOptimisationVerification."
        )
        XCTAssertFalse(
            viewModel.didStartLegacyHangTraceWatchdog,
            "V3 generation must not start the legacy HangTrace watchdog."
        )
        #endif

        viewModel.importArtwork(from: fileURL)
        await GenerationEngine3StudioTestWait.untilGenerationSettles(viewModel)

        XCTAssertEqual(service.callCount, 1)
        #if DEBUG
        XCTAssertFalse(
            viewModel.didLaunchLegacyPipelineVerification,
            "V3 generation must not launch ColouringOptimisationVerification."
        )
        XCTAssertFalse(
            viewModel.didStartLegacyHangTraceWatchdog,
            "V3 generation must not start the legacy HangTrace watchdog."
        )
        #endif
        XCTAssertNil(viewModel.quantisationResult)
        XCTAssertNil(viewModel.optimisationResult)
        XCTAssertNil(viewModel.exportResult)
    }

    func testV1AndV2StillStartLegacyHangTraceWatchdog() async throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        for version in [GenerationEngineVersion.v1, .v2] {
            GenerationEngineSelection.activeVersion = version
            let service = RecordingGenerationEngine3StudioService()
            let viewModel = GeneratorViewModel(
                artworkRepository: RecordingArtworkRepository(),
                engine3StudioService: service
            )

            #if DEBUG
            XCTAssertTrue(
                viewModel.didLaunchLegacyPipelineVerification,
                "V1/V2 development must still launch the legacy verification suite."
            )
            #endif

            viewModel.importArtwork(from: fileURL)
            await GenerationEngine3StudioTestWait.untilGenerationSettles(viewModel)

            XCTAssertEqual(service.callCount, 0, "Engine 3 must not run for \(version)")
            XCTAssertNotNil(viewModel.quantisationResult)
            #if DEBUG
            XCTAssertTrue(
                viewModel.didStartLegacyHangTraceWatchdog,
                "\(version) must still start the HangTrace watchdog."
            )
            #endif
        }
    }

    func testScheduleQuantisationStartsHangTraceWatchdogOnlyAfterV3Return() throws {
        let source = try String(contentsOf: generatorViewModelSourceURL(), encoding: .utf8)
        let schedule = try XCTUnwrap(
            source.range(of: "private func scheduleQuantisation()"),
            "scheduleQuantisation() must remain in GeneratorViewModel."
        )
        let afterSchedule = source[schedule.lowerBound...]

        let v3Branch = try XCTUnwrap(
            afterSchedule.range(of: "if engineVersion == .v3"),
            "V3 must still branch in scheduleQuantisation()."
        )
        let engine3Call = try XCTUnwrap(
            afterSchedule.range(of: "runGenerationEngine3("),
            "V3 must still reach GenerationEngine3StudioService."
        )
        let watchdog = try XCTUnwrap(
            afterSchedule.range(of: "HangTrace.startWatchdog"),
            "V1/V2 HangTrace watchdog must remain in scheduleQuantisation()."
        )
        XCTAssertLessThan(
            v3Branch.lowerBound,
            engine3Call.lowerBound,
            "The V3 branch must call runGenerationEngine3."
        )
        XCTAssertLessThan(
            engine3Call.lowerBound,
            watchdog.lowerBound,
            "The V3 branch must execute before the legacy HangTrace watchdog starts."
        )
        XCTAssertTrue(afterSchedule.contains("engine3Service"))
        let v3Span = source[v3Branch.lowerBound..<watchdog.lowerBound]
        XCTAssertTrue(v3Span.contains("runGenerationEngine3("))
        XCTAssertFalse(v3Span.contains("ColourQuantisationInput"))
        XCTAssertFalse(v3Span.contains("runGenerationV2Pipeline"))
        XCTAssertFalse(v3Span.contains("ColouringOptimiserEngine"))
        XCTAssertFalse(v3Span.contains("DifficultyAdjustmentPass"))
        XCTAssertFalse(v3Span.contains("KMeansColourQuantisationEngine"))
        XCTAssertFalse(v3Span.contains("PlaceholderGenerationV2Pipeline"))
    }

    func testInitGatesLegacyVerificationAwayFromV3() throws {
        let source = try String(contentsOf: generatorViewModelSourceURL(), encoding: .utf8)
        XCTAssertTrue(source.contains("shouldLaunchLegacyPipelineVerification"))
        XCTAssertTrue(source.contains("ColouringOptimisationVerification.run()"))
        XCTAssertTrue(source.contains("runSegmentationVerificationIfNeeded()"))
        XCTAssertTrue(
            source.contains("engineVersion != .v3"),
            "V3 must be the only version that skips legacy verification."
        )
        XCTAssertTrue(source.contains("GenerationEngine3StudioStageLog.start()"))
        XCTAssertTrue(source.contains("stageAsync(\"persistence\")"))
        XCTAssertTrue(source.contains("GenerationEngine3StudioStageLog.complete()"))
    }

    private func generatorViewModelSourceURL() throws -> URL {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Jeska Studio/ViewModels/GeneratorViewModel.swift")
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path), url.path)
        return url
    }
}
