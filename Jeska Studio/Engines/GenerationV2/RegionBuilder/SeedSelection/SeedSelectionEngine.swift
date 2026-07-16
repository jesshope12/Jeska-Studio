//
//  SeedSelectionEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Selects initial region seeds before growth.
///
/// # Future responsibility
///
/// - Place seeds on protected structures preferentially.
/// - Avoid over-seeding simplification zones.
/// - Honour `RegionBudget` (seed count ≤ budget maximum).
/// - Use the quantised image for colour-stable seed locations.
///
/// # Architectural rule
///
/// Receives only `RegionBuilderContext` (quantised image + `PaintabilityPlan`).
/// Must not read Visual Analysis maps.
///
/// Sprint G4.0: architecture scaffold — returns no seeds.
nonisolated protocol SeedSelectionEngine: Sendable {
    func selectSeeds(context: RegionBuilderContext) throws -> [RegionSeed]
}

/// Placeholder seed selection — emits an empty seed list.
nonisolated struct PlaceholderSeedSelectionEngine: SeedSelectionEngine {
    func selectSeeds(context: RegionBuilderContext) throws -> [RegionSeed] {
        _ = context
        return []
    }
}
