//
//  RegionAdjacencyGraph.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// An undirected adjacency between two neighbouring regions.
nonisolated struct RegionAdjacencyEdge: Sendable, Hashable {
    let regionA: UInt32
    let regionB: UInt32
    let sharedBoundaryLength: Int

    init(regionA: UInt32, regionB: UInt32, sharedBoundaryLength: Int) {
        if regionA <= regionB {
            self.regionA = regionA
            self.regionB = regionB
        } else {
            self.regionA = regionB
            self.regionB = regionA
        }
        self.sharedBoundaryLength = sharedBoundaryLength
    }
}

/// Graph of region boundaries for downstream optimisation.
nonisolated struct RegionAdjacencyGraph: Sendable {
    let edges: [RegionAdjacencyEdge]
}
