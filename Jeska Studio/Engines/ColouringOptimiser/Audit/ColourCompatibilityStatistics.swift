//
//  ColourCompatibilityStatistics.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// One compatibility histogram band with accepted / rejected splits.
nonisolated struct ColourCompatibilityHistogramBand: Sendable, Equatable, Identifiable {
    /// Inclusive lower bound.
    let lowerBound: Double
    /// Exclusive upper bound, except the top band which includes 1.0.
    let upperBound: Double
    let totalCount: Int
    let acceptedCount: Int
    let rejectedCount: Int

    var id: String { label }

    var label: String {
        String(format: "%.2f–%.2f", lowerBound, upperBound)
    }
}

/// Count of candidates in one perceptual category.
nonisolated struct ColourCompatibilityCategoryCount: Sendable, Equatable, Identifiable {
    let category: ColourCompatibilityCategory
    let count: Int
    /// Percentage of total candidates (0…100).
    let percentage: Double

    var id: String { category.rawValue }
}

/// Aggregated colour-compatibility diagnostics for one optimisation run.
nonisolated struct ColourCompatibilityStatistics: Sendable, Equatable {
    let totalCandidates: Int
    let averageRGBDistance: Double
    let medianRGBDistance: Double
    let averageCompatibility: Double
    let lowestCompatibility: Double
    let highestCompatibility: Double
    let averageAcceptedCompatibility: Double
    let averageRejectedCompatibility: Double
    /// Fixed 0.10-wide bands from 1.00 down to 0.00.
    let histogram: [ColourCompatibilityHistogramBand]
    /// Perceptual category counts (Excellent → Very Poor).
    let categoryCounts: [ColourCompatibilityCategoryCount]

    static let empty = ColourCompatibilityStatistics(
        totalCandidates: 0,
        averageRGBDistance: 0,
        medianRGBDistance: 0,
        averageCompatibility: 0,
        lowestCompatibility: 0,
        highestCompatibility: 0,
        averageAcceptedCompatibility: 0,
        averageRejectedCompatibility: 0,
        histogram: makeEmptyHistogram(),
        categoryCounts: ColourCompatibilityCategory.allCases.map {
            ColourCompatibilityCategoryCount(category: $0, count: 0, percentage: 0)
        }
    )

    static func aggregating(_ samples: [ColourCompatibilitySample]) -> ColourCompatibilityStatistics {
        aggregating(samples, compatibility: \.normalisedCompatibility)
    }

    /// Aggregates using an alternate compatibility key (legacy / perceptual A/B).
    static func aggregating(
        _ samples: [ColourCompatibilitySample],
        compatibility: KeyPath<ColourCompatibilitySample, Double>
    ) -> ColourCompatibilityStatistics {
        guard !samples.isEmpty else { return .empty }

        let total = samples.count
        let distances = samples.map(\.rgbDistance)
        let compatibilities = samples.map { $0[keyPath: compatibility] }

        let averageRGBDistance = Double(distances.reduce(0, +)) / Double(total)
        let medianRGBDistance = median(of: distances)
        let averageCompatibility = compatibilities.reduce(0, +) / Double(total)
        let lowestCompatibility = compatibilities.min() ?? 0
        let highestCompatibility = compatibilities.max() ?? 0

        let accepted = samples.filter(\.accepted)
        let rejected = samples.filter { !$0.accepted }
        let averageAcceptedCompatibility: Double
        if accepted.isEmpty {
            averageAcceptedCompatibility = 0
        } else {
            averageAcceptedCompatibility =
                accepted.map { $0[keyPath: compatibility] }.reduce(0, +) / Double(accepted.count)
        }
        let averageRejectedCompatibility: Double
        if rejected.isEmpty {
            averageRejectedCompatibility = 0
        } else {
            averageRejectedCompatibility =
                rejected.map { $0[keyPath: compatibility] }.reduce(0, +) / Double(rejected.count)
        }

        return ColourCompatibilityStatistics(
            totalCandidates: total,
            averageRGBDistance: averageRGBDistance,
            medianRGBDistance: medianRGBDistance,
            averageCompatibility: averageCompatibility,
            lowestCompatibility: lowestCompatibility,
            highestCompatibility: highestCompatibility,
            averageAcceptedCompatibility: averageAcceptedCompatibility,
            averageRejectedCompatibility: averageRejectedCompatibility,
            histogram: makeHistogram(from: samples, compatibility: compatibility),
            categoryCounts: makeCategoryCounts(from: samples, compatibility: compatibility, total: total)
        )
    }

    // MARK: - Histogram

    /// Bands from high → low: 0.90–1.00, 0.80–0.90, …, 0.00–0.10.
    static let histogramBounds: [(lower: Double, upper: Double)] = [
        (0.90, 1.00),
        (0.80, 0.90),
        (0.70, 0.80),
        (0.60, 0.70),
        (0.50, 0.60),
        (0.40, 0.50),
        (0.30, 0.40),
        (0.20, 0.30),
        (0.10, 0.20),
        (0.00, 0.10),
    ]

    private static func makeEmptyHistogram() -> [ColourCompatibilityHistogramBand] {
        histogramBounds.map { lower, upper in
            ColourCompatibilityHistogramBand(
                lowerBound: lower,
                upperBound: upper,
                totalCount: 0,
                acceptedCount: 0,
                rejectedCount: 0
            )
        }
    }

    private static func makeHistogram(
        from samples: [ColourCompatibilitySample],
        compatibility: KeyPath<ColourCompatibilitySample, Double>
    ) -> [ColourCompatibilityHistogramBand] {
        histogramBounds.map { lower, upper in
            let inBand = samples.filter { sample in
                belongs(sample[keyPath: compatibility], lower: lower, upper: upper)
            }
            let acceptedCount = inBand.filter(\.accepted).count
            return ColourCompatibilityHistogramBand(
                lowerBound: lower,
                upperBound: upper,
                totalCount: inBand.count,
                acceptedCount: acceptedCount,
                rejectedCount: inBand.count - acceptedCount
            )
        }
    }

    /// Top band includes 1.0; lower bands are [lower, upper).
    private static func belongs(_ value: Double, lower: Double, upper: Double) -> Bool {
        if upper >= 1.0 - .ulpOfOne {
            return value >= lower && value <= 1.0
        }
        return value >= lower && value < upper
    }

    private static func makeCategoryCounts(
        from samples: [ColourCompatibilitySample],
        compatibility: KeyPath<ColourCompatibilitySample, Double>,
        total: Int
    ) -> [ColourCompatibilityCategoryCount] {
        ColourCompatibilityCategory.allCases.map { category in
            let count = samples.filter {
                ColourCompatibilityCategory.categorising($0[keyPath: compatibility]) == category
            }.count
            let percentage = total > 0 ? Double(count) / Double(total) * 100.0 : 0
            return ColourCompatibilityCategoryCount(
                category: category,
                count: count,
                percentage: percentage
            )
        }
    }

    private static func median(of values: [Int]) -> Double {
        guard !values.isEmpty else { return 0 }
        let sorted = values.sorted()
        let mid = sorted.count / 2
        if sorted.count % 2 == 0 {
            return Double(sorted[mid - 1] + sorted[mid]) / 2.0
        }
        return Double(sorted[mid])
    }
}
