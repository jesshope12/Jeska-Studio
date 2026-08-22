//
//  GenerationEngine3StudioIntegrationTests.swift
//  Jeska StudioTests
//
//  S1.0 — Studio generation workflow reaches Engine 3 without V1/V2 fallback.
//

import XCTest
@testable import Jeska_Studio

@MainActor
final class GenerationEngine3StudioIntegrationTests: XCTestCase {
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

    func testEngineSelectionKeepsV1AndV2AndAddsV3() {
        XCTAssertEqual(GenerationEngineVersion.allCases, [.v1, .v2, .v3])
        GenerationEngineSelection.activeVersion = .v3
        XCTAssertEqual(GenerationEngineSelection.activeVersion, .v3)
        GenerationEngineSelection.activeVersion = .v2
        XCTAssertEqual(GenerationEngineSelection.activeVersion, .v2)
        GenerationEngineSelection.activeVersion = .v1
        XCTAssertEqual(GenerationEngineSelection.activeVersion, .v1)
    }

    func testV3SelectionReachesStudioEngine3ServiceWithoutV2OrKMeans() async throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let repository = RecordingArtworkRepository()
        let service = RecordingGenerationEngine3StudioService()
        let viewModel = GeneratorViewModel(
            artworkRepository: repository,
            engine3StudioService: service
        )

        viewModel.importArtwork(from: fileURL)
        await GenerationEngine3StudioTestWait.untilGenerationSettles(viewModel)

        XCTAssertEqual(service.callCount, 1)
        XCTAssertEqual(service.sourceURLs.first?.standardizedFileURL, fileURL.standardizedFileURL)
        XCTAssertNil(viewModel.quantisationResult)
        XCTAssertNil(viewModel.segmentationResult)
        XCTAssertNil(viewModel.optimisationResult)
        XCTAssertNil(viewModel.numberPlacementResult)
        XCTAssertNil(viewModel.paletteAssignmentResult)
        XCTAssertNil(viewModel.exportResult)
        XCTAssertNil(viewModel.quantisationErrorMessage)
        XCTAssertNotNil(viewModel.completedGenerationArtwork)
        XCTAssertNotNil(viewModel.paintByNumberPreviewImage)
        XCTAssertGreaterThan(viewModel.engine3PhysicalColourCount ?? 0, 0)
        XCTAssertEqual(repository.saveRuntimeAssetsCallCount, 1)
        XCTAssertEqual(repository.savedAssets, service.lastResult?.runtimeAssets)
    }

    func testExistingArtworkPersistenceReceivesMappedEngine3Assets() async throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("studio-e3-artwork-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let repository = FileArtworkRepository(
            storageLocation: FileArtworkStorageLocation(rootURL: root)
        )
        let service = RecordingGenerationEngine3StudioService()
        let viewModel = GeneratorViewModel(
            artworkRepository: repository,
            engine3StudioService: service
        )

        viewModel.importArtwork(from: fileURL)
        await GenerationEngine3StudioTestWait.untilGenerationSettles(viewModel)

        let artwork = try XCTUnwrap(viewModel.completedGenerationArtwork)
        let stored = try XCTUnwrap(try repository.loadRuntimeAssets(for: artwork.id))
        XCTAssertEqual(stored, service.lastResult?.runtimeAssets)
        XCTAssertNil(viewModel.exportResult)
    }

    func testV3SettingsDoNotRetriggerOrAlterPhysicalGeneration() async throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let repository = RecordingArtworkRepository()
        let service = RecordingGenerationEngine3StudioService()
        let viewModel = GeneratorViewModel(
            artworkRepository: repository,
            engine3StudioService: service
        )

        viewModel.importArtwork(from: fileURL)
        await GenerationEngine3StudioTestWait.untilGenerationSettles(viewModel)
        let producedCount = try XCTUnwrap(viewModel.engine3PhysicalColourCount)
        XCTAssertEqual(service.callCount, 1)

        viewModel.colourCount = 8
        viewModel.difficulty = .masterpiece
        viewModel.colourCompatibilityStrategy = .perceptualCalibrated
        try? await Task.sleep(for: .milliseconds(250))

        XCTAssertEqual(service.callCount, 1)
        XCTAssertEqual(viewModel.engine3PhysicalColourCount, producedCount)
        XCTAssertNotEqual(producedCount, viewModel.colourCount)
    }

    func testV1AndV2PathsDoNotCallEngine3Service() async throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        for version in [GenerationEngineVersion.v1, .v2] {
            GenerationEngineSelection.activeVersion = version
            let repository = RecordingArtworkRepository()
            let service = RecordingGenerationEngine3StudioService()
            let viewModel = GeneratorViewModel(
                artworkRepository: repository,
                engine3StudioService: service
            )

            viewModel.importArtwork(from: fileURL)
            await GenerationEngine3StudioTestWait.untilGenerationSettles(viewModel)

            XCTAssertEqual(service.callCount, 0, "Engine 3 must not run for \(version)")
            XCTAssertNotNil(
                viewModel.quantisationResult,
                "KMeans quantisation must still run for \(version)"
            )
            #if DEBUG
            XCTAssertTrue(
                viewModel.didStartLegacyHangTraceWatchdog,
                "V1/V2 must retain the HangTrace watchdog."
            )
            #endif
        }
    }

    func testEngine3FailureIsSurfacedWithoutV2Fallback() async throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let repository = RecordingArtworkRepository()
        let viewModel = GeneratorViewModel(
            artworkRepository: repository,
            engine3StudioService: ThrowingGenerationEngine3StudioService()
        )

        viewModel.importArtwork(from: fileURL)
        await GenerationEngine3StudioTestWait.untilGenerationSettles(viewModel)

        XCTAssertEqual(
            viewModel.quantisationErrorMessage,
            "Forced Engine 3 failure for Studio integration test."
        )
        XCTAssertNil(viewModel.quantisationResult)
        XCTAssertNil(viewModel.exportResult)
        XCTAssertNil(viewModel.completedGenerationArtwork)
        XCTAssertEqual(repository.saveRuntimeAssetsCallCount, 0)
    }

    func testNoLegacyExportResultOrEncoderOnV3Success() async throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let repository = RecordingArtworkRepository()
        let viewModel = GeneratorViewModel(artworkRepository: repository)
        viewModel.importArtwork(from: fileURL)
        await GenerationEngine3StudioTestWait.untilGenerationSettles(viewModel)

        XCTAssertNil(viewModel.exportResult)
        XCTAssertNotNil(repository.savedAssets)
        XCTAssertNotNil(viewModel.completedGenerationArtwork)
    }

    func testStudioAdapterSourcesDoNotImportTestOnlySequencer() throws {
        let files = [
            "Jeska Studio/Services/GenerationEngine3StudioService.swift",
            "Jeska Studio/Services/GenerationEngine3StudioPreviewRenderer.swift",
            "Jeska Studio/Persistence/Artwork/GenerationEngine3ArtworkRuntimeMapper.swift",
            "Jeska Studio/ViewModels/GeneratorViewModel.swift"
        ]
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        for relative in files {
            let source = try String(
                contentsOf: root.appendingPathComponent(relative),
                encoding: .utf8
            )
            XCTAssertFalse(
                source.contains("GenerationEngine3PhysicalEndToEndSupport"),
                relative
            )
        }
    }
}
