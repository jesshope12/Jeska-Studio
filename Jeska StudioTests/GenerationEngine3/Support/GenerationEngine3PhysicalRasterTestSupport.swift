//
//  GenerationEngine3PhysicalRasterTestSupport.swift
//  Jeska StudioTests
//
//  Shared fixture builders for E3.64 physical-raster interpretation tests.
//

import CoreGraphics
import CryptoKit
import Foundation
import ImageIO
import UniformTypeIdentifiers
@testable import Jeska_Studio

enum GenerationEngine3PhysicalRasterTestSupport {
    enum FixtureError: Error, CustomStringConvertible {
        case unavailable(String)

        var description: String {
            switch self {
            case .unavailable(let detail):
                return detail
            }
        }
    }

    static func developmentEnvelope(
        maximumEncodedBytes: Int = 16 * 1024 * 1024,
        maximumWidth: Int = 4096,
        maximumHeight: Int = 4096,
        maximumPixelCount: Int = 4096 * 4096,
        maximumCanonicalRasterBytes: Int = 4096 * 4096 * 12,
        maximumWorkingBytes: Int = 256 * 1024 * 1024
    ) throws -> GenerationEngine3RasterResourceEnvelope {
        try GenerationEngine3RasterResourceEnvelope(
            maximumEncodedBytes: maximumEncodedBytes,
            maximumWidth: maximumWidth,
            maximumHeight: maximumHeight,
            maximumPixelCount: maximumPixelCount,
            maximumCanonicalRasterBytes: maximumCanonicalRasterBytes,
            maximumWorkingBytes: maximumWorkingBytes
        )
    }

    static func registeredSRGBProfile() throws -> Data {
        try registeredProfile(
            named: CGColorSpace.sRGB,
            expectedSHA256: GenerationEngine3RasterProfilePolicy.registeredSRGBSHA256
        )
    }

    static func registeredDisplayP3Profile() throws -> Data {
        try registeredProfile(
            named: CGColorSpace.displayP3,
            expectedSHA256: GenerationEngine3RasterProfilePolicy.registeredDisplayP3SHA256
        )
    }

    static func sha256Hex(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    static func temporaryURL(extension ext: String) -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent("ge3-e364-\(UUID().uuidString).\(ext)")
    }

    static func writePNG(
        width: Int,
        height: Int,
        pixelsRGBA: [UInt8],
        colorSpace: CGColorSpace,
        orientation: Int = 1
    ) throws -> URL {
        precondition(pixelsRGBA.count == width * height * 4)
        let url = temporaryURL(extension: "png")
        let bitmapInfo = CGBitmapInfo.byteOrder32Big.union(
            CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue)
        )
        guard let provider = CGDataProvider(data: Data(pixelsRGBA) as CFData),
              let image = CGImage(
                width: width,
                height: height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: bitmapInfo,
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .relativeColorimetric
              ),
              let destination = CGImageDestinationCreateWithURL(
                url as CFURL,
                UTType.png.identifier as CFString,
                1,
                nil
              )
        else {
            throw FixtureError.unavailable("Unable to construct PNG fixture.")
        }

        let properties: [CFString: Any] = [
            kCGImagePropertyOrientation: orientation
        ]
        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else {
            throw FixtureError.unavailable("Unable to finalize PNG fixture.")
        }
        return url
    }

    /// Writes an untagged RGB/RGBA PNG by stripping colour chunks after ImageIO emit.
    static func writeUntaggedPNG(
        width: Int,
        height: Int,
        pixelsRGBA: [UInt8],
        hasAlpha: Bool
    ) throws -> URL {
        guard let srgb = CGColorSpace(name: CGColorSpace.sRGB) else {
            throw FixtureError.unavailable("sRGB colour space unavailable.")
        }
        let url = try writePNG(
            width: width,
            height: height,
            pixelsRGBA: pixelsRGBA,
            colorSpace: srgb
        )
        let original = try Data(contentsOf: url)
        let stripped = try stripPNGColourChunks(original, preserveAlphaExpectation: hasAlpha)
        try stripped.write(to: url, options: .atomic)
        return url
    }

    static func writeJPEG(
        width: Int,
        height: Int,
        pixelsRGB: [UInt8],
        colorSpace: CGColorSpace,
        orientation: Int = 1
    ) throws -> URL {
        precondition(pixelsRGB.count == width * height * 3)
        var rgba: [UInt8] = []
        rgba.reserveCapacity(width * height * 4)
        for index in stride(from: 0, to: pixelsRGB.count, by: 3) {
            rgba.append(pixelsRGB[index])
            rgba.append(pixelsRGB[index + 1])
            rgba.append(pixelsRGB[index + 2])
            rgba.append(255)
        }
        let pngURL = try writePNG(
            width: width,
            height: height,
            pixelsRGBA: rgba,
            colorSpace: colorSpace,
            orientation: orientation
        )
        defer { try? FileManager.default.removeItem(at: pngURL) }

        let url = temporaryURL(extension: "jpg")
        guard let source = CGImageSourceCreateWithURL(pngURL as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
              let destination = CGImageDestinationCreateWithURL(
                url as CFURL,
                UTType.jpeg.identifier as CFString,
                1,
                nil
              )
        else {
            throw FixtureError.unavailable("Unable to construct JPEG fixture.")
        }
        let properties: [CFString: Any] = [
            kCGImagePropertyOrientation: orientation,
            kCGImageDestinationLossyCompressionQuality: 1.0
        ]
        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else {
            throw FixtureError.unavailable("Unable to finalize JPEG fixture.")
        }
        return url
    }

    static func makeAuthority(
        fileURL: URL,
        sourceIdentityToken: String = "e364-fixture",
        envelope: GenerationEngine3RasterResourceEnvelope? = nil
    ) throws -> GenerationEngine3DecodedSourceAuthority {
        let reference = try GenerationEngine3SourceReference(localFileURL: fileURL)
        let descriptor = GenerationEngine3SourceDescriptor(sourceReference: reference)
        var run = GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("run-e364"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("config-e364")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(sourceIdentityToken),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-e364")
            )
        )
        var diagnostics = GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
        let admission = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = admission else {
            throw GenerationEngine3ContractError.importFailure(
                .sourceSnapshotFailure,
                detail: "Test fixture was not admitted."
            )
        }
        let provider = try GenerationEngine3RasterSourceProvider(admittedRecord: record)
        return try GenerationEngine3DecodedSourceFactory.makeAuthority(
            admittedRecord: record,
            provider: provider,
            sourceReference: reference,
            resourceEnvelope: envelope ?? developmentEnvelope()
        )
    }

    static func existingTestAssetURL(named name: String) -> URL? {
        let candidates = [
            URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .appendingPathComponent("Jeska Studio/TestAssets/\(name)"),
            URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .appendingPathComponent("Jeska Studio/TestAssets/\(name)")
        ]
        return candidates.first { FileManager.default.fileExists(atPath: $0.path) }
    }

    // MARK: - Private helpers

    private static func registeredProfile(
        named name: CFString,
        expectedSHA256: String
    ) throws -> Data {
        guard let space = CGColorSpace(name: name),
              let data = space.copyICCData() as Data?
        else {
            throw FixtureError.unavailable("Platform colour space \(name) is unavailable.")
        }
        let digest = sha256Hex(data)
        guard digest == expectedSHA256 else {
            throw FixtureError.unavailable(
                "Platform ICC digest \(digest) no longer matches ge3.physical-raster.v1 registry \(expectedSHA256)."
            )
        }
        return data
    }

    private static func stripPNGColourChunks(
        _ bytes: Data,
        preserveAlphaExpectation: Bool
    ) throws -> Data {
        let signature = Data([137, 80, 78, 71, 13, 10, 26, 10])
        guard bytes.starts(with: signature) else {
            throw GenerationEngine3ContractError.importFailure(
                .malformedSource,
                detail: "Fixture PNG signature missing."
            )
        }
        var output = signature
        var offset = 8
        var sawHeader = false
        var colourType: UInt8?
        while offset + 8 <= bytes.count {
            let length = Int(bytes[offset]) << 24
                | Int(bytes[offset + 1]) << 16
                | Int(bytes[offset + 2]) << 8
                | Int(bytes[offset + 3])
            let typeStart = offset + 4
            let type = String(data: bytes[typeStart..<(typeStart + 4)], encoding: .ascii) ?? ""
            let dataStart = offset + 8
            let dataEnd = dataStart + length
            let chunkEnd = dataEnd + 4
            guard chunkEnd <= bytes.count else { break }
            let chunk = bytes[offset..<chunkEnd]
            if type == "IHDR" {
                sawHeader = true
                colourType = bytes[dataStart + 9]
            }
            let drop = ["iCCP", "sRGB", "gAMA", "cHRM", "iTXt", "tEXt", "zTXt"].contains(type)
            if !drop {
                output.append(chunk)
            }
            offset = chunkEnd
            if type == "IEND" { break }
        }
        guard sawHeader else {
            throw GenerationEngine3ContractError.importFailure(
                .malformedSource,
                detail: "Fixture PNG lacked IHDR."
            )
        }
        let expectsAlpha = colourType == 6
        guard expectsAlpha == preserveAlphaExpectation else {
            throw GenerationEngine3ContractError.importFailure(
                .malformedSource,
                detail: "Fixture PNG alpha expectation mismatch."
            )
        }
        return output
    }
}
