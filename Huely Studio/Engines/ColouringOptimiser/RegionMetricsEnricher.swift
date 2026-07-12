//
//  RegionMetricsEnricher.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Computes shape metrics for each region by scanning the label map.
///
/// Engine 2 output is never modified. Metrics are derived read-only from the
/// existing label map and region metadata.
nonisolated enum RegionMetricsEnricher {
    static func enrich(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion]
    ) throws -> [EnrichedRegion] {
        #if DEBUG
        HangTrace.noteMetricsEnrich(caller: "RegionMetricsEnricher.enrich")
        HangTrace.enter(
            "RegionMetricsEnricher.enrich",
            detail: "\(labelMap.width)×\(labelMap.height) regions=\(regions.count)"
        )
        #endif
        guard labelMap.labels.count == labelMap.width * labelMap.height else {
            throw ColouringOptimisationError.dimensionMismatch
        }

        var accumulators: [UInt32: RegionAccumulator] = [:]

        for y in 0..<labelMap.height {
            for x in 0..<labelMap.width {
                let label = labelMap.label(atX: x, y: y)
                guard label > 0 else { continue }

                var accumulator = accumulators[label] ?? RegionAccumulator()
                accumulator.addPixel(x: x, y: y)

                if isBoundaryPixel(labelMap: labelMap, x: x, y: y, label: label) {
                    accumulator.boundaryPixelCount += 1
                }

                accumulators[label] = accumulator
            }
            #if DEBUG
            HangTrace.loopTick(
                "RegionMetricsEnricher.scanRows",
                index: y + 1,
                total: labelMap.height,
                interval: max(labelMap.height / 4, 1)
            )
            #endif
        }

        let enriched = regions
            .sorted { $0.id < $1.id }
            .map { region in
                let accumulator = accumulators[region.id] ?? RegionAccumulator()
                let shapeMetrics = makeShapeMetrics(from: accumulator)

                return EnrichedRegion(
                    region: region,
                    shapeMetrics: shapeMetrics
                )
            }
        #if DEBUG
        HangTrace.leave("RegionMetricsEnricher.enrich", detail: "enriched=\(enriched.count)")
        #endif
        return enriched
    }

    private static func isBoundaryPixel(
        labelMap: RegionLabelMap,
        x: Int,
        y: Int,
        label: UInt32
    ) -> Bool {
        if x == 0 || y == 0 || x == labelMap.width - 1 || y == labelMap.height - 1 {
            return true
        }

        let neighbors = [
            labelMap.label(atX: x - 1, y: y),
            labelMap.label(atX: x + 1, y: y),
            labelMap.label(atX: x, y: y - 1),
            labelMap.label(atX: x, y: y + 1),
        ]

        return neighbors.contains { $0 != label }
    }

    private static func makeShapeMetrics(from accumulator: RegionAccumulator) -> RegionShapeMetrics {
        let area = accumulator.pixelCount
        let perimeter = accumulator.boundaryPixelCount
        let width = accumulator.maxX - accumulator.minX + 1
        let height = accumulator.maxY - accumulator.minY + 1

        let thinnessRatio: Double
        let compactness: Double

        if area > 0, perimeter > 0 {
            let perimeterSquared = Double(perimeter * perimeter)
            let areaDouble = Double(area)
            thinnessRatio = perimeterSquared / areaDouble
            compactness = (4 * Double.pi * areaDouble) / perimeterSquared
        } else {
            thinnessRatio = 0
            compactness = 0
        }

        let boundingBoxAspectRatio: Double
        if width > 0, height > 0 {
            boundingBoxAspectRatio = Double(max(width, height)) / Double(min(width, height))
        } else {
            boundingBoxAspectRatio = 1
        }

        return RegionShapeMetrics(
            perimeter: perimeter,
            thinnessRatio: thinnessRatio,
            compactness: compactness,
            boundingBoxAspectRatio: boundingBoxAspectRatio
        )
    }
}

private nonisolated struct RegionAccumulator {
    var pixelCount = 0
    var boundaryPixelCount = 0
    var minX = Int.max
    var minY = Int.max
    var maxX = Int.min
    var maxY = Int.min

    mutating func addPixel(x: Int, y: Int) {
        pixelCount += 1
        minX = min(minX, x)
        minY = min(minY, y)
        maxX = max(maxX, x)
        maxY = max(maxY, y)
    }
}
