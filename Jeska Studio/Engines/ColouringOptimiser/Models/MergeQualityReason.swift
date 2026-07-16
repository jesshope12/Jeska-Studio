//
//  MergeQualityReason.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Deterministic explanation for why a merge candidate was accepted or rejected.
///
/// Reasons are derived from score components and hard gates — never random.
/// Display strings are stable for diagnostics and verification.
nonisolated enum MergeQualityReason: String, Sendable, Equatable, CaseIterable, Identifiable {
    // Accepted
    case reducedTinyRegion
    case improvedCompactness
    case betterNumberPlacement
    case strongSharedBoundary
    case colourMatch
    case shapeImprovement
    case balancedQualityGain

    // Rejected
    case excessiveColourDifference
    case belowMinimumScore
    case reducedReadability
    case increasedFragmentation
    case detailPreservationConcern
    case highImportanceRegionProtected

    var id: String { rawValue }

    var isAcceptance: Bool {
        switch self {
        case .reducedTinyRegion,
             .improvedCompactness,
             .betterNumberPlacement,
             .strongSharedBoundary,
             .colourMatch,
             .shapeImprovement,
             .balancedQualityGain:
            true
        case .excessiveColourDifference,
             .belowMinimumScore,
             .reducedReadability,
             .increasedFragmentation,
             .detailPreservationConcern,
             .highImportanceRegionProtected:
            false
        }
    }

    var displayName: String {
        switch self {
        case .reducedTinyRegion:
            "Reduced tiny region"
        case .improvedCompactness:
            "Improved compactness"
        case .betterNumberPlacement:
            "Better number placement"
        case .strongSharedBoundary:
            "Strong shared boundary"
        case .colourMatch:
            "Colour match"
        case .shapeImprovement:
            "Improved shape"
        case .balancedQualityGain:
            "Balanced quality gain"
        case .excessiveColourDifference:
            "Excessive colour difference"
        case .belowMinimumScore:
            "Below minimum score"
        case .reducedReadability:
            "Reduced readability"
        case .increasedFragmentation:
            "Increased fragmentation"
        case .detailPreservationConcern:
            "Detail preservation concern"
        case .highImportanceRegionProtected:
            "High importance region protected"
        }
    }
}

/// Aggregate accept/reject reason counts for one optimisation run (or pass).
nonisolated struct MergeQualityReasonCounts: Sendable, Equatable {
    let reducedTinyRegion: Int
    let improvedCompactness: Int
    let betterNumberPlacement: Int
    let strongSharedBoundary: Int
    let colourMatch: Int
    let shapeImprovement: Int
    let balancedQualityGain: Int
    let excessiveColourDifference: Int
    let belowMinimumScore: Int
    let reducedReadability: Int
    let increasedFragmentation: Int
    let detailPreservationConcern: Int
    let highImportanceRegionProtected: Int

    static let zero = MergeQualityReasonCounts(
        reducedTinyRegion: 0,
        improvedCompactness: 0,
        betterNumberPlacement: 0,
        strongSharedBoundary: 0,
        colourMatch: 0,
        shapeImprovement: 0,
        balancedQualityGain: 0,
        excessiveColourDifference: 0,
        belowMinimumScore: 0,
        reducedReadability: 0,
        increasedFragmentation: 0,
        detailPreservationConcern: 0,
        highImportanceRegionProtected: 0
    )

    var totalAcceptedReasons: Int {
        reducedTinyRegion
            + improvedCompactness
            + betterNumberPlacement
            + strongSharedBoundary
            + colourMatch
            + shapeImprovement
            + balancedQualityGain
    }

    var totalRejectedReasons: Int {
        excessiveColourDifference
            + belowMinimumScore
            + reducedReadability
            + increasedFragmentation
            + detailPreservationConcern
            + highImportanceRegionProtected
    }

    static func counting(_ reasons: [MergeQualityReason]) -> MergeQualityReasonCounts {
        var counts = MergeQualityReasonCounts.zero
        for reason in reasons {
            counts = counts.incrementing(reason)
        }
        return counts
    }

    func incrementing(_ reason: MergeQualityReason) -> MergeQualityReasonCounts {
        MergeQualityReasonCounts(
            reducedTinyRegion: reducedTinyRegion + (reason == .reducedTinyRegion ? 1 : 0),
            improvedCompactness: improvedCompactness + (reason == .improvedCompactness ? 1 : 0),
            betterNumberPlacement: betterNumberPlacement + (reason == .betterNumberPlacement ? 1 : 0),
            strongSharedBoundary: strongSharedBoundary + (reason == .strongSharedBoundary ? 1 : 0),
            colourMatch: colourMatch + (reason == .colourMatch ? 1 : 0),
            shapeImprovement: shapeImprovement + (reason == .shapeImprovement ? 1 : 0),
            balancedQualityGain: balancedQualityGain + (reason == .balancedQualityGain ? 1 : 0),
            excessiveColourDifference: excessiveColourDifference + (reason == .excessiveColourDifference ? 1 : 0),
            belowMinimumScore: belowMinimumScore + (reason == .belowMinimumScore ? 1 : 0),
            reducedReadability: reducedReadability + (reason == .reducedReadability ? 1 : 0),
            increasedFragmentation: increasedFragmentation + (reason == .increasedFragmentation ? 1 : 0),
            detailPreservationConcern: detailPreservationConcern + (reason == .detailPreservationConcern ? 1 : 0),
            highImportanceRegionProtected: highImportanceRegionProtected
                + (reason == .highImportanceRegionProtected ? 1 : 0)
        )
    }

    func merging(_ other: MergeQualityReasonCounts) -> MergeQualityReasonCounts {
        MergeQualityReasonCounts(
            reducedTinyRegion: reducedTinyRegion + other.reducedTinyRegion,
            improvedCompactness: improvedCompactness + other.improvedCompactness,
            betterNumberPlacement: betterNumberPlacement + other.betterNumberPlacement,
            strongSharedBoundary: strongSharedBoundary + other.strongSharedBoundary,
            colourMatch: colourMatch + other.colourMatch,
            shapeImprovement: shapeImprovement + other.shapeImprovement,
            balancedQualityGain: balancedQualityGain + other.balancedQualityGain,
            excessiveColourDifference: excessiveColourDifference + other.excessiveColourDifference,
            belowMinimumScore: belowMinimumScore + other.belowMinimumScore,
            reducedReadability: reducedReadability + other.reducedReadability,
            increasedFragmentation: increasedFragmentation + other.increasedFragmentation,
            detailPreservationConcern: detailPreservationConcern + other.detailPreservationConcern,
            highImportanceRegionProtected: highImportanceRegionProtected
                + other.highImportanceRegionProtected
        )
    }
}

/// Rejection funnel counts for one pass (mutually exclusive score-gate buckets).
nonisolated struct MergeRejectionSummary: Sendable, Equatable {
    let rejectedByColourGate: Int
    let rejectedByScoreThreshold: Int
    let rejectedByFragmentationGate: Int
    let rejectedByConflictOrCap: Int

    static let zero = MergeRejectionSummary(
        rejectedByColourGate: 0,
        rejectedByScoreThreshold: 0,
        rejectedByFragmentationGate: 0,
        rejectedByConflictOrCap: 0
    )
}
