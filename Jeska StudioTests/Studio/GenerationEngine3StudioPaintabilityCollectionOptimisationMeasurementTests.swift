//
//  GenerationEngine3StudioPaintabilityCollectionOptimisationMeasurementTests.swift
//  Jeska StudioTests
//
//  S1.0D — 5×5 Studio V3 physical-output fingerprint for collection optimisation.
//  Does not change Engine 3 behaviour. Prints hashes so before/after runs
//  can prove package bytes remain identical.
//

import CryptoKit
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3StudioPaintabilityCollectionOptimisationMeasurementTests: XCTestCase {
    func testFiveByFiveStudioV3PhysicalOutputFingerprint() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let started = CFAbsoluteTimeGetCurrent()
        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-s10d-paintability-collection",
            artworkTitle: "S1.0D Paintability Collection Fixture"
        )
        let totalMilliseconds = Int(((CFAbsoluteTimeGetCurrent() - started) * 1000).rounded())

        let geometry = sha256(result.packageContents.geometryData)
        let preview = sha256(result.packageContents.previewData)
        let lineArt = sha256(result.packageContents.lineArtData)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let metadata = sha256(try encoder.encode(result.packageContents.metadata))
        let manifest = sha256(try encoder.encode(result.packageContents.manifest))
        let paletteNumbers = result.packageContents.palette.colours.map(\.displayNumber)

        let fingerprint = [
            "totalStudioGenerationMs=\(totalMilliseconds)",
            "physicalColourCount=\(result.physicalColourCount)",
            "physicalRegionCount=\(result.physicalRegionCount)",
            "publicationState=\(result.publicationExportContract.publication.publicationState.rawValue)",
            "exportEligible=\(result.publicationExportContract.isExportEligible)",
            "paletteDisplayNumbers=\(paletteNumbers.map(String.init).joined(separator: ","))",
            "geometrySHA256=\(geometry)",
            "previewSHA256=\(preview)",
            "lineArtSHA256=\(lineArt)",
            "metadataSHA256=\(metadata)",
            "manifestSHA256=\(manifest)",
        ].joined(separator: "\n")

        fputs("[S1.0D] 5x5 fingerprint\n\(fingerprint)\n", stderr)
        fflush(stderr)

        let defaultPath = NSTemporaryDirectory() + "jeska-s10d-fingerprint.txt"
        let path = ProcessInfo.processInfo.environment["S10D_HASH_PATH"] ?? defaultPath
        try fingerprint.write(toFile: path, atomically: true, encoding: .utf8)
        fputs("[S1.0D] wrote fingerprint to \(path)\n", stderr)
        fflush(stderr)

        XCTAssertGreaterThan(result.physicalColourCount, 0)
        XCTAssertGreaterThan(result.physicalRegionCount, 0)
        XCTAssertEqual(
            result.publicationExportContract.publication.publicationState,
            .publicationReady
        )
        XCTAssertFalse(result.packageContents.geometryData.isEmpty)
        XCTAssertFalse(result.packageContents.previewData.isEmpty)
        XCTAssertFalse(result.packageContents.lineArtData.isEmpty)
    }

    private func sha256(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}
