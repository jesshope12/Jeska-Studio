//
//  GeometryBinaryEncoder.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Encodes authoritative painting geometry for `geometry.bin`.
///
/// Layout is provisional until `EXPORT_FORMAT.md` publishes a concrete binary
/// contract. Consumers must treat the payload as opaque except where a format
/// version defines otherwise.
///
/// Provisional little-endian layout (version 1):
/// - magic `"JSKG"` (4 bytes)
/// - `UInt32` format version
/// - `UInt32` width, height, region count
/// - per region (stable region-ID order): id, paintNumber, RGB, labelX/Y, pixelCount
/// - row-major `UInt32` label map (`width * height`)
nonisolated enum GeometryBinaryEncoder {
    static let magic = Data("JSKG".utf8)
    static let formatVersion: UInt32 = 1

    static func encode(
        package: JeskaExportPackage,
        labelMap: RegionLabelMap
    ) throws -> Data {
        guard labelMap.width == package.width,
              labelMap.height == package.height,
              labelMap.labels.count == package.width * package.height,
              !package.regions.isEmpty
        else {
            throw JeskaPackageWriteError.missingRequiredContent(.geometry)
        }

        let regions = package.regions.sorted { $0.regionID < $1.regionID }
        var data = Data()
        data.reserveCapacity(
            4
                + (4 * 4)
                + (regions.count * regionRecordByteCount)
                + (labelMap.labels.count * 4)
        )

        data.append(magic)
        appendUInt32(formatVersion, to: &data)
        appendUInt32(UInt32(package.width), to: &data)
        appendUInt32(UInt32(package.height), to: &data)
        appendUInt32(UInt32(regions.count), to: &data)

        for region in regions {
            appendUInt32(region.regionID, to: &data)
            appendUInt32(UInt32(region.paintNumber), to: &data)
            data.append(region.red)
            data.append(region.green)
            data.append(region.blue)
            data.append(0) // padding
            appendFloat64(region.labelX, to: &data)
            appendFloat64(region.labelY, to: &data)
            appendUInt32(UInt32(region.pixelCount), to: &data)
        }

        for label in labelMap.labels {
            appendUInt32(label, to: &data)
        }

        return data
    }

    // MARK: - Private

    private static let regionRecordByteCount =
        4 + 4 + 4 + 8 + 8 + 4

    private static func appendUInt32(_ value: UInt32, to data: inout Data) {
        var littleEndian = value.littleEndian
        withUnsafeBytes(of: &littleEndian) { data.append(contentsOf: $0) }
    }

    private static func appendFloat64(_ value: Double, to data: inout Data) {
        var littleEndian = value.bitPattern.littleEndian
        withUnsafeBytes(of: &littleEndian) { data.append(contentsOf: $0) }
    }
}
