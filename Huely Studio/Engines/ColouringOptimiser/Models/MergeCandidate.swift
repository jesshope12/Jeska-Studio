//
//  MergeCandidate.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// A scored evaluation of a potential region merge.
struct MergeScore: Sendable, Equatable {
    let sizeBenefit: Double
    let sharedEdgeStrength: Double
    let colourCompatibility: Double
    let shapeImprovement: Double
    let visualImpactPenalty: Double
    let detailPreservation: Double
    let totalScore: Double
    let accepted: Bool
}

/// An adjacent region pair eligible for merge evaluation.
struct MergeCandidate: Sendable, Equatable {
    let regionA: EnrichedRegion
    let regionB: EnrichedRegion
    let sharedBoundaryLength: Int
}
