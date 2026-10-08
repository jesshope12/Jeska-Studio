//
//  GenerationEngine3S11RealArtworkDiagnosticCorpusTests.swift
//  Jeska StudioTests
//
//  S1.1 — real-artwork diagnostic corpus on the Studio Engine 3 production path.
//  Does not change Engine 3 algorithms, thresholds, or validation rules.
//

import CryptoKit
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3S11RealArtworkDiagnosticCorpusTests: XCTestCase {
    func testCorpusManifestPreservesIdentityAndSevenArtworkRegistry() throws {
        let root = try corpusRoot()
        let manifest = try loadManifest(from: root)
        XCTAssertEqual(manifest.corpus, "s1.1-real-artwork-diagnostic")
        XCTAssertEqual(manifest.milestone, "S1.1")
        XCTAssertEqual(manifest.entries.count, 9)

        let ordinals = manifest.entries.map(\.ordinal)
        XCTAssertEqual(ordinals, ["01", "02", "03", "04", "05", "06", "07", "08", "09"])

        for entry in manifest.entries {
            XCTAssertFalse(entry.purpose.isEmpty)
            XCTAssertFalse(entry.intendedCharacteristic.isEmpty)
            let fileURL = root.appendingPathComponent(entry.filename)
            XCTAssertTrue(FileManager.default.fileExists(atPath: fileURL.path), entry.filename)
            let data = try Data(contentsOf: fileURL)
            XCTAssertEqual(SHA256.hash(data: data).hex, entry.sha256, entry.filename)
        }

        let fox = try XCTUnwrap(manifest.entries.first { $0.ordinal == "02" })
        XCTAssertEqual(fox.displayName, "Golden Retriever")
        XCTAssertEqual(fox.observedSubject, "red fox")
        XCTAssertEqual(fox.purpose, "fur and organic boundaries")

        let registry = try String(
            contentsOf: repositoryRoot()
                .appendingPathComponent("Documentation/TEST_ARTWORK.md"),
            encoding: .utf8
        )
        let sevenNames = [
            "Cherry Blossom Garden",
            "Lavender Fields",
            "Forest Path",
            "Mountain Lake",
            "Lighthouse",
            "Rose Garden",
            "Woodland Animals"
        ]
        for name in sevenNames {
            XCTAssertTrue(registry.contains(name), name)
        }
        XCTAssertFalse(registry.contains("s1.1.01.classic-car"))
        for name in sevenNames {
            XCTAssertTrue(
                registry.contains("| \(name) |"),
                "Seven-artwork registry row was renamed or removed: \(name)"
            )
        }
    }

    func testStudioFixtureObservationRecordsProductionPathAndRepeats() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let first = try runProductionPath(
            sourceURL: fileURL,
            artworkIdentifier: "s1.1-fixture",
            artworkTitle: "S1.1 Fixture"
        )
        let second = try runProductionPath(
            sourceURL: fileURL,
            artworkIdentifier: "s1.1-fixture",
            artworkTitle: "S1.1 Fixture"
        )

        XCTAssertNil(first.record.failureStage)
        XCTAssertEqual(first.record.qualityOutcome, "valid")
        XCTAssertEqual(first.record.publicationResult, "admitted:publicationReady")
        XCTAssertEqual(first.record.exportAssemblyResult, "assembled")
        XCTAssertEqual(first.exportWriteResult, "written")
        XCTAssertGreaterThan(first.record.paletteCount ?? 0, 0)
        XCTAssertGreaterThan(first.record.regionCount ?? 0, 0)
        XCTAssertEqual(first.record.paintableRegionCount, first.record.regionCount)
        XCTAssertEqual(first.record.geometryValidity, "valid")
        XCTAssertEqual(first.record.annotationValidity, "valid")
        XCTAssertNotNil(first.record.coverage)
        XCTAssertNotNil(first.peakPhysicalFootprintDeltaBytes)
        XCTAssertGreaterThan(first.wallNanoseconds, 0)
        XCTAssertFalse(first.stageNanoseconds.isEmpty)

        XCTAssertEqual(first.record, second.record)
        XCTAssertEqual(first.packageSHA256, second.packageSHA256)
        XCTAssertEqual(differences(between: first, and: second), [])
    }

    func testRealArtworkDiagnosticCorpusBaseline() throws {
        guard corpusExecutionEnabled() else {
            throw XCTSkip(
                "Set S11_RUN_CORPUS=1 or create RUN_BASELINE in the corpus folder to run the nine-image production baseline."
            )
        }

        let root = try corpusRoot()
        let manifest = try loadManifest(from: root)
        var images: [ImageBaseline] = []
        let resultsURL = root.appendingPathComponent("baseline-results.json")

        for entry in manifest.entries {
            fputs("[S1.1] BEGIN \(entry.ordinal) \(entry.displayName)\n", stderr)
            fflush(stderr)
            let sourceURL = root.appendingPathComponent(entry.filename)
            let first = runProductionPathRecordingFailure(
                sourceURL: sourceURL,
                artworkIdentifier: entry.identifier,
                artworkTitle: entry.displayName
            )
            fputs(
                "[S1.1] RUN1 \(entry.ordinal) failure=\(first.record.failureStage ?? "none") palette=\(first.record.paletteCount.map(String.init) ?? "-") regions=\(first.record.regionCount.map(String.init) ?? "-") quality=\(first.record.qualityOutcome ?? "-")\n",
                stderr
            )
            fflush(stderr)
            let second = runProductionPathRecordingFailure(
                sourceURL: sourceURL,
                artworkIdentifier: entry.identifier,
                artworkTitle: entry.displayName
            )
            fputs(
                "[S1.1] RUN2 \(entry.ordinal) failure=\(second.record.failureStage ?? "none") quality=\(second.record.qualityOutcome ?? "-")\n",
                stderr
            )
            fflush(stderr)

            let image = ImageBaseline(
                ordinal: entry.ordinal,
                identifier: entry.identifier,
                displayName: entry.displayName,
                purpose: entry.purpose,
                observedSubject: entry.observedSubject,
                runs: [first, second],
                deterministicEquivalence: differences(between: first, and: second).isEmpty,
                differences: differences(between: first, and: second)
            )
            images.append(image)
            let payload = CorpusBaselineFile(
                milestone: "S1.1",
                corpus: manifest.corpus,
                productionPath: "GenerationEngine3StudioService E3.64–E3.71",
                validationCriteriaChanged: false,
                images: images
            )
            let encoded = try encodeResults(payload)
            let temporaryResults = FileManager.default.temporaryDirectory
                .appendingPathComponent("s1.1-baseline-results.json")
            try encoded.write(to: temporaryResults, options: .atomic)
            fputs("[S1.1] WROTE \(temporaryResults.path)\n", stderr)
            fputs(summaryLine(image), stderr)
            fflush(stderr)
            do {
                try encoded.write(to: resultsURL, options: .atomic)
            } catch {
                fputs(
                    "[S1.1] corpus-folder write skipped: \((error as? LocalizedError)?.errorDescription ?? String(describing: error))\n",
                    stderr
                )
                fflush(stderr)
            }
        }

        XCTAssertEqual(images.count, 9)
        let temporaryResults = FileManager.default.temporaryDirectory
            .appendingPathComponent("s1.1-baseline-results.json")
        XCTAssertTrue(FileManager.default.fileExists(atPath: temporaryResults.path))
    }

    // MARK: - Production path

    private struct RunCapture: Codable, Equatable {
        var record: GenerationEngine3StudioPipelineRecord
        var stageNanoseconds: [String: UInt64]
        var wallNanoseconds: UInt64
        var peakPhysicalFootprintDeltaBytes: UInt64?
        var exportWriteResult: String
        var packageByteCount: Int?
        var packageSHA256: [String: String]
    }

    private func runProductionPath(
        sourceURL: URL,
        artworkIdentifier: String,
        artworkTitle: String
    ) throws -> RunCapture {
        let observation = GenerationEngine3StudioPipelineObservation()
        let sampler = PhysicalFootprintSampler()
        let started = DispatchTime.now().uptimeNanoseconds
        sampler.start()
        let result = try GenerationEngine3StudioService().generate(
            sourceURL: sourceURL,
            artworkIdentifier: artworkIdentifier,
            artworkTitle: artworkTitle,
            observation: observation
        )
        let packageURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("s1.1-\(UUID().uuidString).jeska", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: packageURL) }
        let exported = try GenerationEngine3PhysicalExport.export(
            contract: result.publicationExportContract,
            presentation: GenerationEngine3PhysicalExportPresentation(
                previewData: result.packageContents.previewData,
                lineArtData: result.packageContents.lineArtData,
                artworkTitle: artworkTitle
            ),
            to: packageURL
        )
        let footprint = sampler.stop()
        let wall = DispatchTime.now().uptimeNanoseconds &- started
        let hashes = try packageHashes(at: packageURL)
        var byteCount = 0
        for file in exported.writeResult?.writtenFiles ?? [] {
            let values = try file.resourceValues(forKeys: [.fileSizeKey])
            byteCount += values.fileSize ?? 0
        }
        return RunCapture(
            record: observation.record,
            stageNanoseconds: observation.stageNanoseconds,
            wallNanoseconds: wall,
            peakPhysicalFootprintDeltaBytes: footprint,
            exportWriteResult: exported.writeResult == nil ? "export returned no write result" : "written",
            packageByteCount: byteCount,
            packageSHA256: hashes
        )
    }

    private func runProductionPathRecordingFailure(
        sourceURL: URL,
        artworkIdentifier: String,
        artworkTitle: String
    ) -> RunCapture {
        let observation = GenerationEngine3StudioPipelineObservation()
        let sampler = PhysicalFootprintSampler()
        let started = DispatchTime.now().uptimeNanoseconds
        sampler.start()
        var exportWriteResult = "not reached"
        var packageByteCount: Int?
        var packageSHA256: [String: String] = [:]
        do {
            let result = try GenerationEngine3StudioService().generate(
                sourceURL: sourceURL,
                artworkIdentifier: artworkIdentifier,
                artworkTitle: artworkTitle,
                observation: observation
            )
            let packageURL = FileManager.default.temporaryDirectory
                .appendingPathComponent("s1.1-\(UUID().uuidString).jeska", isDirectory: true)
            defer { try? FileManager.default.removeItem(at: packageURL) }
            let exported = try GenerationEngine3PhysicalExport.export(
                contract: result.publicationExportContract,
                presentation: GenerationEngine3PhysicalExportPresentation(
                    previewData: result.packageContents.previewData,
                    lineArtData: result.packageContents.lineArtData,
                    artworkTitle: artworkTitle
                ),
                to: packageURL
            )
            packageSHA256 = try packageHashes(at: packageURL)
            var byteCount = 0
            for file in exported.writeResult?.writtenFiles ?? [] {
                let values = try file.resourceValues(forKeys: [.fileSizeKey])
                byteCount += values.fileSize ?? 0
            }
            packageByteCount = byteCount
            exportWriteResult = exported.writeResult == nil ? "export returned no write result" : "written"
        } catch {
            if observation.record.failureStage == nil {
                observation.recordFailure(stage: "export", error: error)
            }
            if observation.record.exportAssemblyResult == "assembled" {
                exportWriteResult = "failed: \((error as? LocalizedError)?.errorDescription ?? String(describing: error))"
            }
        }
        let footprint = sampler.stop()
        return RunCapture(
            record: observation.record,
            stageNanoseconds: observation.stageNanoseconds,
            wallNanoseconds: DispatchTime.now().uptimeNanoseconds &- started,
            peakPhysicalFootprintDeltaBytes: footprint,
            exportWriteResult: exportWriteResult,
            packageByteCount: packageByteCount,
            packageSHA256: packageSHA256
        )
    }

    private func packageHashes(at packageURL: URL) throws -> [String: String] {
        let names = [
            "manifest.json",
            "metadata.json",
            "palette.json",
            "geometry.bin",
            "preview.webp",
            "lineart.webp"
        ]
        var hashes: [String: String] = [:]
        for name in names {
            let data = try Data(contentsOf: packageURL.appendingPathComponent(name))
            hashes[name] = SHA256.hash(data: data).hex
        }
        return hashes
    }

    private func differences(between first: RunCapture, and second: RunCapture) -> [String] {
        var found: [String] = []
        if first.record != second.record {
            found.append("pipeline record differs")
        }
        if first.exportWriteResult != second.exportWriteResult {
            found.append("export write result differs")
        }
        if first.packageSHA256 != second.packageSHA256 {
            let names = Set(first.packageSHA256.keys).union(second.packageSHA256.keys).sorted()
            for name in names where first.packageSHA256[name] != second.packageSHA256[name] {
                found.append("package file differs: \(name)")
            }
        }
        return found
    }

    // MARK: - Corpus files

    private struct CorpusManifest: Decodable {
        let corpus: String
        let milestone: String
        let entries: [CorpusEntry]
    }

    private struct CorpusEntry: Decodable {
        let ordinal: String
        let identifier: String
        let displayName: String
        let filename: String
        let purpose: String
        let intendedCharacteristic: String
        let sha256: String
        let observedSubject: String?
    }

    private struct ImageBaseline: Codable {
        let ordinal: String
        let identifier: String
        let displayName: String
        let purpose: String
        let observedSubject: String?
        let runs: [RunCapture]
        let deterministicEquivalence: Bool
        let differences: [String]
    }

    private struct CorpusBaselineFile: Codable {
        let milestone: String
        let corpus: String
        let productionPath: String
        let validationCriteriaChanged: Bool
        let images: [ImageBaseline]
    }

    private func loadManifest(from root: URL) throws -> CorpusManifest {
        let data = try Data(contentsOf: root.appendingPathComponent("manifest.json"))
        return try JSONDecoder().decode(CorpusManifest.self, from: data)
    }

    private func encodeResults(_ results: CorpusBaselineFile) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(results)
    }

    private func summaryLine(_ image: ImageBaseline) -> String {
        let run = image.runs.first
        let record = run?.record
        return """
        [S1.1] RESULT \(image.ordinal) \(image.displayName) \
        source=\(record?.sourcePixelWidth.map(String.init) ?? "-")x\(record?.sourcePixelHeight.map(String.init) ?? "-") \
        raster=\(record?.physicalRasterWidth.map(String.init) ?? "-")x\(record?.physicalRasterHeight.map(String.init) ?? "-") \
        palette=\(record?.paletteCount.map(String.init) ?? "-") \
        regions=\(record?.regionCount.map(String.init) ?? "-") \
        paintable=\(record?.paintableRegionCount.map(String.init) ?? "-") \
        coverage=\(record?.coverage ?? "-") \
        geometry=\(record?.geometryValidity ?? "-") \
        annotations=\(record?.annotationValidity ?? "-") \
        quality=\(record?.qualityOutcome ?? "-") \
        publication=\(record?.publicationResult ?? "-") \
        export=\(record?.exportAssemblyResult ?? "-") \
        write=\(run?.exportWriteResult ?? "-") \
        failure=\(record?.failureStage ?? "none") \
        detail=\(record?.failureDetail ?? "-") \
        deterministic=\(image.deterministicEquivalence) \
        differences=\(image.differences.joined(separator: "; "))
        \n
        """
    }

    private func corpusExecutionEnabled() -> Bool {
        if ProcessInfo.processInfo.environment["S11_RUN_CORPUS"] == "1" {
            return true
        }
        let flag = repositoryRoot()
            .appendingPathComponent("Validation Corpus/S1.1 Real Artwork Diagnostic/RUN_BASELINE")
        return FileManager.default.fileExists(atPath: flag.path)
    }

    private func corpusRoot() throws -> URL {
        let root = repositoryRoot()
            .appendingPathComponent("Validation Corpus/S1.1 Real Artwork Diagnostic")
        guard FileManager.default.fileExists(atPath: root.appendingPathComponent("manifest.json").path) else {
            throw XCTSkip("S1.1 diagnostic corpus is not available at \(root.path).")
        }
        return root
    }

    private func repositoryRoot(file: StaticString = #filePath) -> URL {
        URL(fileURLWithPath: "\(file)")
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }
}

private extension SHA256.Digest {
    var hex: String {
        map { String(format: "%02x", $0) }.joined()
    }
}
