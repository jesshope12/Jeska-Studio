//
//  SmartSegmentationVerification.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

#if DEBUG

/// Structural verification for Engine 2.
///
/// Runs synthetic fixtures in debug builds to confirm labelling and graph output.
nonisolated enum SmartSegmentationVerification {
    static func run() throws {
        try verifyTwoRegionSplit()
        try verifyAdjacencyGraph()
        try verifyPaletteAlignedComponents()
        try SegmentationPipelineVerification.run()
    }

    private static func verifyTwoRegionSplit() throws {
        // Two 2x2 blocks of palette indices 1 and 2.
        let paletteIndexMap: [UInt8] = [
            1, 1, 2, 2,
            1, 1, 2, 2,
        ]

        let result = try ConnectedComponentLabeller.label(
            paletteIndexMap: paletteIndexMap,
            width: 4,
            height: 2,
            connectivity: .four
        )

        guard result.regionCount == 2 else {
            throw VerificationError.unexpectedRegionCount(expected: 2, actual: result.regionCount)
        }

        guard result.regions.allSatisfy({ $0.neighborRegionIDs.isEmpty }) else {
            throw VerificationError.unexpectedNeighbours
        }

        let leftRegion = result.regions.first { $0.paletteIndex == 1 }
        let rightRegion = result.regions.first { $0.paletteIndex == 2 }

        guard leftRegion?.pixelCount == 4, rightRegion?.pixelCount == 4 else {
            throw VerificationError.unexpectedPixelCount
        }
    }

    private static func verifyAdjacencyGraph() throws {
        let paletteIndexMap: [UInt8] = [
            1, 2,
            1, 2,
        ]

        let labelling = try ConnectedComponentLabeller.label(
            paletteIndexMap: paletteIndexMap,
            width: 2,
            height: 2,
            connectivity: .four
        )

        let (graph, regions) = RegionAdjacencyGraphBuilder.build(
            labelMap: labelling.labelMap,
            regions: labelling.regions
        )

        guard graph.edges.count == 1 else {
            throw VerificationError.unexpectedEdgeCount(expected: 1, actual: graph.edges.count)
        }

        guard graph.edges[0].sharedBoundaryLength == 2 else {
            throw VerificationError.unexpectedBoundaryLength
        }

        guard regions.allSatisfy({ $0.neighborRegionIDs.count == 1 }) else {
            throw VerificationError.unexpectedNeighbours
        }
    }

    private static func verifyPaletteAlignedComponents() throws {
        let paletteIndexMap: [UInt8] = [
            1, 1, 0,
            1, 2, 2,
            0, 2, 2,
        ]

        let labelling = try ConnectedComponentLabeller.label(
            paletteIndexMap: paletteIndexMap,
            width: 3,
            height: 3,
            connectivity: .four
        )

        guard labelling.regionCount == 2 else {
            throw VerificationError.unexpectedRegionCount(expected: 2, actual: labelling.regionCount)
        }

        let unassignedCount = labelling.labelMap.labels.filter { $0 == 0 }.count
        guard unassignedCount == 2 else {
            throw VerificationError.unexpectedUnassignedCount(expected: 2, actual: unassignedCount)
        }
    }

    nonisolated enum VerificationError: Error, CustomStringConvertible {
        case unexpectedRegionCount(expected: Int, actual: Int)
        case unexpectedPixelCount
        case unexpectedEdgeCount(expected: Int, actual: Int)
        case unexpectedBoundaryLength
        case unexpectedNeighbours
        case unexpectedUnassignedCount(expected: Int, actual: Int)

        var description: String {
            switch self {
            case .unexpectedRegionCount(let expected, let actual):
                "Expected \(expected) regions, found \(actual)."
            case .unexpectedPixelCount:
                "Region pixel counts did not match the fixture."
            case .unexpectedEdgeCount(let expected, let actual):
                "Expected \(expected) adjacency edges, found \(actual)."
            case .unexpectedBoundaryLength:
                "Shared boundary length did not match the fixture."
            case .unexpectedNeighbours:
                "Region neighbour lists did not match the fixture."
            case .unexpectedUnassignedCount(let expected, let actual):
                "Expected \(expected) unassigned pixels, found \(actual)."
            }
        }
    }
}

#endif
