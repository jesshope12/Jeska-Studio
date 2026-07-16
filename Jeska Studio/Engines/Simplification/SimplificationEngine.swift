//
//  SimplificationEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Input for the Phase 3.6 Simplification Engine (analysis only).
nonisolated struct SimplificationInput: Sendable {
    let labelMap: RegionLabelMap
    let regions: [PaintableRegion]
    let regionCount: Int
    let adjacencyGraph: RegionAdjacencyGraph
    let palette: [PaletteColour]

    init(segmentationResult: SmartSegmentationResult) {
        self.labelMap = segmentationResult.labelMap
        self.regions = segmentationResult.regions
        self.regionCount = segmentationResult.regionCount
        self.adjacencyGraph = segmentationResult.adjacencyGraph
        self.palette = segmentationResult.palette
    }
}

/// Analysis-only output of the Simplification Engine.
///
/// Does not alter regions, labels, palette, numbering, or export.
nonisolated struct SimplificationResult: Sendable, Equatable {
    let cache: ImportanceCache
    let regionCount: Int
    let averageImportance: Double
    let averageCompactness: Double
    let averageNoiseProbability: Double
    let averageEdgeStrength: Double
    let averageColourContrast: Double
    let averageShapeStability: Double
    let averageNeighbourConsistency: Double
    let highestImportanceRegionID: UInt32?
    let lowestImportanceRegionID: UInt32?
    let highestImportance: Double?
    let lowestImportance: Double?
}

enum SimplificationError: Error, LocalizedError, Equatable {
    case dimensionMismatch
    case regionCountMismatch
    case emptySegmentation

    var errorDescription: String? {
        switch self {
        case .dimensionMismatch:
            "Simplification label map dimensions do not match the label buffer."
        case .regionCountMismatch:
            "Simplification region count does not match the region list."
        case .emptySegmentation:
            "Simplification requires at least one segmented region."
        }
    }
}

/// Coordinates shape → noise → importance analysis into an `ImportanceCache`.
///
/// Pipeline: segmented regions → shape → noise → importance → cache.
/// Analysis only — does not merge or rewrite labels. Engine 3 may consume the
/// resulting `ImportanceCache` for importance-aware merge scoring (Phase 3.6.1).
nonisolated protocol Simplifying: GeneratorEngine
where Input == SimplificationInput, Output == SimplificationResult {}

nonisolated struct SimplificationEngine: Simplifying {
    func process(_ input: SimplificationInput) throws -> SimplificationResult {
        try validate(input)

        let sourceLabels = input.labelMap.labels
        let sourceRegionIDs = input.regions.map(\.id)

        let analyzed = try RegionImportanceAnalyser.analyze(
            labelMap: input.labelMap,
            regions: input.regions,
            palette: input.palette,
            adjacencyGraph: input.adjacencyGraph
        )

        let cache = ImportanceCache(
            importances: analyzed.importances,
            shapes: analyzed.shapes
        )

        assert(
            input.labelMap.labels == sourceLabels,
            "SimplificationEngine must not mutate the source label map."
        )
        assert(
            input.regions.map(\.id) == sourceRegionIDs,
            "SimplificationEngine must not mutate source region identities."
        )

        return makeResult(cache: cache)
    }

    // MARK: - Summary

    private func makeResult(cache: ImportanceCache) -> SimplificationResult {
        let importances = cache.allImportances
        let count = importances.count
        guard count > 0 else {
            return SimplificationResult(
                cache: cache,
                regionCount: 0,
                averageImportance: 0,
                averageCompactness: 0,
                averageNoiseProbability: 0,
                averageEdgeStrength: 0,
                averageColourContrast: 0,
                averageShapeStability: 0,
                averageNeighbourConsistency: 0,
                highestImportanceRegionID: nil,
                lowestImportanceRegionID: nil,
                highestImportance: nil,
                lowestImportance: nil
            )
        }

        let averageImportance =
            importances.map(\.visualImportance).reduce(0, +) / Double(count)
        let averageCompactness =
            importances.map(\.compactness).reduce(0, +) / Double(count)
        let averageNoise =
            importances.map(\.noiseProbability).reduce(0, +) / Double(count)
        let averageEdgeStrength =
            importances.map(\.edgeStrength).reduce(0, +) / Double(count)
        let averageColourContrast =
            importances.map(\.colourContrast).reduce(0, +) / Double(count)
        let averageShapeStability =
            importances.map(\.shapeStability).reduce(0, +) / Double(count)
        let averageNeighbourConsistency =
            importances.map(\.neighbourConsistency).reduce(0, +) / Double(count)

        // Tie-break by ascending region ID for determinism.
        let highest = importances.max { lhs, rhs in
            if lhs.visualImportance != rhs.visualImportance {
                return lhs.visualImportance < rhs.visualImportance
            }
            return lhs.regionID > rhs.regionID
        }
        let lowest = importances.min { lhs, rhs in
            if lhs.visualImportance != rhs.visualImportance {
                return lhs.visualImportance < rhs.visualImportance
            }
            return lhs.regionID < rhs.regionID
        }

        return SimplificationResult(
            cache: cache,
            regionCount: count,
            averageImportance: averageImportance,
            averageCompactness: averageCompactness,
            averageNoiseProbability: averageNoise,
            averageEdgeStrength: averageEdgeStrength,
            averageColourContrast: averageColourContrast,
            averageShapeStability: averageShapeStability,
            averageNeighbourConsistency: averageNeighbourConsistency,
            highestImportanceRegionID: highest?.regionID,
            lowestImportanceRegionID: lowest?.regionID,
            highestImportance: highest?.visualImportance,
            lowestImportance: lowest?.visualImportance
        )
    }

    private func validate(_ input: SimplificationInput) throws {
        guard input.labelMap.labels.count == input.labelMap.width * input.labelMap.height else {
            throw SimplificationError.dimensionMismatch
        }
        guard input.regionCount == input.regions.count else {
            throw SimplificationError.regionCountMismatch
        }
        guard !input.regions.isEmpty else {
            throw SimplificationError.emptySegmentation
        }
    }
}
