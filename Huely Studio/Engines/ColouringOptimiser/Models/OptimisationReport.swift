//
//  OptimisationReport.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Records a single region merge applied during optimisation.
nonisolated struct MergeDecision: Sendable, Equatable {
    let absorbedRegionID: UInt32
    let survivingRegionID: UInt32
    let mergeScore: Double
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
}

/// Summary of optimisation actions performed by Engine 3.
nonisolated struct OptimisationReport: Sendable, Equatable {
    let mergesApplied: [MergeDecision]
    let passesCompleted: Int
    let regionsBefore: Int
    let regionsAfter: Int
    let passSummaries: [OptimisationPassSummary]
    let stopReason: OptimisationStopReason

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
        stopReason: OptimisationStopReason = .maximumPassesReached
    ) {
        self.mergesApplied = mergesApplied
        self.passesCompleted = passesCompleted
        self.regionsBefore = regionsBefore
        self.regionsAfter = regionsAfter
        self.passSummaries = passSummaries
        self.stopReason = stopReason
    }
}
