//
//  GenerationEngine3RasterProfilePolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — exact embedded ICC extraction and policy-v1 admission.
//

import CryptoKit
import Foundation
import zlib

nonisolated struct GenerationEngine3RasterContainerMetadata: Sendable, Hashable {
    let embeddedICCProfile: Data?
    let declaresSRGB: Bool
    let sourceBitDepth: Int
    let sourceHasAlpha: Bool
}

/// Reads profile bytes from the immutable container. ImageIO-inferred colour is never evidence.
nonisolated enum GenerationEngine3RasterProfilePolicy {
    static let registeredSRGBSHA256 =
        "2b3aa1645779a9e634744faf9b01e9102b0c9b88fd6deced7934df86b949af7e"
    static let registeredDisplayP3SHA256 =
        "0ff6958f98684c61f6bbdce1368ddeaf3873baf84545baba482e920d92a914c0"

    private static let maximumRegisteredProfileByteCount = 3_144
    private static let pngSignature = Data([137, 80, 78, 71, 13, 10, 26, 10])
    private static let jpegICCSignature = Data("ICC_PROFILE\0".utf8)
    private static let jpegExifSignature = Data([0x45, 0x78, 0x69, 0x66, 0, 0])

    static func inspect(
        snapshot: GenerationEngine3EncodedSourceSnapshot
    ) throws -> (
        metadata: GenerationEngine3RasterContainerMetadata,
        interpretation: GenerationEngine3SourceColourInterpretation
    ) {
        let metadata: GenerationEngine3RasterContainerMetadata
        switch snapshot.container {
        case .png:
            metadata = try inspectPNG(snapshot.encodedBytes)
        case .jpeg:
            metadata = try inspectJPEG(snapshot.encodedBytes)
        }

        guard let profile = metadata.embeddedICCProfile else {
            return (metadata, .untaggedSRGB)
        }

        try validateICCStructure(profile)
        let digest = SHA256.hash(data: profile).map { String(format: "%02x", $0) }.joined()
        switch digest {
        case registeredSRGBSHA256:
            return (metadata, .taggedSRGB(profileSHA256: digest))
        case registeredDisplayP3SHA256:
            guard !metadata.declaresSRGB else {
                throw GenerationEngine3ContractError.importFailure(
                    .malformedProfile,
                    detail: "Display P3 ICC payload contradicts an sRGB container declaration."
                )
            }
            return (metadata, .taggedDisplayP3(profileSHA256: digest))
        default:
            throw GenerationEngine3ContractError.importFailure(
                .unsupportedProfile,
                detail: "Embedded ICC payload is not registered by ge3.physical-raster.v1."
            )
        }
    }

    // MARK: - PNG

    private static func inspectPNG(_ bytes: Data) throws -> GenerationEngine3RasterContainerMetadata {
        guard bytes.count >= 33, bytes.prefix(8) == pngSignature else {
            throw malformedSource("PNG signature or header is malformed.")
        }

        var offset = 8
        var didReadHeader = false
        var didReachEnd = false
        var bitDepth: Int?
        var colourType: UInt8?
        var profile: Data?
        var declaresSRGB = false
        var gamma: UInt32?
        var chromaticities: [UInt32]?

        while offset < bytes.count {
            let length = try readUInt32BE(bytes, at: offset)
            let dataLength = Int(length)
            let chunkStart = try checkedAdd(offset, 8)
            let crcStart = try checkedAdd(chunkStart, dataLength)
            let nextOffset = try checkedAdd(crcStart, 4)
            guard nextOffset <= bytes.count else {
                throw malformedSource("PNG chunk extends beyond the immutable snapshot.")
            }

            let typeData = bytes[(offset + 4)..<(offset + 8)]
            guard let type = String(data: typeData, encoding: .ascii) else {
                throw malformedSource("PNG chunk type is invalid.")
            }
            let chunk = Data(bytes[chunkStart..<crcStart])

            switch type {
            case "IHDR":
                guard !didReadHeader, offset == 8, chunk.count == 13 else {
                    throw malformedSource("PNG must contain one leading IHDR chunk.")
                }
                didReadHeader = true
                bitDepth = Int(chunk[chunk.startIndex + 8])
                colourType = chunk[chunk.startIndex + 9]

            case "iCCP":
                guard profile == nil else {
                    throw malformedProfile("PNG contains multiple embedded ICC profiles.")
                }
                profile = try decodePNGICCChunk(chunk)

            case "sRGB":
                guard chunk.count == 1, chunk[chunk.startIndex] <= 3 else {
                    throw malformedProfile("PNG sRGB declaration is malformed.")
                }
                declaresSRGB = true

            case "gAMA":
                guard chunk.count == 4 else {
                    throw malformedProfile("PNG gAMA declaration is malformed.")
                }
                gamma = try readUInt32BE(chunk, at: 0)

            case "cHRM":
                guard chunk.count == 32 else {
                    throw malformedProfile("PNG cHRM declaration is malformed.")
                }
                chromaticities = try stride(from: 0, to: 32, by: 4).map {
                    try readUInt32BE(chunk, at: $0)
                }

            case "IEND":
                guard chunk.isEmpty else {
                    throw malformedSource("PNG IEND chunk must be empty.")
                }
                didReachEnd = true

            default:
                break
            }

            offset = nextOffset
            if didReachEnd { break }
        }

        guard didReadHeader, didReachEnd, let bitDepth, let colourType else {
            throw malformedSource("PNG is missing required structural chunks.")
        }
        guard bitDepth == 8 || bitDepth == 16 else {
            throw unsupportedColourModel("PNG source depth must be 8-bit or 16-bit integer RGB.")
        }
        guard colourType == 2 || colourType == 6 else {
            throw unsupportedColourModel("PNG physical component model must be RGB or RGBA, not grayscale or indexed.")
        }

        if let gamma, gamma != 45_455 {
            throw malformedProfile("PNG gAMA metadata contradicts policy-v1 sRGB/Display P3 transfer.")
        }
        if let chromaticities {
            let standardSRGB: [UInt32] = [
                31_270, 32_900,
                64_000, 33_000,
                30_000, 60_000,
                15_000, 6_000
            ]
            guard chromaticities == standardSRGB else {
                throw malformedProfile("PNG cHRM metadata is not the policy-v1 sRGB chromaticity declaration.")
            }
            declaresSRGB = true
        }

        return GenerationEngine3RasterContainerMetadata(
            embeddedICCProfile: profile,
            declaresSRGB: declaresSRGB,
            sourceBitDepth: bitDepth,
            sourceHasAlpha: colourType == 6
        )
    }

    private static func decodePNGICCChunk(_ chunk: Data) throws -> Data {
        guard let separator = chunk.firstIndex(of: 0),
              separator > chunk.startIndex,
              separator - chunk.startIndex <= 79
        else {
            throw malformedProfile("PNG iCCP profile name is malformed.")
        }
        let methodIndex = chunk.index(after: separator)
        guard methodIndex < chunk.endIndex, chunk[methodIndex] == 0 else {
            throw malformedProfile("PNG iCCP compression method is unsupported.")
        }
        let compressedStart = chunk.index(after: methodIndex)
        guard compressedStart < chunk.endIndex else {
            throw malformedProfile("PNG iCCP payload is empty.")
        }

        let compressed = Data(chunk[compressedStart..<chunk.endIndex])
        do {
            let output = try inflateZlibPNGPayload(
                compressed,
                maximumOutputByteCount: maximumRegisteredProfileByteCount
            )
            guard !output.isEmpty else {
                throw malformedProfile("PNG ICC payload could not be decompressed.")
            }
            return output
        } catch let error as GenerationEngine3ContractError {
            throw error
        } catch {
            throw malformedProfile("PNG ICC payload decompression failed.")
        }
    }

    /// PNG `iCCP` payloads are zlib-wrapped DEFLATE. Prefer libz over Compression.framework
    /// because ImageIO-emitted iCCP streams fail closed under `InputFilter(.zlib)`.
    private static func inflateZlibPNGPayload(
        _ compressed: Data,
        maximumOutputByteCount: Int
    ) throws -> Data {
        var stream = z_stream()
        var status = inflateInit2_(
            &stream,
            15,
            ZLIB_VERSION,
            Int32(MemoryLayout<z_stream>.size)
        )
        guard status == Z_OK else {
            throw malformedProfile("PNG ICC zlib stream could not be initialised.")
        }
        defer { inflateEnd(&stream) }

        var output = Data()
        var input = compressed
        var failure: GenerationEngine3ContractError?
        input.withUnsafeMutableBytes { (inputBuffer: UnsafeMutableRawBufferPointer) in
            stream.next_in = inputBuffer.bindMemory(to: Bytef.self).baseAddress
            stream.avail_in = uInt(compressed.count)
            while true {
                var chunk = [UInt8](repeating: 0, count: min(64 * 1024, maximumOutputByteCount + 1))
                let wrote = chunk.withUnsafeMutableBytes { outputBuffer -> Int in
                    stream.next_out = outputBuffer.bindMemory(to: Bytef.self).baseAddress
                    stream.avail_out = uInt(outputBuffer.count)
                    status = inflate(&stream, Z_NO_FLUSH)
                    return outputBuffer.count - Int(stream.avail_out)
                }
                if wrote > 0 {
                    output.append(contentsOf: chunk.prefix(wrote))
                }
                if output.count > maximumOutputByteCount {
                    failure = malformedProfile(
                        "PNG ICC payload exceeds the policy-v1 profile registry bound."
                    )
                    break
                }
                if status == Z_STREAM_END {
                    break
                }
                if status != Z_OK {
                    failure = malformedProfile("PNG ICC payload decompression failed.")
                    break
                }
                if wrote == 0 && stream.avail_in == 0 {
                    failure = malformedProfile("PNG ICC payload decompression stalled.")
                    break
                }
            }
        }
        if let failure {
            throw failure
        }
        return output
    }

    // MARK: - JPEG

    private static func inspectJPEG(_ bytes: Data) throws -> GenerationEngine3RasterContainerMetadata {
        guard bytes.count >= 4, bytes[0] == 0xFF, bytes[1] == 0xD8 else {
            throw malformedSource("JPEG start-of-image marker is missing.")
        }

        var offset = 2
        var profileChunks: [Int: Data] = [:]
        var expectedProfileChunkCount: Int?
        var exifColourSpace: UInt16?

        while offset + 1 < bytes.count {
            guard bytes[offset] == 0xFF else {
                throw malformedSource("JPEG marker stream is malformed before scan data.")
            }
            while offset < bytes.count, bytes[offset] == 0xFF {
                offset += 1
            }
            guard offset < bytes.count else {
                throw malformedSource("JPEG marker is truncated.")
            }

            let marker = bytes[offset]
            offset += 1
            if marker == 0xDA || marker == 0xD9 { break }
            if marker == 0x01 || (0xD0...0xD7).contains(marker) {
                continue
            }

            guard offset + 2 <= bytes.count else {
                throw malformedSource("JPEG segment length is truncated.")
            }
            let segmentLength = Int(try readUInt16BE(bytes, at: offset))
            guard segmentLength >= 2 else {
                throw malformedSource("JPEG segment length is invalid.")
            }
            let payloadStart = offset + 2
            let payloadEnd = try checkedAdd(offset, segmentLength)
            guard payloadEnd <= bytes.count else {
                throw malformedSource("JPEG segment extends beyond the immutable snapshot.")
            }
            let payload = Data(bytes[payloadStart..<payloadEnd])

            if marker == 0xE2, payload.starts(with: jpegICCSignature) {
                guard payload.count >= jpegICCSignature.count + 2 else {
                    throw malformedProfile("JPEG ICC APP2 segment is truncated.")
                }
                let sequence = Int(payload[jpegICCSignature.count])
                let total = Int(payload[jpegICCSignature.count + 1])
                guard sequence > 0, total > 0, sequence <= total,
                      profileChunks[sequence] == nil
                else {
                    throw malformedProfile("JPEG ICC APP2 sequence is malformed.")
                }
                if let expectedProfileChunkCount, expectedProfileChunkCount != total {
                    throw malformedProfile("JPEG ICC APP2 segments disagree on total count.")
                }
                expectedProfileChunkCount = total
                profileChunks[sequence] = Data(payload.dropFirst(jpegICCSignature.count + 2))
            } else if marker == 0xE1, payload.starts(with: jpegExifSignature) {
                exifColourSpace = try parseExifColourSpace(
                    Data(payload.dropFirst(jpegExifSignature.count))
                )
            }

            offset = payloadEnd
        }

        var profile: Data?
        if let count = expectedProfileChunkCount {
            guard profileChunks.count == count else {
                throw malformedProfile("JPEG embedded ICC payload is incomplete.")
            }
            var joined = Data()
            for sequence in 1...count {
                guard let chunk = profileChunks[sequence] else {
                    throw malformedProfile("JPEG embedded ICC payload has a missing sequence.")
                }
                guard joined.count <= maximumRegisteredProfileByteCount - chunk.count else {
                    throw malformedProfile("JPEG ICC payload exceeds the policy-v1 profile registry bound.")
                }
                joined.append(chunk)
            }
            profile = joined
        }

        if profile == nil, exifColourSpace == 0xFFFF {
            throw GenerationEngine3ContractError.importFailure(
                .unsupportedProfile,
                detail: "Untagged JPEG declares an uncalibrated Exif colour space."
            )
        }
        if profile != nil, exifColourSpace == 0xFFFF {
            throw malformedProfile("Embedded JPEG ICC payload contradicts uncalibrated Exif metadata.")
        }

        return GenerationEngine3RasterContainerMetadata(
            embeddedICCProfile: profile,
            declaresSRGB: exifColourSpace == 1,
            sourceBitDepth: 8,
            sourceHasAlpha: false
        )
    }

    // MARK: - ICC / Exif validation

    private static func validateICCStructure(_ profile: Data) throws {
        guard profile.count >= 128,
              Int(try readUInt32BE(profile, at: 0)) == profile.count,
              ascii(profile, range: 16..<20) == "RGB ",
              ascii(profile, range: 20..<24) == "XYZ ",
              ascii(profile, range: 36..<40) == "acsp"
        else {
            throw malformedProfile("Embedded ICC payload has an invalid header or non-RGB component model.")
        }
    }

    private static func parseExifColourSpace(_ tiff: Data) throws -> UInt16? {
        guard tiff.count >= 8 else {
            throw malformedSource("JPEG Exif TIFF header is truncated.")
        }
        let littleEndian: Bool
        switch (tiff[0], tiff[1]) {
        case (0x49, 0x49):
            littleEndian = true
        case (0x4D, 0x4D):
            littleEndian = false
        default:
            throw malformedSource("JPEG Exif byte order is invalid.")
        }
        guard try readUInt16(tiff, at: 2, littleEndian: littleEndian) == 42 else {
            throw malformedSource("JPEG Exif TIFF signature is invalid.")
        }
        let ifd0Offset = Int(try readUInt32(tiff, at: 4, littleEndian: littleEndian))
        guard let exifOffset = try findTIFFLongTag(
            0x8769,
            in: tiff,
            ifdOffset: ifd0Offset,
            littleEndian: littleEndian
        ) else {
            return nil
        }
        return try findTIFFShortTag(
            0xA001,
            in: tiff,
            ifdOffset: Int(exifOffset),
            littleEndian: littleEndian
        )
    }

    private static func findTIFFLongTag(
        _ wantedTag: UInt16,
        in data: Data,
        ifdOffset: Int,
        littleEndian: Bool
    ) throws -> UInt32? {
        try inspectTIFFEntries(data, ifdOffset: ifdOffset, littleEndian: littleEndian) {
            _, tag, type, count, valueOffset in
            guard tag == wantedTag, type == 4, count == 1 else { return nil }
            return valueOffset
        }
    }

    private static func findTIFFShortTag(
        _ wantedTag: UInt16,
        in data: Data,
        ifdOffset: Int,
        littleEndian: Bool
    ) throws -> UInt16? {
        try inspectTIFFEntries(data, ifdOffset: ifdOffset, littleEndian: littleEndian) {
            entryOffset, tag, type, count, _ in
            guard tag == wantedTag, type == 3, count == 1 else { return nil }
            return try readUInt16(data, at: entryOffset + 8, littleEndian: littleEndian)
        }
    }

    private static func inspectTIFFEntries<T>(
        _ data: Data,
        ifdOffset: Int,
        littleEndian: Bool,
        match: (_ entryOffset: Int, _ tag: UInt16, _ type: UInt16, _ count: UInt32, _ valueOffset: UInt32) throws -> T?
    ) throws -> T? {
        guard ifdOffset >= 0, ifdOffset + 2 <= data.count else {
            throw malformedSource("JPEG Exif IFD offset is invalid.")
        }
        let entryCount = Int(try readUInt16(data, at: ifdOffset, littleEndian: littleEndian))
        for index in 0..<entryCount {
            let entryOffset = try checkedAdd(ifdOffset + 2, index * 12)
            guard entryOffset + 12 <= data.count else {
                throw malformedSource("JPEG Exif IFD entry is truncated.")
            }
            let tag = try readUInt16(data, at: entryOffset, littleEndian: littleEndian)
            let type = try readUInt16(data, at: entryOffset + 2, littleEndian: littleEndian)
            let count = try readUInt32(data, at: entryOffset + 4, littleEndian: littleEndian)
            let valueOffset = try readUInt32(data, at: entryOffset + 8, littleEndian: littleEndian)
            if let value = try match(entryOffset, tag, type, count, valueOffset) {
                return value
            }
        }
        return nil
    }

    // MARK: - Byte helpers

    private static func readUInt16BE(_ data: Data, at offset: Int) throws -> UInt16 {
        try readUInt16(data, at: offset, littleEndian: false)
    }

    private static func readUInt32BE(_ data: Data, at offset: Int) throws -> UInt32 {
        try readUInt32(data, at: offset, littleEndian: false)
    }

    private static func readUInt16(
        _ data: Data,
        at offset: Int,
        littleEndian: Bool
    ) throws -> UInt16 {
        guard offset >= 0, offset + 2 <= data.count else {
            throw malformedSource("Encoded metadata read exceeded source bounds.")
        }
        let a = UInt16(data[offset])
        let b = UInt16(data[offset + 1])
        return littleEndian ? a | (b << 8) : (a << 8) | b
    }

    private static func readUInt32(
        _ data: Data,
        at offset: Int,
        littleEndian: Bool
    ) throws -> UInt32 {
        guard offset >= 0, offset + 4 <= data.count else {
            throw malformedSource("Encoded metadata read exceeded source bounds.")
        }
        let bytes = (0..<4).map { UInt32(data[offset + $0]) }
        if littleEndian {
            return bytes[0] | (bytes[1] << 8) | (bytes[2] << 16) | (bytes[3] << 24)
        }
        return (bytes[0] << 24) | (bytes[1] << 16) | (bytes[2] << 8) | bytes[3]
    }

    private static func ascii(_ data: Data, range: Range<Int>) -> String? {
        guard range.lowerBound >= 0, range.upperBound <= data.count else { return nil }
        return String(data: data[range], encoding: .ascii)
    }

    private static func checkedAdd(_ lhs: Int, _ rhs: Int) throws -> Int {
        let result = lhs.addingReportingOverflow(rhs)
        guard !result.overflow else {
            throw malformedSource("Encoded metadata offset overflowed.")
        }
        return result.partialValue
    }

    private static func malformedSource(_ detail: String) -> GenerationEngine3ContractError {
        .importFailure(.malformedSource, detail: detail)
    }

    private static func malformedProfile(_ detail: String) -> GenerationEngine3ContractError {
        .importFailure(.malformedProfile, detail: detail)
    }

    private static func unsupportedColourModel(_ detail: String) -> GenerationEngine3ContractError {
        .importFailure(.unsupportedColourModel, detail: detail)
    }
}
