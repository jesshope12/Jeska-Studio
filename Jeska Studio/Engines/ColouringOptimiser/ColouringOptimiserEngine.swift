//
//  ColouringOptimiserEngine.swift
//  Jeska Studio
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

/// Stage 7 — Engine 3 orchestration.
///
/// Runs the existing multi-pass merge optimisation, then hands the resulting
/// `OptimisationReport` to `PaintabilityPipeline` for Phase 4 pass sequencing.
/// Paintability passes are currently identity transforms; merge behaviour is
/// unchanged.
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
        var importanceScoring = ImportanceScoringDiagnostics.empty
        var mergeDecisionAudits: [MergeDecisionAudit] = []
        var colourCompatibilitySamples: [ColourCompatibilitySample] = []
        #if DEBUG
        var acceptanceAuditRows: [AcceptancePipelineAuditRow] = []
        #endif

        let maximumPasses = input.parameters.maximumPasses
        let targetQuality = input.parameters.targetOptimisationQuality
        let importanceCache = input.importanceCache
        let importancePenaltyWeight = input.parameters.ruleWeights.importancePenalty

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
            #if DEBUG
            HangTrace.enter(
                "ColouringOptimiserEngine.optimisationPass",
                detail: "pass=\(passIndex)/\(maximumPasses) regions=\(regionsAtPassStart)"
            )
            #endif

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
                    rejectedByFragmentationGate: 0,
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
                parameters: input.parameters,
                importanceCache: importanceCache
            )

            importanceScoring = importanceScoring.merging(
                ImportanceScoringDiagnostics.aggregating(
                    scored,
                    importancePenaltyWeight: importancePenaltyWeight
                )
            )

            // Phase 3.6.B — diagnostics only; does not affect scoring or merges.
            mergeDecisionAudits.append(
                contentsOf: MergeDecisionAuditor.audit(
                    scored: scored,
                    passIndex: passIndex,
                    parameters: input.parameters
                )
            )

            // Phase 3.6.C — colour compatibility analysis (diagnostics only).
            colourCompatibilitySamples.append(
                contentsOf: ColourCompatibilityAnalyzer.analyse(
                    scored: scored,
                    passIndex: passIndex,
                    palette: current.palette,
                    parameters: input.parameters
                )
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
            Self.logImportanceScoringDiagnostics(
                passIndex: passIndex,
                scored: scored,
                importancePenaltyWeight: importancePenaltyWeight
            )
            #endif

            let acceptedCandidateCount = scored.reduce(0) { count, entry in
                count + (entry.score.accepted ? 1 : 0)
            }

            if acceptedCandidateCount == 0 {
                let rejectionSummary = Self.makeRejectionSummary(
                    scored: scored,
                    maximumMergesPerPass: input.parameters.maximumMergesPerPass,
                    executedCount: 0
                )
                let reasonCounts = MergeQualityReasonCounts.counting(
                    scored.map(\.score.primaryReason)
                )
                passSummaries.append(
                    OptimisationPassSummary(
                        passIndex: passIndex,
                        candidateCount: candidates.count,
                        acceptedCandidateCount: 0,
                        mergesApplied: 0,
                        regionsBefore: regionsAtPassStart,
                        regionsAfter: regionsAtPassStart,
                        improvementAchieved: 0,
                        rejectionSummary: rejectionSummary,
                        reasonCounts: reasonCounts
                    )
                )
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
                parameters: input.parameters,
                importanceCache: importanceCache
            )

            passesCompleted += 1
            allMerges.append(contentsOf: passResult.decisions)
            #if DEBUG
            HangTrace.leave(
                "ColouringOptimiserEngine.optimisationPass",
                detail: "pass=\(passIndex) merges=\(passResult.decisions.count) "
                    + "regions=\(passResult.segmentationResult.regionCount)"
            )
            #endif

            let regionsAfterPass = passResult.segmentationResult.regionCount
            let improvementAchieved = regionsAtPassStart - regionsAfterPass

            // 6. Record pass statistics.
            let rejectionSummary = Self.makeRejectionSummary(
                scored: scored,
                maximumMergesPerPass: input.parameters.maximumMergesPerPass,
                executedCount: passResult.decisions.count
            )
            let reasonCounts = MergeQualityReasonCounts.counting(
                scored.map(\.score.primaryReason)
            )

            passSummaries.append(
                OptimisationPassSummary(
                    passIndex: passIndex,
                    candidateCount: candidates.count,
                    acceptedCandidateCount: acceptedCandidateCount,
                    mergesApplied: passResult.decisions.count,
                    regionsBefore: regionsAtPassStart,
                    regionsAfter: regionsAfterPass,
                    improvementAchieved: improvementAchieved,
                    rejectionSummary: rejectionSummary,
                    reasonCounts: reasonCounts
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

        let mergeDecisionStatistics = MergeDecisionStatistics.aggregating(mergeDecisionAudits)
        let colourCompatibilityStatistics = ColourCompatibilityStatistics.aggregating(
            colourCompatibilitySamples
        )
        let colourCompatibilityCalibration = ColourCompatibilityCalibrationReport.generating(
            samples: colourCompatibilitySamples,
            statistics: colourCompatibilityStatistics,
            maximumPaletteDistance: input.parameters.maximumPaletteDistance,
            activeStrategy: input.parameters.colourCompatibilityStrategy
        )

        #if DEBUG
        Self.logColourCompatibilityCalibration(colourCompatibilityCalibration)
        #endif

        let report = OptimisationReport(
            mergesApplied: allMerges,
            passesCompleted: passesCompleted,
            regionsBefore: regionsBefore,
            regionsAfter: current.regionCount,
            passSummaries: passSummaries,
            stopReason: stopReason,
            rejectionSummary: Self.aggregateRejectionSummaries(passSummaries),
            reasonCounts: Self.aggregateReasonCounts(passSummaries),
            importanceScoring: importanceScoring,
            mergeDecisionAudits: mergeDecisionAudits,
            mergeDecisionStatistics: mergeDecisionStatistics,
            colourCompatibilitySamples: colourCompatibilitySamples,
            colourCompatibilityStatistics: colourCompatibilityStatistics,
            colourCompatibilityCalibration: colourCompatibilityCalibration
        )

        // Phase 4 — paintability pipeline (Noise Removal active from 4.1).
        let pipelineState = try PaintabilityPipeline.run(
            state: PaintabilityPipelineState(
                segmentation: current,
                report: report,
                parameters: input.parameters,
                importanceCache: importanceCache
            )
        )

        let finalQuality = makeQualityReport(
            segmentation: SmartSegmentationResult(
                labelMap: pipelineState.labelMap,
                regions: pipelineState.regions,
                regionCount: pipelineState.regionCount,
                adjacencyGraph: pipelineState.adjacencyGraph,
                palette: pipelineState.palette,
                quantisedImage: pipelineState.quantisedImage,
                statistics: pipelineState.statistics
            ),
            mergesApplied: pipelineState.report.numberOfMergesApplied
                + pipelineState.report.paintabilityPipeline.noiseRemoval.mergesPerformed
                + pipelineState.report.paintabilityPipeline.shapeRecoveryReport.regionsMerged,
            parameters: input.parameters
        )

        return ColouringOptimisationResult(
            labelMap: pipelineState.labelMap,
            regions: pipelineState.regions,
            regionCount: pipelineState.regionCount,
            adjacencyGraph: pipelineState.adjacencyGraph,
            palette: pipelineState.palette,
            quantisedImage: pipelineState.quantisedImage,
            statistics: pipelineState.statistics,
            optimisationReport: pipelineState.report,
            qualityReport: finalQuality
        )
    }

    // MARK: - Merge quality diagnostics

    /// Builds a deterministic rejection funnel for one scored pass.
    private static func makeRejectionSummary(
        scored: [ScoredMergeCandidate],
        maximumMergesPerPass: Int,
        executedCount: Int
    ) -> MergeRejectionSummary {
        var rejectedByColourGate = 0
        var rejectedByScoreThreshold = 0
        var rejectedByFragmentationGate = 0

        for entry in scored where !entry.score.accepted {
            switch entry.score.primaryReason {
            case .excessiveColourDifference:
                rejectedByColourGate += 1
            case .increasedFragmentation:
                rejectedByFragmentationGate += 1
            case .highImportanceRegionProtected,
                 .belowMinimumScore,
                 .reducedReadability,
                 .detailPreservationConcern,
                 .reducedTinyRegion,
                 .improvedCompactness,
                 .betterNumberPlacement,
                 .strongSharedBoundary,
                 .colourMatch,
                 .shapeImprovement,
                 .balancedQualityGain:
                rejectedByScoreThreshold += 1
            }
        }

        let acceptedCount = scored.reduce(0) { count, entry in
            count + (entry.score.accepted ? 1 : 0)
        }
        let rejectedByConflictOrCap = max(acceptedCount - executedCount, 0)
        _ = maximumMergesPerPass

        return MergeRejectionSummary(
            rejectedByColourGate: rejectedByColourGate,
            rejectedByScoreThreshold: rejectedByScoreThreshold,
            rejectedByFragmentationGate: rejectedByFragmentationGate,
            rejectedByConflictOrCap: rejectedByConflictOrCap
        )
    }

    private static func aggregateRejectionSummaries(
        _ summaries: [OptimisationPassSummary]
    ) -> MergeRejectionSummary {
        summaries.reduce(.zero) { partial, summary in
            MergeRejectionSummary(
                rejectedByColourGate: partial.rejectedByColourGate
                    + summary.rejectionSummary.rejectedByColourGate,
                rejectedByScoreThreshold: partial.rejectedByScoreThreshold
                    + summary.rejectionSummary.rejectedByScoreThreshold,
                rejectedByFragmentationGate: partial.rejectedByFragmentationGate
                    + summary.rejectionSummary.rejectedByFragmentationGate,
                rejectedByConflictOrCap: partial.rejectedByConflictOrCap
                    + summary.rejectionSummary.rejectedByConflictOrCap
            )
        }
    }

    private static func aggregateReasonCounts(
        _ summaries: [OptimisationPassSummary]
    ) -> MergeQualityReasonCounts {
        summaries.reduce(.zero) { partial, summary in
            partial.merging(summary.reasonCounts)
        }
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
        let rejectedByFragmentationGate: Int
        let rejectedByConflictOrInvalid: Int
        let regionsAfter: Int
    }

    /// Builds a pass audit from scored candidates.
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

        let summary = makeRejectionSummary(
            scored: scored,
            maximumMergesPerPass: maximumMergesPerPass,
            executedCount: executedCount
        )

        return AcceptancePipelineAuditRow(
            passIndex: passIndex,
            candidateCount: scored.count,
            colourCompatibleCount: colourCompatibleCount,
            scoreAboveMinimumCount: scoreAboveMinimumCount,
            acceptedCount: acceptedCount,
            executedCount: executedCount,
            rejectedByColourGate: summary.rejectedByColourGate,
            rejectedByScoreThreshold: summary.rejectedByScoreThreshold,
            rejectedByFragmentationGate: summary.rejectedByFragmentationGate,
            rejectedByConflictOrInvalid: summary.rejectedByConflictOrCap,
            regionsAfter: regionsAfter
        )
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
            "rejected because of fragmentation gate: \(row.rejectedByFragmentationGate)",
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
        let totalFragmentReject = rows.reduce(0) { $0 + $1.rejectedByFragmentationGate }

        lines.append("totals — accepted: \(totalAccepted), executed: \(totalExecuted), conflicted: \(totalConflicted)")
        lines.append(
            "totals — rejected by colour: \(totalColourReject), rejected by score: \(totalScoreReject), rejected by fragmentation: \(totalFragmentReject)"
        )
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

        let dominantReject = max(totalColourReject, max(totalScoreReject, totalFragmentReject))
        if dominantReject == totalColourReject {
            lines.append("dominant limiter across passes: colour gate")
        } else if dominantReject == totalFragmentReject {
            lines.append("dominant limiter across passes: fragmentation gate")
        } else {
            lines.append("dominant limiter across passes: score threshold")
        }

        print(lines.joined(separator: "\n"))
    }

    /// Temporary instrumentation — reports candidate score distribution without
    /// affecting merge decisions.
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

        let reasonCounts = MergeQualityReasonCounts.counting(scored.map(\.score.primaryReason))
        lines.append(
            "accepted reasons — tiny: \(reasonCounts.reducedTinyRegion), compactness: \(reasonCounts.improvedCompactness), placement: \(reasonCounts.betterNumberPlacement)"
        )
        lines.append(
            "rejected reasons — colour: \(reasonCounts.excessiveColourDifference), score: \(reasonCounts.belowMinimumScore), fragmentation: \(reasonCounts.increasedFragmentation), importance: \(reasonCounts.highImportanceRegionProtected)"
        )

        lines.append("top 10 highest-scoring candidates:")

        for (index, entry) in scored.prefix(10).enumerated() {
            let regionA = entry.candidate.regionA.id
            let regionB = entry.candidate.regionB.id
            let score = entry.score.totalScore
            let accepted = entry.score.accepted ? "accepted" : "rejected"
            lines.append(
                "  \(index + 1). regions \(regionA)–\(regionB): \(String(format: "%.6f", score)) (importancePenalty \(String(format: "%.4f", entry.score.importancePenalty)); \(accepted); \(entry.score.primaryReason.displayName))"
            )
        }

        print(lines.joined(separator: "\n"))
    }

    /// Phase 3.6.1 developer diagnostic — importance penalty distribution.
    private static func logImportanceScoringDiagnostics(
        passIndex: Int,
        scored: [ScoredMergeCandidate],
        importancePenaltyWeight: Double
    ) {
        let stats = ImportanceScoringDiagnostics.aggregating(
            scored,
            importancePenaltyWeight: importancePenaltyWeight
        )
        let lines = [
            "=== Stage 3.6.1 Importance Scoring (pass \(passIndex)) ===",
            "importancePenalty weight: \(String(format: "%.4f", importancePenaltyWeight))",
            "average importance penalty: \(String(format: "%.6f", stats.averageImportancePenalty))",
            "highest importance penalty: \(String(format: "%.6f", stats.highestImportancePenalty))",
            "lowest importance penalty: \(String(format: "%.6f", stats.lowestImportancePenalty))",
            "merges rejected due to importance: \(stats.mergesRejectedDueToImportance)",
            "merges accepted despite high importance: \(stats.mergesAcceptedDespiteHighImportance)",
        ]
        print(lines.joined(separator: "\n"))
    }

    /// Phase 3.6.C developer diagnostic — observation-only calibration summary.
    private static func logColourCompatibilityCalibration(
        _ report: ColourCompatibilityCalibrationReport
    ) {
        var lines = [
            "=== Stage 3.6.C Colour Compatibility Calibration ===",
            "active strategy: \(report.activeStrategy.displayName)",
            "maximumPaletteDistance: \(report.maximumPaletteDistance)",
            String(
                format: "average accepted compatibility: %.4f",
                report.averageAcceptedCompatibility
            ),
            String(
                format: "average rejected compatibility: %.4f",
                report.averageRejectedCompatibility
            ),
            String(
                format: "legacy avg: %.4f · perceptual avg: %.4f",
                report.legacySnapshot.averageCompatibility,
                report.perceptualSnapshot.averageCompatibility
            ),
            String(
                format: "suggested threshold range (observation only): %.2f–%.2f",
                report.suggestedThresholdRangeLower,
                report.suggestedThresholdRangeUpper
            ),
            "clustered near zero: \(report.clusteredNearZero)",
            "normalisation appears correct: \(report.normalisationAppearsCorrect)",
            "observations:",
        ]
        for observation in report.observations {
            lines.append("  • \(observation)")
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
