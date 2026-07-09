//
//  MergeCandidateBuilder.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Builds adjacent region pairs eligible for merge evaluation.
///
/// Uses the Region Adjacency Graph from Engine 2. Does not score, merge,
/// or mutate any segmentation data.
nonisolated enum MergeCandidateBuilder {
    static func build(
        adjacencyGraph: RegionAdjacencyGraph,
        enrichedRegions: [EnrichedRegion],
        parameters: ColouringOptimisationParameters
    ) -> [MergeCandidate] {
        let enrichedByID = Dictionary(
            uniqueKeysWithValues: enrichedRegions.map { ($0.id, $0) }
        )

        var candidates: [MergeCandidate] = []
        candidates.reserveCapacity(adjacencyGraph.edges.count)

        let sortedEdges = adjacencyGraph.edges.sorted {
            if $0.regionA != $1.regionA {
                return $0.regionA < $1.regionA
            }
            return $0.regionB < $1.regionB
        }

        for edge in sortedEdges {
            guard edge.sharedBoundaryLength >= parameters.minimumSharedBoundaryPixels else {
                continue
            }

            guard let regionA = enrichedByID[edge.regionA],
                  let regionB = enrichedByID[edge.regionB]
            else {
                continue
            }

            candidates.append(
                MergeCandidate(
                    regionA: regionA,
                    regionB: regionB,
                    sharedBoundaryLength: edge.sharedBoundaryLength
                )
            )
        }

        return candidates
    }
}
