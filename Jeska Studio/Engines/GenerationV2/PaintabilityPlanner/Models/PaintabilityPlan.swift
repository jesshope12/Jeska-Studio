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
/// Populated by `DeterministicPaintabilityDecisionEngine` from `VisualAnalysis`
/// using `PaintabilityDecisionSpecification` rules R1–R8.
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
/// Derived from image size, saliency mass, and simplification pressure (R4).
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

    init(targetRegionCount: Int, minimumRegionCount: Int, maximumRegionCount: Int) {
        self.targetRegionCount = targetRegionCount
        self.minimumRegionCount = minimumRegionCount
        self.maximumRegionCount = maximumRegionCount
        self.isPlaceholder = false
    }

    private init(
        targetRegionCount: Int?,
        minimumRegionCount: Int?,
        maximumRegionCount: Int?,
        isPlaceholder: Bool
    ) {
        self.targetRegionCount = targetRegionCount
        self.minimumRegionCount = minimumRegionCount
        self.maximumRegionCount = maximumRegionCount
        self.isPlaceholder = isPlaceholder
    }
}

// MARK: - Protected boundaries

/// Pixels that Region Builder must treat as hard cuts (R1).
///
/// When `isPlaceholder` is `false`, `strengths` is row-major in `0...1`
/// (higher ⇒ stronger protection).
nonisolated struct ProtectedBoundaryPlan: Sendable, Equatable {
    let width: Int
    let height: Int
    let strengths: [Float]
    let isPlaceholder: Bool

    static func placeholder(width: Int, height: Int) -> ProtectedBoundaryPlan {
        ProtectedBoundaryPlan(width: width, height: height, strengths: [], isPlaceholder: true)
    }

    init(width: Int, height: Int, strengths: [Float]) {
        precondition(strengths.count == width * height)
        self.width = width
        self.height = height
        self.strengths = strengths
        self.isPlaceholder = false
    }

    private init(width: Int, height: Int, strengths: [Float], isPlaceholder: Bool) {
        self.width = width
        self.height = height
        self.strengths = strengths
        self.isPlaceholder = isPlaceholder
    }
}

// MARK: - Protected gradients

/// Soft tonal transitions that should remain coherent (R2).
nonisolated struct ProtectedGradientPlan: Sendable, Equatable {
    let width: Int
    let height: Int
    let strengths: [Float]
    let isPlaceholder: Bool

    static func placeholder(width: Int, height: Int) -> ProtectedGradientPlan {
        ProtectedGradientPlan(width: width, height: height, strengths: [], isPlaceholder: true)
    }

    init(width: Int, height: Int, strengths: [Float]) {
        precondition(strengths.count == width * height)
        self.width = width
        self.height = height
        self.strengths = strengths
        self.isPlaceholder = false
    }

    private init(width: Int, height: Int, strengths: [Float], isPlaceholder: Bool) {
        self.width = width
        self.height = height
        self.strengths = strengths
        self.isPlaceholder = isPlaceholder
    }
}

// MARK: - Simplification zones

/// Areas where Builder / Refinement should prefer fewer, larger regions (R3).
nonisolated struct SimplificationZonePlan: Sendable, Equatable {
    let width: Int
    let height: Int
    let strengths: [Float]
    let isPlaceholder: Bool

    static func placeholder(width: Int, height: Int) -> SimplificationZonePlan {
        SimplificationZonePlan(width: width, height: height, strengths: [], isPlaceholder: true)
    }

    init(width: Int, height: Int, strengths: [Float]) {
        precondition(strengths.count == width * height)
        self.width = width
        self.height = height
        self.strengths = strengths
        self.isPlaceholder = false
    }

    private init(width: Int, height: Int, strengths: [Float], isPlaceholder: Bool) {
        self.width = width
        self.height = height
        self.strengths = strengths
        self.isPlaceholder = isPlaceholder
    }
}

// MARK: - Preferred region growth

/// Guidance for expanding regions across continuous paint (R5).
nonisolated struct PreferredRegionGrowthPlan: Sendable, Equatable {
    let width: Int
    let height: Int
    let strengths: [Float]
    let isPlaceholder: Bool

    static func placeholder(width: Int, height: Int) -> PreferredRegionGrowthPlan {
        PreferredRegionGrowthPlan(width: width, height: height, strengths: [], isPlaceholder: true)
    }

    init(width: Int, height: Int, strengths: [Float]) {
        precondition(strengths.count == width * height)
        self.width = width
        self.height = height
        self.strengths = strengths
        self.isPlaceholder = false
    }

    private init(width: Int, height: Int, strengths: [Float], isPlaceholder: Bool) {
        self.width = width
        self.height = height
        self.strengths = strengths
        self.isPlaceholder = isPlaceholder
    }
}

// MARK: - Protected structures

/// High-importance structures to preserve within the region budget (R6 / R7).
nonisolated struct ProtectedStructurePlan: Sendable, Equatable {
    let width: Int
    let height: Int
    let strengths: [Float]
    let isPlaceholder: Bool

    static func placeholder(width: Int, height: Int) -> ProtectedStructurePlan {
        ProtectedStructurePlan(width: width, height: height, strengths: [], isPlaceholder: true)
    }

    init(width: Int, height: Int, strengths: [Float]) {
        precondition(strengths.count == width * height)
        self.width = width
        self.height = height
        self.strengths = strengths
        self.isPlaceholder = false
    }

    private init(width: Int, height: Int, strengths: [Float], isPlaceholder: Bool) {
        self.width = width
        self.height = height
        self.strengths = strengths
        self.isPlaceholder = isPlaceholder
    }
}
