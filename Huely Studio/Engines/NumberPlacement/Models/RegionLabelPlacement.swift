//
//  RegionLabelPlacement.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

/// Label placement metadata for a single paintable region.
///
/// `position` uses the same pixel coordinate space as `PaintableRegion.centroid`
/// (integer pixel indices stored as `CGPoint`).
nonisolated struct RegionLabelPlacement: Sendable, Identifiable, Equatable {
    let regionID: UInt32
    let paletteIndex: Int
    let position: CGPoint
    /// Composite placement quality in the range 0.0…1.0.
    let qualityScore: Double
    let method: PlacementMethod
    /// Winning candidate edge clearance (Manhattan steps).
    let clearance: Int
    /// Euclidean distance from the region visual centre.
    let centreDistance: Double
    /// Readability component for the winning candidate (0…1).
    let readabilityScore: Double
    /// Candidates scored after pruning.
    let candidatesEvaluated: Int
    /// Candidates discarded by clearance / plateau pruning.
    let candidatesPruned: Int

    var id: UInt32 { regionID }

    /// Convenience for fixtures that only need core placement fields.
    init(
        regionID: UInt32,
        paletteIndex: Int,
        position: CGPoint,
        qualityScore: Double,
        method: PlacementMethod
    ) {
        self.init(
            regionID: regionID,
            paletteIndex: paletteIndex,
            position: position,
            qualityScore: qualityScore,
            method: method,
            clearance: 0,
            centreDistance: 0,
            readabilityScore: 0,
            candidatesEvaluated: 0,
            candidatesPruned: 0
        )
    }

    init(
        regionID: UInt32,
        paletteIndex: Int,
        position: CGPoint,
        qualityScore: Double,
        method: PlacementMethod,
        clearance: Int,
        centreDistance: Double,
        readabilityScore: Double,
        candidatesEvaluated: Int,
        candidatesPruned: Int
    ) {
        self.regionID = regionID
        self.paletteIndex = paletteIndex
        self.position = position
        self.qualityScore = qualityScore
        self.method = method
        self.clearance = clearance
        self.centreDistance = centreDistance
        self.readabilityScore = readabilityScore
        self.candidatesEvaluated = candidatesEvaluated
        self.candidatesPruned = candidatesPruned
    }
}
