//
//  GeometryBinaryEncoder.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import CoreGraphics
import Foundation

/// Encodes legacy painting geometry for `geometry.bin` (JSKG version 2).
///
/// Engine 3 physical export writes JSKG version 3 via `PhysicalGeometryBinaryCodec`.
/// Consumers must not reinterpret version 2 bytes as version 3.
///
/// Little-endian layout (version 2):
/// - magic `"JSKG"` (4 bytes)
/// - `UInt32` format version
/// - `UInt32` width, height, region count
/// - per region (stable region-ID order):
///   id, paintNumber, RGB + pad, labelX/Y, pixelCount,
///   boundingBox (minX, minY, width, height), centroid (x, y)
/// - row-major `UInt32` label map (`width * height`)
nonisolated enum GeometryBinaryEncoder {
    static let magic = Data("JSKG".utf8)
    /// Legacy Engine 1 / `PaintableRegion` layout. Physical Export writes `physicalFormatVersion`.
    static let formatVersion: UInt32 = 2
    /// Engine 3 physical geometry layout: v2 region records plus explicit contours/holes.
    static let physicalFormatVersion: UInt32 = 3

    static func encode(
        package: JeskaExportPackage,
        labelMap: RegionLabelMap,
        regions: [PaintableRegion]
    ) throws -> Data {
        guard labelMap.width == package.width,
              labelMap.height == package.height,
              labelMap.labels.count == package.width * package.height,
              !package.regions.isEmpty
        else {
            throw JeskaPackageWriteError.missingRequiredContent(.geometry)
        }

        let geometryByID = Dictionary(uniqueKeysWithValues: regions.map { ($0.id, $0) })
        let exportedRegions = package.regions.sorted { $0.regionID < $1.regionID }

        for exported in exportedRegions {
            guard geometryByID[exported.regionID] != nil else {
                throw JeskaPackageWriteError.missingRequiredContent(.geometry)
            }
        }

        var data = Data()
        data.reserveCapacity(
            4
                + (4 * 4)
                + (exportedRegions.count * regionRecordByteCount)
                + (labelMap.labels.count * 4)
        )

        data.append(magic)
        appendUInt32(formatVersion, to: &data)
        appendUInt32(UInt32(package.width), to: &data)
        appendUInt32(UInt32(package.height), to: &data)
        appendUInt32(UInt32(exportedRegions.count), to: &data)

        for exported in exportedRegions {
            let geometry = geometryByID[exported.regionID]!

            appendUInt32(exported.regionID, to: &data)
            appendUInt32(UInt32(exported.paintNumber), to: &data)
            data.append(exported.red)
            data.append(exported.green)
            data.append(exported.blue)
            data.append(0) // padding
            appendFloat64(exported.labelX, to: &data)
            appendFloat64(exported.labelY, to: &data)
            appendUInt32(UInt32(exported.pixelCount), to: &data)
            appendFloat64(Double(geometry.boundingBox.minX), to: &data)
            appendFloat64(Double(geometry.boundingBox.minY), to: &data)
            appendFloat64(Double(geometry.boundingBox.width), to: &data)
            appendFloat64(Double(geometry.boundingBox.height), to: &data)
            appendFloat64(Double(geometry.centroid.x), to: &data)
            appendFloat64(Double(geometry.centroid.y), to: &data)
        }

        for label in labelMap.labels {
            appendUInt32(label, to: &data)
        }

        return data
    }

    // MARK: - Private

    private static let regionRecordByteCount =
        4 + 4 + 4 + 8 + 8 + 4 + (8 * 4) + (8 * 2)

    private static func appendUInt32(_ value: UInt32, to data: inout Data) {
        var littleEndian = value.littleEndian
        withUnsafeBytes(of: &littleEndian) { data.append(contentsOf: $0) }
    }

    private static func appendFloat64(_ value: Double, to data: inout Data) {
        var littleEndian = value.bitPattern.littleEndian
        withUnsafeBytes(of: &littleEndian) { data.append(contentsOf: $0) }
    }
}
