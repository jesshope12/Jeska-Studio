//
//  GenerationEngine3OKLabPerceptualMeasurement.swift
//  Jeska Studio
//
//  Generation Engine 3 — unified perceptual measurement authority.
//
//  Composes the accepted immutable OKLab raster field and the accepted
//  ΔE_OK / absolute ΔL summaries for one canonical decoded source. Does not
//  copy per-pixel OKLab samples, store pair measurements, or integrate with
//  Studio production generation.
//

import Foundation

/// Immutable identity of the approved unified perceptual-measurement contract.
nonisolated struct GenerationEngine3OKLabPerceptualMeasurementPolicy: Sendable, Hashable, Codable {
    let identifier: String

    static let oklabPerceptualMeasurementV1 = GenerationEngine3OKLabPerceptualMeasurementPolicy(
        identifier: "ge3.oklab-perceptual-measurement.v1"
    )
}

/// Shared source, run and measurement lineage for one unified perceptual result.
///
/// Stores identity and dimension facts only. Does not copy raster storage.
nonisolated struct GenerationEngine3OKLabPerceptualMeasurementLineage: Sendable, Hashable {
    let sourceIdentity: GenerationEngine3SourceIdentity
    let rasterPolicy: GenerationEngine3RasterInterpretationPolicy
    let decoderImplementationIdentity: String
    let sourceColourInterpretation: GenerationEngine3SourceColourInterpretation
    let runIdentity: GenerationEngine3RunIdentity
    let configurationIdentity: GenerationEngine3ConfigurationIdentity
    let oklabPassIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity
    let oklabMeasurementPolicy: GenerationEngine3OKLabRasterMeasurementPolicy
    let differencePassIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity
    let differenceMeasurementPolicy: GenerationEngine3OKLabDifferenceMeasurementPolicy
    let measurementPolicy: GenerationEngine3OKLabPerceptualMeasurementPolicy
    let width: Int
    let height: Int
    let pixelCount: Int
    let encodedByteCount: Int
}

/// Immutable unified perceptual measurements for one canonical decoded source.
///
/// Owns the accepted OKLab raster field and the accepted difference summaries.
/// The OKLab field remains the sole per-pixel perceptual representation.
/// Difference validation continues to use complete lineage and recomputed
/// summaries. It does not retain an exact content identity for the field.
nonisolated struct GenerationEngine3OKLabPerceptualMeasurements: Sendable, Hashable {
    let lineage: GenerationEngine3OKLabPerceptualMeasurementLineage
    let oklabField: GenerationEngine3OKLabRasterMeasurements
    let differenceMeasurements: GenerationEngine3OKLabDifferenceMeasurements

    init(
        measurementPolicy: GenerationEngine3OKLabPerceptualMeasurementPolicy,
        oklabField: GenerationEngine3OKLabRasterMeasurements,
        differenceMeasurements: GenerationEngine3OKLabDifferenceMeasurements
    ) throws {
        try Self.validate(
            measurementPolicy: measurementPolicy,
            oklabField: oklabField,
            differenceMeasurements: differenceMeasurements
        )
        self.lineage = try Self.makeLineage(
            measurementPolicy: measurementPolicy,
            oklabField: oklabField,
            differenceMeasurements: differenceMeasurements
        )
        self.measurementPolicy = measurementPolicy
        self.oklabField = oklabField
        self.differenceMeasurements = differenceMeasurements
    }

    let measurementPolicy: GenerationEngine3OKLabPerceptualMeasurementPolicy

    var width: Int { lineage.width }

    var height: Int { lineage.height }

    var pixelCount: Int { lineage.pixelCount }

    var deltaEOK: GenerationEngine3OKLabDifferenceSummary {
        differenceMeasurements.deltaEOK
    }

    var absoluteDeltaL: GenerationEngine3OKLabDifferenceSummary {
        differenceMeasurements.absoluteDeltaL
    }

    /// Rejects a result that does not describe `decodedSource`.
    ///
    /// Validation uses the existing OKLab-field and difference-measurement
    /// contracts. Difference validation recomputes summaries from the owned
    /// field and does not retain an exact content identity for that field.
    func validate(against decodedSource: GenerationEngine3DecodedSourceAuthority) throws {
        try oklabField.validate(against: decodedSource)
        try differenceMeasurements.validate(against: oklabField)
        try Self.validate(
            measurementPolicy: measurementPolicy,
            oklabField: oklabField,
            differenceMeasurements: differenceMeasurements
        )
        try Self.validateLineage(lineage, against: decodedSource)
        try Self.validateLineage(lineage, against: oklabField, differenceMeasurements: differenceMeasurements)
    }

    static func validateLineage(
        _ lineage: GenerationEngine3OKLabPerceptualMeasurementLineage,
        against decodedSource: GenerationEngine3DecodedSourceAuthority
    ) throws {
        let raster = decodedSource.raster
        guard lineage.sourceIdentity == decodedSource.sourceIdentity,
              lineage.rasterPolicy == decodedSource.interpretationPolicy,
              lineage.decoderImplementationIdentity == decodedSource.decoderImplementationIdentity,
              lineage.sourceColourInterpretation == decodedSource.sourceColourInterpretation,
              lineage.encodedByteCount == decodedSource.encodedSourceSnapshot.encodedByteCount
        else {
            throw perceptualFailure(
                "OKLab perceptual measurement lineage does not match the decoded source."
            )
        }
        guard lineage.width == raster.width,
              lineage.height == raster.height,
              lineage.pixelCount == raster.pixelCount
        else {
            throw perceptualFailure(
                "OKLab perceptual measurement dimensions do not match the decoded source raster."
            )
        }
        guard lineage.measurementPolicy == .oklabPerceptualMeasurementV1,
              lineage.oklabMeasurementPolicy == .oklabRasterMeasurementV1,
              lineage.differenceMeasurementPolicy == .oklabDifferenceMeasurementV1,
              lineage.rasterPolicy == .physicalRasterV1,
              !lineage.differencePassIdentity.isEmpty
        else {
            throw perceptualFailure(
                "OKLab perceptual measurement requires the approved policies and pass identities."
            )
        }
    }

    static func validateLineage(
        _ lineage: GenerationEngine3OKLabPerceptualMeasurementLineage,
        against oklabField: GenerationEngine3OKLabRasterMeasurements,
        differenceMeasurements: GenerationEngine3OKLabDifferenceMeasurements
    ) throws {
        let field = oklabField.lineage
        let difference = differenceMeasurements.lineage
        guard lineage.sourceIdentity == field.sourceIdentity,
              lineage.sourceIdentity == difference.sourceIdentity,
              lineage.rasterPolicy == field.rasterPolicy,
              lineage.rasterPolicy == difference.rasterPolicy,
              lineage.decoderImplementationIdentity == field.decoderImplementationIdentity,
              lineage.decoderImplementationIdentity == difference.decoderImplementationIdentity,
              lineage.sourceColourInterpretation == field.sourceColourInterpretation,
              lineage.sourceColourInterpretation == difference.sourceColourInterpretation,
              lineage.runIdentity == field.runIdentity,
              lineage.runIdentity == difference.runIdentity,
              lineage.configurationIdentity == field.configurationIdentity,
              lineage.configurationIdentity == difference.configurationIdentity,
              lineage.oklabPassIdentity == field.passIdentity,
              lineage.oklabPassIdentity == difference.oklabPassIdentity,
              lineage.oklabMeasurementPolicy == field.measurementPolicy,
              lineage.oklabMeasurementPolicy == difference.oklabMeasurementPolicy,
              lineage.differencePassIdentity == difference.passIdentity,
              lineage.differenceMeasurementPolicy == difference.measurementPolicy,
              lineage.encodedByteCount == field.encodedByteCount,
              lineage.encodedByteCount == difference.encodedByteCount
        else {
            throw perceptualFailure(
                "OKLab perceptual measurement lineage does not match the owned measurement components."
            )
        }
        guard lineage.width == field.width,
              lineage.width == difference.width,
              lineage.width == oklabField.width,
              lineage.height == field.height,
              lineage.height == difference.height,
              lineage.height == oklabField.height,
              lineage.pixelCount == field.pixelCount,
              lineage.pixelCount == difference.pixelCount,
              lineage.pixelCount == oklabField.pixelCount
        else {
            throw perceptualFailure(
                "OKLab perceptual measurement dimensions do not match the owned measurement components."
            )
        }
    }

    private static func validate(
        measurementPolicy: GenerationEngine3OKLabPerceptualMeasurementPolicy,
        oklabField: GenerationEngine3OKLabRasterMeasurements,
        differenceMeasurements: GenerationEngine3OKLabDifferenceMeasurements
    ) throws {
        guard measurementPolicy == .oklabPerceptualMeasurementV1 else {
            throw perceptualFailure(
                "OKLab perceptual measurement requires policy ge3.oklab-perceptual-measurement.v1."
            )
        }
        try validateSharedComponents(
            oklabField: oklabField,
            differenceMeasurements: differenceMeasurements
        )
        try differenceMeasurements.validate(against: oklabField)
    }

    private static func validateSharedComponents(
        oklabField: GenerationEngine3OKLabRasterMeasurements,
        differenceMeasurements: GenerationEngine3OKLabDifferenceMeasurements
    ) throws {
        let field = oklabField.lineage
        let difference = differenceMeasurements.lineage
        guard field.sourceIdentity == difference.sourceIdentity,
              field.rasterPolicy == difference.rasterPolicy,
              field.decoderImplementationIdentity == difference.decoderImplementationIdentity,
              field.sourceColourInterpretation == difference.sourceColourInterpretation,
              field.runIdentity == difference.runIdentity,
              field.configurationIdentity == difference.configurationIdentity,
              field.passIdentity == difference.oklabPassIdentity,
              field.measurementPolicy == difference.oklabMeasurementPolicy,
              field.encodedByteCount == difference.encodedByteCount
        else {
            throw perceptualFailure(
                "OKLab perceptual measurement components do not share source, run or configuration identity."
            )
        }
        guard field.width == difference.width,
              field.height == difference.height,
              field.pixelCount == difference.pixelCount,
              field.pixelCount == oklabField.pixelCount,
              oklabField.width == field.width,
              oklabField.height == field.height
        else {
            throw perceptualFailure(
                "OKLab perceptual measurement components do not share raster dimensions or pixel count."
            )
        }
        guard field.measurementPolicy == .oklabRasterMeasurementV1,
              difference.oklabMeasurementPolicy == .oklabRasterMeasurementV1,
              difference.measurementPolicy == .oklabDifferenceMeasurementV1,
              field.rasterPolicy == .physicalRasterV1,
              difference.rasterPolicy == .physicalRasterV1,
              !difference.passIdentity.isEmpty
        else {
            throw perceptualFailure(
                "OKLab perceptual measurement requires the approved component policies and pass identities."
            )
        }
        let expectedPixels = try GenerationEngine3OKLabRasterMeasurements.checkedPixelCount(
            width: field.width,
            height: field.height
        )
        guard expectedPixels == field.pixelCount else {
            throw perceptualFailure(
                "OKLab perceptual measurement dimensions and pixel count are inconsistent."
            )
        }
    }

    private static func makeLineage(
        measurementPolicy: GenerationEngine3OKLabPerceptualMeasurementPolicy,
        oklabField: GenerationEngine3OKLabRasterMeasurements,
        differenceMeasurements: GenerationEngine3OKLabDifferenceMeasurements
    ) throws -> GenerationEngine3OKLabPerceptualMeasurementLineage {
        try validateSharedComponents(
            oklabField: oklabField,
            differenceMeasurements: differenceMeasurements
        )
        let field = oklabField.lineage
        return GenerationEngine3OKLabPerceptualMeasurementLineage(
            sourceIdentity: field.sourceIdentity,
            rasterPolicy: field.rasterPolicy,
            decoderImplementationIdentity: field.decoderImplementationIdentity,
            sourceColourInterpretation: field.sourceColourInterpretation,
            runIdentity: field.runIdentity,
            configurationIdentity: field.configurationIdentity,
            oklabPassIdentity: field.passIdentity,
            oklabMeasurementPolicy: field.measurementPolicy,
            differencePassIdentity: differenceMeasurements.lineage.passIdentity,
            differenceMeasurementPolicy: differenceMeasurements.lineage.measurementPolicy,
            measurementPolicy: measurementPolicy,
            width: field.width,
            height: field.height,
            pixelCount: field.pixelCount,
            encodedByteCount: field.encodedByteCount
        )
    }
}

/// Visual Analysis pass that publishes one unified perceptual measurement result.
///
/// Construction is sequential and fail-closed: OKLab field, field validation,
/// difference summaries, difference validation, then shared-lineage checks.
/// A partial unified result is never returned.
nonisolated enum GenerationEngine3OKLabPerceptualMeasurementPass {
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    static func measure(
        decodedSource: GenerationEngine3DecodedSourceAuthority,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        oklabPassIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity,
        differencePassIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity,
        oklabMeasurementPolicy: GenerationEngine3OKLabRasterMeasurementPolicy = .oklabRasterMeasurementV1,
        differenceMeasurementPolicy: GenerationEngine3OKLabDifferenceMeasurementPolicy = .oklabDifferenceMeasurementV1,
        measurementPolicy: GenerationEngine3OKLabPerceptualMeasurementPolicy = .oklabPerceptualMeasurementV1
    ) throws -> GenerationEngine3OKLabPerceptualMeasurements {
        guard measurementPolicy == .oklabPerceptualMeasurementV1 else {
            throw perceptualFailure(
                "OKLab perceptual measurement requires policy ge3.oklab-perceptual-measurement.v1."
            )
        }

        let oklabField = try GenerationEngine3OKLabRasterMeasurementPass.measure(
            decodedSource: decodedSource,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: oklabPassIdentity,
            measurementPolicy: oklabMeasurementPolicy
        )
        try oklabField.validate(against: decodedSource)

        let differenceMeasurements = try GenerationEngine3OKLabDifferenceMeasurementPass.measure(
            oklabField: oklabField,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: differencePassIdentity,
            measurementPolicy: differenceMeasurementPolicy
        )
        try differenceMeasurements.validate(against: oklabField)

        let measurements = try GenerationEngine3OKLabPerceptualMeasurements(
            measurementPolicy: measurementPolicy,
            oklabField: oklabField,
            differenceMeasurements: differenceMeasurements
        )
        try measurements.validate(against: decodedSource)
        return measurements
    }
}

nonisolated private func perceptualFailure(_ detail: String) -> GenerationEngine3ContractError {
    GenerationEngine3ContractError(
        domain: .visualAnalysis,
        kind: .contractUnmet,
        detail: detail
    )
}
