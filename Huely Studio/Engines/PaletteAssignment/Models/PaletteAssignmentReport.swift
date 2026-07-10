//
//  PaletteAssignmentReport.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Export-oriented metadata describing how the final palette was built.
nonisolated struct PaletteAssignmentReport: Sendable, Equatable {
    /// Quantisation indices referenced by at least one region, sorted ascending.
    let usedQuantisationIndices: [Int]
    /// Quantisation indices present in the source palette but unused by regions.
    let unusedQuantisationIndices: [Int]
    /// Number of unique final colours after RGB deduplication.
    let deduplicatedColourCount: Int
    /// Groups of quantisation indices that collapsed to the same RGB.
    /// Each group is sorted ascending; groups are ordered by their minimum index.
    let duplicateRGBGroups: [[Int]]
}
