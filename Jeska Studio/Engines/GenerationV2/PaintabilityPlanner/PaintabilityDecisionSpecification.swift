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
/// The Paintability Decision Engine reads `VisualAnalysis` (and shared
/// quantisation context) and emits a `PaintabilityPlan` **before** any regions
/// exist. It does not label pixels, create regions, merge, or split.
///
/// Region Builder (Engine 4) and Region Refinement (Engine 5) are the consumers.
/// This file documents the decision rules those engines will eventually honour;
/// Sprint G3.0 is architecture only — no rule evaluation is implemented yet.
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
/// # Decision rules (future behaviour)
///
/// ## R1 — Protect strong object boundaries
/// Where edge strength is high **and** colour continuity is low, mark
/// `protectedBoundaries`. Region Builder must not grow across these cuts.
///
/// ## R2 — Protect soft gradients as continuous surfaces
/// Where gradient smoothness is high **and** continuity is supportive, mark
/// `protectedGradients`. Neighbouring palette steps on a ramp should stay
/// coherent rather than becoming hard-cut micro-regions.
///
/// ## R3 — Mark simplification zones in busy / noisy areas
/// Where texture density is high and/or noise likelihood is high — and saliency
/// is not protecting the fleck — mark `simplificationZones`. Prefer fewer,
/// larger regions; do not spend budget on speckles.
///
/// ## R4 — Set a region budget from difficulty and content pressure
/// Derive `regionBudget` (target / min / max) from:
/// - intended puzzle difficulty (when supplied by a future input),
/// - saliency mass (more important structure ⇒ allow more regions),
/// - simplification pressure (more noise/texture ⇒ lean toward fewer regions).
/// Budget is a plan constraint, not a region list.
///
/// ## R5 — Prefer growth along continuous paint
/// Where continuity is high and boundaries are unprotected, mark
/// `preferredRegionGrowth` so Region Builder expands along the surface
/// (including soft ramps) instead of fragmenting every palette step.
///
/// ## R6 — Protect salient structures within the budget
/// Where saliency is high — especially when reinforced by edges — mark
/// `protectedStructures`. Simplification must not erase these first; they
/// consume budget preferentially over low-saliency background.
///
/// ## R7 — Noise never outranks structure
/// High `NoiseMap` likelihood cannot create protected boundaries or protected
/// structures. Noise feeds simplification zones only.
///
/// ## R8 — Decision-only stage
/// The engine outputs a `PaintabilityPlan` only. Creating, merging, splitting,
/// or scoring regions is forbidden here.
///
/// # Generation v1
///
/// These rules do not alter Connected Components or the Colouring Optimiser.
/// Generation v1 remains the production path until v2 is wired deliberately.
nonisolated enum PaintabilityDecisionSpecification {
    /// Identifiers for the documented decision rules (for future implementation
    /// and tracing). Not evaluated in Sprint G3.0.
    nonisolated enum Rule: String, Sendable, CaseIterable {
        /// R1 — strong edges + low continuity → protected boundaries.
        case protectStrongBoundaries = "R1"
        /// R2 — smooth gradients + continuity → protected gradients.
        case protectSoftGradients = "R2"
        /// R3 — texture / noise (without saliency) → simplification zones.
        case markSimplificationZones = "R3"
        /// R4 — difficulty + saliency + simplification → region budget.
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
