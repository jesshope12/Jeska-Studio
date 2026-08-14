//
//  GenerationEngine3PhysicalRaster.swift
//  Jeska Studio
//
//  Generation Engine 3 — immutable decoded physical source authority.
//

import Foundation

/// Immutable identity of the approved physical-raster interpretation contract.
nonisolated struct GenerationEngine3RasterInterpretationPolicy: Sendable, Hashable, Codable {
    let identifier: String

    static let physicalRasterV1 = GenerationEngine3RasterInterpretationPolicy(
        identifier: "ge3.physical-raster.v1"
    )
}

/// Source colour interpretation recorded by decoded authority.
nonisolated enum GenerationEngine3SourceColourInterpretation: Sendable, Hashable, Codable {
    case untaggedSRGB
    case taggedSRGB(profileSHA256: String)
    case taggedDisplayP3(profileSHA256: String)
}

/// One opaque canonical nonlinear-sRGB physical pixel.
nonisolated struct GenerationEngine3PhysicalRGB: Sendable, Hashable {
    let red: Float
    let green: Float
    let blue: Float

    init(red: Float, green: Float, blue: Float) throws {
        let components = [red, green, blue]
        guard components.allSatisfy({ $0.isFinite && (0...1).contains($0) }) else {
            throw GenerationEngine3ContractError.importFailure(
                .invalidColourData,
                detail: "Canonical physical RGB components must be finite Float32 values in [0, 1]."
            )
        }
        self.red = red == 0 ? 0 : red
        self.green = green == 0 ? 0 : green
        self.blue = blue == 0 ? 0 : blue
    }

    /// Observational construction of raw Float32 components.
    ///
    /// Does not canonicalize, clamp, or repair. Physical Quality Validation
    /// uses this only to observe already-invalid storage. Production raster
    /// interpretation never uses this path to admit invalid colour.
    init(observationalRed red: Float, green: Float, blue: Float) {
        self.red = red
        self.green = green
        self.blue = blue
    }
}

/// Top-left, +X right, +Y down, row-major opaque physical raster.
nonisolated struct GenerationEngine3PhysicalRaster: Sendable, Hashable {
    let width: Int
    let height: Int
    private let storage: [GenerationEngine3PhysicalRGB]

    init(
        width: Int,
        height: Int,
        pixels: [GenerationEngine3PhysicalRGB]
    ) throws {
        let expectedCount = width.multipliedReportingOverflow(by: height)
        guard width > 0, height > 0,
              !expectedCount.overflow,
              pixels.count == expectedCount.partialValue
        else {
            throw GenerationEngine3ContractError.importFailure(
                .invalidDimensions,
                detail: "Physical raster dimensions and row-major storage count are inconsistent."
            )
        }

        self.width = width
        self.height = height
        self.storage = pixels
    }

    var pixelCount: Int { storage.count }

    /// Value-semantic copy-on-write storage; mutable decoder storage never escapes.
    var pixels: [GenerationEngine3PhysicalRGB] { storage }

    func pixel(x: Int, y: Int) throws -> GenerationEngine3PhysicalRGB {
        guard x >= 0, y >= 0, x < width, y < height else {
            throw GenerationEngine3ContractError.importFailure(
                .invalidDimensions,
                detail: "Physical raster pixel coordinates are out of bounds."
            )
        }
        let (rowOffset, overflow) = y.multipliedReportingOverflow(by: width)
        guard !overflow else {
            throw GenerationEngine3ContractError.importFailure(
                .invalidDimensions,
                detail: "Physical raster row-major index overflowed."
            )
        }
        let (index, additionOverflow) = rowOffset.addingReportingOverflow(x)
        guard !additionOverflow, storage.indices.contains(index) else {
            throw GenerationEngine3ContractError.importFailure(
                .invalidDimensions,
                detail: "Physical raster row-major index is invalid."
            )
        }
        return storage[index]
    }
}

/// Timing and bounded-storage facts produced during one interpretation.
nonisolated struct GenerationEngine3RasterInterpretationMetrics: Sendable, Hashable, Codable {
    let encodedSourceBytes: Int
    let decodedWidth: Int
    let decodedHeight: Int
    let decodedPixelCount: Int
    let canonicalRasterBytes: Int
    let decodeNanoseconds: UInt64
    let conversionNanoseconds: UInt64
    let compositingNanoseconds: UInt64
    let totalNanoseconds: UInt64
}

/// Immutable Engine 3 authority at the end of the Import physical-source boundary.
nonisolated struct GenerationEngine3DecodedSourceAuthority: Sendable, Hashable {
    let sourceIdentity: GenerationEngine3SourceIdentity
    let encodedSourceSnapshot: GenerationEngine3EncodedSourceSnapshot
    let interpretationPolicy: GenerationEngine3RasterInterpretationPolicy
    let sourceColourInterpretation: GenerationEngine3SourceColourInterpretation
    let decoderImplementationIdentity: String
    let raster: GenerationEngine3PhysicalRaster
    let metrics: GenerationEngine3RasterInterpretationMetrics

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        encodedSourceSnapshot: GenerationEngine3EncodedSourceSnapshot,
        interpretationPolicy: GenerationEngine3RasterInterpretationPolicy,
        sourceColourInterpretation: GenerationEngine3SourceColourInterpretation,
        decoderImplementationIdentity: String,
        raster: GenerationEngine3PhysicalRaster,
        metrics: GenerationEngine3RasterInterpretationMetrics
    ) throws {
        guard sourceIdentity == encodedSourceSnapshot.sourceIdentity else {
            throw GenerationEngine3ContractError.importFailure(
                .sourceSnapshotFailure,
                detail: "Decoded authority Source Identity does not match its immutable snapshot."
            )
        }
        guard interpretationPolicy == .physicalRasterV1 else {
            throw GenerationEngine3ContractError.importFailure(
                .colourConversionFailure,
                detail: "Decoded authority requires the approved physical-raster policy version."
            )
        }

        self.sourceIdentity = sourceIdentity
        self.encodedSourceSnapshot = encodedSourceSnapshot
        self.interpretationPolicy = interpretationPolicy
        self.sourceColourInterpretation = sourceColourInterpretation
        self.decoderImplementationIdentity = decoderImplementationIdentity
        self.raster = raster
        self.metrics = metrics
    }
}
