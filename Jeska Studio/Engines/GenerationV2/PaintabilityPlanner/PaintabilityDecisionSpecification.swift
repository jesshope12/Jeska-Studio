//
//  PaintabilityDecisionSpecification.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Design specification for Generation Engine v2 — Engine 3 decisions.
///
/// # Role
///
/// The Paintability Decision Engine reads `VisualAnalysis` and emits a
/// `PaintabilityPlan` **before** any regions exist. It does not label pixels,
/// create regions, merge, or split.
///
/// Implemented by `PaintabilityDecisionEvaluator` /
/// `DeterministicPaintabilityDecisionEngine` (Sprint G3.1).
///
/// # Inputs
///
/// - `EdgeMap` — hard object boundaries
/// - `GradientMap` — smooth tonal transitions
/// - `TextureMap` — repeated fine detail
/// - `ColourContinuityMap` — same continuous painted surface
/// - `NoiseMap` — insignificant speckles
/// - `SaliencyMap` — visual importance to preserve
///
/// # Decision rules (implemented)
///
/// ## R1 — Protect strong object boundaries
/// Classic gates: edge ≥ 0.35 **and** continuity ≤ 0.45. Mark
/// `protectedBoundaries` with strength `edge × (1 − continuity)`, then
/// interpret with `detailPreservation`. Region Builder must not grow across
/// these cuts. Gated by R7 (noise cannot create protected boundaries).
///
/// ## R2 — Protect soft gradients as continuous surfaces
/// Classic gates: smoothness ≥ 0.12, continuity ≥ 0.40, edge < 0.50. Mark
/// `protectedGradients` with strength `smoothness × continuity × (1 − edge)`,
/// then interpret with `detailPreservation`.
///
/// ## R3 — Mark simplification zones in busy / noisy areas
/// Classic gates: texture ≥ 0.35 and/or noise ≥ 0.25 — and saliency < 0.55.
/// Gates shift with `targetComplexity`. Strength
/// `max(texture, noise) × (1 − saliency)`. Prefer fewer, larger regions.
///
/// ## R4 — Set a region budget from content pressure
/// Derive `regionBudget` from pixel count (base ≈ pixels / 1200, clamped
/// 24…400), raised by mean saliency, lowered by mean texture/noise
/// simplification pressure, then scaled by `targetComplexity` (identity at 0.5).
///
/// ## R5 — Prefer growth along continuous paint
/// Classic gate: continuity ≥ 0.45 and protected-boundary strength < 0.50
/// (continuity minimum scales with `detailPreservation`). Mark
/// `preferredRegionGrowth` with
/// `continuity × (1 − boundary) × (0.70 + 0.30 × gradientProtection)`.
///
/// ## R6 — Protect salient structures within the budget
/// Classic gate: saliency ≥ 0.40 (scaled by `detailPreservation`). Mark
/// `protectedStructures` with `saliency × (0.60 + 0.40 × edge)`, then
/// detail-interpret. Gated by R7.
///
/// ## R7 — Noise never outranks structure
/// If noise likelihood ≥ 0.50, R1 and R6 strengths are forced to `0`.
/// Noise feeds simplification zones (R3) only.
///
/// ## R8 — Decision-only stage
/// The engine outputs a `PaintabilityPlan` only. Creating, merging, splitting,
/// or scoring regions is forbidden here.
///
/// # Generation v1
///
/// These rules do not alter Connected Components or the Colouring Optimiser.
nonisolated enum PaintabilityDecisionSpecification {
    /// Identifiers for the implemented decision rules.
    nonisolated enum Rule: String, Sendable, CaseIterable {
        /// R1 — strong edges + low continuity → protected boundaries.
        case protectStrongBoundaries = "R1"
        /// R2 — smooth gradients + continuity → protected gradients.
        case protectSoftGradients = "R2"
        /// R3 — texture / noise (without saliency) → simplification zones.
        case markSimplificationZones = "R3"
        /// R4 — saliency + simplification pressure → region budget.
        case setRegionBudget = "R4"
        /// R5 — high continuity, open boundaries → preferred growth.
        case preferContinuousGrowth = "R5"
        /// R6 — high saliency (+ edges) → protected structures.
        case protectSalientStructures = "R6"
        /// R7 — noise cannot create protected structure.
        case noiseNeverOutranksStructure = "R7"
        /// R8 — plan only; no region geometry.
        case decisionOnlyNoRegions = "R8"
    }
}
