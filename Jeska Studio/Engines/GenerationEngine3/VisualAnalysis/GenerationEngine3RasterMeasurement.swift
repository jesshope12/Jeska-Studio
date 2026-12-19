//
//  GenerationEngine3RasterMeasurement.swift
//  Jeska Studio
//
//  Generation Engine 3 — pixel-reading Visual Analysis measurements.
//
//  Reads the canonical physical raster through decoded-source authority.
//  Does not assign paint numbers, construct physical regions, interpret
//  artistic meaning, or write colour-addressed evidence.
//

import Foundation

/// Immutable identity of the approved raster-measurement contract.
nonisolated struct GenerationEngine3RasterMeasurementPolicy: Sendable, Hashable, Codable {
    let identifier: String

    static let rasterMeasurementV1 = GenerationEngine3RasterMeasurementPolicy(
        identifier: "ge3.raster-measurement.v1"
    )
}

/// Stable identity of one intentional raster-measurement pass.
///
/// Callers supply a deterministic raw value. This type never invents UUIDs,
/// timestamps, or process-order identifiers.
nonisolated struct GenerationEngine3RasterMeasurementPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3RasterMeasurementPassIdentity,
        rhs: GenerationEngine3RasterMeasurementPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Lineage binding from one raster measurement to the decoded source it read.
///
/// Stores identity and dimension facts only. Does not copy raster storage.
nonisolated struct GenerationEngine3RasterMeasurementLineage: Sendable, Hashable {
    let sourceIdentity: GenerationEngine3SourceIdentity
    let rasterPolicy: GenerationEngine3RasterInterpretationPolicy
    let decoderImplementationIdentity: String
    let sourceColourInterpretation: GenerationEngine3SourceColourInterpretation
    let runIdentity: GenerationEngine3RunIdentity
    let configurationIdentity: GenerationEngine3ConfigurationIdentity
    let passIdentity: GenerationEngine3RasterMeasurementPassIdentity
    let measurementPolicy: GenerationEngine3RasterMeasurementPolicy
    let width: Int
    let height: Int
    let pixelCount: Int
    let encodedByteCount: Int
}

/// Frequency of one exact canonical physical colour.
///
/// The colour identity is the existing bit-exact physical colour identity.
/// This record does not assign a paint number.
nonisolated struct GenerationEngine3RasterColourFrequency: Sendable, Hashable {
    let colourIdentity: GenerationEngine3PhysicalColourIdentity
    let sampleCount: UInt64
}

/// Counts of valid four-connected neighbour pairs.
///
/// Each undirected pair is counted once: the right neighbour and the
/// neighbour below. Image edges are not wrapped. A pair differs when the
/// two pixels have different canonical colour identities. No perceptual
/// distance is used.
nonisolated struct GenerationEngine3RasterNeighbourVariation: Sendable, Hashable {
    let horizontalPairCount: UInt64
    let verticalPairCount: UInt64
    let differingHorizontalPairCount: UInt64
    let differingVerticalPairCount: UInt64
    let equalHorizontalPairCount: UInt64
    let equalVerticalPairCount: UInt64
}

/// One observational connected area of identical canonical colour.
///
/// Connectedness is orthogonal 4-neighbourhood. The seed is the lowest
/// row-major pixel index in the area. This is not a physical region, and
/// it carries no region label, geometry, or paint assignment.
nonisolated struct GenerationEngine3RasterObservationalArea: Sendable, Hashable {
    let seedPixelIndex: Int
    let colourIdentity: GenerationEngine3PhysicalColourIdentity
    let pixelCount: UInt64
}

/// Immutable raster measurements for one decoded source.
///
/// Owned by Visual Analysis. Construction validates counts, ordering, and
/// completeness. The value does not interpret the measurements.
nonisolated struct GenerationEngine3RasterMeasurements: Sendable, Hashable {
    let lineage: GenerationEngine3RasterMeasurementLineage
    let uniqueColourCount: Int
    let colourFrequencies: [GenerationEngine3RasterColourFrequency]
    let neighbourVariation: GenerationEngine3RasterNeighbourVariation
    let observationalAreas: [GenerationEngine3RasterObservationalArea]

    init(
        lineage: GenerationEngine3RasterMeasurementLineage,
        colourFrequencies: [GenerationEngine3RasterColourFrequency],
        neighbourVariation: GenerationEngine3RasterNeighbourVariation,
        observationalAreas: [GenerationEngine3RasterObservationalArea]
    ) throws {
        try Self.validate(
            lineage: lineage,
            colourFrequencies: colourFrequencies,
            neighbourVariation: neighbourVariation,
            observationalAreas: observationalAreas
        )
        self.lineage = lineage
        self.uniqueColourCount = colourFrequencies.count
        self.colourFrequencies = colourFrequencies
        self.neighbourVariation = neighbourVariation
        self.observationalAreas = observationalAreas
    }

    /// Rejects a measurement that does not describe `decodedSource`.
    func validate(against decodedSource: GenerationEngine3DecodedSourceAuthority) throws {
        try Self.validateLineage(lineage, against: decodedSource)
        try Self.validate(
            lineage: lineage,
            colourFrequencies: colourFrequencies,
            neighbourVariation: neighbourVariation,
            observationalAreas: observationalAreas
        )
    }

    static func validateLineage(
        _ lineage: GenerationEngine3RasterMeasurementLineage,
        against decodedSource: GenerationEngine3DecodedSourceAuthority
    ) throws {
        let raster = decodedSource.raster
        guard lineage.sourceIdentity == decodedSource.sourceIdentity,
              lineage.rasterPolicy == decodedSource.interpretationPolicy,
              lineage.decoderImplementationIdentity == decodedSource.decoderImplementationIdentity,
              lineage.sourceColourInterpretation == decodedSource.sourceColourInterpretation,
              lineage.encodedByteCount == decodedSource.encodedSourceSnapshot.encodedByteCount
        else {
            throw measurementFailure("Raster measurement lineage does not match the decoded source.")
        }
        guard lineage.width == raster.width,
              lineage.height == raster.height,
              lineage.pixelCount == raster.pixelCount
        else {
            throw measurementFailure("Raster measurement dimensions do not match the decoded source raster.")
        }
        guard lineage.measurementPolicy == .rasterMeasurementV1,
              lineage.rasterPolicy == .physicalRasterV1
        else {
            throw measurementFailure("Raster measurement requires the approved raster and measurement policies.")
        }
    }

    private static func validate(
        lineage: GenerationEngine3RasterMeasurementLineage,
        colourFrequencies: [GenerationEngine3RasterColourFrequency],
        neighbourVariation: GenerationEngine3RasterNeighbourVariation,
        observationalAreas: [GenerationEngine3RasterObservationalArea]
    ) throws {
        let expectedPixels = lineage.width.multipliedReportingOverflow(by: lineage.height)
        guard lineage.width > 0, lineage.height > 0,
              !expectedPixels.overflow,
              expectedPixels.partialValue == lineage.pixelCount
        else {
            throw measurementFailure("Raster measurement dimensions and pixel count are inconsistent.")
        }

        guard !colourFrequencies.isEmpty else {
            throw measurementFailure("Raster measurement requires at least one exact-colour frequency.")
        }
        var frequencyTotal: UInt64 = 0
        var previousIdentity: GenerationEngine3PhysicalColourIdentity?
        for frequency in colourFrequencies {
            guard frequency.sampleCount > 0 else {
                throw measurementFailure("Raster measurement colour frequency must be positive.")
            }
            if let previousIdentity, !(previousIdentity < frequency.colourIdentity) {
                throw measurementFailure("Raster measurement colour frequencies are not in colour-identity order.")
            }
            previousIdentity = frequency.colourIdentity
            let summed = frequencyTotal.addingReportingOverflow(frequency.sampleCount)
            guard !summed.overflow else {
                throw measurementFailure("Raster measurement colour frequency total overflowed.")
            }
            frequencyTotal = summed.partialValue
        }
        guard frequencyTotal == UInt64(lineage.pixelCount) else {
            throw measurementFailure("Raster measurement colour frequencies do not cover every pixel.")
        }

        let expectedHorizontal = try pairCount(lineage.height, lineage.width - 1)
        let expectedVertical = try pairCount(lineage.width, lineage.height - 1)
        guard neighbourVariation.horizontalPairCount == expectedHorizontal,
              neighbourVariation.verticalPairCount == expectedVertical
        else {
            throw measurementFailure("Raster measurement neighbour-pair counts do not match the raster dimensions.")
        }
        try validatePairSplit(
            total: neighbourVariation.horizontalPairCount,
            differing: neighbourVariation.differingHorizontalPairCount,
            equal: neighbourVariation.equalHorizontalPairCount
        )
        try validatePairSplit(
            total: neighbourVariation.verticalPairCount,
            differing: neighbourVariation.differingVerticalPairCount,
            equal: neighbourVariation.equalVerticalPairCount
        )

        guard !observationalAreas.isEmpty else {
            throw measurementFailure("Raster measurement requires at least one observational area.")
        }
        var areaTotal: UInt64 = 0
        var previousSeed = -1
        for area in observationalAreas {
            guard area.pixelCount > 0,
                  area.seedPixelIndex >= 0,
                  area.seedPixelIndex < lineage.pixelCount,
                  area.seedPixelIndex > previousSeed
            else {
                throw measurementFailure("Raster measurement observational areas are incomplete or out of seed order.")
            }
            previousSeed = area.seedPixelIndex
            let summed = areaTotal.addingReportingOverflow(area.pixelCount)
            guard !summed.overflow else {
                throw measurementFailure("Raster measurement observational area total overflowed.")
            }
            areaTotal = summed.partialValue
        }
        guard areaTotal == UInt64(lineage.pixelCount) else {
            throw measurementFailure("Raster measurement observational areas do not cover every pixel.")
        }
    }

    private static func pairCount(_ first: Int, _ second: Int) throws -> UInt64 {
        guard first >= 0, second >= 0 else { return 0 }
        let product = first.multipliedReportingOverflow(by: second)
        guard !product.overflow, let count = UInt64(exactly: product.partialValue) else {
            throw measurementFailure("Raster measurement neighbour-pair count overflowed.")
        }
        return count
    }

    private static func validatePairSplit(total: UInt64, differing: UInt64, equal: UInt64) throws {
        let summed = differing.addingReportingOverflow(equal)
        guard !summed.overflow, summed.partialValue == total else {
            throw measurementFailure("Raster measurement neighbour differences do not account for every pair.")
        }
    }
}

/// Visual Analysis pass that measures one canonical physical raster.
///
/// The pass reads `raster.pixels` in row-major order. It does not call
/// `pixel(x:y:)` inside the measurement loops.
nonisolated enum GenerationEngine3RasterMeasurementPass {
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    static func measure(
        decodedSource: GenerationEngine3DecodedSourceAuthority,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        passIdentity: GenerationEngine3RasterMeasurementPassIdentity,
        measurementPolicy: GenerationEngine3RasterMeasurementPolicy = .rasterMeasurementV1
    ) throws -> GenerationEngine3RasterMeasurements {
        guard measurementPolicy == .rasterMeasurementV1 else {
            throw measurementFailure("Raster measurement requires policy ge3.raster-measurement.v1.")
        }
        guard decodedSource.interpretationPolicy == .physicalRasterV1 else {
            throw measurementFailure("Raster measurement requires raster policy ge3.physical-raster.v1.")
        }

        let raster = decodedSource.raster
        let pixels = raster.pixels
        let expectedCount = raster.width.multipliedReportingOverflow(by: raster.height)
        guard pixels.count == raster.pixelCount,
              !expectedCount.overflow,
              expectedCount.partialValue == raster.pixelCount
        else {
            throw measurementFailure("Raster measurement requires a complete row-major raster.")
        }

        var identities: [GenerationEngine3PhysicalColourIdentity] = []
        identities.reserveCapacity(pixels.count)
        var frequencyByIdentity: [GenerationEngine3PhysicalColourIdentity: UInt64] = [:]

        for pixel in pixels {
            let identity = try colourIdentity(for: pixel)
            identities.append(identity)
            let current = frequencyByIdentity[identity] ?? 0
            let summed = current.addingReportingOverflow(1)
            guard !summed.overflow else {
                throw measurementFailure("Raster measurement colour frequency overflowed.")
            }
            frequencyByIdentity[identity] = summed.partialValue
        }

        let frequencies = frequencyByIdentity.keys.sorted().map { identity in
            GenerationEngine3RasterColourFrequency(
                colourIdentity: identity,
                sampleCount: frequencyByIdentity[identity] ?? 0
            )
        }

        let neighbourVariation = try measureNeighbourVariation(
            identities: identities,
            width: raster.width,
            height: raster.height
        )
        let areas = try measureObservationalAreas(
            identities: identities,
            width: raster.width,
            height: raster.height
        )

        let lineage = GenerationEngine3RasterMeasurementLineage(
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
        let measurements = try GenerationEngine3RasterMeasurements(
            lineage: lineage,
            colourFrequencies: frequencies,
            neighbourVariation: neighbourVariation,
            observationalAreas: areas
        )
        try measurements.validate(against: decodedSource)
        return measurements
    }

    private static func colourIdentity(
        for pixel: GenerationEngine3PhysicalRGB
    ) throws -> GenerationEngine3PhysicalColourIdentity {
        try GenerationEngine3PhysicalPaletteColourKey.make(pixel)
            .identity(policy: .physicalPaletteV1)
    }

    private static func measureNeighbourVariation(
        identities: [GenerationEngine3PhysicalColourIdentity],
        width: Int,
        height: Int
    ) throws -> GenerationEngine3RasterNeighbourVariation {
        var horizontal: UInt64 = 0
        var vertical: UInt64 = 0
        var differingHorizontal: UInt64 = 0
        var differingVertical: UInt64 = 0
        var equalHorizontal: UInt64 = 0
        var equalVertical: UInt64 = 0

        for y in 0..<height {
            for x in 0..<width {
                let index = (y * width) + x
                if x + 1 < width {
                    horizontal = try increment(horizontal)
                    if identities[index] == identities[index + 1] {
                        equalHorizontal = try increment(equalHorizontal)
                    } else {
                        differingHorizontal = try increment(differingHorizontal)
                    }
                }
                if y + 1 < height {
                    vertical = try increment(vertical)
                    if identities[index] == identities[index + width] {
                        equalVertical = try increment(equalVertical)
                    } else {
                        differingVertical = try increment(differingVertical)
                    }
                }
            }
        }

        return GenerationEngine3RasterNeighbourVariation(
            horizontalPairCount: horizontal,
            verticalPairCount: vertical,
            differingHorizontalPairCount: differingHorizontal,
            differingVerticalPairCount: differingVertical,
            equalHorizontalPairCount: equalHorizontal,
            equalVerticalPairCount: equalVertical
        )
    }

    private static func measureObservationalAreas(
        identities: [GenerationEngine3PhysicalColourIdentity],
        width: Int,
        height: Int
    ) throws -> [GenerationEngine3RasterObservationalArea] {
        var visited = [Bool](repeating: false, count: identities.count)
        var areas: [GenerationEngine3RasterObservationalArea] = []
        var stack: [Int] = []

        for seed in identities.indices where !visited[seed] {
            let colour = identities[seed]
            var pixelCount: UInt64 = 0
            stack.removeAll(keepingCapacity: true)
            stack.append(seed)
            visited[seed] = true

            while let index = stack.popLast() {
                pixelCount = try increment(pixelCount)
                let x = index % width
                let y = index / width
                visitNeighbour(
                    x: x - 1, y: y, width: width, height: height,
                    colour: colour, identities: identities, visited: &visited, stack: &stack
                )
                visitNeighbour(
                    x: x + 1, y: y, width: width, height: height,
                    colour: colour, identities: identities, visited: &visited, stack: &stack
                )
                visitNeighbour(
                    x: x, y: y - 1, width: width, height: height,
                    colour: colour, identities: identities, visited: &visited, stack: &stack
                )
                visitNeighbour(
                    x: x, y: y + 1, width: width, height: height,
                    colour: colour, identities: identities, visited: &visited, stack: &stack
                )
            }

            areas.append(
                GenerationEngine3RasterObservationalArea(
                    seedPixelIndex: seed,
                    colourIdentity: colour,
                    pixelCount: pixelCount
                )
            )
        }
        return areas
    }

    private static func visitNeighbour(
        x: Int,
        y: Int,
        width: Int,
        height: Int,
        colour: GenerationEngine3PhysicalColourIdentity,
        identities: [GenerationEngine3PhysicalColourIdentity],
        visited: inout [Bool],
        stack: inout [Int]
    ) {
        guard x >= 0, y >= 0, x < width, y < height else { return }
        let index = (y * width) + x
        guard !visited[index], identities[index] == colour else { return }
        visited[index] = true
        stack.append(index)
    }

    private static func increment(_ value: UInt64) throws -> UInt64 {
        let summed = value.addingReportingOverflow(1)
        guard !summed.overflow else {
            throw measurementFailure("Raster measurement count overflowed.")
        }
        return summed.partialValue
    }
}

nonisolated private func measurementFailure(_ detail: String) -> GenerationEngine3ContractError {
    GenerationEngine3ContractError(
        domain: .visualAnalysis,
        kind: .contractUnmet,
        detail: detail
    )
}
