//
//  ColouringOptimiserEngine.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

nonisolated enum ColouringOptimisationError: LocalizedError {
    case emptyRegionMap
    case invalidParameters
    case dimensionMismatch
    case disconnectedRegion(regionID: UInt32)

    var errorDescription: String? {
        switch self {
        case .emptyRegionMap:
            "The region map does not contain any regions to optimise."
        case .invalidParameters:
            "The colouring optimisation parameters are invalid."
        case .dimensionMismatch:
            "The region label map does not match the image dimensions."
        case .disconnectedRegion(let regionID):
            "Region \(regionID) is disconnected after merge; merges must preserve 4-connectivity."
        }
    }
}

/// Engine 3 — improves the colouring experience by simplifying the region map.
///
/// The objective is to maximise colouring quality. Region count is only
/// one contributing factor. Engine 3 does not detect regions; it consumes
/// the structural output of Engine 2 and produces an optimised region map.
nonisolated protocol ColouringOptimising: GeneratorEngine
where Input == ColouringOptimisationInput, Output == ColouringOptimisationResult {}

/// Stage 7 — multi-pass optimisation orchestration for Engine 3.
///
/// Coordinates existing Stage 2–6 modules without duplicating their logic:
/// enrich → build candidates → score → accept → merge (`RegionMergeEngine`) →
/// rebuild, recording pass statistics and repeating until a stopping condition
/// is met. Engine 2 output is never mutated; each pass produces a brand-new
/// `SmartSegmentationResult`.
nonisolated struct ColouringOptimiserEngine: ColouringOptimising {
    func process(_ input: ColouringOptimisationInput) throws -> ColouringOptimisationResult {
        try validate(input)

        let regionsBefore = input.regionCount
        var current = SmartSegmentationResult(
            labelMap: input.labelMap,
            regions: input.regions,
            regionCount: input.regionCount,
            adjacencyGraph: input.adjacencyGraph,
            palette: input.palette,
            quantisedImage: input.quantisedImage,
            statistics: SegmentationStatistics(
                totalRegions: input.regionCount,
                regionsPerPaletteIndex: [:],
                smallestRegionPixels: 0,
                largestRegionPixels: 0
            )
        )

        // Snapshot source labels so verification can prove Engine 2 immutability.
        let sourceLabels = input.labelMap.labels

        var allMerges: [MergeDecision] = []
        var passSummaries: [OptimisationPassSummary] = []
        var passesCompleted = 0
        var stopReason = OptimisationStopReason.maximumPassesReached
        #if DEBUG
        var acceptanceAuditRows: [AcceptancePipelineAuditRow] = []
        #endif

        let maximumPasses = input.parameters.maximumPasses
        let targetQuality = input.parameters.targetOptimisationQuality

        // Stop immediately when the input already meets the quality target.
        var currentQuality = makeQualityReport(
            segmentation: current,
            mergesApplied: 0,
            parameters: input.parameters
        )
        if meetsTargetQuality(currentQuality.overallQualityScore, target: targetQuality) {
            stopReason = .targetQualityReached
        }

        while stopReason != .targetQualityReached, passesCompleted < maximumPasses {
            let passIndex = passesCompleted + 1
            let regionsAtPassStart = current.regionCount

            // 1. Enrich metrics (Stage 2) then generate merge candidates (Stage 3).
            let enriched = try RegionMetricsEnricher.enrich(
                labelMap: current.labelMap,
                regions: current.regions
            )

            let candidates = MergeCandidateBuilder.build(
                adjacencyGraph: current.adjacencyGraph,
                enrichedRegions: enriched,
                parameters: input.parameters
            )

            if candidates.isEmpty {
                #if DEBUG
                Self.logCandidateScoreDiagnostics(
                    passIndex: passIndex,
                    scored: [],
                    minimumMergeScore: input.parameters.minimumMergeScore
                )
                let emptyAudit = AcceptancePipelineAuditRow(
                    passIndex: passIndex,
                    candidateCount: 0,
                    colourCompatibleCount: 0,
                    scoreAboveMinimumCount: 0,
                    acceptedCount: 0,
                    executedCount: 0,
                    rejectedByColourGate: 0,
                    rejectedByScoreThreshold: 0,
                    rejectedByConflictOrInvalid: 0,
                    regionsAfter: regionsAtPassStart
                )
                acceptanceAuditRows.append(emptyAudit)
                Self.logAcceptancePipelinePass(emptyAudit)
                #endif
                stopReason = .noMergeCandidates
                break
            }

            // 2. Score merge candidates (Stage 4) via the acceptance pipeline.
            let scored = MergeExecutor.scoreAndOrder(
                candidates: candidates,
                palette: current.palette,
                parameters: input.parameters
            )

            #if DEBUG
            Self.logCandidateScoreDiagnostics(
                passIndex: passIndex,
                scored: scored,
                minimumMergeScore: input.parameters.minimumMergeScore
            )
            MergeScoringEngine.logColourCompatibilityAnalysis(
                passIndex: passIndex,
                scored: scored,
                palette: current.palette,
                parameters: input.parameters
            )
            #endif

            let acceptedCandidateCount = scored.reduce(0) { count, entry in
                count + (entry.score.accepted ? 1 : 0)
            }

            if acceptedCandidateCount == 0 {
                #if DEBUG
                let audit = Self.makeAcceptancePipelineAuditRow(
                    passIndex: passIndex,
                    scored: scored,
                    minimumMergeScore: input.parameters.minimumMergeScore,
                    maximumMergesPerPass: input.parameters.maximumMergesPerPass,
                    executedCount: 0,
                    regionsAfter: regionsAtPassStart
                )
                acceptanceAuditRows.append(audit)
                Self.logAcceptancePipelinePass(audit)
                #endif
                stopReason = .noCandidateAboveMinimumScore
                break
            }

            // 3–5. Apply acceptance, merge accepted regions, rebuild graph (Stages 5–6).
            let passResult = try MergeExecutor.executePass(
                labelMap: current.labelMap,
                regions: current.regions,
                candidates: candidates,
                palette: current.palette,
                quantisedImage: current.quantisedImage,
                parameters: input.parameters
            )

            passesCompleted += 1
            allMerges.append(contentsOf: passResult.decisions)

            let regionsAfterPass = passResult.segmentationResult.regionCount
            let improvementAchieved = regionsAtPassStart - regionsAfterPass

            // 6. Record pass statistics.
            passSummaries.append(
                OptimisationPassSummary(
                    passIndex: passIndex,
                    candidateCount: candidates.count,
                    acceptedCandidateCount: acceptedCandidateCount,
                    mergesApplied: passResult.decisions.count,
                    regionsBefore: regionsAtPassStart,
                    regionsAfter: regionsAfterPass,
                    improvementAchieved: improvementAchieved
                )
            )

            #if DEBUG
            let audit = Self.makeAcceptancePipelineAuditRow(
                passIndex: passIndex,
                scored: scored,
                minimumMergeScore: input.parameters.minimumMergeScore,
                maximumMergesPerPass: input.parameters.maximumMergesPerPass,
                executedCount: passResult.decisions.count,
                regionsAfter: regionsAfterPass
            )
            acceptanceAuditRows.append(audit)
            Self.logAcceptancePipelinePass(audit)
            #endif

            current = passResult.segmentationResult
            currentQuality = makeQualityReport(
                segmentation: current,
                mergesApplied: allMerges.count,
                parameters: input.parameters
            )

            // 7. Decide whether another pass is required.
            if passResult.decisions.isEmpty || improvementAchieved == 0 {
                // Zero applied merges / zero region reduction ⇒ no further improvement.
                stopReason = .noFurtherImprovement
                break
            }

            if meetsTargetQuality(currentQuality.overallQualityScore, target: targetQuality) {
                stopReason = .targetQualityReached
                break
            }

            if passesCompleted >= maximumPasses {
                stopReason = .maximumPassesReached
                break
            }
        }

        #if DEBUG
        Self.logAcceptancePipelineSummary(
            rows: acceptanceAuditRows,
            stopReason: stopReason,
            regionsBefore: regionsBefore,
            regionsAfter: current.regionCount,
            totalMerges: allMerges.count,
            maximumPasses: maximumPasses
        )
        #endif

        // Engine 2 immutability: input label map must be unchanged after orchestration.
        assert(
            input.labelMap.labels == sourceLabels,
            "ColouringOptimiserEngine must not mutate Engine 2 label map input."
        )

        let report = OptimisationReport(
            mergesApplied: allMerges,
            passesCompleted: passesCompleted,
            regionsBefore: regionsBefore,
            regionsAfter: current.regionCount,
            passSummaries: passSummaries,
            stopReason: stopReason
        )

        return ColouringOptimisationResult(
            labelMap: current.labelMap,
            regions: current.regions,
            regionCount: current.regionCount,
            adjacencyGraph: current.adjacencyGraph,
            palette: current.palette,
            quantisedImage: current.quantisedImage,
            statistics: current.statistics,
            optimisationReport: report,
            qualityReport: currentQuality
        )
    }

    // MARK: - Temporary DEBUG score diagnostics

    #if DEBUG
    /// Stage 5.3 diagnostic row — one optimisation pass filter funnel.
    private struct AcceptancePipelineAuditRow {
        let passIndex: Int
        let candidateCount: Int
        let colourCompatibleCount: Int
        let scoreAboveMinimumCount: Int
        let acceptedCount: Int
        let executedCount: Int
        let rejectedByColourGate: Int
        let rejectedByScoreThreshold: Int
        let rejectedByConflictOrInvalid: Int
        let regionsAfter: Int
    }

    /// Builds a pass audit from scored candidates. Conflict count mirrors
    /// `MergeExecutor` absorbed-ID skipping without changing merge behaviour.
    private static func makeAcceptancePipelineAuditRow(
        passIndex: Int,
        scored: [ScoredMergeCandidate],
        minimumMergeScore: Double,
        maximumMergesPerPass: Int,
        executedCount: Int,
        regionsAfter: Int
    ) -> AcceptancePipelineAuditRow {
        let colourCompatibleCount = scored.reduce(0) { count, entry in
            count + (entry.score.colourCompatibility > 0 ? 1 : 0)
        }
        let scoreAboveMinimumCount = scored.reduce(0) { count, entry in
            count + (entry.score.totalScore >= minimumMergeScore ? 1 : 0)
        }
        let acceptedCount = scored.reduce(0) { count, entry in
            count + (entry.score.accepted ? 1 : 0)
        }

        // Mutually exclusive rejection buckets for non-accepted candidates.
        var rejectedByColourGate = 0
        var rejectedByScoreThreshold = 0
        for entry in scored where !entry.score.accepted {
            if entry.score.colourCompatibility <= 0 {
                rejectedByColourGate += 1
            } else {
                // colour OK but not accepted ⇒ totalScore below minimum.
                rejectedByScoreThreshold += 1
            }
        }

        // Simulate MergeExecutor conflict / cap filtering on accepted candidates.
        var absorbed = Set<UInt32>()
        var simulatedExecuted = 0
        var rejectedByConflictOrInvalid = 0
        for entry in scored where entry.score.accepted {
            if simulatedExecuted >= maximumMergesPerPass {
                rejectedByConflictOrInvalid += 1
                continue
            }

            let regionAID = entry.candidate.regionA.id
            let regionBID = entry.candidate.regionB.id
            if absorbed.contains(regionAID) || absorbed.contains(regionBID) {
                rejectedByConflictOrInvalid += 1
                continue
            }

            let (survivingID, absorbedID) = survivingAndAbsorbedForAudit(
                regionA: entry.candidate.regionA,
                regionB: entry.candidate.regionB
            )
            _ = survivingID
            absorbed.insert(absorbedID)
            simulatedExecuted += 1
        }

        // Prefer actual executed count from MergeExecutor when available.
        _ = simulatedExecuted

        return AcceptancePipelineAuditRow(
            passIndex: passIndex,
            candidateCount: scored.count,
            colourCompatibleCount: colourCompatibleCount,
            scoreAboveMinimumCount: scoreAboveMinimumCount,
            acceptedCount: acceptedCount,
            executedCount: executedCount,
            rejectedByColourGate: rejectedByColourGate,
            rejectedByScoreThreshold: rejectedByScoreThreshold,
            rejectedByConflictOrInvalid: rejectedByConflictOrInvalid,
            regionsAfter: regionsAfter
        )
    }

    private static func survivingAndAbsorbedForAudit(
        regionA: EnrichedRegion,
        regionB: EnrichedRegion
    ) -> (survivingID: UInt32, absorbedID: UInt32) {
        if regionA.region.pixelCount != regionB.region.pixelCount {
            if regionA.region.pixelCount > regionB.region.pixelCount {
                return (regionA.id, regionB.id)
            }
            return (regionB.id, regionA.id)
        }
        if regionA.id < regionB.id {
            return (regionA.id, regionB.id)
        }
        return (regionB.id, regionA.id)
    }

    private static func logAcceptancePipelinePass(_ row: AcceptancePipelineAuditRow) {
        let lines = [
            "=== Stage 5.3 Acceptance Pipeline Audit — PASS \(row.passIndex) ===",
            "candidate count: \(row.candidateCount)",
            "colourCompatibility > 0: \(row.colourCompatibleCount)",
            "totalScore ≥ minimumMergeScore: \(row.scoreAboveMinimumCount)",
            "accepted candidates: \(row.acceptedCount)",
            "merges actually executed: \(row.executedCount)",
            "rejected because of colour gate: \(row.rejectedByColourGate)",
            "rejected because of score threshold: \(row.rejectedByScoreThreshold)",
            "rejected because candidate became invalid/conflicted: \(row.rejectedByConflictOrInvalid)",
            "region count after pass: \(row.regionsAfter)",
        ]
        print(lines.joined(separator: "\n"))
    }

    private static func logAcceptancePipelineSummary(
        rows: [AcceptancePipelineAuditRow],
        stopReason: OptimisationStopReason,
        regionsBefore: Int,
        regionsAfter: Int,
        totalMerges: Int,
        maximumPasses: Int
    ) {
        var lines: [String] = [
            "=== Stage 5.3 Acceptance Pipeline Summary ===",
            "stop reason: \(stopReason)",
            "regions before: \(regionsBefore)",
            "regions after: \(regionsAfter)",
            "total merges executed: \(totalMerges)",
            "maximumPasses: \(maximumPasses)",
            "",
            "Pass | Candidates | Colour OK | Score OK | Accepted | Executed | Regions Remaining",
        ]

        for row in rows {
            lines.append(
                String(
                    format: "%4d | %10d | %9d | %8d | %8d | %8d | %17d",
                    row.passIndex,
                    row.candidateCount,
                    row.colourCompatibleCount,
                    row.scoreAboveMinimumCount,
                    row.acceptedCount,
                    row.executedCount,
                    row.regionsAfter
                )
            )
        }

        if let majority = rows.max(by: { $0.executedCount < $1.executedCount }) {
            lines.append("")
            lines.append(
                "majority of merges in pass \(majority.passIndex) (\(majority.executedCount) executed)"
            )
        }

        let totalAccepted = rows.reduce(0) { $0 + $1.acceptedCount }
        let totalExecuted = rows.reduce(0) { $0 + $1.executedCount }
        let totalConflicted = rows.reduce(0) { $0 + $1.rejectedByConflictOrInvalid }
        let totalColourReject = rows.reduce(0) { $0 + $1.rejectedByColourGate }
        let totalScoreReject = rows.reduce(0) { $0 + $1.rejectedByScoreThreshold }

        lines.append("totals — accepted: \(totalAccepted), executed: \(totalExecuted), conflicted: \(totalConflicted)")
        lines.append("totals — rejected by colour: \(totalColourReject), rejected by score: \(totalScoreReject)")
        if totalAccepted > totalExecuted {
            lines.append(
                "accepted candidates discarded later (conflict/cap): \(totalAccepted - totalExecuted)"
            )
        } else {
            lines.append("accepted candidates discarded later (conflict/cap): 0")
        }

        let last = rows.last
        if stopReason == .maximumPassesReached,
           let last,
           last.acceptedCount > 0 || last.scoreAboveMinimumCount > 0
        {
            lines.append(
                "convergence: hit maximumPasses with remaining accepted/score-OK candidates — additional passes may continue reducing regions"
            )
        } else if stopReason == .noCandidateAboveMinimumScore || stopReason == .noMergeCandidates {
            lines.append("convergence: natural stop — no further accepted merges available")
        } else if stopReason == .noMergesApplied || stopReason == .noFurtherImprovement {
            lines.append("convergence: no further improvement possible this pass")
        } else if stopReason == .targetQualityReached {
            lines.append("convergence: target optimisation quality reached")
        }

        if totalColourReject >= totalScoreReject {
            lines.append("dominant limiter across passes: colour gate")
        } else {
            lines.append("dominant limiter across passes: score threshold")
        }

        print(lines.joined(separator: "\n"))
    }

    /// Temporary instrumentation — reports candidate score distribution without
    /// affecting merge decisions. Remove once score thresholds are tuned.
    private static func logCandidateScoreDiagnostics(
        passIndex: Int,
        scored: [ScoredMergeCandidate],
        minimumMergeScore: Double
    ) {
        var lines: [String] = [
            "=== Engine 3 Candidate Score Diagnostics (pass \(passIndex)) ===",
            "minimumMergeScore: \(String(format: "%.4f", minimumMergeScore))",
            "total merge candidates: \(scored.count)",
        ]

        guard !scored.isEmpty else {
            lines.append("No candidates to score.")
            print(lines.joined(separator: "\n"))
            return
        }

        let scores = scored.map(\.score.totalScore)
        let highest = scores.max() ?? 0
        let lowest = scores.min() ?? 0
        let average = scores.reduce(0, +) / Double(scores.count)
        let aboveMinimum = scores.filter { $0 >= minimumMergeScore }.count

        lines.append("highest merge score: \(String(format: "%.6f", highest))")
        lines.append("lowest merge score: \(String(format: "%.6f", lowest))")
        lines.append("average merge score: \(String(format: "%.6f", average))")
        lines.append("candidates above minimumMergeScore: \(aboveMinimum)")
        lines.append("top 10 highest-scoring candidates:")

        for (index, entry) in scored.prefix(10).enumerated() {
            let regionA = entry.candidate.regionA.id
            let regionB = entry.candidate.regionB.id
            let score = entry.score.totalScore
            let accepted = entry.score.accepted ? "accepted" : "rejected"
            lines.append(
                "  \(index + 1). regions \(regionA)–\(regionB): \(String(format: "%.6f", score)) (\(accepted))"
            )
        }

        print(lines.joined(separator: "\n"))
    }
    #endif

    // MARK: - Validation

    private func validate(_ input: ColouringOptimisationInput) throws {
        guard input.regionCount > 0, !input.regions.isEmpty else {
            throw ColouringOptimisationError.emptyRegionMap
        }

        guard input.labelMap.labels.count == input.labelMap.width * input.labelMap.height else {
            throw ColouringOptimisationError.dimensionMismatch
        }

        let parameters = input.parameters
        guard parameters.minimumPaintablePixels > 0,
              parameters.maximumMergesPerPass >= 0,
              parameters.maximumPasses > 0,
              parameters.minimumMergeScore > 0,
              parameters.minimumMergeScore < 1,
              parameters.minimumSharedBoundaryPixels > 0,
              parameters.targetOptimisationQuality >= 0
        else {
            throw ColouringOptimisationError.invalidParameters
        }
    }

    /// Quality-target stopping is enabled when the target is within 0...1 inclusive.
    private func meetsTargetQuality(_ score: Double, target: Double) -> Bool {
        target <= 1.0 && score >= target
    }

    // MARK: - Quality Report

    /// Deterministic quality assessment from the current region map.
    /// Used by Stage 7 for target-quality stopping; fuller automated quality
    /// assessment remains reserved for a later stage.
    private func makeQualityReport(
        segmentation: SmartSegmentationResult,
        mergesApplied: Int,
        parameters: ColouringOptimisationParameters
    ) -> QualityReport {
        let regions = segmentation.regions
        let regionCount = regions.count

        guard regionCount > 0 else {
            return QualityReport(
                overallQualityScore: 0,
                paintabilityScore: 0,
                visualFidelityScore: 0,
                complexityScore: 0,
                regionCount: 0,
                tinyRegionCount: 0,
                averageRegionSize: 0,
                largestRegion: 0,
                smallestRegion: 0,
                numberOfMergesApplied: mergesApplied
            )
        }

        let pixelCounts = regions.map(\.pixelCount)
        let totalPixels = pixelCounts.reduce(0, +)
        let smallest = pixelCounts.min() ?? 0
        let largest = pixelCounts.max() ?? 0
        let average = Double(totalPixels) / Double(regionCount)
        let tinyRegionCount = pixelCounts.filter { $0 < parameters.minimumPaintablePixels }.count

        let paintabilityScore = clamp01(
            1.0 - Double(tinyRegionCount) / Double(regionCount)
        )
        let complexityScore = clamp01(
            1.0 - min(Double(regionCount) / 500.0, 1.0)
        )
        let visualFidelityScore = clamp01(
            1.0 - min(Double(mergesApplied) / max(Double(regionCount + mergesApplied), 1.0), 1.0)
        )
        let overallQualityScore = clamp01(
            (paintabilityScore * 0.45)
                + (visualFidelityScore * 0.35)
                + (complexityScore * 0.20)
        )

        return QualityReport(
            overallQualityScore: overallQualityScore,
            paintabilityScore: paintabilityScore,
            visualFidelityScore: visualFidelityScore,
            complexityScore: complexityScore,
            regionCount: regionCount,
            tinyRegionCount: tinyRegionCount,
            averageRegionSize: average,
            largestRegion: largest,
            smallestRegion: smallest,
            numberOfMergesApplied: mergesApplied
        )
    }

    private func clamp01(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}
