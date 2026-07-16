//
//  MergeDecisionStatistics.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// One rejection-reason bucket with a percentage of all rejections.
///
/// Percentages across entries from `MergeDecisionStatistics.rejectionBreakdown`
/// always sum to 100% when there is at least one rejection (largest-remainder
/// rounding). When there are zero rejections, the breakdown is empty.
nonisolated struct MergeDecisionRejectionBreakdownEntry: Sendable, Equatable, Identifiable {
    let reason: MergeDecisionReason
    let count: Int
    /// Percentage of rejected candidates (0…100). Sums to 100 across the list.
    let percentage: Double

    var id: String { reason.rawValue }
}

/// Aggregated merge-decision audit statistics for one optimisation run.
nonisolated struct MergeDecisionStatistics: Sendable, Equatable {
    let totalCandidates: Int
    let acceptedMerges: Int
    let rejectedMerges: Int
    /// `acceptedMerges / totalCandidates * 100`, or 0 when empty.
    let acceptancePercentage: Double
    let averageScore: Double
    let averageImportancePenalty: Double
    let averageColourCompatibility: Double
    let averageBoundaryScore: Double
    let averageSizeScore: Double
    /// Rejection reasons ordered by descending count, then stable enum order.
    /// Percentages total 100% when `rejectedMerges > 0`.
    let rejectionBreakdown: [MergeDecisionRejectionBreakdownEntry]

    static let empty = MergeDecisionStatistics(
        totalCandidates: 0,
        acceptedMerges: 0,
        rejectedMerges: 0,
        acceptancePercentage: 0,
        averageScore: 0,
        averageImportancePenalty: 0,
        averageColourCompatibility: 0,
        averageBoundaryScore: 0,
        averageSizeScore: 0,
        rejectionBreakdown: []
    )

    /// Builds aggregate statistics from immutable audit records.
    static func aggregating(_ audits: [MergeDecisionAudit]) -> MergeDecisionStatistics {
        guard !audits.isEmpty else { return .empty }

        let total = audits.count
        let accepted = audits.reduce(0) { $0 + ($1.accepted ? 1 : 0) }
        let rejected = total - accepted

        let averageScore = audits.map(\.finalScore).reduce(0, +) / Double(total)
        let averageImportancePenalty =
            audits.map(\.importancePenalty).reduce(0, +) / Double(total)
        let averageColourCompatibility =
            audits.map(\.colourCompatibility).reduce(0, +) / Double(total)
        let averageBoundaryScore =
            audits.map(\.boundaryScore).reduce(0, +) / Double(total)
        let averageSizeScore =
            audits.map(\.sizeScore).reduce(0, +) / Double(total)

        let acceptancePercentage =
            Double(accepted) / Double(total) * 100.0

        let breakdown = makeRejectionBreakdown(from: audits, rejectedCount: rejected)

        return MergeDecisionStatistics(
            totalCandidates: total,
            acceptedMerges: accepted,
            rejectedMerges: rejected,
            acceptancePercentage: acceptancePercentage,
            averageScore: averageScore,
            averageImportancePenalty: averageImportancePenalty,
            averageColourCompatibility: averageColourCompatibility,
            averageBoundaryScore: averageBoundaryScore,
            averageSizeScore: averageSizeScore,
            rejectionBreakdown: breakdown
        )
    }

    /// Deterministic rejection histogram with percentages summing to 100%.
    private static func makeRejectionBreakdown(
        from audits: [MergeDecisionAudit],
        rejectedCount: Int
    ) -> [MergeDecisionRejectionBreakdownEntry] {
        guard rejectedCount > 0 else { return [] }

        var counts: [MergeDecisionReason: Int] = [:]
        for audit in audits where !audit.accepted {
            let reason = audit.primaryRejectionReason ?? .other
            counts[reason, default: 0] += 1
        }

        let orderedReasons = MergeDecisionReason.allCases.filter { (counts[$0] ?? 0) > 0 }
            .sorted { lhs, rhs in
                let left = counts[lhs] ?? 0
                let right = counts[rhs] ?? 0
                if left != right { return left > right }
                let lhsIndex = MergeDecisionReason.allCases.firstIndex(of: lhs) ?? 0
                let rhsIndex = MergeDecisionReason.allCases.firstIndex(of: rhs) ?? 0
                return lhsIndex < rhsIndex
            }

        let percentages = largestRemainderPercentages(
            counts: orderedReasons.map { counts[$0] ?? 0 },
            total: rejectedCount
        )

        return zip(orderedReasons, percentages).map { reason, percentage in
            MergeDecisionRejectionBreakdownEntry(
                reason: reason,
                count: counts[reason] ?? 0,
                percentage: percentage
            )
        }
    }

    /// Largest-remainder method so integer-rounded percentages sum to exactly 100.
    /// Returns fractional percentages (one decimal place) that still sum to 100.
    private static func largestRemainderPercentages(
        counts: [Int],
        total: Int
    ) -> [Double] {
        guard total > 0, !counts.isEmpty else {
            return Array(repeating: 0, count: counts.count)
        }

        // Work in tenths of a percent so displayed one-decimal values sum to 100.0.
        let scale = 10
        let target = 100 * scale
        let exact = counts.map { Double($0) / Double(total) * Double(target) }
        var floors = exact.map { Int($0.rounded(.down)) }
        var assigned = floors.reduce(0, +)
        var remainders = exact.enumerated().map { index, value in
            (index: index, fraction: value - Double(floors[index]))
        }
        remainders.sort { lhs, rhs in
            if lhs.fraction != rhs.fraction {
                return lhs.fraction > rhs.fraction
            }
            return lhs.index < rhs.index
        }

        var remainderIndex = 0
        while assigned < target, remainderIndex < remainders.count {
            floors[remainders[remainderIndex].index] += 1
            assigned += 1
            remainderIndex += 1
        }

        return floors.map { Double($0) / Double(scale) }
    }
}
