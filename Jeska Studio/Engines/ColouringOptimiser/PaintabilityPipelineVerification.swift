//
//  PaintabilityPipelineVerification.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Phase 4.0 / 4.1 / 4.2 verification for the paintability pipeline.
///
/// Confirms pass execution order. Noise Removal and Shape Recovery behavioural
/// checks live in their dedicated verification types. Remaining passes stay
/// identity transforms.
nonisolated enum PaintabilityPipelineVerification {
    enum VerificationError: Error, CustomStringConvertible {
        case passDidNotExecute(stage: PaintabilityPipelineStage)
        case passExecutedMoreThanOnce(stage: PaintabilityPipelineStage)
        case executionOrderIncorrect(actual: [PaintabilityPipelineStage])
        case identityPassMutatedState(stage: PaintabilityPipelineStage)
        case nonDeterministicPipeline
        case totalTimeMismatch(total: TimeInterval, sum: TimeInterval)
        case engineMissingPipelineDiagnostics
        case fixtureImageCreation

        var description: String {
            switch self {
            case .passDidNotExecute(let stage):
                "Paintability pipeline pass \(stage) must execute exactly once."
            case .passExecutedMoreThanOnce(let stage):
                "Paintability pipeline pass \(stage) executed more than once."
            case .executionOrderIncorrect(let actual):
                "Paintability pipeline execution order must be deterministic; got \(actual)."
            case .identityPassMutatedState(let stage):
                "Identity paintability pass \(stage) must not mutate geometry."
            case .nonDeterministicPipeline:
                "Repeated paintability pipeline runs must produce identical results."
            case .totalTimeMismatch(let total, let sum):
                "Total pipeline time (\(total)) must equal the sum of pass times (\(sum))."
            case .engineMissingPipelineDiagnostics:
                "ColouringOptimiserEngine must record paintability pipeline diagnostics."
            case .fixtureImageCreation:
                "Failed to create paintability pipeline verification fixture image."
            }
        }
    }

    static func run() throws {
        try verifyEveryPassExecutesExactlyOnce()
        try verifyExecutionOrderIsDeterministic()
        try verifyIdentityPassesDoNotMutate()
        try verifyRepeatedRunsIdentical()
        try verifyTotalEqualsSumOfPassTimes()
        try verifyEngineRunsPipeline()
        try NoiseRemovalVerification.run()
        try ShapeRecoveryVerification.run()
    }

    // MARK: - Suite

    private static func verifyEveryPassExecutesExactlyOnce() throws {
        let output = try PaintabilityPipeline.run(state: try makeSampleState())
        let pipeline = output.report.paintabilityPipeline

        guard pipeline.executions.count == PaintabilityPipelineStage.allCases.count else {
            throw VerificationError.passExecutedMoreThanOnce(stage: .noiseRemoval)
        }

        for stage in PaintabilityPipelineStage.allCases {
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
        let expected = PaintabilityPipelineStage.allCases
        let first = try PaintabilityPipeline.run(state: try makeSampleState())
        let second = try PaintabilityPipeline.run(state: try makeSampleState())

        let firstOrder = first.report.paintabilityPipeline.executions.map(\.stage)
        let secondOrder = second.report.paintabilityPipeline.executions.map(\.stage)

        guard firstOrder == expected else {
            throw VerificationError.executionOrderIncorrect(actual: firstOrder)
        }
        guard secondOrder == expected else {
            throw VerificationError.executionOrderIncorrect(actual: secondOrder)
        }
    }

    private static func verifyIdentityPassesDoNotMutate() throws {
        let state = try makeSampleState()
        let identityPasses: [(PaintabilityPipelineStage, any PaintabilityOptimisationPass)] = [
            (.paintability, PaintabilityPass()),
            (.difficultyAdjustment, DifficultyAdjustmentPass()),
        ]

        for (stage, pass) in identityPasses {
            let output = try pass.process(state)
            guard output.labelMap.labels == state.labelMap.labels,
                  output.regionCount == state.regionCount,
                  output.regions.map(\.id) == state.regions.map(\.id)
            else {
                throw VerificationError.identityPassMutatedState(stage: stage)
            }
        }
    }

    private static func verifyRepeatedRunsIdentical() throws {
        let first = try PaintabilityPipeline.run(state: try makeSampleState())
        let second = try PaintabilityPipeline.run(state: try makeSampleState())

        guard first.labelMap.labels == second.labelMap.labels,
              first.regionCount == second.regionCount,
              first.report.paintabilityPipeline.noiseRemoval.records
                == second.report.paintabilityPipeline.noiseRemoval.records,
              first.report.paintabilityPipeline.shapeRecoveryReport.records
                == second.report.paintabilityPipeline.shapeRecoveryReport.records,
              first.report.paintabilityPipeline.executions.map(\.stage)
                == second.report.paintabilityPipeline.executions.map(\.stage)
        else {
            throw VerificationError.nonDeterministicPipeline
        }
    }

    private static func verifyTotalEqualsSumOfPassTimes() throws {
        let output = try PaintabilityPipeline.run(state: try makeSampleState())
        let pipeline = output.report.paintabilityPipeline
        let sum = pipeline.sumOfPassSeconds

        guard abs(pipeline.totalSeconds - sum) < 0.000_000_1 else {
            throw VerificationError.totalTimeMismatch(
                total: pipeline.totalSeconds,
                sum: sum
            )
        }
    }

    private static func verifyEngineRunsPipeline() throws {
        let result = try runEngineFixture()
        let pipeline = result.optimisationReport.paintabilityPipeline

        guard pipeline.executions.count == PaintabilityPipelineStage.allCases.count,
              pipeline.executions.allSatisfy(\.executed)
        else {
            throw VerificationError.engineMissingPipelineDiagnostics
        }

        let order = pipeline.executions.map(\.stage)
        guard order == PaintabilityPipelineStage.allCases else {
            throw VerificationError.executionOrderIncorrect(actual: order)
        }
    }

    // MARK: - Fixtures

    private static func makeSampleState() throws -> PaintabilityPipelineState {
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
        let adjacency = RegionAdjacencyGraph(edges: [
            RegionAdjacencyEdge(regionA: 1, regionB: 2, sharedBoundaryLength: 2),
            RegionAdjacencyEdge(regionA: 1, regionB: 3, sharedBoundaryLength: 2),
            RegionAdjacencyEdge(regionA: 2, regionB: 4, sharedBoundaryLength: 2),
            RegionAdjacencyEdge(regionA: 3, regionB: 4, sharedBoundaryLength: 2),
        ])
        let segmentation = SmartSegmentationResult(
            labelMap: labelMap,
            regions: regions,
            regionCount: 4,
            adjacencyGraph: adjacency,
            palette: palette,
            quantisedImage: try makeFixtureImage(width: 4, height: 4),
            statistics: SegmentationStatistics(
                totalRegions: 4,
                regionsPerPaletteIndex: [1: 1, 2: 1, 3: 1, 4: 1],
                smallestRegionPixels: 4,
                largestRegionPixels: 4
            )
        )
        let report = OptimisationReport(
            mergesApplied: [],
            passesCompleted: 0,
            regionsBefore: 4,
            regionsAfter: 4,
            stopReason: .noMergeCandidates
        )
        return PaintabilityPipelineState(
            segmentation: segmentation,
            report: report,
            parameters: ColouringOptimisationParameters.preset(for: .classic),
            importanceCache: nil
        )
    }

    private static func runEngineFixture() throws -> ColouringOptimisationResult {
        let state = try makeSampleState()
        return try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: SmartSegmentationResult(
                    labelMap: state.labelMap,
                    regions: state.regions,
                    regionCount: state.regionCount,
                    adjacencyGraph: state.adjacencyGraph,
                    palette: state.palette,
                    quantisedImage: state.quantisedImage,
                    statistics: state.statistics
                ),
                parameters: state.parameters
            )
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
        for index in 0..<(width * height) {
            let offset = index * 4
            pixels[offset] = 180
            pixels[offset + 1] = 90
            pixels[offset + 2] = 100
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
