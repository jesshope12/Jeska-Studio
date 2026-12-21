//
//  GenerationEngine3OKLabRasterMeasurement.swift
//  Jeska Studio
//
//  Generation Engine 3 — immutable full-raster OKLab measurement field.
//
//  Reads the canonical physical raster through decoded-source authority and
//  converts each pixel with the accepted OKLab numerical kernel. Does not
//  compute ΔE_OK, summarise tones, group colours, or alter physical identity.
//

import Foundation

/// Immutable identity of the approved OKLab raster-measurement contract.
nonisolated struct GenerationEngine3OKLabRasterMeasurementPolicy: Sendable, Hashable, Codable {
    let identifier: String

    static let oklabRasterMeasurementV1 = GenerationEngine3OKLabRasterMeasurementPolicy(
        identifier: "ge3.oklab-raster-measurement.v1"
    )
}

/// Stable identity of one intentional OKLab raster-measurement pass.
///
/// Callers supply a deterministic raw value. This type never invents UUIDs,
/// timestamps, or process-order identifiers. It is distinct from the exact
/// colour `GenerationEngine3RasterMeasurementPassIdentity`.
nonisolated struct GenerationEngine3OKLabRasterMeasurementPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3OKLabRasterMeasurementPassIdentity,
        rhs: GenerationEngine3OKLabRasterMeasurementPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Lineage binding from one OKLab raster field to the decoded source it read.
///
/// Stores identity and dimension facts only. Does not copy raster storage.
nonisolated struct GenerationEngine3OKLabRasterMeasurementLineage: Sendable, Hashable {
    let sourceIdentity: GenerationEngine3SourceIdentity
    let rasterPolicy: GenerationEngine3RasterInterpretationPolicy
    let decoderImplementationIdentity: String
    let sourceColourInterpretation: GenerationEngine3SourceColourInterpretation
    let runIdentity: GenerationEngine3RunIdentity
    let configurationIdentity: GenerationEngine3ConfigurationIdentity
    let passIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity
    let measurementPolicy: GenerationEngine3OKLabRasterMeasurementPolicy
    let width: Int
    let height: Int
    let pixelCount: Int
    let encodedByteCount: Int
}

/// Immutable per-pixel OKLab field for one decoded source.
///
/// Owned by Visual Analysis. Construction validates dimensions, checked
/// storage size, row-major completeness, and policy. The value does not
/// interpret the field.
nonisolated struct GenerationEngine3OKLabRasterMeasurements: Sendable, Hashable {
    /// Canonical binary64 OKLab payload: three `Double` components.
    static let bytesPerSample = 24

    let lineage: GenerationEngine3OKLabRasterMeasurementLineage
    private let storage: [GenerationEngine3OKLab]

    init(
        lineage: GenerationEngine3OKLabRasterMeasurementLineage,
        samples: [GenerationEngine3OKLab]
    ) throws {
        try Self.validate(lineage: lineage, samples: samples)
        self.lineage = lineage
        self.storage = samples
    }

    var samples: [GenerationEngine3OKLab] { storage }

    var pixelCount: Int { storage.count }

    var width: Int { lineage.width }

    var height: Int { lineage.height }

    var storageByteCount: Int {
        lineage.pixelCount * Self.bytesPerSample
    }

    func sample(at index: Int) throws -> GenerationEngine3OKLab {
        guard storage.indices.contains(index) else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement sample index is out of bounds."
            )
        }
        return storage[index]
    }

    func sample(x: Int, y: Int) throws -> GenerationEngine3OKLab {
        guard x >= 0, y >= 0, x < lineage.width, y < lineage.height else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement sample coordinates are out of bounds."
            )
        }
        let (rowOffset, overflow) = y.multipliedReportingOverflow(by: lineage.width)
        guard !overflow else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement row-major index overflowed."
            )
        }
        let (index, additionOverflow) = rowOffset.addingReportingOverflow(x)
        guard !additionOverflow else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement row-major index overflowed."
            )
        }
        return try sample(at: index)
    }

    /// Rejects a measurement that does not describe `decodedSource`.
    func validate(against decodedSource: GenerationEngine3DecodedSourceAuthority) throws {
        try Self.validateLineage(lineage, against: decodedSource)
        try Self.validate(lineage: lineage, samples: storage)
        guard storage.count == decodedSource.raster.pixelCount else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement sample count does not match the decoded source raster."
            )
        }
    }

    static func validateLineage(
        _ lineage: GenerationEngine3OKLabRasterMeasurementLineage,
        against decodedSource: GenerationEngine3DecodedSourceAuthority
    ) throws {
        let raster = decodedSource.raster
        guard lineage.sourceIdentity == decodedSource.sourceIdentity,
              lineage.rasterPolicy == decodedSource.interpretationPolicy,
              lineage.decoderImplementationIdentity == decodedSource.decoderImplementationIdentity,
              lineage.sourceColourInterpretation == decodedSource.sourceColourInterpretation,
              lineage.encodedByteCount == decodedSource.encodedSourceSnapshot.encodedByteCount
        else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement lineage does not match the decoded source."
            )
        }
        guard lineage.width == raster.width,
              lineage.height == raster.height,
              lineage.pixelCount == raster.pixelCount
        else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement dimensions do not match the decoded source raster."
            )
        }
        guard lineage.measurementPolicy == .oklabRasterMeasurementV1,
              lineage.rasterPolicy == .physicalRasterV1
        else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement requires the approved raster and measurement policies."
            )
        }
    }

    static func checkedPixelCount(width: Int, height: Int) throws -> Int {
        guard width > 0, height > 0 else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement requires positive raster dimensions."
            )
        }
        let product = width.multipliedReportingOverflow(by: height)
        guard !product.overflow, product.partialValue > 0 else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement pixel count overflowed."
            )
        }
        return product.partialValue
    }

    static func checkedStorageByteCount(pixelCount: Int) throws -> Int {
        guard pixelCount > 0 else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement requires a positive pixel count."
            )
        }
        guard MemoryLayout<GenerationEngine3OKLab>.stride == bytesPerSample,
              MemoryLayout<Double>.size * 3 == bytesPerSample
        else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement requires a 24-byte binary64 sample layout."
            )
        }
        let bytes = pixelCount.multipliedReportingOverflow(by: bytesPerSample)
        guard !bytes.overflow, bytes.partialValue > 0 else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement storage byte count overflowed."
            )
        }
        return bytes.partialValue
    }

    private static func validate(
        lineage: GenerationEngine3OKLabRasterMeasurementLineage,
        samples: [GenerationEngine3OKLab]
    ) throws {
        guard lineage.measurementPolicy == .oklabRasterMeasurementV1,
              lineage.rasterPolicy == .physicalRasterV1
        else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement requires the approved raster and measurement policies."
            )
        }
        let expectedPixels = try checkedPixelCount(width: lineage.width, height: lineage.height)
        guard expectedPixels == lineage.pixelCount else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement dimensions and pixel count are inconsistent."
            )
        }
        let expectedBytes = try checkedStorageByteCount(pixelCount: lineage.pixelCount)
        guard expectedBytes == lineage.pixelCount * bytesPerSample else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement storage byte count is inconsistent."
            )
        }
        guard samples.count == lineage.pixelCount else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement requires exactly one sample per pixel."
            )
        }
        for sample in samples {
            guard sample.L.isFinite, sample.a.isFinite, sample.b.isFinite else {
                throw oklabRasterMeasurementFailure(
                    "OKLab raster measurement samples must be finite."
                )
            }
        }
    }
}

/// Visual Analysis pass that converts one canonical physical raster to OKLab.
///
/// The pass reads `raster.pixels` in row-major order and converts one pixel
/// at a time into a single result buffer. It does not call `pixel(x:y:)`
/// inside the conversion loop.
nonisolated enum GenerationEngine3OKLabRasterMeasurementPass {
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    static func measure(
        decodedSource: GenerationEngine3DecodedSourceAuthority,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        passIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity,
        measurementPolicy: GenerationEngine3OKLabRasterMeasurementPolicy = .oklabRasterMeasurementV1
    ) throws -> GenerationEngine3OKLabRasterMeasurements {
        guard measurementPolicy == .oklabRasterMeasurementV1 else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement requires policy ge3.oklab-raster-measurement.v1."
            )
        }
        guard decodedSource.interpretationPolicy == .physicalRasterV1 else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement requires raster policy ge3.physical-raster.v1."
            )
        }

        let raster = decodedSource.raster
        let pixels = raster.pixels
        let pixelCount = try GenerationEngine3OKLabRasterMeasurements.checkedPixelCount(
            width: raster.width,
            height: raster.height
        )
        _ = try GenerationEngine3OKLabRasterMeasurements.checkedStorageByteCount(
            pixelCount: pixelCount
        )
        guard pixels.count == raster.pixelCount,
              pixels.count == pixelCount
        else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement requires a complete row-major raster."
            )
        }

        var samples: [GenerationEngine3OKLab] = []
        samples.reserveCapacity(pixelCount)
        for pixel in pixels {
            do {
                samples.append(
                    try GenerationEngine3OKLabMath.convert(canonicalNonlinearSRGB: pixel)
                )
            } catch {
                throw oklabRasterMeasurementFailure(
                    "OKLab raster measurement conversion failed closed."
                )
            }
        }
        guard samples.count == pixelCount else {
            throw oklabRasterMeasurementFailure(
                "OKLab raster measurement did not convert every pixel."
            )
        }

        let lineage = GenerationEngine3OKLabRasterMeasurementLineage(
            sourceIdentity: decodedSource.sourceIdentity,
            rasterPolicy: decodedSource.interpretationPolicy,
            decoderImplementationIdentity: decodedSource.decoderImplementationIdentity,
            sourceColourInterpretation: decodedSource.sourceColourInterpretation,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: passIdentity,
            measurementPolicy: measurementPolicy,
            width: raster.width,
            height: raster.height,
            pixelCount: raster.pixelCount,
            encodedByteCount: decodedSource.encodedSourceSnapshot.encodedByteCount
        )
        let measurements = try GenerationEngine3OKLabRasterMeasurements(
            lineage: lineage,
            samples: samples
        )
        try measurements.validate(against: decodedSource)
        return measurements
    }
}

nonisolated private func oklabRasterMeasurementFailure(_ detail: String) -> GenerationEngine3ContractError {
    GenerationEngine3ContractError(
        domain: .visualAnalysis,
        kind: .contractUnmet,
        detail: detail
    )
}
