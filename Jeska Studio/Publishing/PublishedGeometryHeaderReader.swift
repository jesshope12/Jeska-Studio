//
//  PublishedGeometryHeaderReader.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation

/// Reads region count from a persisted `geometry.bin` header without decoding
/// the full painting payload.
enum PublishedGeometryHeaderReader {
    /// Byte length of magic + version + width + height + regionCount.
    private static let headerByteCount = 20

    static func regionCount(from data: Data) throws -> Int {
        guard data.count >= headerByteCount else {
            throw ReadError.truncatedHeader
        }

        let magic = data.prefix(GeometryBinaryEncoder.magic.count)
        guard magic == GeometryBinaryEncoder.magic else {
            throw ReadError.invalidMagic
        }

        let version = readUInt32(data, at: 4)
        guard version == GeometryBinaryEncoder.formatVersion
            || version == GeometryBinaryEncoder.physicalFormatVersion
        else {
            throw ReadError.unsupportedVersion(version)
        }

        let regionCount = readUInt32(data, at: 16)
        guard regionCount > 0 else {
            throw ReadError.invalidRegionCount
        }
        return Int(regionCount)
    }

    private static func readUInt32(_ data: Data, at offset: Int) -> UInt32 {
        var value: UInt32 = 0
        withUnsafeMutableBytes(of: &value) { destination in
            data.copyBytes(
                to: destination,
                from: offset..<(offset + MemoryLayout<UInt32>.size)
            )
        }
        return UInt32(littleEndian: value)
    }

    enum ReadError: Error {
        case truncatedHeader
        case invalidMagic
        case unsupportedVersion(UInt32)
        case invalidRegionCount
    }
}
