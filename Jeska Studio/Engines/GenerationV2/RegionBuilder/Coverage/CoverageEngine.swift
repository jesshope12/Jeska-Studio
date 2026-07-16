//
//  CoverageEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Ensures the built region set covers the full quantised image.
///
/// # Future responsibility
///
/// - Detect uncovered pixels after growth.
/// - Assign leftover pixels without violating protected boundaries.
/// - Report whether coverage is complete for `RegionBuilderResult`.
///
/// # Architectural rule
///
/// Uses quantised image dimensions and the plan from `RegionBuilderContext`.
/// Must not read Visual Analysis maps.
///
/// Sprint G4.0: architecture scaffold — reports incomplete coverage.
nonisolated protocol CoverageEngine: Sendable {
    func ensureCoverage(
        context: RegionBuilderContext,
        regions: [BuiltRegion]
    ) throws -> CoverageResult
}

/// Result of a coverage pass.
nonisolated struct CoverageResult: Sendable {
    /// Regions after any coverage fill-in (unchanged in the scaffold).
    let regions: [BuiltRegion]
    /// `true` when every image pixel belongs to a region.
    let isComplete: Bool
}

/// Placeholder coverage — does not fill gaps; marks coverage incomplete.
nonisolated struct PlaceholderCoverageEngine: CoverageEngine {
    func ensureCoverage(
        context: RegionBuilderContext,
        regions: [BuiltRegion]
    ) throws -> CoverageResult {
        _ = context
        return CoverageResult(regions: regions, isComplete: false)
    }
}
