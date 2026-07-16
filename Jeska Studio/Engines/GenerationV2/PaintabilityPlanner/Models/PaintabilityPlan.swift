//
//  PaintabilityPlan.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Decisions that Generation v2 Engine 3 makes **before** any regions exist.
///
/// Consumed later by Region Builder (growth / boundaries) and Region Refinement
/// (simplification). Descriptive planning only — this type never contains region
/// labels, merges, or pixel ownership.
///
/// See `PaintabilityDecisionSpecification` for the rules that will populate these
/// fields from `VisualAnalysis`.
nonisolated struct PaintabilityPlan: Sendable, Equatable {
    /// Width of the planned image, in pixels.
    let width: Int
    /// Height of the planned image, in pixels.
    let height: Int

    /// How many paintable regions the build stage should aim for.
    let regionBudget: RegionBudget
    /// Boundaries that must not be crossed when growing regions.
    let protectedBoundaries: ProtectedBoundaryPlan
    /// Soft tonal ramps that should stay coherent (not hard-cut).
    let protectedGradients: ProtectedGradientPlan
    /// Busy / noisy areas where aggressive simplification is preferred.
    let simplificationZones: SimplificationZonePlan
    /// Preferred directions / modes for growing regions across continuous paint.
    let preferredRegionGrowth: PreferredRegionGrowthPlan
    /// High-saliency structures that must survive within the region budget.
    let protectedStructures: ProtectedStructurePlan

    /// `true` while this plan has not been populated by a real decision pass.
    let isPlaceholder: Bool

    /// Empty scaffold plan sized to the analysis frame.
    static func placeholder(width: Int, height: Int) -> PaintabilityPlan {
        PaintabilityPlan(
            width: width,
            height: height,
            regionBudget: .placeholder,
            protectedBoundaries: .placeholder(width: width, height: height),
            protectedGradients: .placeholder(width: width, height: height),
            simplificationZones: .placeholder(width: width, height: height),
            preferredRegionGrowth: .placeholder(width: width, height: height),
            protectedStructures: .placeholder(width: width, height: height),
            isPlaceholder: true
        )
    }

    /// Backward-compatible empty plan (zero-sized scaffold).
    static let empty = PaintabilityPlan.placeholder(width: 0, height: 0)
}

// MARK: - Region budget

/// Target and bounds for how many paintable regions Engine 4 may create.
///
/// Derived eventually from difficulty, saliency mass, and simplification pressure.
nonisolated struct RegionBudget: Sendable, Equatable {
    /// Soft target region count (unset while placeholder).
    let targetRegionCount: Int?
    /// Inclusive lower bound (unset while placeholder).
    let minimumRegionCount: Int?
    /// Inclusive upper bound (unset while placeholder).
    let maximumRegionCount: Int?
    /// `true` while budget values have not been decided.
    let isPlaceholder: Bool

    static let placeholder = RegionBudget(
        targetRegionCount: nil,
        minimumRegionCount: nil,
        maximumRegionCount: nil,
        isPlaceholder: true
    )
}

// MARK: - Protected boundaries

/// Pixels / edges that Region Builder must treat as hard cuts.
///
/// Sourced primarily from strong `EdgeMap` responses that coincide with
/// low colour continuity (true object silhouettes).
nonisolated struct ProtectedBoundaryPlan: Sendable, Equatable {
    let width: Int
    let height: Int
    /// `true` while protection masks have not been decided.
    let isPlaceholder: Bool

    static func placeholder(width: Int, height: Int) -> ProtectedBoundaryPlan {
        ProtectedBoundaryPlan(width: width, height: height, isPlaceholder: true)
    }
}

// MARK: - Protected gradients

/// Soft tonal transitions that should remain coherent painted surfaces.
///
/// Sourced primarily from high `GradientMap` smoothness with supportive
/// `ColourContinuityMap` scores — colours may differ, surface continues.
nonisolated struct ProtectedGradientPlan: Sendable, Equatable {
    let width: Int
    let height: Int
    /// `true` while protection masks have not been decided.
    let isPlaceholder: Bool

    static func placeholder(width: Int, height: Int) -> ProtectedGradientPlan {
        ProtectedGradientPlan(width: width, height: height, isPlaceholder: true)
    }
}

// MARK: - Simplification zones

/// Areas where Region Builder / Refinement should prefer fewer, larger regions.
///
/// Sourced primarily from high `TextureMap` density and/or high `NoiseMap`
/// likelihood — busy flecks that should not become tiny paint cells.
nonisolated struct SimplificationZonePlan: Sendable, Equatable {
    let width: Int
    let height: Int
    /// `true` while zone masks have not been decided.
    let isPlaceholder: Bool

    static func placeholder(width: Int, height: Int) -> SimplificationZonePlan {
        SimplificationZonePlan(width: width, height: height, isPlaceholder: true)
    }
}

// MARK: - Preferred region growth

/// Guidance for how Region Builder should expand regions across continuous paint.
///
/// Prefer growth along high `ColourContinuityMap` / protected-gradient areas and
/// away from protected boundaries.
nonisolated struct PreferredRegionGrowthPlan: Sendable, Equatable {
    let width: Int
    let height: Int
    /// `true` while growth guidance has not been decided.
    let isPlaceholder: Bool

    static func placeholder(width: Int, height: Int) -> PreferredRegionGrowthPlan {
        PreferredRegionGrowthPlan(width: width, height: height, isPlaceholder: true)
    }
}

// MARK: - Protected structures

/// High-importance structures that must be preserved within the region budget.
///
/// Sourced primarily from `SaliencyMap`, reinforced by strong edges.
nonisolated struct ProtectedStructurePlan: Sendable, Equatable {
    let width: Int
    let height: Int
    /// `true` while protection masks have not been decided.
    let isPlaceholder: Bool

    static func placeholder(width: Int, height: Int) -> ProtectedStructurePlan {
        ProtectedStructurePlan(width: width, height: height, isPlaceholder: true)
    }
}
