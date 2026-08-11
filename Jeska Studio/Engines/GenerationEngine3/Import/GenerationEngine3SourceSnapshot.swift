//
//  GenerationEngine3SourceSnapshot.swift
//  Jeska Studio
//
//  Generation Engine 3 — typed local source reference and immutable snapshot.
//

import Foundation

/// The production raster container families admitted by Engine 3 Import.
nonisolated enum GenerationEngine3RasterContainer: String, Sendable, Hashable, Codable {
    case png
    case jpeg
}

/// Immutable, validated production reference to one absolute local file.
///
/// This is the sole authoritative Import admission path for physical decode.
/// Network, relative, and non-file references fail closed here before snapshot.
nonisolated struct GenerationEngine3SourceReference: Sendable, Hashable, Codable {
    let url: URL
    let canonicalString: String
    let declaredContainer: GenerationEngine3RasterContainer

    init(localFileURL url: URL) throws {
        guard url.isFileURL else {
            throw GenerationEngine3ContractError.importFailure(
                .unsupportedSourceReference,
                detail: "Engine 3 raster sources reject network and non-file references."
            )
        }
        let host = url.host?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard host.isEmpty || host == "localhost" else {
            throw GenerationEngine3ContractError.importFailure(
                .unsupportedSourceReference,
                detail: "Engine 3 raster sources reject remote file-host references."
            )
        }
        guard url.baseURL == nil, url.path.hasPrefix("/"), !url.path.isEmpty else {
            throw GenerationEngine3ContractError.importFailure(
                .unsupportedSourceReference,
                detail: "Engine 3 raster sources require an absolute local-file URL."
            )
        }

        let standardized = url.standardizedFileURL
        let container: GenerationEngine3RasterContainer
        switch standardized.pathExtension.lowercased() {
        case "png":
            container = .png
        case "jpg", "jpeg":
            container = .jpeg
        default:
            throw GenerationEngine3ContractError.importFailure(
                .unsupportedFormat,
                detail: "Engine 3 raster sources support only PNG and JPEG extensions."
            )
        }

        self.url = standardized
        self.canonicalString = standardized.absoluteString
        self.declaredContainer = container
    }
}

/// Explicit caller-supplied `developmentSafetyGuard` for decode/measurement.
///
/// This is **not** a hidden production resource policy and must not be treated as
/// approved product limits. Production numeric limits remain:
///
/// ```
/// PENDING MEASUREMENT — no arbitrary values, no silent defaults.
/// ```
///
/// Until measurement of the seven real artworks is complete and reviewed, every
/// decode/measurement call must supply positive explicit bounds. E3.64 provides
/// no default envelope, so callers cannot accidentally perform an unbounded decode.
nonisolated struct GenerationEngine3RasterResourceEnvelope: Sendable, Hashable, Codable {
    let maximumEncodedBytes: Int
    let maximumWidth: Int
    let maximumHeight: Int
    let maximumPixelCount: Int
    let maximumCanonicalRasterBytes: Int
    let maximumWorkingBytes: Int

    /// Creates an explicit development/measurement guard. All bounds must be > 0.
    init(
        maximumEncodedBytes: Int,
        maximumWidth: Int,
        maximumHeight: Int,
        maximumPixelCount: Int,
        maximumCanonicalRasterBytes: Int,
        maximumWorkingBytes: Int
    ) throws {
        let values = [
            maximumEncodedBytes,
            maximumWidth,
            maximumHeight,
            maximumPixelCount,
            maximumCanonicalRasterBytes,
            maximumWorkingBytes
        ]
        guard values.allSatisfy({ $0 > 0 }) else {
            throw GenerationEngine3ContractError.importFailure(
                .resourceLimitExceeded,
                detail: "A raster resource envelope requires positive explicit bounds."
            )
        }

        self.maximumEncodedBytes = maximumEncodedBytes
        self.maximumWidth = maximumWidth
        self.maximumHeight = maximumHeight
        self.maximumPixelCount = maximumPixelCount
        self.maximumCanonicalRasterBytes = maximumCanonicalRasterBytes
        self.maximumWorkingBytes = maximumWorkingBytes
    }
}

/// Complete immutable encoded bytes acquired once and bound to admitted Source Identity.
nonisolated struct GenerationEngine3EncodedSourceSnapshot: Sendable, Hashable {
    let sourceIdentity: GenerationEngine3SourceIdentity
    let sourceReference: GenerationEngine3SourceReference
    let encodedBytes: Data
    let container: GenerationEngine3RasterContainer

    var encodedByteCount: Int { encodedBytes.count }
}

/// Import-owned source acquisition. It reads a local file once into value-semantic storage.
nonisolated enum GenerationEngine3SourceSnapshotAcquirer {
    static func acquire(
        sourceIdentity: GenerationEngine3SourceIdentity,
        reference: GenerationEngine3SourceReference,
        resourceEnvelope: GenerationEngine3RasterResourceEnvelope
    ) throws -> GenerationEngine3EncodedSourceSnapshot {
        let url = reference.url
        let didStartAccessing = url.startAccessingSecurityScopedResource()
        defer {
            if didStartAccessing {
                url.stopAccessingSecurityScopedResource()
            }
        }

        guard FileManager.default.isReadableFile(atPath: url.path) else {
            throw GenerationEngine3ContractError.importFailure(
                .sourceSnapshotFailure,
                detail: "The Engine 3 source is inaccessible or unreadable."
            )
        }

        let keys: Set<URLResourceKey> = [
            .isRegularFileKey,
            .fileSizeKey,
            .contentModificationDateKey
        ]

        let before: URLResourceValues
        do {
            before = try url.resourceValues(forKeys: keys)
        } catch {
            throw GenerationEngine3ContractError.importFailure(
                .sourceSnapshotFailure,
                detail: "Source metadata could not be read before snapshot acquisition."
            )
        }

        guard before.isRegularFile == true, let declaredSize = before.fileSize, declaredSize > 0 else {
            throw GenerationEngine3ContractError.importFailure(
                .sourceSnapshotFailure,
                detail: "The Engine 3 source must be a non-empty regular file."
            )
        }
        guard declaredSize <= resourceEnvelope.maximumEncodedBytes else {
            throw GenerationEngine3ContractError.importFailure(
                .resourceLimitExceeded,
                detail: "Encoded source bytes exceed the supplied raster resource envelope."
            )
        }

        let bytes: Data
        do {
            bytes = try Data(contentsOf: url, options: [])
        } catch {
            throw GenerationEngine3ContractError.importFailure(
                .sourceSnapshotFailure,
                detail: "The complete encoded source snapshot could not be acquired."
            )
        }

        guard !bytes.isEmpty, bytes.count == declaredSize else {
            throw GenerationEngine3ContractError.importFailure(
                .sourceSnapshotFailure,
                detail: "The encoded source changed or was read incompletely during acquisition."
            )
        }

        let after: URLResourceValues
        do {
            after = try url.resourceValues(forKeys: keys)
        } catch {
            throw GenerationEngine3ContractError.importFailure(
                .sourceSnapshotFailure,
                detail: "Source metadata could not be verified after snapshot acquisition."
            )
        }

        guard after.isRegularFile == true,
              after.fileSize == before.fileSize,
              after.contentModificationDate == before.contentModificationDate
        else {
            throw GenerationEngine3ContractError.importFailure(
                .sourceSnapshotFailure,
                detail: "Detectable source mutation occurred during snapshot acquisition."
            )
        }

        return GenerationEngine3EncodedSourceSnapshot(
            sourceIdentity: sourceIdentity,
            sourceReference: reference,
            encodedBytes: bytes,
            container: reference.declaredContainer
        )
    }
}
