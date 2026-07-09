//
//  SegmentationStatistics.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Factual summary of a segmentation result.
///
/// Contains only structural measurements. No quality judgements are made here.
nonisolated struct SegmentationStatistics: Sendable {
    let totalRegions: Int
    let regionsPerPaletteIndex: [Int: Int]
    let smallestRegionPixels: Int
    let largestRegionPixels: Int
}
