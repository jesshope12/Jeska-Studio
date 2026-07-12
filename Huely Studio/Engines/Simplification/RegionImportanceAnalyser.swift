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

    /// Produces one importance record per input region, sorted by ascending region ID.
    static func analyze(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion],
        palette: [PaletteColour],
        adjacencyGraph: RegionAdjacencyGraph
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
        let sharedBoundaryByRegion = sharedBoundaryTotals(from: adjacencyGraph)
        let neighborColours = neighborPaletteIndices(from: adjacencyGraph, regions: regions)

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

            let colourContrast = colourContrastScore(
                region: region,
                neighborPaletteIndices: neighborColours[region.id] ?? [],
                paletteByIndex: paletteByIndex
            )
            let isolation = isolationScore(neighborCount: region.neighborRegionIDs.count)
            let edge = edgeStrength(
                sharedBoundary: sharedBoundaryByRegion[region.id] ?? 0,
                perimeter: shape.perimeter
            )
            let noise = NoiseAnalyser.analyze(
                region: region,
                shape: shape,
                colourContrast: colourContrast,
                isolationScore: isolation
            )
            let visual = visualImportance(
                region: region,
                shape: shape,
                edgeStrength: edge,
                colourContrast: colourContrast,
                noiseProbability: noise.noiseProbability
            )

            importances.append(
                RegionImportance(
                    regionID: region.id,
                    visualImportance: visual,
                    edgeStrength: edge,
                    colourContrast: colourContrast,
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

    // MARK: - Signals

    private static func colourContrastScore(
        region: PaintableRegion,
        neighborPaletteIndices: [Int],
        paletteByIndex: [Int: PaletteColour]
    ) -> Double {
        guard let selfColour = paletteByIndex[region.paletteIndex] else {
            return 0
        }

        var maxDistance = 0.0
        for index in neighborPaletteIndices {
            guard let other = paletteByIndex[index] else { continue }
            maxDistance = max(maxDistance, rgbDistance(selfColour, other))
        }

        return clamp01(maxDistance / maxRGBDistance)
    }

    private static func isolationScore(neighborCount: Int) -> Double {
        // Zero neighbours → fully isolated; many neighbours → well embedded.
        clamp01(1 / Double(neighborCount + 1))
    }

    private static func edgeStrength(sharedBoundary: Int, perimeter: Int) -> Double {
        guard perimeter > 0 else { return 0 }
        return clamp01(Double(sharedBoundary) / Double(perimeter))
    }

    private static func visualImportance(
        region: PaintableRegion,
        shape: ShapeQuality,
        edgeStrength: Double,
        colourContrast: Double,
        noiseProbability: Double
    ) -> Double {
        // Soft size factor: tiny regions score low; large ones saturate.
        let sizeFactor = clamp01(Double(region.pixelCount) / 400.0)
        let compactnessFactor = shape.compactness
        let keepSignal = clamp01(1 - noiseProbability)

        return clamp01(
            (keepSignal * 0.35)
                + (sizeFactor * 0.25)
                + (colourContrast * 0.20)
                + (edgeStrength * 0.10)
                + (compactnessFactor * 0.10)
        )
    }

    // MARK: - Graph helpers

    private static func sharedBoundaryTotals(
        from graph: RegionAdjacencyGraph
    ) -> [UInt32: Int] {
        var totals: [UInt32: Int] = [:]
        for edge in graph.edges {
            totals[edge.regionA, default: 0] += edge.sharedBoundaryLength
            totals[edge.regionB, default: 0] += edge.sharedBoundaryLength
        }
        return totals
    }

    private static func neighborPaletteIndices(
        from graph: RegionAdjacencyGraph,
        regions: [PaintableRegion]
    ) -> [UInt32: [Int]] {
        let paletteByID = Dictionary(uniqueKeysWithValues: regions.map { ($0.id, $0.paletteIndex) })
        var neighbors: [UInt32: Set<Int>] = [:]

        for edge in graph.edges {
            if let paletteB = paletteByID[edge.regionB] {
                neighbors[edge.regionA, default: []].insert(paletteB)
            }
            if let paletteA = paletteByID[edge.regionA] {
                neighbors[edge.regionB, default: []].insert(paletteA)
            }
        }

        return neighbors.mapValues { Set($0).sorted() }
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
