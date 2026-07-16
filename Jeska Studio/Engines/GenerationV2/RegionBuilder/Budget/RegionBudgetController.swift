//
//  RegionBudgetController.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Enforces the plan’s `RegionBudget` during Region Builder.
///
/// # Future responsibility
///
/// - Cap seed count and grown region count within min / target / max.
/// - Prefer dropping low-priority seeds in simplification zones when over budget.
/// - Preserve protected-structure seeds when trimming.
///
/// # Architectural rule
///
/// Reads budget and related plan fields from `RegionBuilderContext` only.
/// Must not read Visual Analysis maps.
///
/// Sprint G4.0: architecture scaffold — passes regions through unchanged.
nonisolated protocol RegionBudgetControlling: Sendable {
    func enforceBudget(
        context: RegionBuilderContext,
        regions: [BuiltRegion]
    ) throws -> [BuiltRegion]
}

/// Placeholder budget controller — no trimming or expansion yet.
nonisolated struct PlaceholderRegionBudgetController: RegionBudgetControlling {
    func enforceBudget(
        context: RegionBuilderContext,
        regions: [BuiltRegion]
    ) throws -> [BuiltRegion] {
        _ = context
        return regions
    }
}
