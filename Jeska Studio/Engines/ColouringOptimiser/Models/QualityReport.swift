//
//  QualityReport.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Quality assessment of an optimised paint-by-number region map.
///
/// This report will become the basis for future automated quality assessment
/// of Jeska artwork. Scores are normalised to the range 0.0–1.0.
nonisolated struct QualityReport: Sendable, Equatable {
    let overallQualityScore: Double
    let paintabilityScore: Double
    let visualFidelityScore: Double
    let complexityScore: Double
    let regionCount: Int
    let tinyRegionCount: Int
    let averageRegionSize: Double
    let largestRegion: Int
    let smallestRegion: Int
    let numberOfMergesApplied: Int
}
