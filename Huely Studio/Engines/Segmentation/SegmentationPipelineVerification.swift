//
//  SegmentationPipelineVerification.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Phase 5.0 verification for the paintability segmentation pipeline scaffold.
///
/// Confirms pass execution order, identity behaviour, and that labelling geometry
/// remains unchanged. Behavioural texture / grouping work belongs to later phases.
nonisolated enum SegmentationPipelineVerification {
    enum VerificationError: Error, CustomStringConvertible {
        case passDidNotExecute(stage: PaintabilitySegmentationStage)
        case passExecutedMoreThanOnce(stage: PaintabilitySegmentationStage)
        case executionOrderIncorrect(actual: [PaintabilitySegmentationStage])
        case identityPassMutatedState(stage: PaintabilitySegmentationStage)
        case labelMapChanged
        case regionCountChanged(before: Int, after: Int)
        case nonDeterministicPipeline
        case totalTimeMismatch(total: TimeInterval, sum: TimeInterval)
        case engineMissingPipelineDiagnostics
        case fixtureImageCreation

        var description: String {
            switch self {
            case .passDidNotExecute(let stage):
                "Segmentation pipeline pass \(stage) must execute exactly once."
            case .passExecutedMoreThanOnce(let stage):
                "Segmentation pipeline pass \(stage) executed more than once."
            case .executionOrderIncorrect(let actual):
                "Segmentation pipeline execution order must be deterministic; got \(actual)."
            case .identityPassMutatedState(let stage):
                "Identity segmentation pass \(stage) must not mutate labelling."
            case .labelMapChanged:
                "Segmentation pipeline must leave the label map unchanged in Phase 5.0."
            case .regionCountChanged(let before, let after):
                "Segmentation pipeline must leave region count unchanged (\(before) → \(after))."
            case .nonDeterministicPipeline:
                "Repeated segmentation pipeline runs must produce identical results."
            case .totalTimeMismatch(let total, let sum):
                "Total pipeline time (\(total)) must equal the sum of pass times (\(sum))."
            case .engineMissingPipelineDiagnostics:
                "ConnectedComponentSmartSegmentationEngine must record segmentation pipeline diagnostics."
            case .fixtureImageCreation:
                "Failed to create segmentation pipeline verification fixture image."
            }
        }
    }

    static func run() throws {
        try verifyEveryPassExecutesExactlyOnce()
        try verifyExecutionOrderIsDeterministic()
        try verifyIdentityPassesDoNotMutate()
        try verifyLabelMapUnchanged()
        try verifyRegionCountUnchanged()
        try verifyRepeatedRunsIdentical()
        try verifyTotalEqualsSumOfPassTimes()
        try verifyEngineRunsPipeline()
    }

    // MARK: - Suite

    private static func verifyEveryPassExecutesExactlyOnce() throws {
        let output = try PaintabilitySegmentationPipeline.run(state: try makeSampleState())
        let pipeline = output.report

        guard pipeline.executions.count == PaintabilitySegmentationStage.allCases.count else {
            throw VerificationError.passExecutedMoreThanOnce(stage: .textureSimplification)
        }

        for stage in PaintabilitySegmentationStage.allCases {
            let matches = pipeline.executions.filter { $0.stage == stage }
            guard matches.count == 1 else {
                if matches.isEmpty {
                    throw VerificationError.passDidNotExecute(stage: stage)
                }
                throw VerificationError.passExecutedMoreThanOnce(stage: stage)
            }
            guard matches[0].executed else {
                throw VerificationError.passDidNotExecute(stage: stage)
            }
        }
    }

    private static func verifyExecutionOrderIsDeterministic() throws {
        let expected = PaintabilitySegmentationStage.allCases
        let first = try PaintabilitySegmentationPipeline.run(state: try makeSampleState())
        let second = try PaintabilitySegmentationPipeline.run(state: try makeSampleState())

        let firstOrder = first.report.executions.map(\.stage)
        let secondOrder = second.report.executions.map(\.stage)

        guard firstOrder == expected else {
            throw VerificationError.executionOrderIncorrect(actual: firstOrder)
        }
        guard secondOrder == expected else {
            throw VerificationError.executionOrderIncorrect(actual: secondOrder)
        }
    }

    private static func verifyIdentityPassesDoNotMutate() throws {
        let state = try makeSampleState()
        let identityPasses: [(PaintabilitySegmentationStage, any PaintabilitySegmentationPass)] = [
            (.textureSimplification, TextureSimplificationPass()),
            (.paintabilityGrouping, PaintabilityGroupingPass()),
            (.silhouetteProtection, SilhouetteProtectionPass()),
        ]

        for (stage, pass) in identityPasses {
            let output = try pass.process(state)
            guard output.labelMap.labels == state.labelMap.labels,
                  output.regionCount == state.regionCount,
                  output.regions.map(\.id) == state.regions.map(\.id),
                  output.regions.map(\.pixelCount) == state.regions.map(\.pixelCount)
            else {
                throw VerificationError.identityPassMutatedState(stage: stage)
            }
        }
    }

    private static func verifyLabelMapUnchanged() throws {
        let state = try makeSampleState()
        let output = try PaintabilitySegmentationPipeline.run(state: state)
        guard output.labelMap.labels == state.labelMap.labels else {
            throw VerificationError.labelMapChanged
        }
    }

    private static func verifyRegionCountUnchanged() throws {
        let state = try makeSampleState()
        let output = try PaintabilitySegmentationPipeline.run(state: state)
        guard output.regionCount == state.regionCount else {
            throw VerificationError.regionCountChanged(
                before: state.regionCount,
                after: output.regionCount
            )
        }
    }

    private static func verifyRepeatedRunsIdentical() throws {
        let first = try PaintabilitySegmentationPipeline.run(state: try makeSampleState())
        let second = try PaintabilitySegmentationPipeline.run(state: try makeSampleState())

        guard first.labelMap.labels == second.labelMap.labels,
              first.regionCount == second.regionCount,
              first.regions.map(\.id) == second.regions.map(\.id),
              first.report.executions.map(\.stage) == second.report.executions.map(\.stage)
        else {
            throw VerificationError.nonDeterministicPipeline
        }
    }

    private static func verifyTotalEqualsSumOfPassTimes() throws {
        let output = try PaintabilitySegmentationPipeline.run(state: try makeSampleState())
        let pipeline = output.report
        let sum = pipeline.sumOfPassSeconds

        guard abs(pipeline.totalSeconds - sum) < 0.000_000_1 else {
            throw VerificationError.totalTimeMismatch(
                total: pipeline.totalSeconds,
                sum: sum
            )
        }
    }

    private static func verifyEngineRunsPipeline() throws {
        let first = try runEngineFixture()
        let second = try runEngineFixture()
        let pipeline = first.paintabilitySegmentationPipeline

        guard pipeline.executions.count == PaintabilitySegmentationStage.allCases.count,
              pipeline.executions.allSatisfy(\.executed)
        else {
            throw VerificationError.engineMissingPipelineDiagnostics
        }

        let order = pipeline.executions.map(\.stage)
        guard order == PaintabilitySegmentationStage.allCases else {
            throw VerificationError.executionOrderIncorrect(actual: order)
        }

        // Engine output must remain deterministic with the identity scaffold.
        guard first.labelMap.labels == second.labelMap.labels,
              first.regionCount == second.regionCount,
              first.regions.map(\.id) == second.regions.map(\.id)
        else {
            throw VerificationError.nonDeterministicPipeline
        }
    }

    // MARK: - Fixtures

    private static func makeSampleState() throws -> PaintabilitySegmentationState {
        let labels: [UInt32] = [
            1, 1, 2, 2,
            1, 1, 2, 2,
            3, 3, 4, 4,
            3, 3, 4, 4,
        ]
        let labelMap = RegionLabelMap(labels: labels, width: 4, height: 4)
        let palette: [PaletteColour] = [
            PaletteColour(index: 1, red: 200, green: 80, blue: 90),
            PaletteColour(index: 2, red: 190, green: 85, blue: 95),
            PaletteColour(index: 3, red: 40, green: 120, blue: 200),
            PaletteColour(index: 4, red: 45, green: 125, blue: 195),
        ]
        let regions: [PaintableRegion] = [
            makeRegion(id: 1, paletteIndex: 1, pixelCount: 4, box: CGRect(x: 0, y: 0, width: 2, height: 2)),
            makeRegion(id: 2, paletteIndex: 2, pixelCount: 4, box: CGRect(x: 2, y: 0, width: 2, height: 2)),
            makeRegion(id: 3, paletteIndex: 3, pixelCount: 4, box: CGRect(x: 0, y: 2, width: 2, height: 2)),
            makeRegion(id: 4, paletteIndex: 4, pixelCount: 4, box: CGRect(x: 2, y: 2, width: 2, height: 2)),
        ]
        return PaintabilitySegmentationState(
            labelMap: labelMap,
            regions: regions,
            regionCount: 4,
            palette: palette,
            quantisedImage: try makeFixtureImage(width: 4, height: 4),
            parameters: SmartSegmentationParameters()
        )
    }

    private static func runEngineFixture() throws -> SmartSegmentationResult {
        let palette: [PaletteColour] = [
            PaletteColour(index: 1, red: 200, green: 80, blue: 90),
            PaletteColour(index: 2, red: 190, green: 85, blue: 95),
            PaletteColour(index: 3, red: 40, green: 120, blue: 200),
            PaletteColour(index: 4, red: 45, green: 125, blue: 195),
        ]
        let image = try makeFixtureImage(width: 4, height: 4)
        let quantisation = ColourQuantisationResult(
            quantisedImage: image,
            palette: palette,
            colourCount: palette.count
        )
        return try ConnectedComponentSmartSegmentationEngine().process(
            SmartSegmentationInput(quantisationResult: quantisation)
        )
    }

    private static func makeRegion(
        id: UInt32,
        paletteIndex: Int,
        pixelCount: Int,
        box: CGRect
    ) -> PaintableRegion {
        PaintableRegion(
            id: id,
            paletteIndex: paletteIndex,
            pixelCount: pixelCount,
            boundingBox: box,
            centroid: CGPoint(x: box.midX, y: box.midY),
            neighborRegionIDs: []
        )
    }

    private static func makeFixtureImage(width: Int, height: Int) throws -> CGImage {
        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 0, count: height * bytesPerRow)
        // 2×2 colour blocks matching palette indices 1–4 (approximate RGB).
        let colours: [(UInt8, UInt8, UInt8)] = [
            (200, 80, 90),
            (190, 85, 95),
            (40, 120, 200),
            (45, 125, 195),
        ]
        for y in 0..<height {
            for x in 0..<width {
                let colourIndex = (y < height / 2 ? 0 : 2) + (x < width / 2 ? 0 : 1)
                let colour = colours[colourIndex]
                let offset = (y * width + x) * 4
                pixels[offset] = colour.0
                pixels[offset + 1] = colour.1
                pixels[offset + 2] = colour.2
                pixels[offset + 3] = 255
            }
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
