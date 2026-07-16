//
//  ConnectedComponentLabeller.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Labels connected components that share a palette index.
nonisolated enum ConnectedComponentLabeller {
    nonisolated struct LabellingResult: Sendable {
        let labelMap: RegionLabelMap
        let regions: [PaintableRegion]
        let regionCount: Int
    }

    static func label(
        paletteIndexMap: PixelClassifier.PaletteIndexMap,
        width: Int,
        height: Int,
        connectivity: PixelConnectivity
    ) throws -> LabellingResult {
        let pixelCount = width * height

        guard paletteIndexMap.count == pixelCount else {
            throw SmartSegmentationError.dimensionMismatch
        }

        var unionFind = UnionFind(count: pixelCount)
        connectComponents(
            paletteIndexMap: paletteIndexMap,
            width: width,
            height: height,
            connectivity: connectivity,
            unionFind: &unionFind
        )

        let components = groupComponents(
            paletteIndexMap: paletteIndexMap,
            width: width,
            height: height,
            unionFind: &unionFind
        )

        var labels = [UInt32](repeating: 0, count: pixelCount)
        var regions: [PaintableRegion] = []
        regions.reserveCapacity(components.count)

        for (regionID, component) in components.enumerated() {
            let id = UInt32(regionID + 1)
            let paletteIndex = component.paletteIndex

            var minX = width
            var minY = height
            var maxX = 0
            var maxY = 0
            var sumX = 0.0
            var sumY = 0.0

            for pixelIndex in component.pixelIndices {
                labels[pixelIndex] = id

                let x = pixelIndex % width
                let y = pixelIndex / width

                minX = min(minX, x)
                minY = min(minY, y)
                maxX = max(maxX, x)
                maxY = max(maxY, y)
                sumX += Double(x)
                sumY += Double(y)
            }

            let pixelCount = component.pixelIndices.count
            let centroid = CGPoint(
                x: sumX / Double(pixelCount),
                y: sumY / Double(pixelCount)
            )

            regions.append(
                PaintableRegion(
                    id: id,
                    paletteIndex: paletteIndex,
                    pixelCount: pixelCount,
                    boundingBox: CGRect(
                        x: minX,
                        y: minY,
                        width: (maxX - minX) + 1,
                        height: (maxY - minY) + 1
                    ),
                    centroid: centroid,
                    neighborRegionIDs: []
                )
            )
        }

        return LabellingResult(
            labelMap: RegionLabelMap(labels: labels, width: width, height: height),
            regions: regions,
            regionCount: regions.count
        )
    }

    private static func connectComponents(
        paletteIndexMap: PixelClassifier.PaletteIndexMap,
        width: Int,
        height: Int,
        connectivity: PixelConnectivity,
        unionFind: inout UnionFind
    ) {
        for y in 0..<height {
            for x in 0..<width {
                let index = (y * width) + x
                let paletteIndex = paletteIndexMap[index]

                guard paletteIndex > 0 else { continue }

                if x + 1 < width {
                    let rightIndex = index + 1
                    if paletteIndexMap[rightIndex] == paletteIndex {
                        unionFind.union(index, rightIndex)
                    }
                }

                if y + 1 < height {
                    let belowIndex = index + width
                    if paletteIndexMap[belowIndex] == paletteIndex {
                        unionFind.union(index, belowIndex)
                    }
                }

                guard connectivity == .eight else { continue }

                if x > 0, y > 0 {
                    let diagonalIndex = index - width - 1
                    if paletteIndexMap[diagonalIndex] == paletteIndex {
                        unionFind.union(index, diagonalIndex)
                    }
                }

                if x + 1 < width, y > 0 {
                    let diagonalIndex = index - width + 1
                    if paletteIndexMap[diagonalIndex] == paletteIndex {
                        unionFind.union(index, diagonalIndex)
                    }
                }

                if x > 0, y + 1 < height {
                    let diagonalIndex = index + width - 1
                    if paletteIndexMap[diagonalIndex] == paletteIndex {
                        unionFind.union(index, diagonalIndex)
                    }
                }

                if x + 1 < width, y + 1 < height {
                    let diagonalIndex = index + width + 1
                    if paletteIndexMap[diagonalIndex] == paletteIndex {
                        unionFind.union(index, diagonalIndex)
                    }
                }
            }
        }
    }

    private static func groupComponents(
        paletteIndexMap: PixelClassifier.PaletteIndexMap,
        width: Int,
        height: Int,
        unionFind: inout UnionFind
    ) -> [ComponentAccumulator] {
        var buckets: [Int: ComponentAccumulator] = [:]

        for y in 0..<height {
            for x in 0..<width {
                let pixelIndex = (y * width) + x
                let paletteIndex = Int(paletteIndexMap[pixelIndex])

                guard paletteIndex > 0 else { continue }

                let root = unionFind.find(pixelIndex)

                if var component = buckets[root] {
                    component.pixelIndices.append(pixelIndex)
                    buckets[root] = component
                } else {
                    buckets[root] = ComponentAccumulator(
                        paletteIndex: paletteIndex,
                        pixelIndices: [pixelIndex]
                    )
                }
            }
        }

        return buckets.values.sorted { lhs, rhs in
            let lhsMin = lhs.pixelIndices.min() ?? 0
            let rhsMin = rhs.pixelIndices.min() ?? 0
            return lhsMin < rhsMin
        }
    }
}

// MARK: - Union-Find

private nonisolated struct UnionFind {
    private var parent: [Int]
    private var rank: [Int]

    init(count: Int) {
        parent = Array(0..<count)
        rank = Array(repeating: 0, count: count)
    }

    mutating func find(_ index: Int) -> Int {
        var current = index

        while parent[current] != current {
            parent[current] = parent[parent[current]]
            current = parent[current]
        }

        return current
    }

    mutating func union(_ lhs: Int, _ rhs: Int) {
        let leftRoot = find(lhs)
        let rightRoot = find(rhs)

        guard leftRoot != rightRoot else { return }

        if rank[leftRoot] < rank[rightRoot] {
            parent[leftRoot] = rightRoot
        } else if rank[leftRoot] > rank[rightRoot] {
            parent[rightRoot] = leftRoot
        } else {
            parent[rightRoot] = leftRoot
            rank[leftRoot] += 1
        }
    }
}

private nonisolated struct ComponentAccumulator {
    let paletteIndex: Int
    var pixelIndices: [Int]
}
