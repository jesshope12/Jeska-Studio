//
//  RegionPixelIndex.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Single-pass index of region pixels for Engine 4.
///
/// Built once per `NumberPlacementEngine.process` call so each region avoids
/// a full label-map scan. Pixels for each region are stored in row-major
/// `(y, x)` order for deterministic candidate evaluation.
nonisolated enum RegionPixelIndex {
    /// Maps `regionID` → pixels belonging to that region (row-major).
    typealias Index = [UInt32: [(x: Int, y: Int)]]

    /// Builds the index in one O(width × height) pass.
    static func build(labelMap: RegionLabelMap) -> Index {
        var index: Index = [:]
        let width = labelMap.width
        let height = labelMap.height
        let labels = labelMap.labels

        guard labels.count == width * height, width > 0, height > 0 else {
            return [:]
        }

        for y in 0..<height {
            let rowOffset = y * width
            for x in 0..<width {
                let regionID = labels[rowOffset + x]
                guard regionID != 0 else { continue }
                index[regionID, default: []].append((x, y))
            }
        }

        return index
    }
}
