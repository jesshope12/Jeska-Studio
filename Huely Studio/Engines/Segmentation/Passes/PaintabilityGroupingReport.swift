//
//  PaintabilityGroupingReport.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Why a region was classified as a paintability-grouping candidate (Phase 5.2).
nonisolated enum PaintabilityGroupingReason: String, Sendable, Equatable, CaseIterable, CustomStringConvertible {
    case weakTonalVariation
    case sameSurfaceShading
    case softGradientFragment
    case enclosedInteriorGroup

    var description: String {
        switch self {
        case .weakTonalVariation:
            "Weak tonal variation"
        case .sameSurfaceShading:
            "Same surface shading"
        case .softGradientFragment:
            "Soft gradient fragment"
        case .enclosedInteriorGroup:
            "Enclosed interior group"
        }
    }
}

/// One deterministic paintability-grouping merge.
nonisolated struct PaintabilityGroupingRecord: Sendable, Equatable, Identifiable {
    let removedRegionID: UInt32
    let mergeTargetID: UInt32
    let reason: PaintabilityGroupingReason
    let colourCompatibility: Double
    let visualImportance: Double
    let groupedRegionSize: Int
    let sharedBoundaryLength: Int
    let samePerceivedSurface: Bool

    var id: UInt32 { removedRegionID }
}

/// Diagnostics for the Paintability Grouping segmentation pass.
nonisolated struct PaintabilityGroupingReport: Sendable, Equatable {
    let candidatesFound: Int
    /// Candidates that selected a merge target (before conflict resolution).
    let mergesAttempted: Int
    let successfulGroups: Int
    let averageGroupedSize: Double
    let largestGroupedArea: Int
    let averageCompatibility: Double
    let averageImportance: Double
    let records: [PaintabilityGroupingRecord]
    let executionSeconds: TimeInterval

    static let empty = PaintabilityGroupingReport(
        candidatesFound: 0,
        mergesAttempted: 0,
        successfulGroups: 0,
        averageGroupedSize: 0,
        largestGroupedArea: 0,
        averageCompatibility: 0,
        averageImportance: 0,
        records: [],
        executionSeconds: 0
    )

    static func make(
        candidatesFound: Int,
        records: [PaintabilityGroupingRecord],
        executionSeconds: TimeInterval,
        mergesAttempted: Int? = nil
    ) -> PaintabilityGroupingReport {
        let sizes = records.map(\.groupedRegionSize)
        let averageSize: Double
        let averageCompatibility: Double
        let averageImportance: Double
        if records.isEmpty {
            averageSize = 0
            averageCompatibility = 0
            averageImportance = 0
        } else {
            let count = Double(records.count)
            averageSize = Double(sizes.reduce(0, +)) / count
            averageCompatibility = records.map(\.colourCompatibility).reduce(0, +) / count
            averageImportance = records.map(\.visualImportance).reduce(0, +) / count
        }

        return PaintabilityGroupingReport(
            candidatesFound: candidatesFound,
            mergesAttempted: mergesAttempted ?? records.count,
            successfulGroups: records.count,
            averageGroupedSize: averageSize,
            largestGroupedArea: sizes.max() ?? 0,
            averageCompatibility: averageCompatibility,
            averageImportance: averageImportance,
            records: records,
            executionSeconds: executionSeconds
        )
    }

    func record(forRemovedRegionID regionID: UInt32) -> PaintabilityGroupingRecord? {
        records.first { $0.removedRegionID == regionID }
    }

    func recordsAbsorbing(into regionID: UInt32) -> [PaintabilityGroupingRecord] {
        records.filter { $0.mergeTargetID == regionID }
    }
}
