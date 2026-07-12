//
//  ShapeRecoveryVerification.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Phase 4.2 verification for the Shape Recovery paintability pass.
nonisolated enum ShapeRecoveryVerification {
    enum VerificationError: Error, CustomStringConvertible {
        case nonDeterministicOutput
        case invalidLabelMap
        case disconnectedRegion(regionID: UInt32)
        case regionCountDidNotDecrease
        case shapeRecoveryDidNotExecuteAfterNoise
        case silhouetteCollapsed(regionID: UInt32)
        case protectedRegionMerged(regionID: UInt32)
        case mergeTargetMissing(regionID: UInt32)
        case fixtureImageCreation

        var description: String {
            switch self {
            case .nonDeterministicOutput:
                "Shape Recovery must produce identical results for identical input."
            case .invalidLabelMap:
                "Shape Recovery produced an invalid label map."
            case .disconnectedRegion(let regionID):
                "Shape Recovery left region \(regionID) disconnected."
            case .regionCountDidNotDecrease:
                "Fragmented interior fixture should reduce region count via Shape Recovery."
            case .shapeRecoveryDidNotExecuteAfterNoise:
                "Shape Recovery must execute immediately after Noise Removal."
            case .silhouetteCollapsed(let regionID):
                "Silhouette region \(regionID) must remain after Shape Recovery."
            case .protectedRegionMerged(let regionID):
                "Protected silhouette / high-importance region \(regionID) was merged."
            case .mergeTargetMissing(let regionID):
                "Shape recovery for \(regionID) is missing a merge target."
            case .fixtureImageCreation:
                "Failed to create Shape Recovery verification fixture image."
            }
        }
    }

    static func run() throws {
        try verifyDeterministicExecution()
        try verifyRepeatedRunsIdentical()
        try verifySilhouettesPreserved()
        try verifyNoDisconnectedRegions()
        try verifyNoInvalidLabelMaps()
        try verifyExecutesAfterNoiseRemoval()
        try verifyRegionCountDecreasesOnFragmentedFixture()
    }

    // MARK: - Suite

    private static func verifyDeterministicExecution() throws {
        let first = try runFragmentedFixture()
        let second = try runFragmentedFixture()
        guard first.labelMap.labels == second.labelMap.labels,
              first.regionCount == second.regionCount,
              first.optimisationReport.paintabilityPipeline.shapeRecoveryReport.records
                == second.optimisationReport.paintabilityPipeline.shapeRecoveryReport.records
        else {
            throw VerificationError.nonDeterministicOutput
        }
    }

    private static func verifyRepeatedRunsIdentical() throws {
        try verifyDeterministicExecution()
    }

    private static func verifySilhouettesPreserved() throws {
        let input = try makeFragmentedInteriorSegmentation()
        let silhouetteID: UInt32 = 1
        guard input.regions.contains(where: { $0.id == silhouetteID }) else {
            throw VerificationError.silhouetteCollapsed(regionID: silhouetteID)
        }

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: input,
                parameters: makeShapeRecoveryFriendlyParameters()
            )
        )

        guard result.regions.contains(where: { $0.id == silhouetteID }) else {
            throw VerificationError.silhouetteCollapsed(regionID: silhouetteID)
        }

        let shape = result.optimisationReport.paintabilityPipeline.shapeRecoveryReport
        for record in shape.records {
            guard record.removedRegionID != silhouetteID else {
                throw VerificationError.protectedRegionMerged(regionID: silhouetteID)
            }
            guard record.visualImportance < ShapeRecoveryPass.maxVisualImportance,
                  record.colourCompatibility >= ShapeRecoveryPass.minMergeCompatibility,
                  record.mergeTargetID != record.removedRegionID
            else {
                throw VerificationError.protectedRegionMerged(regionID: record.removedRegionID)
            }
        }
    }

    private static func verifyNoDisconnectedRegions() throws {
        let result = try runFragmentedFixture()
        for region in result.regions {
            guard isFourConnected(
                labels: result.labelMap.labels,
                width: result.labelMap.width,
                height: result.labelMap.height,
                regionID: region.id
            ) else {
                throw VerificationError.disconnectedRegion(regionID: region.id)
            }
        }
    }

    private static func verifyNoInvalidLabelMaps() throws {
        let result = try runFragmentedFixture()
        let labels = result.labelMap.labels
        guard labels.count == result.labelMap.width * result.labelMap.height else {
            throw VerificationError.invalidLabelMap
        }

        let liveIDs = Set(result.regions.map(\.id))
        for label in labels where label != 0 {
            guard liveIDs.contains(label) else {
                throw VerificationError.invalidLabelMap
            }
        }

        for region in result.regions {
            let count = labels.reduce(0) { $0 + ($1 == region.id ? 1 : 0) }
            guard count == region.pixelCount else {
                throw VerificationError.invalidLabelMap
            }
        }
    }

    private static func verifyExecutesAfterNoiseRemoval() throws {
        let result = try runFragmentedFixture()
        let executions = result.optimisationReport.paintabilityPipeline.executions
        guard executions.count >= 2,
              executions[0].stage == .noiseRemoval,
              executions[0].executed,
              executions[1].stage == .shapeRecovery,
              executions[1].executed
        else {
            throw VerificationError.shapeRecoveryDidNotExecuteAfterNoise
        }
    }

    private static func verifyRegionCountDecreasesOnFragmentedFixture() throws {
        let input = try makeFragmentedInteriorSegmentation()
        let before = input.regionCount
        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: input,
                parameters: makeShapeRecoveryFriendlyParameters()
            )
        )
        let shape = result.optimisationReport.paintabilityPipeline.shapeRecoveryReport
        guard shape.regionsMerged > 0, result.regionCount < before else {
            throw VerificationError.regionCountDidNotDecrease
        }
        for record in shape.records {
            guard record.mergeTargetID != 0 else {
                throw VerificationError.mergeTargetMissing(regionID: record.removedRegionID)
            }
        }
    }

    // MARK: - Fixtures

    private static func runFragmentedFixture() throws -> ColouringOptimisationResult {
        try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: try makeFragmentedInteriorSegmentation(),
                parameters: makeShapeRecoveryFriendlyParameters()
            )
        )
    }

    /// Parameters that leave interior fragments for Shape Recovery (Engine 3 merges little).
    private static func makeShapeRecoveryFriendlyParameters() -> ColouringOptimisationParameters {
        ColouringOptimisationParameters(
            minimumPaintablePixels: 100,
            maximumThinnessRatio: 40,
            minimumCompactness: 0.2,
            minimumSharedBoundaryPixels: 2,
            maximumPaletteDistance: 60,
            minimumMergeScore: 0.95,
            maximumMergesPerPass: 0,
            maximumPasses: 1,
            targetOptimisationQuality: 1.01,
            ruleWeights: ColouringOptimisationParameters.classic.ruleWeights
        )
    }

    /// 14×14 map: distinct silhouette ring (1) around medium similar-colour interior fragments.
    ///
    /// Interior islands are intentionally at/above Noise Removal's absolute ceiling so
    /// Shape Recovery is the stage that consolidates them. Every region is 4-connected.
    private static func makeFragmentedInteriorSegmentation() throws -> SmartSegmentationResult {
        let width = 14
        let height = 14
        let interior: [[UInt32]] = [
            [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
            [1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1],
            [1, 2, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 2, 1],
            [1, 2, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 2, 1],
            [1, 2, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 2, 1],
            [1, 2, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 2, 1],
            [1, 2, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 2, 1],
            [1, 2, 5, 5, 5, 5, 5, 6, 6, 6, 6, 6, 2, 1],
            [1, 2, 5, 5, 5, 5, 5, 6, 6, 6, 6, 6, 2, 1],
            [1, 2, 5, 5, 5, 5, 5, 6, 6, 6, 6, 6, 2, 1],
            [1, 2, 5, 5, 5, 5, 5, 6, 6, 6, 6, 6, 2, 1],
            [1, 2, 5, 5, 5, 5, 5, 7, 7, 7, 7, 7, 2, 1],
            [1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1],
            [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
        ]
        var labels = [UInt32](repeating: 0, count: width * height)
        for y in 0..<height {
            for x in 0..<width {
                labels[y * width + x] = interior[y][x]
            }
        }

        let labelMap = RegionLabelMap(labels: labels, width: width, height: height)

        // Silhouette is strongly distinct; interior fragments are near-identical reds.
        let palette: [PaletteColour] = [
            PaletteColour(index: 1, red: 20, green: 20, blue: 30),
            PaletteColour(index: 2, red: 200, green: 70, blue: 80),
            PaletteColour(index: 3, red: 198, green: 72, blue: 82),
            PaletteColour(index: 4, red: 202, green: 68, blue: 78),
            PaletteColour(index: 5, red: 196, green: 74, blue: 84),
            PaletteColour(index: 6, red: 199, green: 71, blue: 81),
            PaletteColour(index: 7, red: 201, green: 69, blue: 79),
        ]

        let regionIDs: [UInt32] = [1, 2, 3, 4, 5, 6, 7]
        let regions: [PaintableRegion] = regionIDs.map { id in
            makeRegion(id: id, paletteIndex: Int(id), labels: labels, width: width, height: height)
        }

        let (adjacency, regionsWithNeighbours) = RegionAdjacencyGraphBuilder.build(
            labelMap: labelMap,
            regions: regions
        )

        return SmartSegmentationResult(
            labelMap: labelMap,
            regions: regionsWithNeighbours,
            regionCount: regionsWithNeighbours.count,
            adjacencyGraph: adjacency,
            palette: palette,
            quantisedImage: try makeFixtureImage(width: width, height: height),
            statistics: SegmentationStatistics(
                totalRegions: regionsWithNeighbours.count,
                regionsPerPaletteIndex: Dictionary(
                    uniqueKeysWithValues: regionsWithNeighbours.map { ($0.paletteIndex, 1) }
                ),
                smallestRegionPixels: regionsWithNeighbours.map(\.pixelCount).min() ?? 1,
                largestRegionPixels: regionsWithNeighbours.map(\.pixelCount).max() ?? 1
            )
        )
    }

    private static func makeRegion(
        id: UInt32,
        paletteIndex: Int,
        labels: [UInt32],
        width: Int,
        height: Int
    ) -> PaintableRegion {
        var minX = width
        var minY = height
        var maxX = 0
        var maxY = 0
        var count = 0
        var sumX = 0.0
        var sumY = 0.0

        for y in 0..<height {
            for x in 0..<width {
                guard labels[y * width + x] == id else { continue }
                count += 1
                minX = min(minX, x)
                minY = min(minY, y)
                maxX = max(maxX, x)
                maxY = max(maxY, y)
                sumX += Double(x)
                sumY += Double(y)
            }
        }

        return PaintableRegion(
            id: id,
            paletteIndex: paletteIndex,
            pixelCount: count,
            boundingBox: CGRect(
                x: minX,
                y: minY,
                width: max(maxX - minX + 1, 0),
                height: max(maxY - minY + 1, 0)
            ),
            centroid: count > 0
                ? CGPoint(x: sumX / Double(count), y: sumY / Double(count))
                : .zero,
            neighborRegionIDs: []
        )
    }

    private static func isFourConnected(
        labels: [UInt32],
        width: Int,
        height: Int,
        regionID: UInt32
    ) -> Bool {
        var start: Int?
        for (index, label) in labels.enumerated() where label == regionID {
            start = index
            break
        }
        guard let start else { return false }

        var visited = Set<Int>()
        var queue = [start]
        visited.insert(start)
        let offsets = [-1, 1, -width, width]

        while let current = queue.first {
            queue.removeFirst()
            let x = current % width
            let y = current / width
            for offset in offsets {
                let next = current + offset
                guard next >= 0, next < labels.count else { continue }
                let nx = next % width
                let ny = next / width
                guard abs(nx - x) + abs(ny - y) == 1 else { continue }
                guard labels[next] == regionID, !visited.contains(next) else { continue }
                visited.insert(next)
                queue.append(next)
            }
        }

        let total = labels.reduce(0) { $0 + ($1 == regionID ? 1 : 0) }
        return visited.count == total
    }

    private static func makeFixtureImage(width: Int, height: Int) throws -> CGImage {
        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 0, count: height * bytesPerRow)
        for index in 0..<(width * height) {
            let offset = index * 4
            pixels[offset] = 160
            pixels[offset + 1] = 100
            pixels[offset + 2] = 110
            pixels[offset + 3] = 255
        }
        guard let provider = CGDataProvider(data: Data(pixels) as CFData),
              let image = CGImage(
                width: width,
                height: height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: bytesPerRow,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .defaultIntent
              )
        else {
            throw VerificationError.fixtureImageCreation
        }
        return image
    }
}

#endif
