//
//  RegionInteriorAnalyzer.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Pixel-level interior analysis for a single region.
///
/// Collects region pixels and computes deterministic edge-clearance via a
/// multi-source BFS seeded from boundary pixels. Engine 2/3 data is never mutated.
nonisolated enum RegionInteriorAnalyzer {
    /// A candidate label site inside a region.
    nonisolated struct Candidate: Sendable, Equatable {
        let x: Int
        let y: Int
        /// Manhattan steps from the nearest boundary (0 = on boundary).
        let clearance: Int
    }

    /// Collects every pixel belonging to `regionID` and assigns clearance.
    ///
    /// Prefer `candidates(labelMap:pixels:)` when a `RegionPixelIndex` is available.
    /// Candidates are returned in deterministic row-major order `(y, x)`.
    static func candidates(
        labelMap: RegionLabelMap,
        regionID: UInt32
    ) -> [Candidate] {
        var pixels: [(x: Int, y: Int)] = []
        pixels.reserveCapacity(64)

        for y in 0..<labelMap.height {
            for x in 0..<labelMap.width {
                if labelMap.label(atX: x, y: y) == regionID {
                    pixels.append((x, y))
                }
            }
        }

        return candidates(labelMap: labelMap, regionID: regionID, pixels: pixels)
    }

    /// Assigns clearance to a pre-collected, row-major pixel list.
    static func candidates(
        labelMap: RegionLabelMap,
        regionID: UInt32,
        pixels: [(x: Int, y: Int)]
    ) -> [Candidate] {
        guard !pixels.isEmpty else { return [] }

        let clearanceByKey = computeClearance(
            labelMap: labelMap,
            regionID: regionID,
            pixels: pixels
        )

        return pixels.map { pixel in
            let key = pixel.y * labelMap.width + pixel.x
            return Candidate(
                x: pixel.x,
                y: pixel.y,
                clearance: clearanceByKey[key] ?? 0
            )
        }
    }

    // MARK: - Clearance

    /// Multi-source BFS from boundary pixels inward.
    ///
    /// Uses a compact dictionary keyed by flat label-map index so memory scales
    /// with region size rather than full image size. Clearance values are
    /// identical to a full-image buffer implementation.
    private static func computeClearance(
        labelMap: RegionLabelMap,
        regionID: UInt32,
        pixels: [(x: Int, y: Int)]
    ) -> [Int: Int] {
        let width = labelMap.width
        let height = labelMap.height

        var clearanceByKey: [Int: Int] = [:]
        clearanceByKey.reserveCapacity(pixels.count)
        var queue: [(x: Int, y: Int)] = []
        queue.reserveCapacity(pixels.count)

        for pixel in pixels {
            let key = pixel.y * width + pixel.x
            if isBoundaryPixel(labelMap: labelMap, x: pixel.x, y: pixel.y, regionID: regionID) {
                clearanceByKey[key] = 0
                queue.append(pixel)
            }
        }

        // Fully interior regions with no boundary seed (should not occur for
        // finite images) — treat every pixel as clearance 0 so scoring still runs.
        if queue.isEmpty {
            for pixel in pixels {
                clearanceByKey[pixel.y * width + pixel.x] = 0
            }
            return clearanceByKey
        }

        var head = 0
        while head < queue.count {
            let current = queue[head]
            head += 1
            let currentKey = current.y * width + current.x
            let currentClearance = clearanceByKey[currentKey] ?? 0

            let neighbors = [
                (current.x - 1, current.y),
                (current.x + 1, current.y),
                (current.x, current.y - 1),
                (current.x, current.y + 1),
            ]

            for (nx, ny) in neighbors {
                guard nx >= 0, ny >= 0, nx < width, ny < height else { continue }
                guard labelMap.label(atX: nx, y: ny) == regionID else { continue }

                let neighborKey = ny * width + nx
                if clearanceByKey[neighborKey] != nil { continue }

                clearanceByKey[neighborKey] = currentClearance + 1
                queue.append((nx, ny))
            }
        }

        // Any remaining unvisited region pixels fall back to clearance 0.
        for pixel in pixels {
            let key = pixel.y * width + pixel.x
            if clearanceByKey[key] == nil {
                clearanceByKey[key] = 0
            }
        }

        return clearanceByKey
    }

    private static func isBoundaryPixel(
        labelMap: RegionLabelMap,
        x: Int,
        y: Int,
        regionID: UInt32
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

        return neighbors.contains { $0 != regionID }
    }
}
