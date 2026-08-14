//
//  GenerationEngine3PhysicalPaletteMaterializer.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Physical Palette Materialization.
//
//  Owns the physical palette. Consumes the E3.64 canonical physical raster
//  without mutating it. Does not write Palette Design, construct regions,
//  or promote Engine 1 / legacy palette output.
//

import Foundation

/// Fail-closed request for one Physical Palette Materialization pass.
nonisolated struct GenerationEngine3PhysicalPaletteRequest: Sendable {
    let decodedSource: GenerationEngine3DecodedSourceAuthority?
    let runIdentity: GenerationEngine3RunIdentity?
    let configurationIdentity: GenerationEngine3ConfigurationIdentity?
    let passIdentity: GenerationEngine3PhysicalPalettePassIdentity?
    let palettePolicy: GenerationEngine3PhysicalPalettePolicy?

    init(
        decodedSource: GenerationEngine3DecodedSourceAuthority?,
        runIdentity: GenerationEngine3RunIdentity?,
        configurationIdentity: GenerationEngine3ConfigurationIdentity?,
        passIdentity: GenerationEngine3PhysicalPalettePassIdentity?,
        palettePolicy: GenerationEngine3PhysicalPalettePolicy? = .physicalPaletteV1
    ) {
        self.decodedSource = decodedSource
        self.runIdentity = runIdentity
        self.configurationIdentity = configurationIdentity
        self.passIdentity = passIdentity
        self.palettePolicy = palettePolicy
    }
}

/// Physical Palette Materialization entrypoint.
///
/// Algorithm (`ge3.physical-palette.v1`):
/// 1. Scan the canonical raster top-to-bottom, left-to-right, index `y * width + x`.
/// 2. Treat each pixel as one canonical nonlinear-sRGB Float32 RGB triple.
/// 3. Deduplicate by bit-exact equality after signed-zero canonicalisation.
/// 4. Order by sample-count descending, then red/green/blue bit patterns ascending.
/// 5. Assign consecutive paint numbers starting at `firstPaintNumber` (1).
///
/// This is unique physical-colour enumeration. It is not K-means, not a random
/// seed, and not semantic colour-economy reduction. Artwork Planning palette
/// strategy remains unimplemented semantic posture and is not applied here.
nonisolated enum GenerationEngine3PhysicalPaletteMaterializer {
    static func materialize(
        from decodedSource: GenerationEngine3DecodedSourceAuthority,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        passIdentity: GenerationEngine3PhysicalPalettePassIdentity,
        palettePolicy: GenerationEngine3PhysicalPalettePolicy = .physicalPaletteV1
    ) throws -> GenerationEngine3PhysicalPalette {
        try materialize(
            request: GenerationEngine3PhysicalPaletteRequest(
                decodedSource: decodedSource,
                runIdentity: runIdentity,
                configurationIdentity: configurationIdentity,
                passIdentity: passIdentity,
                palettePolicy: palettePolicy
            )
        )
    }

    static func materialize(
        request: GenerationEngine3PhysicalPaletteRequest
    ) throws -> GenerationEngine3PhysicalPalette {
        guard let policy = request.palettePolicy else {
            throw GenerationEngine3ContractError.physicalPaletteFailure(
                .missingPolicyIdentity,
                detail: "Physical palette materialization requires an explicit palette policy identity."
            )
        }
        guard policy == .physicalPaletteV1 else {
            throw GenerationEngine3ContractError.physicalPaletteFailure(
                .unsatisfiableConstraints,
                detail: "Physical palette materialization requires ge3.physical-palette.v1."
            )
        }

        guard let decodedSource = request.decodedSource else {
            throw GenerationEngine3ContractError.physicalPaletteFailure(
                .missingPhysicalRaster,
                detail: "Physical palette materialization requires decoded physical raster authority."
            )
        }

        guard let runIdentity = request.runIdentity,
              let passIdentity = request.passIdentity
        else {
            throw GenerationEngine3ContractError.physicalPaletteFailure(
                .missingLineage,
                detail: "Physical palette materialization requires run and pass lineage."
            )
        }

        guard let configurationIdentity = request.configurationIdentity else {
            throw GenerationEngine3ContractError.physicalPaletteFailure(
                .missingConfiguration,
                detail: "Physical palette materialization requires configuration identity."
            )
        }

        guard decodedSource.interpretationPolicy == .physicalRasterV1 else {
            throw GenerationEngine3ContractError.physicalPaletteFailure(
                .unsatisfiableConstraints,
                detail: "Physical palette materialization requires ge3.physical-raster.v1 decoded authority."
            )
        }

        let raster = decodedSource.raster
        let uniqueColours = try collectUniqueColours(from: raster)
        guard !uniqueColours.isEmpty else {
            throw GenerationEngine3ContractError.physicalPaletteFailure(
                .unsatisfiableConstraints,
                detail: "Physical palette materialization produced no colours from a declared physical raster."
            )
        }

        let ordered = uniqueColours.sorted(by: Self.isOrderedBefore)
        let colours = try assignPaintNumbers(to: ordered, policy: policy)
        try validateNumbering(colours)

        return GenerationEngine3PhysicalPalette(
            policy: policy,
            passIdentity: passIdentity,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            rasterBinding: GenerationEngine3PhysicalPaletteRasterBinding(
                sourceIdentity: decodedSource.sourceIdentity,
                interpretationPolicy: decodedSource.interpretationPolicy,
                decoderImplementationIdentity: decodedSource.decoderImplementationIdentity,
                sourceColourInterpretation: decodedSource.sourceColourInterpretation,
                width: raster.width,
                height: raster.height,
                pixelCount: raster.pixelCount,
                encodedByteCount: decodedSource.encodedSourceSnapshot.encodedByteCount
            ),
            colours: colours
        )
    }

    // MARK: - Scan

    private struct AccumulatedColour {
        let key: GenerationEngine3PhysicalPaletteColourKey
        let rgb: GenerationEngine3PhysicalRGB
        var sampleCount: UInt64
    }

    /// Scans `y` from 0..<height, `x` from 0..<width, using raster `pixel(x:y:)`.
    ///
    /// Lookup uses an explicit key map. Palette order is never taken from
    /// dictionary iteration.
    private static func collectUniqueColours(
        from raster: GenerationEngine3PhysicalRaster
    ) throws -> [AccumulatedColour] {
        var unique: [AccumulatedColour] = []
        var indexByKey: [GenerationEngine3PhysicalPaletteColourKey: Int] = [:]

        for y in 0..<raster.height {
            for x in 0..<raster.width {
                let pixel = try raster.pixel(x: x, y: y)
                let key = try GenerationEngine3PhysicalPaletteColourKey.make(pixel)
                if let existingIndex = indexByKey[key] {
                    let nextCount = unique[existingIndex].sampleCount.addingReportingOverflow(1)
                    guard !nextCount.overflow else {
                        throw GenerationEngine3ContractError.physicalPaletteFailure(
                            .unsatisfiableConstraints,
                            detail: "Physical palette sample count overflowed during raster scan."
                        )
                    }
                    unique[existingIndex].sampleCount = nextCount.partialValue
                } else {
                    indexByKey[key] = unique.count
                    unique.append(
                        AccumulatedColour(key: key, rgb: pixel, sampleCount: 1)
                    )
                }
            }
        }

        return unique
    }

    /// Frequency descending, then red/green/blue bit patterns ascending.
    private static func isOrderedBefore(
        _ lhs: AccumulatedColour,
        _ rhs: AccumulatedColour
    ) -> Bool {
        if lhs.sampleCount != rhs.sampleCount {
            return lhs.sampleCount > rhs.sampleCount
        }
        return lhs.key < rhs.key
    }

    private static func assignPaintNumbers(
        to ordered: [AccumulatedColour],
        policy: GenerationEngine3PhysicalPalettePolicy
    ) throws -> [GenerationEngine3PhysicalPaletteColour] {
        var colours: [GenerationEngine3PhysicalPaletteColour] = []
        colours.reserveCapacity(ordered.count)

        for (offset, entry) in ordered.enumerated() {
            let (paintNumber, overflow) = GenerationEngine3PhysicalPalettePolicy
                .firstPaintNumber
                .addingReportingOverflow(offset)
            guard !overflow, paintNumber >= GenerationEngine3PhysicalPalettePolicy.firstPaintNumber else {
                throw GenerationEngine3ContractError.physicalPaletteFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical palette paint numbering overflowed."
                )
            }
            colours.append(
                GenerationEngine3PhysicalPaletteColour(
                    identity: entry.key.identity(policy: policy),
                    paintNumber: paintNumber,
                    rgb: entry.rgb,
                    sampleCount: entry.sampleCount
                )
            )
        }

        return colours
    }

    private static func validateNumbering(
        _ colours: [GenerationEngine3PhysicalPaletteColour]
    ) throws {
        var seenIdentities: Set<GenerationEngine3PhysicalColourIdentity> = []
        seenIdentities.reserveCapacity(colours.count)

        for (offset, colour) in colours.enumerated() {
            let expected = GenerationEngine3PhysicalPalettePolicy.firstPaintNumber + offset
            guard colour.paintNumber == expected else {
                throw GenerationEngine3ContractError.physicalPaletteFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical palette paint numbers must be consecutive starting at 1."
                )
            }
            guard seenIdentities.insert(colour.identity).inserted else {
                throw GenerationEngine3ContractError.physicalPaletteFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical palette identities must be unique."
                )
            }
        }
    }
}
