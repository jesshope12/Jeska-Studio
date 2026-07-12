//
//  NoiseRemovalReport.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Why a region was classified as removable noise (Phase 4.1).
nonisolated enum NoiseRemovalReason: String, Sendable, Equatable, CaseIterable, CustomStringConvertible {
    case isolatedIsland
    case tinySpeckle
    case microscopicFragment
    case extremeSliver

    var description: String {
        switch self {
        case .isolatedIsland:
            "Isolated pixel island"
        case .tinySpeckle:
            "Tiny enclosed speckle"
        case .microscopicFragment:
            "Microscopic fragment"
        case .extremeSliver:
            "Extremely thin sliver"
        }
    }
}

/// One deterministic noise-removal merge.
nonisolated struct NoiseRemovalRecord: Sendable, Equatable, Identifiable {
    let removedRegionID: UInt32
    let mergeTargetID: UInt32
    let reason: NoiseRemovalReason
    let colourCompatibility: Double
    let visualImportance: Double
    let removedRegionSize: Int
    let sharedBoundaryLength: Int

    var id: UInt32 { removedRegionID }
}

/// Diagnostics for the Noise Removal paintability pass.
nonisolated struct NoiseRemovalReport: Sendable, Equatable {
    let candidatesFound: Int
    let mergesPerformed: Int
    let averageRemovedRegionSize: Double
    let largestRemovedRegion: Int
    let smallestRemovedRegion: Int
    let records: [NoiseRemovalRecord]
    let executionSeconds: TimeInterval

    static let empty = NoiseRemovalReport(
        candidatesFound: 0,
        mergesPerformed: 0,
        averageRemovedRegionSize: 0,
        largestRemovedRegion: 0,
        smallestRemovedRegion: 0,
        records: [],
        executionSeconds: 0
    )

    static func make(
        candidatesFound: Int,
        records: [NoiseRemovalRecord],
        executionSeconds: TimeInterval
    ) -> NoiseRemovalReport {
        let sizes = records.map(\.removedRegionSize)
        let average: Double
        if sizes.isEmpty {
            average = 0
        } else {
            average = Double(sizes.reduce(0, +)) / Double(sizes.count)
        }
        return NoiseRemovalReport(
            candidatesFound: candidatesFound,
            mergesPerformed: records.count,
            averageRemovedRegionSize: average,
            largestRemovedRegion: sizes.max() ?? 0,
            smallestRemovedRegion: sizes.min() ?? 0,
            records: records,
            executionSeconds: executionSeconds
        )
    }

    func record(forRemovedRegionID regionID: UInt32) -> NoiseRemovalRecord? {
        records.first { $0.removedRegionID == regionID }
    }

    func recordsAbsorbing(into regionID: UInt32) -> [NoiseRemovalRecord] {
        records.filter { $0.mergeTargetID == regionID }
    }
}
