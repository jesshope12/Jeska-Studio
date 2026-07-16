//
//  ShapeRecoveryReport.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Why a region was classified as a Shape Recovery candidate (Phase 4.2).
nonisolated enum ShapeRecoveryReason: String, Sendable, Equatable, CaseIterable, CustomStringConvertible {
    case enclosedInteriorFragment
    case repeatedColourIsland
    case textureFragmentation
    case isolatedInteriorBoundary

    var description: String {
        switch self {
        case .enclosedInteriorFragment:
            "Enclosed interior fragment"
        case .repeatedColourIsland:
            "Repeated colour island"
        case .textureFragmentation:
            "Unnecessary texture fragmentation"
        case .isolatedInteriorBoundary:
            "Isolated interior boundary"
        }
    }
}

/// One deterministic Shape Recovery merge.
nonisolated struct ShapeRecoveryRecord: Sendable, Equatable, Identifiable {
    let removedRegionID: UInt32
    let mergeTargetID: UInt32
    let reason: ShapeRecoveryReason
    let colourCompatibility: Double
    let visualImportance: Double
    let importancePenalty: Double
    let removedRegionSize: Int
    let recoveredRegionSize: Int
    let sharedBoundaryLength: Int
    let enclosureScore: Double

    var id: UInt32 { removedRegionID }
}

/// Diagnostics for the Shape Recovery paintability pass.
nonisolated struct ShapeRecoveryReport: Sendable, Equatable {
    let candidatesAnalysed: Int
    let regionsMerged: Int
    let interiorFragmentsRemoved: Int
    let averageRecoveredRegionSize: Double
    let largestRecoveredRegion: Int
    let averageCompatibility: Double
    let averageImportancePenalty: Double
    let records: [ShapeRecoveryRecord]
    let executionSeconds: TimeInterval

    static let empty = ShapeRecoveryReport(
        candidatesAnalysed: 0,
        regionsMerged: 0,
        interiorFragmentsRemoved: 0,
        averageRecoveredRegionSize: 0,
        largestRecoveredRegion: 0,
        averageCompatibility: 0,
        averageImportancePenalty: 0,
        records: [],
        executionSeconds: 0
    )

    static func make(
        candidatesAnalysed: Int,
        records: [ShapeRecoveryRecord],
        executionSeconds: TimeInterval
    ) -> ShapeRecoveryReport {
        let recoveredSizes = records.map(\.recoveredRegionSize)
        let averageRecovered: Double
        if recoveredSizes.isEmpty {
            averageRecovered = 0
        } else {
            averageRecovered = Double(recoveredSizes.reduce(0, +)) / Double(recoveredSizes.count)
        }

        let averageCompatibility: Double
        let averageImportancePenalty: Double
        if records.isEmpty {
            averageCompatibility = 0
            averageImportancePenalty = 0
        } else {
            let count = Double(records.count)
            averageCompatibility = records.map(\.colourCompatibility).reduce(0, +) / count
            averageImportancePenalty = records.map(\.importancePenalty).reduce(0, +) / count
        }

        return ShapeRecoveryReport(
            candidatesAnalysed: candidatesAnalysed,
            regionsMerged: records.count,
            interiorFragmentsRemoved: records.count,
            averageRecoveredRegionSize: averageRecovered,
            largestRecoveredRegion: recoveredSizes.max() ?? 0,
            averageCompatibility: averageCompatibility,
            averageImportancePenalty: averageImportancePenalty,
            records: records,
            executionSeconds: executionSeconds
        )
    }

    func record(forRemovedRegionID regionID: UInt32) -> ShapeRecoveryRecord? {
        records.first { $0.removedRegionID == regionID }
    }

    func recordsAbsorbing(into regionID: UInt32) -> [ShapeRecoveryRecord] {
        records.filter { $0.mergeTargetID == regionID }
    }
}
