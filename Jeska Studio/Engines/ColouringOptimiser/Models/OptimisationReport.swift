//
//  OptimisationReport.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Records a single region merge applied during optimisation.
nonisolated struct MergeDecision: Sendable, Equatable {
    let absorbedRegionID: UInt32
    let survivingRegionID: UInt32
    let mergeScore: Double
    /// Deterministic primary quality reason for this applied merge.
    let primaryReason: MergeQualityReason

    init(
        absorbedRegionID: UInt32,
        survivingRegionID: UInt32,
        mergeScore: Double,
        primaryReason: MergeQualityReason = .balancedQualityGain
    ) {
        self.absorbedRegionID = absorbedRegionID
        self.survivingRegionID = survivingRegionID
        self.mergeScore = mergeScore
        self.primaryReason = primaryReason
    }
}

/// Why the multi-pass optimiser stopped.
nonisolated enum OptimisationStopReason: Sendable, Equatable, CustomStringConvertible {
    /// No adjacent pairs remained eligible for evaluation.
    case noMergeCandidates
    /// Candidates existed, but none met `minimumMergeScore` (and colour rules).
    case noCandidateAboveMinimumScore
    /// A pass ran but applied zero merges (e.g. all accepted pairs conflicted).
    /// Treated as a form of no further improvement.
    case noMergesApplied
    /// `maximumPasses` was reached.
    case maximumPassesReached
    /// Overall quality score reached `targetOptimisationQuality`.
    case targetQualityReached
    /// A pass completed without measurable improvement (zero region reduction).
    case noFurtherImprovement

    var description: String {
        switch self {
        case .noMergeCandidates:
            "No merge candidates"
        case .noCandidateAboveMinimumScore:
            "No candidate above minimum score"
        case .noMergesApplied:
            "No merges applied"
        case .maximumPassesReached:
            "Maximum passes reached"
        case .targetQualityReached:
            "Target optimisation quality reached"
        case .noFurtherImprovement:
            "No further improvement possible"
        }
    }
}

/// Summary of a single optimisation pass within a multi-pass run.
nonisolated struct OptimisationPassSummary: Sendable, Equatable {
    /// 1-based pass index.
    let passIndex: Int
    /// Candidates produced by `MergeCandidateBuilder` for this pass.
    let candidateCount: Int
    /// Candidates whose score was accepted before conflict filtering.
    let acceptedCandidateCount: Int
    /// Merges actually applied by `MergeExecutor` in this pass.
    let mergesApplied: Int
    /// Region count at the start of this pass.
    let regionsBefore: Int
    /// Region count after this pass completed.
    let regionsAfter: Int
    /// Regions removed this pass (`regionsBefore - regionsAfter`).
    let improvementAchieved: Int
    /// Score-gate and conflict rejection funnel for this pass.
    let rejectionSummary: MergeRejectionSummary
    /// Primary-reason histogram for every scored candidate this pass.
    let reasonCounts: MergeQualityReasonCounts

    init(
        passIndex: Int,
        candidateCount: Int,
        acceptedCandidateCount: Int,
        mergesApplied: Int,
        regionsBefore: Int,
        regionsAfter: Int,
        improvementAchieved: Int,
        rejectionSummary: MergeRejectionSummary = .zero,
        reasonCounts: MergeQualityReasonCounts = .zero
    ) {
        self.passIndex = passIndex
        self.candidateCount = candidateCount
        self.acceptedCandidateCount = acceptedCandidateCount
        self.mergesApplied = mergesApplied
        self.regionsBefore = regionsBefore
        self.regionsAfter = regionsAfter
        self.improvementAchieved = improvementAchieved
        self.rejectionSummary = rejectionSummary
        self.reasonCounts = reasonCounts
    }
}

/// Summary of optimisation actions performed by Engine 3.
nonisolated struct OptimisationReport: Sendable, Equatable {
    let mergesApplied: [MergeDecision]
    let passesCompleted: Int
    let regionsBefore: Int
    let regionsAfter: Int
    let passSummaries: [OptimisationPassSummary]
    let stopReason: OptimisationStopReason
    /// Aggregated rejection funnel across all passes.
    let rejectionSummary: MergeRejectionSummary
    /// Aggregated primary-reason histogram across all scored candidates.
    let reasonCounts: MergeQualityReasonCounts
    /// Phase 3.6.1 importance-aware scoring statistics (developer diagnostics).
    let importanceScoring: ImportanceScoringDiagnostics
    /// Phase 3.6.B per-candidate merge decision audit trail (diagnostics only).
    let mergeDecisionAudits: [MergeDecisionAudit]
    /// Phase 3.6.B aggregated merge-decision statistics (diagnostics only).
    let mergeDecisionStatistics: MergeDecisionStatistics
    /// Phase 3.6.C per-candidate colour-compatibility analysis (diagnostics only).
    let colourCompatibilitySamples: [ColourCompatibilitySample]
    /// Phase 3.6.C aggregated colour-compatibility statistics (diagnostics only).
    let colourCompatibilityStatistics: ColourCompatibilityStatistics
    /// Phase 3.6.C observation-only calibration report (diagnostics only).
    let colourCompatibilityCalibration: ColourCompatibilityCalibrationReport
    /// Phase 4.0 paintability pipeline execution diagnostics (identity passes).
    let paintabilityPipeline: PaintabilityPipelineReport

    var numberOfMergesApplied: Int {
        mergesApplied.count
    }

    /// Percentage reduction in region count: `(before - after) / before * 100`.
    var percentageReduction: Double {
        guard regionsBefore > 0 else { return 0 }
        return Double(regionsBefore - regionsAfter) / Double(regionsBefore) * 100.0
    }

    init(
        mergesApplied: [MergeDecision],
        passesCompleted: Int,
        regionsBefore: Int,
        regionsAfter: Int,
        passSummaries: [OptimisationPassSummary] = [],
        stopReason: OptimisationStopReason = .maximumPassesReached,
        rejectionSummary: MergeRejectionSummary = .zero,
        reasonCounts: MergeQualityReasonCounts = .zero,
        importanceScoring: ImportanceScoringDiagnostics = .empty,
        mergeDecisionAudits: [MergeDecisionAudit] = [],
        mergeDecisionStatistics: MergeDecisionStatistics = .empty,
        colourCompatibilitySamples: [ColourCompatibilitySample] = [],
        colourCompatibilityStatistics: ColourCompatibilityStatistics = .empty,
        colourCompatibilityCalibration: ColourCompatibilityCalibrationReport = .empty,
        paintabilityPipeline: PaintabilityPipelineReport = .empty
    ) {
        self.mergesApplied = mergesApplied
        self.passesCompleted = passesCompleted
        self.regionsBefore = regionsBefore
        self.regionsAfter = regionsAfter
        self.passSummaries = passSummaries
        self.stopReason = stopReason
        self.rejectionSummary = rejectionSummary
        self.reasonCounts = reasonCounts
        self.importanceScoring = importanceScoring
        self.mergeDecisionAudits = mergeDecisionAudits
        self.mergeDecisionStatistics = mergeDecisionStatistics
        self.colourCompatibilitySamples = colourCompatibilitySamples
        self.colourCompatibilityStatistics = colourCompatibilityStatistics
        self.colourCompatibilityCalibration = colourCompatibilityCalibration
        self.paintabilityPipeline = paintabilityPipeline
    }

    /// Returns a copy with only the paintability-pipeline diagnostics replaced.
    func replacingPaintabilityPipeline(
        _ paintabilityPipeline: PaintabilityPipelineReport
    ) -> OptimisationReport {
        OptimisationReport(
            mergesApplied: mergesApplied,
            passesCompleted: passesCompleted,
            regionsBefore: regionsBefore,
            regionsAfter: regionsAfter,
            passSummaries: passSummaries,
            stopReason: stopReason,
            rejectionSummary: rejectionSummary,
            reasonCounts: reasonCounts,
            importanceScoring: importanceScoring,
            mergeDecisionAudits: mergeDecisionAudits,
            mergeDecisionStatistics: mergeDecisionStatistics,
            colourCompatibilitySamples: colourCompatibilitySamples,
            colourCompatibilityStatistics: colourCompatibilityStatistics,
            colourCompatibilityCalibration: colourCompatibilityCalibration,
            paintabilityPipeline: paintabilityPipeline
        )
    }

    /// Appends Phase 4.1 noise-removal merges and updates `regionsAfter`.
    func appendingNoiseRemoval(
        decisions: [MergeDecision],
        regionsAfter: Int
    ) -> OptimisationReport {
        OptimisationReport(
            mergesApplied: mergesApplied + decisions,
            passesCompleted: passesCompleted,
            regionsBefore: regionsBefore,
            regionsAfter: regionsAfter,
            passSummaries: passSummaries,
            stopReason: stopReason,
            rejectionSummary: rejectionSummary,
            reasonCounts: reasonCounts,
            importanceScoring: importanceScoring,
            mergeDecisionAudits: mergeDecisionAudits,
            mergeDecisionStatistics: mergeDecisionStatistics,
            colourCompatibilitySamples: colourCompatibilitySamples,
            colourCompatibilityStatistics: colourCompatibilityStatistics,
            colourCompatibilityCalibration: colourCompatibilityCalibration,
            paintabilityPipeline: paintabilityPipeline
        )
    }

    /// Updates final region count after paintability geometry changes.
    func updatingRegionsAfter(_ regionsAfter: Int) -> OptimisationReport {
        OptimisationReport(
            mergesApplied: mergesApplied,
            passesCompleted: passesCompleted,
            regionsBefore: regionsBefore,
            regionsAfter: regionsAfter,
            passSummaries: passSummaries,
            stopReason: stopReason,
            rejectionSummary: rejectionSummary,
            reasonCounts: reasonCounts,
            importanceScoring: importanceScoring,
            mergeDecisionAudits: mergeDecisionAudits,
            mergeDecisionStatistics: mergeDecisionStatistics,
            colourCompatibilitySamples: colourCompatibilitySamples,
            colourCompatibilityStatistics: colourCompatibilityStatistics,
            colourCompatibilityCalibration: colourCompatibilityCalibration,
            paintabilityPipeline: paintabilityPipeline
        )
    }

    /// Merge / scoring content equality, ignoring paintability pipeline timings.
    func hasIdenticalOptimisationContent(to other: OptimisationReport) -> Bool {
        mergesApplied == other.mergesApplied
            && passesCompleted == other.passesCompleted
            && regionsBefore == other.regionsBefore
            && regionsAfter == other.regionsAfter
            && passSummaries == other.passSummaries
            && stopReason == other.stopReason
            && rejectionSummary == other.rejectionSummary
            && reasonCounts == other.reasonCounts
            && importanceScoring == other.importanceScoring
            && mergeDecisionAudits == other.mergeDecisionAudits
            && mergeDecisionStatistics == other.mergeDecisionStatistics
            && colourCompatibilitySamples == other.colourCompatibilitySamples
            && colourCompatibilityStatistics == other.colourCompatibilityStatistics
            && colourCompatibilityCalibration == other.colourCompatibilityCalibration
    }
}

/// Developer diagnostics for Phase 3.6.1 importance-aware merge scoring.
nonisolated struct ImportanceScoringDiagnostics: Sendable, Equatable {
    let averageImportancePenalty: Double
    let highestImportancePenalty: Double
    let lowestImportancePenalty: Double
    let mergesRejectedDueToImportance: Int
    let mergesAcceptedDespiteHighImportance: Int
    /// Number of scored candidates contributing to penalty averages.
    let scoredCandidateCount: Int

    static let empty = ImportanceScoringDiagnostics(
        averageImportancePenalty: 0,
        highestImportancePenalty: 0,
        lowestImportancePenalty: 0,
        mergesRejectedDueToImportance: 0,
        mergesAcceptedDespiteHighImportance: 0,
        scoredCandidateCount: 0
    )

    /// Aggregates importance-penalty statistics from scored candidates.
    static func aggregating(
        _ scored: [ScoredMergeCandidate],
        importancePenaltyWeight: Double
    ) -> ImportanceScoringDiagnostics {
        guard !scored.isEmpty else { return .empty }

        let penalties = scored.map(\.score.importancePenalty)
        let sum = penalties.reduce(0, +)
        let average = sum / Double(penalties.count)
        let highest = penalties.max() ?? 0
        let lowest = penalties.min() ?? 0

        var rejectedDueToImportance = 0
        var acceptedDespiteHigh = 0

        for entry in scored {
            let score = entry.score
            if score.primaryReason == .highImportanceRegionProtected {
                rejectedDueToImportance += 1
            }
            if score.accepted {
                let averageImportance: Double
                if importancePenaltyWeight > 0 {
                    averageImportance = score.importancePenalty / importancePenaltyWeight
                } else {
                    averageImportance = 0
                }
                if averageImportance >= MergeScoringEngine.highImportanceDiagnosticThreshold {
                    acceptedDespiteHigh += 1
                }
            }
        }

        return ImportanceScoringDiagnostics(
            averageImportancePenalty: average,
            highestImportancePenalty: highest,
            lowestImportancePenalty: lowest,
            mergesRejectedDueToImportance: rejectedDueToImportance,
            mergesAcceptedDespiteHighImportance: acceptedDespiteHigh,
            scoredCandidateCount: scored.count
        )
    }

    func merging(_ other: ImportanceScoringDiagnostics) -> ImportanceScoringDiagnostics {
        let totalCount = scoredCandidateCount + other.scoredCandidateCount
        guard totalCount > 0 else { return .empty }

        let combinedSum =
            (averageImportancePenalty * Double(scoredCandidateCount))
            + (other.averageImportancePenalty * Double(other.scoredCandidateCount))

        let highest: Double
        let lowest: Double
        if scoredCandidateCount == 0 {
            highest = other.highestImportancePenalty
            lowest = other.lowestImportancePenalty
        } else if other.scoredCandidateCount == 0 {
            highest = highestImportancePenalty
            lowest = lowestImportancePenalty
        } else {
            highest = max(highestImportancePenalty, other.highestImportancePenalty)
            lowest = min(lowestImportancePenalty, other.lowestImportancePenalty)
        }

        return ImportanceScoringDiagnostics(
            averageImportancePenalty: combinedSum / Double(totalCount),
            highestImportancePenalty: highest,
            lowestImportancePenalty: lowest,
            mergesRejectedDueToImportance: mergesRejectedDueToImportance
                + other.mergesRejectedDueToImportance,
            mergesAcceptedDespiteHighImportance: mergesAcceptedDespiteHighImportance
                + other.mergesAcceptedDespiteHighImportance,
            scoredCandidateCount: totalCount
        )
    }
}
