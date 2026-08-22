//
//  GenerationEngine3ArtworkRuntimeMapperTests.swift
//  Jeska StudioTests
//
//  S1.0 — JeskaPackageContents maps into ArtworkRuntimeAssets without
//  reconstructing physical authority or using ArtworkRuntimeAssetEncoder.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ArtworkRuntimeMapperTests: XCTestCase {
    func testMapsPackageContentsWithoutRebuildingPhysicalAuthority() throws {
        let contents = JeskaPackageContents(
            manifest: JeskaPackageManifest.makeRequired(
                formatVersion: JeskaPackageContentsBuilder.formatVersion,
                packageIdentifier: "studio-mapper-fixture"
            ),
            metadata: JeskaArtworkMetadata(
                title: "Mapper Fixture",
                collection: "",
                author: "Jeska Studio",
                difficulty: "",
                estimatedPaintingTimeMinutes: nil,
                regionCount: 2,
                colourCount: 2,
                exportVersion: "physical-geometry-v3"
            ),
            palette: JeskaPackagePalette(
                colours: [
                    JeskaPackagePaletteColour(
                        id: "paint-1",
                        displayNumber: 1,
                        red: 255,
                        green: 0,
                        blue: 0,
                        redBits: 1,
                        greenBits: 2,
                        blueBits: 3
                    ),
                    JeskaPackagePaletteColour(
                        id: "paint-2",
                        displayNumber: 2,
                        red: 0,
                        green: 255,
                        blue: 0
                    )
                ]
            ),
            geometryData: Data([0x4A, 0x53, 0x4B, 0x47, 0x03]),
            previewData: Data([0x89, 0x50, 0x4E, 0x47]),
            lineArtData: Data([0x89, 0x50, 0x4E, 0x47, 0x0A])
        )

        let assets = try GenerationEngine3ArtworkRuntimeMapper.map(contents)
        let expectedPalette = try PaletteWriter().encode(contents.palette)

        XCTAssertEqual(assets.previewData, contents.previewData)
        XCTAssertEqual(assets.lineArtData, contents.lineArtData)
        XCTAssertEqual(assets.geometryData, contents.geometryData)
        XCTAssertEqual(assets.paletteData, expectedPalette)
        XCTAssertNotEqual(assets.paletteData, Data())
    }

    func testMapperSourceDoesNotUseLegacyEncoderOrExportResult() throws {
        let source = try String(contentsOf: mapperSourceURL(), encoding: .utf8)
        XCTAssertFalse(source.contains("ArtworkRuntimeAssetEncoder.encode"))
        XCTAssertFalse(source.contains("ExportEngine"))
        XCTAssertTrue(source.contains("PaletteWriter"))
    }

    private func mapperSourceURL() throws -> URL {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent(
                "Jeska Studio/Persistence/Artwork/GenerationEngine3ArtworkRuntimeMapper.swift"
            )
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path), url.path)
        return url
    }
}
