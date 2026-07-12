//
//  NumberPlacementReport.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Aggregate placement-quality diagnostics for one Engine 4 run.
///
/// Analysis-only metadata — never exported and never fed back into Engines 1–3.
nonisolated struct NumberPlacementReport: Sendable, Equatable {
    let regionsPlaced: Int
    let primaryCount: Int
    let fallbackCount: Int
    let averageQualityScore: Double
    let averageClearance: Double
    let averageCentreDistance: Double
    let averageReadabilityScore: Double
    let candidatesEvaluated: Int
    let candidatesPruned: Int
    let regionsWithLowClearance: Int

    static let empty = NumberPlacementReport(
        regionsPlaced: 0,
        primaryCount: 0,
        fallbackCount: 0,
        averageQualityScore: 0,
        averageClearance: 0,
        averageCentreDistance: 0,
        averageReadabilityScore: 0,
        candidatesEvaluated: 0,
        candidatesPruned: 0,
        regionsWithLowClearance: 0
    )

    static func make(from placements: [RegionLabelPlacement]) -> NumberPlacementReport {
        let count = placements.count
        guard count > 0 else { return .empty }

        let primaryCount = placements.filter { $0.method == .primary }.count
        let fallbackCount = count - primaryCount
        let qualitySum = placements.reduce(0.0) { $0 + $1.qualityScore }
        let clearanceSum = placements.reduce(0) { $0 + $1.clearance }
        let centreSum = placements.reduce(0.0) { $0 + $1.centreDistance }
        let readabilitySum = placements.reduce(0.0) { $0 + $1.readabilityScore }
        let evaluated = placements.reduce(0) { $0 + $1.candidatesEvaluated }
        let pruned = placements.reduce(0) { $0 + $1.candidatesPruned }
        let lowClearance = placements.filter { $0.clearance == 0 }.count

        return NumberPlacementReport(
            regionsPlaced: count,
            primaryCount: primaryCount,
            fallbackCount: fallbackCount,
            averageQualityScore: qualitySum / Double(count),
            averageClearance: Double(clearanceSum) / Double(count),
            averageCentreDistance: centreSum / Double(count),
            averageReadabilityScore: readabilitySum / Double(count),
            candidatesEvaluated: evaluated,
            candidatesPruned: pruned,
            regionsWithLowClearance: lowClearance
        )
    }
}
