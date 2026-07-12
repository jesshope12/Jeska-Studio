//
//  RegionAdjacencyGraphBuilder.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Builds adjacency edges and neighbour lists from a region label map.
nonisolated enum RegionAdjacencyGraphBuilder {
    static func build(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion]
    ) -> (adjacencyGraph: RegionAdjacencyGraph, regions: [PaintableRegion]) {
        #if DEBUG
        HangTrace.noteAdjacencyGraphBuild(caller: "RegionAdjacencyGraphBuilder.build")
        HangTrace.enter(
            "RegionAdjacencyGraphBuilder.build",
            detail: "\(labelMap.width)×\(labelMap.height) regions=\(regions.count)"
        )
        #endif
        var edgeLengths: [RegionAdjacencyEdge: Int] = [:]

        for y in 0..<labelMap.height {
            for x in 0..<labelMap.width {
                let label = labelMap.label(atX: x, y: y)
                guard label > 0 else { continue }

                if x + 1 < labelMap.width {
                    let rightLabel = labelMap.label(atX: x + 1, y: y)
                    if rightLabel > 0, rightLabel != label {
                        let edge = RegionAdjacencyEdge(
                            regionA: label,
                            regionB: rightLabel,
                            sharedBoundaryLength: 0
                        )
                        edgeLengths[edge, default: 0] += 1
                    }
                }

                if y + 1 < labelMap.height {
                    let belowLabel = labelMap.label(atX: x, y: y + 1)
                    if belowLabel > 0, belowLabel != label {
                        let edge = RegionAdjacencyEdge(
                            regionA: label,
                            regionB: belowLabel,
                            sharedBoundaryLength: 0
                        )
                        edgeLengths[edge, default: 0] += 1
                    }
                }
            }
            #if DEBUG
            HangTrace.loopTick(
                "RegionAdjacencyGraphBuilder.scanRows",
                index: y + 1,
                total: labelMap.height,
                interval: max(labelMap.height / 4, 1)
            )
            #endif
        }

        let edges = edgeLengths.map { edge, length in
            RegionAdjacencyEdge(
                regionA: edge.regionA,
                regionB: edge.regionB,
                sharedBoundaryLength: length
            )
        }
        .sorted {
            if $0.regionA != $1.regionA {
                return $0.regionA < $1.regionA
            }
            return $0.regionB < $1.regionB
        }

        var neighboursByRegion: [UInt32: Set<UInt32>] = [:]
        for edge in edges {
            neighboursByRegion[edge.regionA, default: []].insert(edge.regionB)
            neighboursByRegion[edge.regionB, default: []].insert(edge.regionA)
        }

        let updatedRegions = regions.map { region in
            let neighbours = neighboursByRegion[region.id, default: []]
            return PaintableRegion(
                id: region.id,
                paletteIndex: region.paletteIndex,
                pixelCount: region.pixelCount,
                boundingBox: region.boundingBox,
                centroid: region.centroid,
                neighborRegionIDs: neighbours.sorted()
            )
        }

        let result = (RegionAdjacencyGraph(edges: edges), updatedRegions)
        #if DEBUG
        HangTrace.leave(
            "RegionAdjacencyGraphBuilder.build",
            detail: "edges=\(edges.count)"
        )
        #endif
        return result
    }
}
