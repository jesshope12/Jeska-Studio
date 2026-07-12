//
//  MergeCandidate.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// A scored evaluation of a potential region merge.
nonisolated struct MergeScore: Sendable, Equatable {
    let sizeBenefit: Double
    let sharedEdgeStrength: Double
    let colourCompatibility: Double
    let shapeImprovement: Double
    let visualImpactPenalty: Double
    let detailPreservation: Double
    /// Estimated post-merge shape improvement (compactness / sliver reduction).
    let mergedShapeBenefit: Double
    /// Estimated improvement in number-placement suitability.
    let placementSuitabilityBenefit: Double
    /// Weighted `visualImportance` penalty subtracted from the base score.
    let importancePenalty: Double
    /// Weighted-sum score before subtracting `importancePenalty`.
    let baseScore: Double
    let totalScore: Double
    let accepted: Bool
    /// Deterministic primary reason for acceptance or rejection.
    let primaryReason: MergeQualityReason
}

/// An adjacent region pair eligible for merge evaluation.
nonisolated struct MergeCandidate: Sendable, Equatable {
    let regionA: EnrichedRegion
    let regionB: EnrichedRegion
    let sharedBoundaryLength: Int
}
