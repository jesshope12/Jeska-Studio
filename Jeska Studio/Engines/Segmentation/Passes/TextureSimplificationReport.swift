//
//  TextureSimplificationReport.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Why a region was classified as removable photographic texture (Phase 5.1).
nonisolated enum TextureSimplificationReason: String, Sendable, Equatable, CaseIterable, CustomStringConvertible {
    case microscopicTexture
    case isolatedTextureIsland
    case weakContrastSpeckle
    case enclosedTextureFragment

    var description: String {
        switch self {
        case .microscopicTexture:
            "Microscopic texture fragment"
        case .isolatedTextureIsland:
            "Isolated texture island"
        case .weakContrastSpeckle:
            "Weak-contrast texture speckle"
        case .enclosedTextureFragment:
            "Enclosed texture fragment"
        }
    }
}

/// One deterministic texture-simplification merge.
nonisolated struct TextureSimplificationRecord: Sendable, Equatable, Identifiable {
    let removedRegionID: UInt32
    let mergeTargetID: UInt32
    let reason: TextureSimplificationReason
    let colourCompatibility: Double
    let visualImportance: Double
    let removedRegionSize: Int
    let sharedBoundaryLength: Int

    var id: UInt32 { removedRegionID }
}

/// Diagnostics for the Texture Simplification segmentation pass.
nonisolated struct TextureSimplificationReport: Sendable, Equatable {
    let candidatesFound: Int
    /// Candidates that selected a merge target (before conflict resolution).
    let mergesAttempted: Int
    let candidatesMerged: Int
    let averageRemovedSize: Double
    let largestRemovedSize: Int
    let smallestRemovedSize: Int
    let averageCompatibility: Double
    let averageImportance: Double
    let records: [TextureSimplificationRecord]
    let executionSeconds: TimeInterval

    static let empty = TextureSimplificationReport(
        candidatesFound: 0,
        mergesAttempted: 0,
        candidatesMerged: 0,
        averageRemovedSize: 0,
        largestRemovedSize: 0,
        smallestRemovedSize: 0,
        averageCompatibility: 0,
        averageImportance: 0,
        records: [],
        executionSeconds: 0
    )

    static func make(
        candidatesFound: Int,
        records: [TextureSimplificationRecord],
        executionSeconds: TimeInterval,
        mergesAttempted: Int? = nil
    ) -> TextureSimplificationReport {
        let sizes = records.map(\.removedRegionSize)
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

        return TextureSimplificationReport(
            candidatesFound: candidatesFound,
            mergesAttempted: mergesAttempted ?? records.count,
            candidatesMerged: records.count,
            averageRemovedSize: averageSize,
            largestRemovedSize: sizes.max() ?? 0,
            smallestRemovedSize: sizes.min() ?? 0,
            averageCompatibility: averageCompatibility,
            averageImportance: averageImportance,
            records: records,
            executionSeconds: executionSeconds
        )
    }

    func record(forRemovedRegionID regionID: UInt32) -> TextureSimplificationRecord? {
        records.first { $0.removedRegionID == regionID }
    }

    func recordsAbsorbing(into regionID: UInt32) -> [TextureSimplificationRecord] {
        records.filter { $0.mergeTargetID == regionID }
    }
}
