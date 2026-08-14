//
//  PhysicalGeometryBinaryCodec.swift
//  Jeska Studio
//
//  Engine 3 physical `geometry.bin` layout (JSKG version 3).
//
//  Version 3 is an explicit additive layout: it preserves the v2 region
//  record fields, then stores E3.67 contours/holes, then the E3.66 label map.
//  It does not reinterpret v2 bytes.
//

import Foundation

/// Decoded Engine 3 physical `geometry.bin` projection.
///
/// This is package read-back, not a new physical geometry authority.
nonisolated struct PhysicalGeometryBinaryDecodedPackage: Sendable, Equatable {
    let formatVersion: UInt32
    let width: UInt32
    let height: UInt32
    let regions: [PhysicalGeometryBinaryDecodedRegion]
    let labelMap: [UInt32]
}

/// One region record plus contours from physical `geometry.bin` version 3.
nonisolated struct PhysicalGeometryBinaryDecodedRegion: Sendable, Equatable {
    let regionID: UInt32
    let paintNumber: UInt32
    let red: UInt8
    let green: UInt8
    let blue: UInt8
    let labelX: Double
    let labelY: Double
    let pixelCount: UInt32
    let boundsMinX: Double
    let boundsMinY: Double
    let boundsWidth: Double
    let boundsHeight: Double
    let centroidX: Double
    let centroidY: Double
    let contours: [PhysicalGeometryBinaryDecodedContour]
}

/// One contour ring projected into `geometry.bin`.
nonisolated struct PhysicalGeometryBinaryDecodedContour: Sendable, Equatable {
    enum Kind: UInt32, Sendable, Equatable {
        case outer = 0
        case hole = 1
    }

    let kind: Kind
    let vertices: [PhysicalGeometryBinaryDecodedVertex]
}

/// Integer pixel-boundary vertex projected into `geometry.bin`.
nonisolated struct PhysicalGeometryBinaryDecodedVertex: Sendable, Equatable {
    let x: Int32
    let y: Int32
}

/// Encodes and decodes Engine 3 physical painting geometry for `geometry.bin`.
///
/// Little-endian layout (version 3):
/// - magic `"JSKG"` (4 bytes)
/// - `UInt32` format version (`3`)
/// - `UInt32` width, height, region count
/// - per region (ascending physical region label):
///   id, paintNumber, RGB + pad, labelX/Y (E3.68), pixelCount,
///   boundingBox (minX, minY, width, height from E3.67),
///   centroid (x, y from E3.66),
///   contourCount, then per contour: kind, vertexCount, Int32 x/y vertices
/// - row-major `UInt32` label map (`width * height`) from E3.66
nonisolated enum PhysicalGeometryBinaryCodec {
    static let magic = GeometryBinaryEncoder.magic
    static let formatVersion = GeometryBinaryEncoder.physicalFormatVersion

    static func encode(
        payload: GenerationEngine3PhysicalPublicationPayload
    ) throws -> Data {
        let width = payload.decodedSource.raster.width
        let height = payload.decodedSource.raster.height
        let labels = payload.physicalRegions.labelMap.rowMajorLabels
        guard width > 0,
              height > 0,
              labels.count == width * height,
              payload.physicalRegions.regionCount > 0
        else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidSerialisationContract,
                detail: "Physical geometry.bin requires positive dimensions, a matching E3.66 label map, and at least one region."
            )
        }

        let regions = payload.physicalRegions.regions.sorted { $0.label < $1.label }
        var data = Data()
        data.append(magic)
        appendUInt32(formatVersion, to: &data)
        appendUInt32(UInt32(width), to: &data)
        appendUInt32(UInt32(height), to: &data)
        appendUInt32(UInt32(regions.count), to: &data)

        for region in regions {
            guard let geometry = payload.physicalGeometries.geometry(
                regionIdentity: region.identity
            ) else {
                throw GenerationEngine3PhysicalExportError(
                    reason: .invalidSerialisationContract,
                    detail: "Physical geometry.bin is missing E3.67 geometry for a physical region."
                )
            }
            guard let annotation = payload.physicalAnnotations.annotation(
                regionIdentity: region.identity
            ) else {
                throw GenerationEngine3PhysicalExportError(
                    reason: .invalidSerialisationContract,
                    detail: "Physical geometry.bin is missing E3.68 annotation for a physical region."
                )
            }
            guard let colour = payload.physicalPalette.colour(
                identity: region.colourIdentity
            ) else {
                throw GenerationEngine3PhysicalExportError(
                    reason: .invalidSerialisationContract,
                    detail: "Physical geometry.bin is missing E3.65 palette colour for a physical region."
                )
            }

            guard let paintNumber = UInt32(exactly: colour.paintNumber),
                  let pixelCount = UInt32(exactly: region.pixelCount)
            else {
                throw GenerationEngine3PhysicalExportError(
                    reason: .invalidSerialisationContract,
                    detail: "Physical geometry.bin paint number or pixel count does not fit the explicit UInt32 contract."
                )
            }

            appendUInt32(region.label, to: &data)
            appendUInt32(paintNumber, to: &data)
            data.append(GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.red))
            data.append(GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.green))
            data.append(GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.blue))
            data.append(0)
            appendFloat64(annotation.position.x, to: &data)
            appendFloat64(annotation.position.y, to: &data)
            appendUInt32(pixelCount, to: &data)
            appendFloat64(Double(geometry.bounds.minX), to: &data)
            appendFloat64(Double(geometry.bounds.minY), to: &data)
            appendFloat64(Double(geometry.bounds.maxX - geometry.bounds.minX), to: &data)
            appendFloat64(Double(geometry.bounds.maxY - geometry.bounds.minY), to: &data)
            appendFloat64(region.centroid.x, to: &data)
            appendFloat64(region.centroid.y, to: &data)

            guard let contourCount = UInt32(exactly: geometry.contours.count) else {
                throw GenerationEngine3PhysicalExportError(
                    reason: .invalidSerialisationContract,
                    detail: "Physical geometry.bin contour count does not fit the explicit UInt32 contract."
                )
            }
            appendUInt32(contourCount, to: &data)

            for contour in geometry.contours {
                let kind: UInt32
                switch contour.kind {
                case .outer:
                    kind = PhysicalGeometryBinaryDecodedContour.Kind.outer.rawValue
                case .hole:
                    kind = PhysicalGeometryBinaryDecodedContour.Kind.hole.rawValue
                }
                guard let vertexCount = UInt32(exactly: contour.vertices.count) else {
                    throw GenerationEngine3PhysicalExportError(
                        reason: .invalidSerialisationContract,
                        detail: "Physical geometry.bin vertex count does not fit the explicit UInt32 contract."
                    )
                }
                appendUInt32(kind, to: &data)
                appendUInt32(vertexCount, to: &data)
                for vertex in contour.vertices {
                    guard let x = Int32(exactly: vertex.x),
                          let y = Int32(exactly: vertex.y)
                    else {
                        throw GenerationEngine3PhysicalExportError(
                            reason: .invalidSerialisationContract,
                            detail: "Physical geometry.bin vertex coordinates do not fit the explicit Int32 contract."
                        )
                    }
                    appendInt32(x, to: &data)
                    appendInt32(y, to: &data)
                }
            }
        }

        for label in labels {
            appendUInt32(label, to: &data)
        }

        return data
    }

    static func decode(_ data: Data) throws -> PhysicalGeometryBinaryDecodedPackage {
        var cursor = 0
        let magicBytes = try readBytes(data, count: 4, cursor: &cursor)
        guard magicBytes == magic else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidSerialisationContract,
                detail: "Physical geometry.bin magic is not JSKG."
            )
        }

        let version = try readUInt32(data, cursor: &cursor)
        guard version == formatVersion else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidSerialisationContract,
                detail: "Physical geometry.bin requires format version \(formatVersion); found \(version)."
            )
        }

        let width = try readUInt32(data, cursor: &cursor)
        let height = try readUInt32(data, cursor: &cursor)
        let regionCount = try readUInt32(data, cursor: &cursor)
        guard width > 0, height > 0, regionCount > 0 else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidSerialisationContract,
                detail: "Physical geometry.bin header dimensions or region count are invalid."
            )
        }

        var regions: [PhysicalGeometryBinaryDecodedRegion] = []
        regions.reserveCapacity(Int(regionCount))
        for _ in 0..<regionCount {
            let regionID = try readUInt32(data, cursor: &cursor)
            let paintNumber = try readUInt32(data, cursor: &cursor)
            let red = try readUInt8(data, cursor: &cursor)
            let green = try readUInt8(data, cursor: &cursor)
            let blue = try readUInt8(data, cursor: &cursor)
            _ = try readUInt8(data, cursor: &cursor)
            let labelX = try readFloat64(data, cursor: &cursor)
            let labelY = try readFloat64(data, cursor: &cursor)
            let pixelCount = try readUInt32(data, cursor: &cursor)
            let boundsMinX = try readFloat64(data, cursor: &cursor)
            let boundsMinY = try readFloat64(data, cursor: &cursor)
            let boundsWidth = try readFloat64(data, cursor: &cursor)
            let boundsHeight = try readFloat64(data, cursor: &cursor)
            let centroidX = try readFloat64(data, cursor: &cursor)
            let centroidY = try readFloat64(data, cursor: &cursor)
            let contourCount = try readUInt32(data, cursor: &cursor)

            var contours: [PhysicalGeometryBinaryDecodedContour] = []
            contours.reserveCapacity(Int(contourCount))
            for _ in 0..<contourCount {
                let kindRaw = try readUInt32(data, cursor: &cursor)
                guard let kind = PhysicalGeometryBinaryDecodedContour.Kind(rawValue: kindRaw) else {
                    throw GenerationEngine3PhysicalExportError(
                        reason: .invalidSerialisationContract,
                        detail: "Physical geometry.bin contour kind \(kindRaw) is not in the version 3 contract."
                    )
                }
                let vertexCount = try readUInt32(data, cursor: &cursor)
                var vertices: [PhysicalGeometryBinaryDecodedVertex] = []
                vertices.reserveCapacity(Int(vertexCount))
                for _ in 0..<vertexCount {
                    let x = try readInt32(data, cursor: &cursor)
                    let y = try readInt32(data, cursor: &cursor)
                    vertices.append(PhysicalGeometryBinaryDecodedVertex(x: x, y: y))
                }
                contours.append(
                    PhysicalGeometryBinaryDecodedContour(kind: kind, vertices: vertices)
                )
            }

            regions.append(
                PhysicalGeometryBinaryDecodedRegion(
                    regionID: regionID,
                    paintNumber: paintNumber,
                    red: red,
                    green: green,
                    blue: blue,
                    labelX: labelX,
                    labelY: labelY,
                    pixelCount: pixelCount,
                    boundsMinX: boundsMinX,
                    boundsMinY: boundsMinY,
                    boundsWidth: boundsWidth,
                    boundsHeight: boundsHeight,
                    centroidX: centroidX,
                    centroidY: centroidY,
                    contours: contours
                )
            )
        }

        let expectedLabels = Int(width) * Int(height)
        var labelMap: [UInt32] = []
        labelMap.reserveCapacity(expectedLabels)
        for _ in 0..<expectedLabels {
            labelMap.append(try readUInt32(data, cursor: &cursor))
        }

        guard cursor == data.count else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidSerialisationContract,
                detail: "Physical geometry.bin has trailing bytes after the version 3 contract."
            )
        }

        return PhysicalGeometryBinaryDecodedPackage(
            formatVersion: version,
            width: width,
            height: height,
            regions: regions,
            labelMap: labelMap
        )
    }

    // MARK: - Encoding helpers

    private static func appendUInt32(_ value: UInt32, to data: inout Data) {
        var littleEndian = value.littleEndian
        withUnsafeBytes(of: &littleEndian) { data.append(contentsOf: $0) }
    }

    private static func appendInt32(_ value: Int32, to data: inout Data) {
        var littleEndian = value.littleEndian
        withUnsafeBytes(of: &littleEndian) { data.append(contentsOf: $0) }
    }

    private static func appendFloat64(_ value: Double, to data: inout Data) {
        var littleEndian = value.bitPattern.littleEndian
        withUnsafeBytes(of: &littleEndian) { data.append(contentsOf: $0) }
    }

    // MARK: - Decoding helpers

    private static func readBytes(
        _ data: Data,
        count: Int,
        cursor: inout Int
    ) throws -> Data {
        let end = cursor + count
        guard end <= data.count else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidSerialisationContract,
                detail: "Physical geometry.bin is truncated."
            )
        }
        let bytes = data.subdata(in: cursor..<end)
        cursor = end
        return bytes
    }

    private static func readUInt8(_ data: Data, cursor: inout Int) throws -> UInt8 {
        let bytes = try readBytes(data, count: 1, cursor: &cursor)
        return bytes[bytes.startIndex]
    }

    private static func readUInt32(_ data: Data, cursor: inout Int) throws -> UInt32 {
        let bytes = try readBytes(data, count: 4, cursor: &cursor)
        var value: UInt32 = 0
        withUnsafeMutableBytes(of: &value) { destination in
            bytes.copyBytes(to: destination, count: 4)
        }
        return UInt32(littleEndian: value)
    }

    private static func readInt32(_ data: Data, cursor: inout Int) throws -> Int32 {
        let bytes = try readBytes(data, count: 4, cursor: &cursor)
        var value: Int32 = 0
        withUnsafeMutableBytes(of: &value) { destination in
            bytes.copyBytes(to: destination, count: 4)
        }
        return Int32(littleEndian: value)
    }

    private static func readFloat64(_ data: Data, cursor: inout Int) throws -> Double {
        let bytes = try readBytes(data, count: 8, cursor: &cursor)
        var pattern: UInt64 = 0
        withUnsafeMutableBytes(of: &pattern) { destination in
            bytes.copyBytes(to: destination, count: 8)
        }
        return Double(bitPattern: UInt64(littleEndian: pattern))
    }
}
