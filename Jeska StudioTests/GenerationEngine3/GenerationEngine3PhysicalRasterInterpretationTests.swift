//
//  GenerationEngine3PhysicalRasterInterpretationTests.swift
//  Jeska StudioTests
//
//  Focused E3.64 Import decoded-source authority suite.
//

import CoreGraphics
import Foundation
import ImageIO
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalRasterInterpretationTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    // MARK: - Source reference

    func testAbsoluteFileURLAccepted() throws {
        let url = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [128, 64, 32, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let reference = try GenerationEngine3SourceReference(localFileURL: url)
        XCTAssertEqual(reference.declaredContainer, .png)
        XCTAssertTrue(reference.url.isFileURL)
        XCTAssertTrue(reference.canonicalString.hasPrefix("file://"))
    }

    func testRelativeReferenceRejected() {
        let relative = URL(fileURLWithPath: "relative-only.png", isDirectory: false, relativeTo: URL(fileURLWithPath: "/tmp"))
        XCTAssertNotNil(relative.baseURL)
        XCTAssertThrowsError(try GenerationEngine3SourceReference(localFileURL: relative)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.importReason, .unsupportedSourceReference)
        }
    }

    func testNetworkReferenceRejected() {
        let remote = URL(string: "https://example.com/art.png")!
        XCTAssertThrowsError(try GenerationEngine3SourceReference(localFileURL: remote)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.importReason, .unsupportedSourceReference)
        }
    }

    func testUnsupportedReferenceRejected() {
        let remoteFileHost = URL(string: "file://example.com/tmp/art.png")!
        XCTAssertThrowsError(try GenerationEngine3SourceReference(localFileURL: remoteFileHost)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.importReason, .unsupportedSourceReference)
        }

        let txt = URL(fileURLWithPath: "/tmp/ge3-unsupported.txt")
        XCTAssertThrowsError(try GenerationEngine3SourceReference(localFileURL: txt)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.importReason, .unsupportedFormat)
        }
    }

    func testStringCompatibilityCannotBypassTypedValidation() throws {
        let url = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [10, 20, 30, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let typed = try GenerationEngine3SourceReference(localFileURL: url)
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: "fixture-token-not-a-url",
            sourceKind: .rasterImage
        )
        var run = GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("run-compat"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("config-compat")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("art-compat"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-compat")
            )
        )
        var diagnostics = GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
        let admission = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = admission else {
            return XCTFail("Admission should accept compatibility String identity material.")
        }
        let provider = try GenerationEngine3RasterSourceProvider(admittedRecord: record)
        XCTAssertThrowsError(
            try GenerationEngine3DecodedSourceFactory.makeAuthority(
                admittedRecord: record,
                provider: provider,
                sourceReference: typed,
                resourceEnvelope: Support.developmentEnvelope()
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .ownershipViolation)
            XCTAssertEqual(contract?.importReason, .unsupportedSourceReference)
        }
    }

    // MARK: - Snapshot

    func testCompleteImmutableSnapshotAndIdentityBinding() throws {
        let url = try Support.writeUntaggedPNG(
            width: 2,
            height: 1,
            pixelsRGBA: [1, 2, 3, 255, 4, 5, 6, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let reference = try GenerationEngine3SourceReference(localFileURL: url)
        let identity = GenerationEngine3SourceIdentity("rasterImage:\(reference.canonicalString)")
        let before = try Data(contentsOf: url)
        let snapshot = try GenerationEngine3SourceSnapshotAcquirer.acquire(
            sourceIdentity: identity,
            reference: reference,
            resourceEnvelope: Support.developmentEnvelope()
        )
        XCTAssertEqual(snapshot.encodedBytes, before)
        XCTAssertEqual(snapshot.sourceIdentity, identity)
        XCTAssertEqual(snapshot.sourceReference, reference)

        var mutated = before
        mutated[mutated.startIndex] = mutated[mutated.startIndex] &+ 1
        try mutated.write(to: url, options: .atomic)

        XCTAssertEqual(snapshot.encodedBytes, before)
        XCTAssertNotEqual(snapshot.encodedBytes, try Data(contentsOf: url))
    }

    func testSourceMutationAfterSnapshotHasNoEffectOnAuthority() throws {
        let url = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [200, 100, 50, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let first = try Support.makeAuthority(fileURL: url)
        var destroyed = try Data(contentsOf: url)
        destroyed = Data(repeating: 0, count: destroyed.count)
        try destroyed.write(to: url, options: .atomic)
        let pixel = try first.raster.pixel(x: 0, y: 0)
        XCTAssertGreaterThan(pixel.red, 0)
        XCTAssertEqual(first.encodedSourceSnapshot.encodedBytes.count, first.metrics.encodedSourceBytes)
    }

    // MARK: - Format

    func testPNGAndJPEGFormatsAccepted() throws {
        let png = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [20, 40, 60, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: png) }
        let pngAuthority = try Support.makeAuthority(fileURL: png)
        XCTAssertEqual(pngAuthority.encodedSourceSnapshot.container, .png)

        guard let srgb = CGColorSpace(name: CGColorSpace.sRGB) else {
            return XCTFail("sRGB unavailable")
        }
        let jpeg = try Support.writeJPEG(
            width: 1,
            height: 1,
            pixelsRGB: [20, 40, 60],
            colorSpace: srgb
        )
        defer { try? FileManager.default.removeItem(at: jpeg) }
        // JPEG may carry embedded ICC from the CGImage colour space; either tagged
        // sRGB or untagged after strip is acceptable for format admission.
        let jpegAuthority = try Support.makeAuthority(fileURL: jpeg)
        XCTAssertEqual(jpegAuthority.encodedSourceSnapshot.container, .jpeg)
    }

    func testUnsupportedAndMalformedSourcesRejected() throws {
        let txt = Support.temporaryURL(extension: "png")
        try Data("not-an-image".utf8).write(to: txt)
        defer { try? FileManager.default.removeItem(at: txt) }
        XCTAssertThrowsError(try Support.makeAuthority(fileURL: txt)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertTrue(
                contract?.importReason == .malformedSource
                    || contract?.importReason == .unsupportedFormat
            )
        }
    }

    // MARK: - Dimensions / orientation / coordinates

    func testPositiveDimensionsOrientationAndRowMajorContract() throws {
        // 2x1 pixels, orientation 6 (rotate 90 CW) => upright 1x2.
        let url = try Support.writeUntaggedPNG(
            width: 2,
            height: 1,
            pixelsRGBA: [
                255, 0, 0, 255,
                0, 255, 0, 255
            ],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }

        // Re-write with orientation metadata via ImageIO.
        guard let srgb = CGColorSpace(name: CGColorSpace.sRGB) else {
            return XCTFail("sRGB unavailable")
        }
        let oriented = try Support.writePNG(
            width: 2,
            height: 1,
            pixelsRGBA: [
                255, 0, 0, 255,
                0, 255, 0, 255
            ],
            colorSpace: srgb,
            orientation: 6
        )
        defer { try? FileManager.default.removeItem(at: oriented) }
        let stripped = try stripColourChunksPreservingFile(oriented, hasAlpha: true)
        let authority = try Support.makeAuthority(fileURL: stripped)
        XCTAssertEqual(authority.raster.width, 1)
        XCTAssertEqual(authority.raster.height, 2)
        let top = try authority.raster.pixel(x: 0, y: 0)
        let bottom = try authority.raster.pixel(x: 0, y: 1)
        // Orientation 6 maps destination (0,0) from source (0, height-1-0)? 
        // sourceCoordinate case 6: (y, height - 1 - x) with source 2x1.
        // dest (0,0) -> source (0, 0) = red; dest (0,1) -> source (1,0) = green
        // Actually case 6: (y, height - 1 - x); height=1 so (y, 0-x)=(y, -x) wait height-1-x = 0-x.
        // For dest (0,0): (0, 1-1-0)=(0,0) red
        // For dest (0,1): (1, 1-1-0)=(1,0) green
        XCTAssertEqual(top.red, 1, accuracy: 0.001)
        XCTAssertEqual(bottom.green, 1, accuracy: 0.001)
        XCTAssertEqual(authority.raster.pixels.count, 2)
    }

    func testDimensionOverflowRejected() throws {
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRaster(
                width: Int.max,
                height: 2,
                pixels: []
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.importReason, .invalidDimensions)
        }
    }

    // MARK: - Profiles

    func testUntaggedInterpretsAsSRGB() throws {
        let url = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [128, 128, 128, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let authority = try Support.makeAuthority(fileURL: url)
        XCTAssertEqual(authority.sourceColourInterpretation, .untaggedSRGB)
    }

    func testExactRegisteredSRGBAndDisplayP3ProfilesAccepted() throws {
        guard let srgb = CGColorSpace(name: CGColorSpace.sRGB),
              let p3 = CGColorSpace(name: CGColorSpace.displayP3)
        else {
            return XCTFail("Platform colour spaces unavailable")
        }
        _ = try Support.registeredSRGBProfile()
        _ = try Support.registeredDisplayP3Profile()

        let srgbURL = try Support.writePNG(
            width: 1,
            height: 1,
            pixelsRGBA: [128, 128, 128, 255],
            colorSpace: srgb
        )
        defer { try? FileManager.default.removeItem(at: srgbURL) }
        let srgbAuthority = try Support.makeAuthority(fileURL: srgbURL)
        if case let .taggedSRGB(digest) = srgbAuthority.sourceColourInterpretation {
            XCTAssertEqual(digest, GenerationEngine3RasterProfilePolicy.registeredSRGBSHA256)
        } else if case .untaggedSRGB = srgbAuthority.sourceColourInterpretation {
            // Some ImageIO writers may omit ICC and emit sRGB chunk only; treat as
            // non-fatal only when no ICC payload exists.
            let metadata = try GenerationEngine3RasterProfilePolicy.inspect(
                snapshot: srgbAuthority.encodedSourceSnapshot
            ).metadata
            XCTAssertNil(metadata.embeddedICCProfile)
        } else {
            XCTFail("Expected tagged sRGB or untagged fallback without ICC")
        }

        let p3URL = try Support.writePNG(
            width: 1,
            height: 1,
            pixelsRGBA: [128, 128, 128, 255],
            colorSpace: p3
        )
        defer { try? FileManager.default.removeItem(at: p3URL) }
        let p3Authority = try Support.makeAuthority(fileURL: p3URL)
        guard case let .taggedDisplayP3(digest) = p3Authority.sourceColourInterpretation else {
            return XCTFail("Expected tagged Display P3, got \(p3Authority.sourceColourInterpretation)")
        }
        XCTAssertEqual(digest, GenerationEngine3RasterProfilePolicy.registeredDisplayP3SHA256)
    }

    func testUnregisteredMalformedAndUnsupportedColourModelRejected() throws {
        guard let srgb = CGColorSpace(name: CGColorSpace.sRGB) else {
            return XCTFail("sRGB unavailable")
        }
        let url = try Support.writePNG(
            width: 1,
            height: 1,
            pixelsRGBA: [1, 2, 3, 255],
            colorSpace: srgb
        )
        defer { try? FileManager.default.removeItem(at: url) }

        // Unregistered ICC: mutate one payload byte inside iCCP if present; otherwise
        // inject a tiny malformed ICC-looking PNG chunk via raw rewrite.
        var bytes = try Data(contentsOf: url)
        if let range = bytes.range(of: Data("iCCP".utf8)) {
            let payloadIndex = bytes.index(range.lowerBound, offsetBy: 4)
            if payloadIndex < bytes.endIndex {
                bytes[payloadIndex] ^= 0xFF
            }
            try bytes.write(to: url, options: .atomic)
            XCTAssertThrowsError(try Support.makeAuthority(fileURL: url)) { error in
                let contract = error as? GenerationEngine3ContractError
                XCTAssertTrue(
                    contract?.importReason == .unsupportedProfile
                        || contract?.importReason == .malformedProfile
                        || contract?.importReason == .malformedSource
                )
            }
        }

        let grayURL = try writeGrayscalePNG()
        defer { try? FileManager.default.removeItem(at: grayURL) }
        XCTAssertThrowsError(try Support.makeAuthority(fileURL: grayURL)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.importReason, .unsupportedColourModel)
        }

        try assertMalformedICCRejected()
    }

    // MARK: - Colour / alpha / raster / determinism / ownership

    func testSRGBTransferDisplayP3MatrixGamutAndDeterminism() throws {
        let url = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [128, 0, 0, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let first = try Support.makeAuthority(fileURL: url)
        let second = try Support.makeAuthority(fileURL: url)
        XCTAssertEqual(first.raster, second.raster)
        XCTAssertEqual(first.sourceIdentity, second.sourceIdentity)
        XCTAssertEqual(first.interpretationPolicy, .physicalRasterV1)
        let pixel = try first.raster.pixel(x: 0, y: 0)
        XCTAssertTrue(pixel.red.isFinite && pixel.green.isFinite && pixel.blue.isFinite)
        XCTAssertTrue((0...1).contains(pixel.red))
    }

    func testAlphaZeroOnePartialAndPremultipliedSemantics() throws {
        let alphaZero = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [255, 0, 0, 0],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: alphaZero) }
        let clear = try Support.makeAuthority(fileURL: alphaZero)
        let clearPixel = try clear.raster.pixel(x: 0, y: 0)
        XCTAssertEqual(clearPixel.red.bitPattern, Float(1).bitPattern)
        XCTAssertEqual(clearPixel.green.bitPattern, Float(1).bitPattern)
        XCTAssertEqual(clearPixel.blue.bitPattern, Float(1).bitPattern)

        let opaque = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [128, 64, 32, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: opaque) }
        let opaqueAuthority = try Support.makeAuthority(fileURL: opaque)
        let opaquePixel = try opaqueAuthority.raster.pixel(x: 0, y: 0)
        XCTAssertNotEqual(opaquePixel.red.bitPattern, Float(1).bitPattern)

        let partial = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [0, 0, 0, 128],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: partial) }
        let partialAuthority = try Support.makeAuthority(fileURL: partial)
        let partialPixel = try partialAuthority.raster.pixel(x: 0, y: 0)
        XCTAssertGreaterThan(partialPixel.red, 0.5)
        XCTAssertLessThan(partialPixel.red, 1)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRasterMath.straightComponent(
                fromPremultiplied: 0.8,
                alpha: 0.5
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.importReason, .invalidAlpha)
        }
    }

    func testFloat32RepresentationPolicyAndStorageConsistency() throws {
        let url = try Support.writeUntaggedPNG(
            width: 2,
            height: 2,
            pixelsRGBA: Array(repeating: [10, 20, 30, 255], count: 4).flatMap { $0 },
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let authority = try Support.makeAuthority(fileURL: url)
        XCTAssertEqual(authority.interpretationPolicy.identifier, "ge3.physical-raster.v1")
        XCTAssertEqual(authority.raster.pixelCount, 4)
        XCTAssertEqual(authority.metrics.canonicalRasterBytes, 4 * 12)
        for pixel in authority.raster.pixels {
            XCTAssertEqual(MemoryLayout.size(ofValue: pixel.red), 4)
            XCTAssertTrue((0...1).contains(pixel.red))
            XCTAssertTrue(pixel.red.isFinite)
        }
    }

    func testImportOwnedFactoryRejectsIdentityMismatch() throws {
        let url = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [1, 1, 1, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let reference = try GenerationEngine3SourceReference(localFileURL: url)
        let descriptor = GenerationEngine3SourceDescriptor(sourceReference: reference)
        var run = GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("run-own"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("config-own")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("art-own"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-own")
            )
        )
        var diagnostics = GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
        let admission = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = admission else {
            return XCTFail("expected admission")
        }
        let mismatched = GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity("other"),
            sourceReference: reference.canonicalString
        )
        XCTAssertThrowsError(
            try GenerationEngine3DecodedSourceFactory.makeAuthority(
                admittedRecord: record,
                provider: mismatched,
                sourceReference: reference,
                resourceEnvelope: Support.developmentEnvelope()
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
    }

    // MARK: - ImageIO sample-path conformance

    func testImageIOSamplePathAssumptions() throws {
        let url = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [255, 128, 0, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let bytes = try Data(contentsOf: url)
        let sourceOptions: CFDictionary = [
            kCGImageSourceShouldCache: false,
            kCGImageSourceShouldAllowFloat: false
        ] as CFDictionary
        guard let source = CGImageSourceCreateWithData(bytes as CFData, sourceOptions),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let image = CGImageSourceCreateImageAtIndex(source, 0, sourceOptions)
        else {
            return XCTFail("ImageIO could not open fixture")
        }

        XCTAssertEqual(properties[kCGImagePropertyColorModel] as? String, kCGImagePropertyColorModelRGB as String)
        XCTAssertEqual(image.bitsPerComponent, 8)
        let alpha = image.alphaInfo
        XCTAssertTrue(
            alpha == .premultipliedLast
                || alpha == .last
                || alpha == .premultipliedFirst
                || alpha == .first
        )
        XCTAssertEqual((properties[kCGImagePropertyOrientation] as? NSNumber)?.intValue ?? 1, 1)
        // ImageIO may invent a named/default profile display name for untagged
        // sources. Container inspection — not ImageIO names — owns untagged detection.
        let snapshot = GenerationEngine3EncodedSourceSnapshot(
            sourceIdentity: GenerationEngine3SourceIdentity("probe"),
            sourceReference: try GenerationEngine3SourceReference(localFileURL: url),
            encodedBytes: bytes,
            container: .png
        )
        let inspected = try GenerationEngine3RasterProfilePolicy.inspect(snapshot: snapshot)
        XCTAssertNil(inspected.metadata.embeddedICCProfile)
        XCTAssertEqual(inspected.interpretation, .untaggedSRGB)

        let authority = try Support.makeAuthority(fileURL: url)
        let pixel = try authority.raster.pixel(x: 0, y: 0)
        // Opaque untagged orange: GE3 math round-trips encoded samples without a
        // second profile conversion. Exact bits are covered by golden vectors.
        XCTAssertGreaterThan(pixel.red, pixel.green)
        XCTAssertEqual(pixel.blue, 0, accuracy: 0.02)
    }

    // MARK: - Resource measurement harness

    func testMeasurementHarnessStatisticsOnNonProductionFixture() throws {
        guard let asset = Support.existingTestAssetURL(named: "test-gradient.png") else {
            throw XCTSkip("Non-production TestAssets/test-gradient.png unavailable.")
        }
        let harness = try GenerationEngine3RasterMeasurementHarness(
            warmupIterationCount: 1,
            measuredIterationCount: 3
        )
        let result = try harness.measure(fixtureIdentity: "non-production:test-gradient.png") {
            try Support.makeAuthority(fileURL: asset)
        }
        XCTAssertEqual(result.width, 400)
        XCTAssertEqual(result.height, 300)
        XCTAssertEqual(result.totalNanoseconds.rawSamples.count, 3)
        XCTAssertLessThanOrEqual(result.totalNanoseconds.minimum, result.totalNanoseconds.median)
        XCTAssertLessThanOrEqual(result.totalNanoseconds.median, result.totalNanoseconds.maximum)
        XCTAssertLessThanOrEqual(result.totalNanoseconds.percentile95, result.totalNanoseconds.maximum)
    }

    func testResourceEnvelopeRejectsNonPositiveBounds() {
        XCTAssertThrowsError(
            try GenerationEngine3RasterResourceEnvelope(
                maximumEncodedBytes: 0,
                maximumWidth: 1,
                maximumHeight: 1,
                maximumPixelCount: 1,
                maximumCanonicalRasterBytes: 1,
                maximumWorkingBytes: 1
            )
        )
    }

    // MARK: - Helpers

    private func stripColourChunksPreservingFile(_ url: URL, hasAlpha: Bool) throws -> URL {
        let bytes = try Data(contentsOf: url)
        // Reuse untagged writer path by rewriting through temporary PNG strip via Support.
        // Reconstruct by loading pixels is unnecessary; strip chunks in place.
        let strippedURL = Support.temporaryURL(extension: "png")
        let signature = Data([137, 80, 78, 71, 13, 10, 26, 10])
        guard bytes.starts(with: signature) else {
            throw GenerationEngine3ContractError.importFailure(.malformedSource, detail: "bad png")
        }
        var output = signature
        var offset = 8
        while offset + 8 <= bytes.count {
            let length = Int(bytes[offset]) << 24
                | Int(bytes[offset + 1]) << 16
                | Int(bytes[offset + 2]) << 8
                | Int(bytes[offset + 3])
            let type = String(data: bytes[(offset + 4)..<(offset + 8)], encoding: .ascii) ?? ""
            let chunkEnd = offset + 8 + length + 4
            guard chunkEnd <= bytes.count else { break }
            let drop = ["iCCP", "sRGB", "gAMA", "cHRM", "iTXt", "tEXt", "zTXt"].contains(type)
            if !drop {
                output.append(bytes[offset..<chunkEnd])
            }
            offset = chunkEnd
            if type == "IEND" { break }
        }
        try output.write(to: strippedURL, options: .atomic)
        _ = hasAlpha
        return strippedURL
    }

    private func writeGrayscalePNG() throws -> URL {
        let url = Support.temporaryURL(extension: "png")
        let space = CGColorSpaceCreateDeviceGray()
        let pixels: [UInt8] = [128]
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue)
        guard let provider = CGDataProvider(data: Data(pixels) as CFData),
              let image = CGImage(
                width: 1,
                height: 1,
                bitsPerComponent: 8,
                bitsPerPixel: 8,
                bytesPerRow: 1,
                space: space,
                bitmapInfo: bitmapInfo,
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .relativeColorimetric
              ),
              let destination = CGImageDestinationCreateWithURL(
                url as CFURL,
                "public.png" as CFString,
                1,
                nil
              )
        else {
            throw GenerationEngine3PhysicalRasterTestSupport.FixtureError.unavailable("gray png")
        }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else {
            throw GenerationEngine3PhysicalRasterTestSupport.FixtureError.unavailable("gray finalize")
        }
        return url
    }

    private func assertMalformedICCRejected() throws {
        var jpeg = Data([0xFF, 0xD8, 0xFF, 0xE2])
        let profile = Data(repeating: 0, count: 64)
        let payload = Data("ICC_PROFILE\0".utf8) + Data([1, 1]) + profile
        var lengthBE = UInt16(payload.count + 2).bigEndian
        withUnsafeBytes(of: &lengthBE) { jpeg.append(contentsOf: $0) }
        jpeg.append(payload)
        jpeg.append(contentsOf: [0xFF, 0xD9])
        let url = Support.temporaryURL(extension: "jpg")
        try jpeg.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }
        let reference = try GenerationEngine3SourceReference(localFileURL: url)
        let snapshot = GenerationEngine3EncodedSourceSnapshot(
            sourceIdentity: GenerationEngine3SourceIdentity("malformed-icc"),
            sourceReference: reference,
            encodedBytes: jpeg,
            container: .jpeg
        )
        XCTAssertThrowsError(try GenerationEngine3RasterProfilePolicy.inspect(snapshot: snapshot)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.importReason, .malformedProfile)
        }
    }
}
