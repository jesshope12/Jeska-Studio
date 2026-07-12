//
//  PaintabilityGroupingVerification.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Phase 5.2 verification for the Paintability Grouping segmentation pass.
nonisolated enum PaintabilityGroupingVerification {
    enum VerificationError: Error, CustomStringConvertible {
        case nonDeterministicOutput
        case disconnectedRegion(regionID: UInt32)
        case orphanLabel(label: UInt32)
        case invalidLabelMap
        case silhouetteCollapsed(regionID: UInt32)
        case protectedRegionGrouped(regionID: UInt32)
        case strongEdgeCollapsed(regionID: UInt32)
        case regionCountDidNotDecrease(detail: String)
        case groupingPassDidNotExecute
        case fixtureImageCreation

        var description: String {
            switch self {
            case .nonDeterministicOutput:
                "Paintability Grouping must produce identical results for identical input."
            case .disconnectedRegion(let regionID):
                "Paintability Grouping left region \(regionID) disconnected."
            case .orphanLabel(let label):
                "Paintability Grouping left orphan label \(label) with no region metadata."
            case .invalidLabelMap:
                "Paintability Grouping produced an invalid label map."
            case .silhouetteCollapsed(let regionID):
                "Protected silhouette region \(regionID) must remain after Paintability Grouping."
            case .protectedRegionGrouped(let regionID):
                "Protected silhouette / high-importance region \(regionID) was grouped."
            case .strongEdgeCollapsed(let regionID):
                "Strong-edge / high-contrast feature region \(regionID) must remain."
            case .regionCountDidNotDecrease(let detail):
                "Photographic shading fixture should reduce region count via Paintability Grouping. \(detail)"
            case .groupingPassDidNotExecute:
                "Paintability Grouping must execute as the second segmentation pipeline pass."
            case .fixtureImageCreation:
                "Failed to create Paintability Grouping verification fixture image."
            }
        }
    }

    static func run() throws {
        try verifyDeterministicOutput()
        try verifyRepeatedRunsIdentical()
        try verifyValidConnectivity()
        try verifyNoOrphanRegions()
        try verifySilhouettesPreserved()
        try verifyStrongEdgesPreserved()
        try verifyRegionCountReducedOnPhotographicFixture()
        try verifyGroupingIsSecondPass()
    }

    // MARK: - Suite

    private static func verifyDeterministicOutput() throws {
        let first = try runPhotographicFixture()
        let second = try runPhotographicFixture()
        guard first.labelMap.labels == second.labelMap.labels,
              first.regionCount == second.regionCount,
              first.paintabilitySegmentationPipeline.paintabilityGroupingReport.records
                == second.paintabilitySegmentationPipeline.paintabilityGroupingReport.records
        else {
            throw VerificationError.nonDeterministicOutput
        }
    }

    private static func verifyRepeatedRunsIdentical() throws {
        try verifyDeterministicOutput()
    }

    private static func verifyValidConnectivity() throws {
        let result = try runPhotographicFixture()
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

    private static func verifyNoOrphanRegions() throws {
        let result = try runPhotographicFixture()
        let labels = result.labelMap.labels
        guard labels.count == result.labelMap.width * result.labelMap.height else {
            throw VerificationError.invalidLabelMap
        }

        let liveIDs = Set(result.regions.map(\.id))
        for label in labels where label != 0 {
            guard liveIDs.contains(label) else {
                throw VerificationError.orphanLabel(label: label)
            }
        }

        for region in result.regions {
            let count = labels.reduce(0) { $0 + ($1 == region.id ? 1 : 0) }
            guard count == region.pixelCount else {
                throw VerificationError.invalidLabelMap
            }
        }
    }

    private static func verifySilhouettesPreserved() throws {
        let input = try makePhotographicShadingLabelling()
        let silhouetteID: UInt32 = 1
        let result = try runPipeline(on: input)

        guard result.regions.contains(where: { $0.id == silhouetteID }) else {
            throw VerificationError.silhouetteCollapsed(regionID: silhouetteID)
        }

        let grouping = result.report.paintabilityGroupingReport
        for record in grouping.records {
            guard record.removedRegionID != silhouetteID else {
                throw VerificationError.protectedRegionGrouped(regionID: silhouetteID)
            }
            guard record.visualImportance < PaintabilityGroupingPass.maxVisualImportance,
                  record.colourCompatibility >= PaintabilityGroupingPass.minMergeCompatibility,
                  record.groupedRegionSize > 0,
                  record.mergeTargetID != record.removedRegionID
            else {
                throw VerificationError.protectedRegionGrouped(regionID: record.removedRegionID)
            }
        }
    }

    private static func verifyStrongEdgesPreserved() throws {
        let input = try makePhotographicShadingLabelling()
        let eyeID: UInt32 = 5
        let shadowID: UInt32 = 6
        let result = try runPipeline(on: input)

        for protectedID in [eyeID, shadowID] {
            guard result.regions.contains(where: { $0.id == protectedID }) else {
                throw VerificationError.strongEdgeCollapsed(regionID: protectedID)
            }
        }

        let grouping = result.report.paintabilityGroupingReport
        for record in grouping.records {
            guard record.removedRegionID != eyeID,
                  record.removedRegionID != shadowID
            else {
                throw VerificationError.strongEdgeCollapsed(regionID: record.removedRegionID)
            }
        }
    }

    private static func verifyRegionCountReducedOnPhotographicFixture() throws {
        let input = try makePhotographicShadingLabelling()
        let before = input.regionCount
        let result = try runPipeline(on: input)
        let grouping = result.report.paintabilityGroupingReport
        guard grouping.successfulGroups > 0, result.regionCount < before else {
            throw VerificationError.regionCountDidNotDecrease(
                detail: "before=\(before) after=\(result.regionCount) candidates=\(grouping.candidatesFound) groups=\(grouping.successfulGroups) sizes=\(input.regions.map { "\($0.id):\($0.pixelCount)" }) records=\(grouping.records)"
            )
        }
    }

    private static func verifyGroupingIsSecondPass() throws {
        let result = try runPhotographicFixture()
        let executions = result.paintabilitySegmentationPipeline.executions
        guard executions.count >= 2,
              executions[1].stage == .paintabilityGrouping,
              executions[1].executed
        else {
            throw VerificationError.groupingPassDidNotExecute
        }
    }

    // MARK: - Fixtures

    private static func runPhotographicFixture() throws -> SmartSegmentationResult {
        let labelling = try makePhotographicShadingLabelling()
        let pipeline = try runPipeline(on: labelling)
        let (adjacency, regions) = RegionAdjacencyGraphBuilder.build(
            labelMap: pipeline.labelMap,
            regions: pipeline.regions
        )
        return SmartSegmentationResult(
            labelMap: pipeline.labelMap,
            regions: regions,
            regionCount: pipeline.regionCount,
            adjacencyGraph: adjacency,
            palette: labelling.palette,
            quantisedImage: labelling.quantisedImage,
            statistics: SegmentationStatistics(
                totalRegions: regions.count,
                regionsPerPaletteIndex: Dictionary(
                    uniqueKeysWithValues: regions.map { ($0.paletteIndex, 1) }
                ),
                smallestRegionPixels: regions.map(\.pixelCount).min() ?? 0,
                largestRegionPixels: regions.map(\.pixelCount).max() ?? 0
            ),
            paintabilitySegmentationPipeline: pipeline.report
        )
    }

    private static func runPipeline(
        on state: PaintabilitySegmentationState
    ) throws -> PaintabilitySegmentationState {
        try PaintabilitySegmentationPipeline.run(state: state)
    }

    /// Silhouette (1) around soft shading fragments (2–4) plus protected eye (5)
    /// and strong shadow (6). Regions 3/4 should group into the larger skin field (2).
    private static func makePhotographicShadingLabelling() throws -> PaintabilitySegmentationState {
        let width = 14
        let height = 14
        // Layout legend:
        // 1 = silhouette ring
        // 2 = large skin field (left) — merge target only (> absoluteMaxPixels)
        // 3 = soft skin shade — groups into 2
        // 4 = soft skin shade — groups into 2/3
        // 5 = eye / high-contrast feature — protected (embedded in field 2)
        // 6 = strong shadow strip — protected
        let interior: [[UInt32]] = [
            [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
            [1, 2, 2, 2, 2, 2, 2, 3, 3, 4, 4, 6, 6, 1],
            [1, 2, 2, 2, 2, 2, 2, 3, 3, 4, 4, 6, 6, 1],
            [1, 2, 2, 2, 2, 2, 2, 3, 3, 4, 4, 6, 6, 1],
            [1, 2, 2, 2, 5, 5, 2, 3, 3, 4, 4, 6, 6, 1],
            [1, 2, 2, 2, 5, 5, 2, 3, 3, 4, 4, 6, 6, 1],
            [1, 2, 2, 2, 2, 2, 2, 3, 3, 4, 4, 6, 6, 1],
            [1, 2, 2, 2, 2, 2, 2, 3, 3, 4, 4, 6, 6, 1],
            [1, 2, 2, 2, 2, 2, 2, 3, 3, 4, 4, 6, 6, 1],
            [1, 2, 2, 2, 2, 2, 2, 3, 3, 4, 4, 6, 6, 1],
            [1, 2, 2, 2, 2, 2, 2, 3, 3, 4, 4, 6, 6, 1],
            [1, 2, 2, 2, 2, 2, 2, 3, 3, 4, 4, 6, 6, 1],
            [1, 2, 2, 2, 2, 2, 2, 3, 3, 4, 4, 6, 6, 1],
            [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
        ]
        var labels = [UInt32](repeating: 0, count: width * height)
        for y in 0..<height {
            for x in 0..<width {
                labels[y * width + x] = interior[y][x]
            }
        }

        let labelMap = RegionLabelMap(labels: labels, width: width, height: height)
        let palette: [PaletteColour] = [
            PaletteColour(index: 1, red: 20, green: 20, blue: 30),
            PaletteColour(index: 2, red: 210, green: 170, blue: 150),
            PaletteColour(index: 3, red: 205, green: 165, blue: 145),
            PaletteColour(index: 4, red: 208, green: 168, blue: 148),
            PaletteColour(index: 5, red: 35, green: 25, blue: 25),
            PaletteColour(index: 6, red: 70, green: 40, blue: 35),
        ]

        let regionIDs: [UInt32] = [1, 2, 3, 4, 5, 6]
        let regions: [PaintableRegion] = regionIDs.map { id in
            makeRegion(id: id, paletteIndex: Int(id), labels: labels, width: width, height: height)
        }

        return PaintabilitySegmentationState(
            labelMap: labelMap,
            regions: regions,
            regionCount: regions.count,
            palette: palette,
            quantisedImage: try makeFixtureImage(width: width, height: height),
            parameters: SmartSegmentationParameters()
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
            pixels[offset] = 180
            pixels[offset + 1] = 140
            pixels[offset + 2] = 130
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
