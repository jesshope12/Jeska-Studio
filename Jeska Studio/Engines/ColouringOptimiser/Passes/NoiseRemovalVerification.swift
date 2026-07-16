//
//  NoiseRemovalVerification.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Phase 4.1 verification for the Noise Removal paintability pass.
nonisolated enum NoiseRemovalVerification {
    enum VerificationError: Error, CustomStringConvertible {
        case removedRegionViolatesNoiseRules(regionID: UInt32, size: Int)
        case duplicateRemoval(regionID: UInt32)
        case nonDeterministicOutput
        case invalidLabelMap
        case disconnectedRegion(regionID: UInt32)
        case regionCountDidNotDecrease
        case noisePassDidNotExecute
        case mergeTargetMissing(regionID: UInt32)
        case fixtureImageCreation

        var description: String {
            switch self {
            case .removedRegionViolatesNoiseRules(let regionID, let size):
                "Removed region \(regionID) (size \(size)) does not satisfy conservative noise rules."
            case .duplicateRemoval(let regionID):
                "Region \(regionID) was removed more than once by Noise Removal."
            case .nonDeterministicOutput:
                "Noise Removal must produce identical results for identical input."
            case .invalidLabelMap:
                "Noise Removal produced an invalid label map."
            case .disconnectedRegion(let regionID):
                "Noise Removal left region \(regionID) disconnected."
            case .regionCountDidNotDecrease:
                "Fixture with obvious noise islands should reduce region count."
            case .noisePassDidNotExecute:
                "Noise Removal must execute as the first paintability pass."
            case .mergeTargetMissing(let regionID):
                "Noise removal for \(regionID) is missing a merge target."
            case .fixtureImageCreation:
                "Failed to create Noise Removal verification fixture image."
            }
        }
    }

    static func run() throws {
        try verifyRemovedRegionsSatisfyNoiseRules()
        try verifyNoDuplicateRemovals()
        try verifyDeterministicOutput()
        try verifyRepeatedRunsIdentical()
        try verifyLabelMapValid()
        try verifyNoDisconnectedRegions()
        try verifyRegionCountDecreasesOnNoisyFixture()
        try verifyNoiseIsFirstActivePass()
    }

    // MARK: - Suite

    private static func verifyRemovedRegionsSatisfyNoiseRules() throws {
        let result = try runNoisyFixture()
        let noise = result.optimisationReport.paintabilityPipeline.noiseRemoval
        let maxPixels = NoiseRemovalPass.absoluteMaxNoisePixels

        for record in noise.records {
            guard record.removedRegionSize > 0,
                  record.removedRegionSize <= maxPixels,
                  record.visualImportance < NoiseRemovalPass.maxVisualImportance,
                  record.colourCompatibility > 0,
                  record.mergeTargetID != record.removedRegionID
            else {
                throw VerificationError.removedRegionViolatesNoiseRules(
                    regionID: record.removedRegionID,
                    size: record.removedRegionSize
                )
            }
        }
    }

    private static func verifyNoDuplicateRemovals() throws {
        let result = try runNoisyFixture()
        let ids = result.optimisationReport.paintabilityPipeline.noiseRemoval.records.map(\.removedRegionID)
        let unique = Set(ids)
        guard unique.count == ids.count else {
            let duplicate = ids.first { id in ids.filter { $0 == id }.count > 1 } ?? 0
            throw VerificationError.duplicateRemoval(regionID: duplicate)
        }
    }

    private static func verifyDeterministicOutput() throws {
        let first = try runNoisyFixture()
        let second = try runNoisyFixture()
        guard first.labelMap.labels == second.labelMap.labels,
              first.regionCount == second.regionCount,
              first.optimisationReport.paintabilityPipeline.noiseRemoval.records
                == second.optimisationReport.paintabilityPipeline.noiseRemoval.records
        else {
            throw VerificationError.nonDeterministicOutput
        }
    }

    private static func verifyRepeatedRunsIdentical() throws {
        try verifyDeterministicOutput()
    }

    private static func verifyLabelMapValid() throws {
        let result = try runNoisyFixture()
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

    private static func verifyNoDisconnectedRegions() throws {
        let result = try runNoisyFixture()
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

    private static func verifyRegionCountDecreasesOnNoisyFixture() throws {
        let input = try makeNoisySegmentation()
        let before = input.regionCount
        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: input,
                parameters: makeNoiseFriendlyParameters()
            )
        )
        let noise = result.optimisationReport.paintabilityPipeline.noiseRemoval
        guard result.regionCount < before || noise.mergesPerformed > 0 else {
            throw VerificationError.regionCountDidNotDecrease
        }
        for record in noise.records {
            guard record.mergeTargetID != 0 else {
                throw VerificationError.mergeTargetMissing(regionID: record.removedRegionID)
            }
        }
    }

    private static func verifyNoiseIsFirstActivePass() throws {
        let result = try runNoisyFixture()
        let executions = result.optimisationReport.paintabilityPipeline.executions
        guard let first = executions.first,
              first.stage == .noiseRemoval,
              first.executed
        else {
            throw VerificationError.noisePassDidNotExecute
        }
    }

    // MARK: - Fixtures

    private static func runNoisyFixture() throws -> ColouringOptimisationResult {
        try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: try makeNoisySegmentation(),
                parameters: makeNoiseFriendlyParameters()
            )
        )
    }

    /// Parameters that leave tiny islands for Noise Removal (Engine 3 merges little).
    private static func makeNoiseFriendlyParameters() -> ColouringOptimisationParameters {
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

    /// 8×8 map with three obvious 1-pixel noise islands next to larger blocks.
    private static func makeNoisySegmentation() throws -> SmartSegmentationResult {
        // Layout (IDs):
        // 1 1 1 1 2 2 2 2
        // 1 1 1 1 2 2 2 2
        // 1 1 1 1 2 2 2 2
        // 1 1 1 3 2 2 2 2   ← 3 is 1px noise between 1 and 2
        // 4 4 4 4 5 5 5 5
        // 4 4 4 4 5 5 5 5
        // 4 4 4 6 5 5 5 5   ← 6 is 1px noise
        // 4 4 4 4 5 5 7 5   ← 7 is 1px noise
        let labels: [UInt32] = [
            1, 1, 1, 1, 2, 2, 2, 2,
            1, 1, 1, 1, 2, 2, 2, 2,
            1, 1, 1, 1, 2, 2, 2, 2,
            1, 1, 1, 3, 2, 2, 2, 2,
            4, 4, 4, 4, 5, 5, 5, 5,
            4, 4, 4, 4, 5, 5, 5, 5,
            4, 4, 4, 6, 5, 5, 5, 5,
            4, 4, 4, 4, 5, 5, 7, 5,
        ]
        let width = 8
        let height = 8
        let labelMap = RegionLabelMap(labels: labels, width: width, height: height)
        let palette: [PaletteColour] = [
            PaletteColour(index: 1, red: 200, green: 80, blue: 90),
            PaletteColour(index: 2, red: 195, green: 85, blue: 95),
            PaletteColour(index: 3, red: 198, green: 82, blue: 92),
            PaletteColour(index: 4, red: 40, green: 120, blue: 200),
            PaletteColour(index: 5, red: 45, green: 125, blue: 195),
            PaletteColour(index: 6, red: 42, green: 122, blue: 198),
            PaletteColour(index: 7, red: 48, green: 128, blue: 190),
        ]

        let regions: [PaintableRegion] = [
            makeRegion(id: 1, paletteIndex: 1, labels: labels, width: width, height: height),
            makeRegion(id: 2, paletteIndex: 2, labels: labels, width: width, height: height),
            makeRegion(id: 3, paletteIndex: 3, labels: labels, width: width, height: height),
            makeRegion(id: 4, paletteIndex: 4, labels: labels, width: width, height: height),
            makeRegion(id: 5, paletteIndex: 5, labels: labels, width: width, height: height),
            makeRegion(id: 6, paletteIndex: 6, labels: labels, width: width, height: height),
            makeRegion(id: 7, paletteIndex: 7, labels: labels, width: width, height: height),
        ]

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
                smallestRegionPixels: 1,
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
