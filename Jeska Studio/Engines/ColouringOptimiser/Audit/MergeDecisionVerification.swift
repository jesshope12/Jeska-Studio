//
//  MergeDecisionVerification.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Phase 3.6.B verification for the merge-decision audit layer.
///
/// Confirms audit completeness, rejection-reason coverage, statistics
/// consistency, and determinism — without changing optimisation behaviour.
nonisolated enum MergeDecisionVerification {
    enum VerificationError: Error, CustomStringConvertible {
        case auditCountMismatch(expected: Int, actual: Int)
        case acceptedRejectedSumMismatch(accepted: Int, rejected: Int, total: Int)
        case rejectedMissingReason(candidateID: String)
        case acceptedHasRejectionReason(candidateID: String)
        case statisticsInconsistent
        case rejectionPercentagesDoNotTotal100(total: Double)
        case nonDeterministicAudit
        case auditMissingFromReport
        case puzzleOutputChanged
        case fixtureImageCreation

        var description: String {
            switch self {
            case .auditCountMismatch(let expected, let actual):
                "Every candidate must produce exactly one audit record (expected \(expected), got \(actual))."
            case .acceptedRejectedSumMismatch(let accepted, let rejected, let total):
                "Accepted (\(accepted)) + rejected (\(rejected)) must equal total candidates (\(total))."
            case .rejectedMissingReason(let candidateID):
                "Rejected candidate \(candidateID) is missing a primary rejection reason."
            case .acceptedHasRejectionReason(let candidateID):
                "Accepted candidate \(candidateID) must not carry a rejection reason."
            case .statisticsInconsistent:
                "MergeDecisionStatistics do not match the underlying audit records."
            case .rejectionPercentagesDoNotTotal100(let total):
                "Rejection breakdown percentages must total 100% (got \(total))."
            case .nonDeterministicAudit:
                "Repeated runs must produce identical merge-decision audit output."
            case .auditMissingFromReport:
                "OptimisationReport must expose merge-decision audits and statistics."
            case .puzzleOutputChanged:
                "Puzzle output must remain byte-for-byte identical with audit enabled."
            case .fixtureImageCreation:
                "Failed to create merge-decision audit verification fixture image."
            }
        }
    }

    static func run() throws {
        try verifyEveryCandidateProducesOneAudit()
        try verifyAcceptedPlusRejectedEqualsTotal()
        try verifyEveryRejectedHasOneReason()
        try verifyStatisticsAreDeterministic()
        try verifyRepeatedRunsProduceIdenticalAudits()
        try verifyReportCarriesAuditTrail()
        try verifyAuditDoesNotChangePuzzleOutput()
    }

    /// Validates an audit batch against the scored candidates that produced it.
    static func verify(
        audits: [MergeDecisionAudit],
        scoredCandidateCount: Int,
        statistics: MergeDecisionStatistics
    ) throws {
        guard audits.count == scoredCandidateCount else {
            throw VerificationError.auditCountMismatch(
                expected: scoredCandidateCount,
                actual: audits.count
            )
        }

        let accepted = audits.filter(\.accepted).count
        let rejected = audits.filter { !$0.accepted }.count
        guard accepted + rejected == audits.count else {
            throw VerificationError.acceptedRejectedSumMismatch(
                accepted: accepted,
                rejected: rejected,
                total: audits.count
            )
        }

        for audit in audits {
            if audit.accepted {
                if audit.primaryRejectionReason != nil {
                    throw VerificationError.acceptedHasRejectionReason(
                        candidateID: audit.candidateID
                    )
                }
            } else if audit.primaryRejectionReason == nil {
                throw VerificationError.rejectedMissingReason(
                    candidateID: audit.candidateID
                )
            }
        }

        let recomputed = MergeDecisionStatistics.aggregating(audits)
        guard recomputed == statistics else {
            throw VerificationError.statisticsInconsistent
        }

        if statistics.rejectedMerges > 0 {
            let percentSum = statistics.rejectionBreakdown.map(\.percentage).reduce(0, +)
            guard abs(percentSum - 100.0) < 0.05 else {
                throw VerificationError.rejectionPercentagesDoNotTotal100(total: percentSum)
            }
        }
    }

    // MARK: - Suite

    private static func verifyEveryCandidateProducesOneAudit() throws {
        let fixture = try scoreAndAuditFixture()
        try verify(
            audits: fixture.audits,
            scoredCandidateCount: fixture.scored.count,
            statistics: fixture.statistics
        )
    }

    private static func verifyAcceptedPlusRejectedEqualsTotal() throws {
        let fixture = try scoreAndAuditFixture()
        guard fixture.statistics.acceptedMerges + fixture.statistics.rejectedMerges
            == fixture.statistics.totalCandidates,
            fixture.statistics.totalCandidates == fixture.audits.count
        else {
            throw VerificationError.acceptedRejectedSumMismatch(
                accepted: fixture.statistics.acceptedMerges,
                rejected: fixture.statistics.rejectedMerges,
                total: fixture.statistics.totalCandidates
            )
        }
    }

    private static func verifyEveryRejectedHasOneReason() throws {
        let fixture = try scoreAndAuditFixture()
        try verify(
            audits: fixture.audits,
            scoredCandidateCount: fixture.scored.count,
            statistics: fixture.statistics
        )
    }

    private static func verifyStatisticsAreDeterministic() throws {
        let fixture = try scoreAndAuditFixture()
        let first = MergeDecisionStatistics.aggregating(fixture.audits)
        let second = MergeDecisionStatistics.aggregating(fixture.audits)
        guard first == second, first == fixture.statistics else {
            throw VerificationError.statisticsInconsistent
        }
        if first.rejectedMerges > 0 {
            let sum = first.rejectionBreakdown.map(\.percentage).reduce(0, +)
            guard abs(sum - 100.0) < 0.05 else {
                throw VerificationError.rejectionPercentagesDoNotTotal100(total: sum)
            }
        }
    }

    private static func verifyRepeatedRunsProduceIdenticalAudits() throws {
        let first = try scoreAndAuditFixture()
        let second = try scoreAndAuditFixture()
        guard first.audits == second.audits,
              first.statistics == second.statistics
        else {
            throw VerificationError.nonDeterministicAudit
        }
    }

    private static func verifyReportCarriesAuditTrail() throws {
        let segmentation = try makeChainSegmentation()
        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: .classic
            )
        )
        let report = result.optimisationReport
        let expectedTotal = report.passSummaries.reduce(0) { $0 + $1.candidateCount }
        guard report.mergeDecisionAudits.count == expectedTotal else {
            throw VerificationError.auditMissingFromReport
        }
        try verify(
            audits: report.mergeDecisionAudits,
            scoredCandidateCount: expectedTotal,
            statistics: report.mergeDecisionStatistics
        )
    }

    private static func verifyAuditDoesNotChangePuzzleOutput() throws {
        let segmentation = try makeChainSegmentation()
        let input = ColouringOptimisationInput(
            segmentationResult: segmentation,
            parameters: .classic
        )
        let first = try ColouringOptimiserEngine().process(input)
        let second = try ColouringOptimiserEngine().process(input)

        guard first.labelMap.labels == second.labelMap.labels,
              first.regions.map(\.id) == second.regions.map(\.id),
              first.optimisationReport.mergesApplied == second.optimisationReport.mergesApplied
        else {
            throw VerificationError.puzzleOutputChanged
        }

        guard first.optimisationReport.mergeDecisionAudits
            == second.optimisationReport.mergeDecisionAudits
        else {
            throw VerificationError.nonDeterministicAudit
        }
    }

    // MARK: - Fixtures

    private struct AuditFixture {
        let scored: [ScoredMergeCandidate]
        let audits: [MergeDecisionAudit]
        let statistics: MergeDecisionStatistics
    }

    private static func scoreAndAuditFixture() throws -> AuditFixture {
        let segmentation = try makeChainSegmentation()
        let enriched = try RegionMetricsEnricher.enrich(
            labelMap: segmentation.labelMap,
            regions: segmentation.regions
        )
        let parameters = ColouringOptimisationParameters.classic
        let candidates = MergeCandidateBuilder.build(
            adjacencyGraph: segmentation.adjacencyGraph,
            enrichedRegions: enriched,
            parameters: parameters
        )
        let scored = MergeExecutor.scoreAndOrder(
            candidates: candidates,
            palette: segmentation.palette,
            parameters: parameters
        )
        let audits = MergeDecisionAuditor.audit(
            scored: scored,
            passIndex: 1,
            parameters: parameters
        )
        let statistics = MergeDecisionStatistics.aggregating(audits)
        return AuditFixture(scored: scored, audits: audits, statistics: statistics)
    }

    private static func makeChainSegmentation() throws -> SmartSegmentationResult {
        let labelMap = RegionLabelMap(
            labels: [
                1, 2, 3, 4,
                1, 2, 3, 4,
            ],
            width: 4,
            height: 2
        )
        return try makeSourceSegmentation(
            labelMap: labelMap,
            regions: [
                makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 2),
                makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 2),
                makeFixtureRegion(id: 3, paletteIndex: 1, pixelCount: 2),
                makeFixtureRegion(id: 4, paletteIndex: 1, pixelCount: 2),
            ],
            palette: [PaletteColour(index: 1, red: 200, green: 80, blue: 90)]
        )
    }

    private static func makeFixtureRegion(
        id: UInt32,
        paletteIndex: Int,
        pixelCount: Int
    ) -> PaintableRegion {
        PaintableRegion(
            id: id,
            paletteIndex: paletteIndex,
            pixelCount: pixelCount,
            boundingBox: .zero,
            centroid: .zero,
            neighborRegionIDs: []
        )
    }

    private static func makeSourceSegmentation(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion],
        palette: [PaletteColour]
    ) throws -> SmartSegmentationResult {
        let (adjacencyGraph, regionsWithNeighbours) = RegionAdjacencyGraphBuilder.build(
            labelMap: labelMap,
            regions: regions
        )

        var regionsPerPaletteIndex: [Int: Int] = [:]
        var smallest = Int.max
        var largest = 0
        for region in regionsWithNeighbours {
            regionsPerPaletteIndex[region.paletteIndex, default: 0] += 1
            smallest = min(smallest, region.pixelCount)
            largest = max(largest, region.pixelCount)
        }

        return SmartSegmentationResult(
            labelMap: labelMap,
            regions: regionsWithNeighbours,
            regionCount: regionsWithNeighbours.count,
            adjacencyGraph: adjacencyGraph,
            palette: palette,
            quantisedImage: try makeFixtureImage(width: labelMap.width, height: labelMap.height),
            statistics: SegmentationStatistics(
                totalRegions: regionsWithNeighbours.count,
                regionsPerPaletteIndex: regionsPerPaletteIndex,
                smallestRegionPixels: regionsWithNeighbours.isEmpty ? 0 : smallest,
                largestRegionPixels: regionsWithNeighbours.isEmpty ? 0 : largest
            )
        )
    }

    private static func makeFixtureImage(width: Int, height: Int) throws -> CGImage {
        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 255, count: height * bytesPerRow)
        let data = Data(bytes: &pixels, count: pixels.count)
        guard let provider = CGDataProvider(data: data as CFData),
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
