//
//  RegionImportanceAnalyser.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Analyses every segmented region into a `RegionImportance` measurement.
///
/// Never mutates the region graph, label map, or palette.
nonisolated enum RegionImportanceAnalyser {
    /// Maximum RGB Euclidean distance used to normalise contrast (`√(255²·3)`).
    private static let maxRGBDistance = (3.0 * 255.0 * 255.0).squareRoot()

    /// Soft size scale for smooth saturation (`area / (area + k)`).
    private static let sizeSoftnessPixels = 120.0

    /// Thinness reference for shape-stability normalisation.
    private static let thinnessReference = 80.0

    /// Elongation span mapped into `0...1` beyond a square (`aspect − 1`).
    private static let elongationSpan = 6.0

    /// Produces one importance record per input region, sorted by ascending region ID.
    static func analyze(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion],
        palette: [PaletteColour],
        adjacencyGraph: RegionAdjacencyGraph,
        weights: VisualImportanceWeights = .default
    ) throws -> (importances: [RegionImportance], shapes: [UInt32: ShapeQuality]) {
        let enriched = try RegionMetricsEnricher.enrich(labelMap: labelMap, regions: regions)
        let shapeByID = Dictionary(uniqueKeysWithValues: enriched.map { enrichedRegion in
            (
                enrichedRegion.id,
                ShapeQuality.from(
                    metrics: enrichedRegion.shapeMetrics,
                    pixelCount: enrichedRegion.region.pixelCount
                )
            )
        })

        let paletteByIndex = Dictionary(uniqueKeysWithValues: palette.map { ($0.index, $0) })
        let paletteByRegionID = Dictionary(uniqueKeysWithValues: regions.map { ($0.id, $0.paletteIndex) })
        let adjacencyByRegion = adjacencyLists(
            from: adjacencyGraph,
            paletteByRegionID: paletteByRegionID
        )

        let sortedRegions = regions.sorted { $0.id < $1.id }
        var importances: [RegionImportance] = []
        importances.reserveCapacity(sortedRegions.count)

        for region in sortedRegions {
            let shape = shapeByID[region.id] ?? ShapeQuality(
                area: region.pixelCount,
                perimeter: 0,
                compactness: 0,
                perimeterAreaRatio: 0,
                elongation: 1,
                thinness: 0
            )

            let neighbors = adjacencyByRegion[region.id] ?? []
            let contrastSignals = neighborContrastSignals(
                region: region,
                neighbors: neighbors,
                paletteByIndex: paletteByIndex
            )

            let colourContrast = contrastSignals.peakContrast
            let edge = edgeStrengthScore(
                neighbors: neighbors,
                contrasts: contrastSignals.perNeighborContrast,
                perimeter: shape.perimeter
            )
            let sizeScore = regionSizeScore(pixelCount: region.pixelCount)
            let stability = shapeStabilityScore(shape: shape)
            let consistency = neighbourConsistencyScore(
                region: region,
                neighbors: neighbors,
                contrasts: contrastSignals.perNeighborContrast,
                peakContrast: colourContrast,
                neighborSeparation: contrastSignals.neighborSeparation
            )
            let isolation = isolationScore(neighborCount: region.neighborRegionIDs.count)
            let noise = NoiseAnalyser.analyze(
                region: region,
                shape: shape,
                colourContrast: colourContrast,
                isolationScore: isolation
            )
            let visual = compositeVisualImportance(
                edgeStrength: edge,
                colourContrast: colourContrast,
                regionSize: sizeScore,
                shapeStability: stability,
                neighbourConsistency: consistency,
                weights: weights
            )

            importances.append(
                RegionImportance(
                    regionID: region.id,
                    visualImportance: visual,
                    edgeStrength: edge,
                    colourContrast: colourContrast,
                    regionSizeScore: sizeScore,
                    shapeStability: stability,
                    neighbourConsistency: consistency,
                    compactness: shape.compactness,
                    elongation: shape.elongation,
                    perimeterAreaRatio: shape.perimeterAreaRatio,
                    isolationScore: isolation,
                    noiseProbability: noise.noiseProbability
                )
            )
        }

        return (importances, shapeByID)
    }

    // MARK: - Composite

    /// Weighted blend of normalised components. Missing / zero weights are safe.
    static func compositeVisualImportance(
        edgeStrength: Double,
        colourContrast: Double,
        regionSize: Double,
        shapeStability: Double,
        neighbourConsistency: Double,
        weights: VisualImportanceWeights = .default
    ) -> Double {
        let totalWeight = max(weights.total, 0)
        guard totalWeight > 0 else { return 0 }

        let weighted =
            (weights.edgeStrength * clamp01(edgeStrength))
            + (weights.colourContrast * clamp01(colourContrast))
            + (weights.regionSize * clamp01(regionSize))
            + (weights.shapeStability * clamp01(shapeStability))
            + (weights.neighbourConsistency * clamp01(neighbourConsistency))

        return clamp01(weighted / totalWeight)
    }

    // MARK: - Component scores

    /// Boundary-weighted contrast prominence along shared edges.
    ///
    /// Strong visual boundaries raise the score; smooth same-colour interiors
    /// and image-border-only regions score low.
    private static func edgeStrengthScore(
        neighbors: [AdjacencyNeighbor],
        contrasts: [UInt32: Double],
        perimeter: Int
    ) -> Double {
        guard perimeter > 0, !neighbors.isEmpty else { return 0 }

        var weightedContrast = 0.0
        var sharedLength = 0
        for neighbor in neighbors {
            let length = neighbor.sharedBoundaryLength
            sharedLength += length
            weightedContrast += Double(length) * (contrasts[neighbor.regionID] ?? 0)
        }

        guard sharedLength > 0 else { return 0 }

        let averageBoundaryContrast = weightedContrast / Double(sharedLength)
        let boundaryCoverage = clamp01(Double(sharedLength) / Double(perimeter))
        // Coverage softens isolated border pixels; contrast carries the edge signal.
        return clamp01(averageBoundaryContrast * (0.35 + 0.65 * boundaryCoverage))
    }

    /// Smooth size contribution — tiny regions stay low; large regions saturate gently.
    private static func regionSizeScore(pixelCount: Int) -> Double {
        let area = Double(max(pixelCount, 0))
        return clamp01(area / (area + sizeSoftnessPixels))
    }

    /// Compact, smooth, non-sliver geometry scores high; jagged fragments score low.
    private static func shapeStabilityScore(shape: ShapeQuality) -> Double {
        let compactness = clamp01(shape.compactness)
        let thinnessPenalty = clamp01(shape.thinness / thinnessReference)
        let elongationPenalty = clamp01((shape.elongation - 1) / elongationSpan)
        // Soft perimeter/area penalty for single-pixel islands and spiked outlines.
        let perimeterPenalty = clamp01(shape.perimeterAreaRatio / 4.0)

        return clamp01(
            (compactness * 0.45)
                + ((1 - thinnessPenalty) * 0.25)
                + ((1 - elongationPenalty) * 0.15)
                + ((1 - perimeterPenalty) * 0.15)
        )
    }

    /// Meaningful structure vs same-colour fragment / interior noise.
    ///
    /// High when the region contrasts with neighbours or separates distinct objects.
    /// Low when surrounded by nearly identical colours (especially tiny fragments).
    private static func neighbourConsistencyScore(
        region: PaintableRegion,
        neighbors: [AdjacencyNeighbor],
        contrasts: [UInt32: Double],
        peakContrast: Double,
        neighborSeparation: Double
    ) -> Double {
        guard !neighbors.isEmpty else {
            // Fully isolated regions are not structural separators.
            return 0
        }

        var sameColourLength = 0
        var totalLength = 0
        var weightedContrast = 0.0

        for neighbor in neighbors {
            let length = neighbor.sharedBoundaryLength
            totalLength += length
            weightedContrast += Double(length) * (contrasts[neighbor.regionID] ?? 0)
            if neighbor.paletteIndex == region.paletteIndex {
                sameColourLength += length
            }
        }

        guard totalLength > 0 else { return 0 }

        let averageContrast = weightedContrast / Double(totalLength)
        let sameColourFraction = Double(sameColourLength) / Double(totalLength)
        let distinctiveness = clamp01(1 - sameColourFraction)

        // Soft size dampener: tiny same-colour fragments stay low without a hard cutoff.
        let sizeSupport = regionSizeScore(pixelCount: region.pixelCount)

        return clamp01(
            (averageContrast * 0.40)
                + (peakContrast * 0.15)
                + (neighborSeparation * 0.25)
                + (distinctiveness * 0.10)
                + (sizeSupport * 0.10)
        )
    }

    private static func isolationScore(neighborCount: Int) -> Double {
        clamp01(1 / Double(neighborCount + 1))
    }

    // MARK: - Contrast helpers

    private struct NeighborContrastSignals {
        let peakContrast: Double
        let perNeighborContrast: [UInt32: Double]
        /// Strongest palette contrast among the region's neighbours (`0...1`).
        let neighborSeparation: Double
    }

    private static func neighborContrastSignals(
        region: PaintableRegion,
        neighbors: [AdjacencyNeighbor],
        paletteByIndex: [Int: PaletteColour]
    ) -> NeighborContrastSignals {
        guard let selfColour = paletteByIndex[region.paletteIndex] else {
            return NeighborContrastSignals(
                peakContrast: 0,
                perNeighborContrast: [:],
                neighborSeparation: 0
            )
        }

            var perNeighbor: [UInt32: Double] = [:]
        var peak = 0.0
        var neighborPaletteIndices = Set<Int>()

        for neighbor in neighbors {
            guard let other = paletteByIndex[neighbor.paletteIndex] else { continue }
            let contrast = clamp01(rgbDistance(selfColour, other) / maxRGBDistance)
            perNeighbor[neighbor.regionID] = contrast
            peak = max(peak, contrast)
            neighborPaletteIndices.insert(neighbor.paletteIndex)
        }

        var separation = 0.0
        let sortedNeighborIndices = neighborPaletteIndices.sorted()
        if sortedNeighborIndices.count >= 2 {
            for index in 0..<(sortedNeighborIndices.count - 1) {
                guard let colourA = paletteByIndex[sortedNeighborIndices[index]] else { continue }
                for otherIndex in (index + 1)..<sortedNeighborIndices.count {
                    guard let colourB = paletteByIndex[sortedNeighborIndices[otherIndex]] else {
                        continue
                    }
                    let distance = rgbDistance(colourA, colourB)
                    separation = max(separation, distance / maxRGBDistance)
                }
            }
        }

        return NeighborContrastSignals(
            peakContrast: clamp01(peak),
            perNeighborContrast: perNeighbor,
            neighborSeparation: clamp01(separation)
        )
    }

    // MARK: - Graph helpers

    private struct AdjacencyNeighbor {
        let regionID: UInt32
        let paletteIndex: Int
        let sharedBoundaryLength: Int
    }

    private static func adjacencyLists(
        from graph: RegionAdjacencyGraph,
        paletteByRegionID: [UInt32: Int]
    ) -> [UInt32: [AdjacencyNeighbor]] {
        var raw: [UInt32: [(UInt32, Int)]] = [:]
        for edge in graph.edges {
            raw[edge.regionA, default: []].append((edge.regionB, edge.sharedBoundaryLength))
            raw[edge.regionB, default: []].append((edge.regionA, edge.sharedBoundaryLength))
        }

        return raw.mapValues { pairs in
            pairs
                .sorted { lhs, rhs in
                    if lhs.0 != rhs.0 { return lhs.0 < rhs.0 }
                    return lhs.1 < rhs.1
                }
                .map { pair in
                    AdjacencyNeighbor(
                        regionID: pair.0,
                        paletteIndex: paletteByRegionID[pair.0] ?? 0,
                        sharedBoundaryLength: pair.1
                    )
                }
        }
    }

    private static func rgbDistance(_ a: PaletteColour, _ b: PaletteColour) -> Double {
        let dr = Double(a.red) - Double(b.red)
        let dg = Double(a.green) - Double(b.green)
        let db = Double(a.blue) - Double(b.blue)
        return (dr * dr + dg * dg + db * db).squareRoot()
    }

    private static func clamp01(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}
