//
//  ImportanceCache.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Deterministic lookup cache for Phase 3.6 simplification analysis.
///
/// Engine 3 queries `visualImportance` for importance-aware merge scoring.
nonisolated struct ImportanceCache: Sendable, Equatable {
    private let importanceByID: [UInt32: RegionImportance]
    private let shapeByID: [UInt32: ShapeQuality]

    /// Ordered region IDs present in the cache (ascending).
    let regionIDs: [UInt32]

    init(
        importances: [RegionImportance],
        shapes: [UInt32: ShapeQuality]
    ) {
        let sorted = importances.sorted { $0.regionID < $1.regionID }
        self.importanceByID = Dictionary(uniqueKeysWithValues: sorted.map { ($0.regionID, $0) })
        self.shapeByID = shapes
        self.regionIDs = sorted.map(\.regionID)
    }

    var count: Int { regionIDs.count }

    func importance(for regionID: UInt32) -> RegionImportance? {
        importanceByID[regionID]
    }

    func shapeQuality(for regionID: UInt32) -> ShapeQuality? {
        shapeByID[regionID]
    }

    func noiseProbability(for regionID: UInt32) -> Double? {
        importanceByID[regionID]?.noiseProbability
    }

    /// All importance records in ascending region-ID order.
    var allImportances: [RegionImportance] {
        regionIDs.compactMap { importanceByID[$0] }
    }
}
