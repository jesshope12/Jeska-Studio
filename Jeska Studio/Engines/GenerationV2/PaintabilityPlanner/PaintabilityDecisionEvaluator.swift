//
//  PaintabilityDecisionEvaluator.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Deterministic evaluator for `PaintabilityDecisionSpecification` rules R1–R8.
///
/// Operates only on `VisualAnalysis` maps. Produces a `PaintabilityPlan` with
/// no region labels, merges, or splits (R8).
nonisolated enum PaintabilityDecisionEvaluator {
    // MARK: Thresholds (deterministic)

    /// R1 — minimum edge strength to consider a hard cut.
    private static let boundaryEdgeMinimum: Float = 0.35
    /// R1 — maximum continuity allowed for a protected boundary.
    private static let boundaryContinuityMaximum: Float = 0.45

    /// R2 — minimum gradient smoothness for a protected soft ramp.
    private static let gradientSmoothnessMinimum: Float = 0.12
    /// R2 — minimum continuity supporting a protected gradient.
    private static let gradientContinuityMinimum: Float = 0.40
    /// R2 — edges above this are too hard to count as soft gradients.
    private static let gradientEdgeMaximum: Float = 0.50

    /// R3 — texture density that suggests simplification.
    private static let simplificationTextureMinimum: Float = 0.35
    /// R3 — noise likelihood that suggests simplification.
    private static let simplificationNoiseMinimum: Float = 0.25
    /// R3 — saliency at/above this blocks simplification (structure wins).
    private static let simplificationSaliencyMaximum: Float = 0.55

    /// R5 — minimum continuity for preferred growth.
    private static let growthContinuityMinimum: Float = 0.45

    /// R6 — minimum saliency for protected structure.
    private static let structureSaliencyMinimum: Float = 0.40

    /// R7 — noise at/above this cannot contribute protected boundary/structure.
    private static let noiseStructureBlock: Float = 0.50

    /// R4 — pixels per nominal region in the base budget.
    private static let pixelsPerBaseRegion: Float = 1_200
    private static let minimumTargetRegions = 24
    private static let maximumTargetRegions = 400

    enum EvaluationError: Error {
        case incompleteAnalysis
        case dimensionMismatch
    }

    /// Evaluates all decision rules and returns a populated `PaintabilityPlan`.
    static func evaluate(_ analysis: VisualAnalysis) throws -> PaintabilityPlan {
        try validate(analysis)

        let width = analysis.width
        let height = analysis.height
        let count = width * height

        let edges = analysis.edgeMap.strengths
        let smoothnesses = analysis.gradientMap.smoothnesses
        let textures = analysis.textureMap.densities
        let noises = analysis.noiseMap.likelihoods
        let continuities = analysis.colourContinuityMap.continuities
        let saliencies = analysis.saliencyMap.scores

        var boundaryStrengths = [Float](repeating: 0, count: count)
        var gradientStrengths = [Float](repeating: 0, count: count)
        var simplificationStrengths = [Float](repeating: 0, count: count)
        var growthStrengths = [Float](repeating: 0, count: count)
        var structureStrengths = [Float](repeating: 0, count: count)

        for index in 0..<count {
            let edge = edges[index]
            let smooth = smoothnesses[index]
            let texture = textures[index]
            let noise = noises[index]
            let continuity = continuities[index]
            let saliency = saliencies[index]

            // R1 + R7 — protected boundaries (noise cannot create them).
            boundaryStrengths[index] = rule1ProtectedBoundary(
                edge: edge,
                continuity: continuity,
                noise: noise
            )

            // R2 — protected gradients (soft continuous ramps).
            gradientStrengths[index] = rule2ProtectedGradient(
                smoothness: smooth,
                continuity: continuity,
                edge: edge
            )

            // R3 — simplification zones (busy/noisy, not salient).
            simplificationStrengths[index] = rule3SimplificationZone(
                texture: texture,
                noise: noise,
                saliency: saliency
            )

            // R6 + R7 — protected structures (noise cannot create them).
            structureStrengths[index] = rule6ProtectedStructure(
                saliency: saliency,
                edge: edge,
                noise: noise
            )
        }

        // R5 — preferred growth uses R1 boundary strengths (open surfaces only).
        for index in 0..<count {
            growthStrengths[index] = rule5PreferredGrowth(
                continuity: continuities[index],
                boundaryStrength: boundaryStrengths[index],
                gradientStrength: gradientStrengths[index]
            )
        }

        // R4 — region budget from saliency mass and simplification pressure.
        let regionBudget = rule4RegionBudget(
            width: width,
            height: height,
            saliencies: saliencies,
            textures: textures,
            noises: noises
        )

        // R8 — plan only; no region geometry is produced here.
        return PaintabilityPlan(
            width: width,
            height: height,
            regionBudget: regionBudget,
            protectedBoundaries: ProtectedBoundaryPlan(
                width: width,
                height: height,
                strengths: boundaryStrengths
            ),
            protectedGradients: ProtectedGradientPlan(
                width: width,
                height: height,
                strengths: gradientStrengths
            ),
            simplificationZones: SimplificationZonePlan(
                width: width,
                height: height,
                strengths: simplificationStrengths
            ),
            preferredRegionGrowth: PreferredRegionGrowthPlan(
                width: width,
                height: height,
                strengths: growthStrengths
            ),
            protectedStructures: ProtectedStructurePlan(
                width: width,
                height: height,
                strengths: structureStrengths
            ),
            isPlaceholder: false
        )
    }

    // MARK: - Rules

    /// **R1 — Protect strong object boundaries**
    ///
    /// If edge strength is high and colour continuity is low, mark a hard cut.
    /// Strength = `edge × (1 − continuity)`, gated by thresholds.
    /// **R7:** noise at/above `noiseStructureBlock` forces strength to `0`.
    private static func rule1ProtectedBoundary(
        edge: Float,
        continuity: Float,
        noise: Float
    ) -> Float {
        guard noise < noiseStructureBlock else { return 0 }
        guard edge >= boundaryEdgeMinimum, continuity <= boundaryContinuityMaximum else {
            return 0
        }
        return clamp01(edge * (1 - continuity))
    }

    /// **R2 — Protect soft gradients as continuous surfaces**
    ///
    /// If gradient smoothness and continuity are supportive, and the edge is
    /// not a hard cut, protect the ramp so palette steps stay coherent.
    /// Strength = `smoothness × continuity × (1 − edge)`.
    private static func rule2ProtectedGradient(
        smoothness: Float,
        continuity: Float,
        edge: Float
    ) -> Float {
        guard smoothness >= gradientSmoothnessMinimum,
              continuity >= gradientContinuityMinimum,
              edge < gradientEdgeMaximum
        else {
            return 0
        }
        return clamp01(smoothness * continuity * (1 - edge))
    }

    /// **R3 — Mark simplification zones in busy / noisy areas**
    ///
    /// If texture and/or noise is high and saliency is not protecting the
    /// location, prefer fewer larger regions.
    /// Strength = `max(texture, noise) × (1 − saliency)`.
    private static func rule3SimplificationZone(
        texture: Float,
        noise: Float,
        saliency: Float
    ) -> Float {
        let busy = texture >= simplificationTextureMinimum || noise >= simplificationNoiseMinimum
        guard busy, saliency < simplificationSaliencyMaximum else { return 0 }
        return clamp01(max(texture, noise) * (1 - saliency))
    }

    /// **R4 — Set a region budget from content pressure**
    ///
    /// Base target scales with pixel count. Mean saliency raises the budget;
    /// mean texture/noise (simplification pressure) lowers it. `DifficultyProfile`
    /// is available on the decision input (G4.1) but unread here — budget stays
    /// content-driven only until a behaviour sprint.
    private static func rule4RegionBudget(
        width: Int,
        height: Int,
        saliencies: [Float],
        textures: [Float],
        noises: [Float]
    ) -> RegionBudget {
        let pixelCount = width * height
        let meanSaliency = mean(saliencies)
        let meanTexture = mean(textures)
        let meanNoise = mean(noises)
        let simplificationPressure = clamp01(0.5 * meanTexture + 0.5 * meanNoise)

        let rawBase = Float(pixelCount) / pixelsPerBaseRegion
        let base = Int(rawBase.rounded())
        let clampedBase = min(maximumTargetRegions, max(minimumTargetRegions, base))

        let saliencyFactor = 0.75 + (0.50 * meanSaliency) // 0.75...1.25
        let simplifyFactor = 1.0 - (0.35 * simplificationPressure) // down to 0.65
        var target = Int((Float(clampedBase) * saliencyFactor * simplifyFactor).rounded())
        target = min(maximumTargetRegions, max(minimumTargetRegions, target))

        let minimum = max(12, Int((Float(target) * 0.60).rounded()))
        let maximum = min(maximumTargetRegions, Int((Float(target) * 1.40).rounded()))

        return RegionBudget(
            targetRegionCount: target,
            minimumRegionCount: minimum,
            maximumRegionCount: max(maximum, target)
        )
    }

    /// **R5 — Prefer growth along continuous paint**
    ///
    /// Where continuity is high and the pixel is not a protected boundary,
    /// prefer region growth. Soft gradients further encourage growth.
    /// Strength = `continuity × (1 − boundary) × (0.70 + 0.30 × gradientProtection)`.
    private static func rule5PreferredGrowth(
        continuity: Float,
        boundaryStrength: Float,
        gradientStrength: Float
    ) -> Float {
        guard continuity >= growthContinuityMinimum, boundaryStrength < 0.50 else {
            return 0
        }
        let open = 1 - boundaryStrength
        let rampBoost = 0.70 + (0.30 * gradientStrength)
        return clamp01(continuity * open * rampBoost)
    }

    /// **R6 — Protect salient structures within the budget**
    ///
    /// High saliency — reinforced by edges — marks structure to preserve.
    /// Strength = `saliency × (0.60 + 0.40 × edge)`.
    /// **R7:** noise at/above `noiseStructureBlock` forces strength to `0`.
    private static func rule6ProtectedStructure(
        saliency: Float,
        edge: Float,
        noise: Float
    ) -> Float {
        guard noise < noiseStructureBlock else { return 0 }
        guard saliency >= structureSaliencyMinimum else { return 0 }
        return clamp01(saliency * (0.60 + 0.40 * edge))
    }

    // MARK: - Validation / helpers

    private static func validate(_ analysis: VisualAnalysis) throws {
        let width = analysis.width
        let height = analysis.height
        let expected = width * height
        guard expected > 0 else { throw EvaluationError.dimensionMismatch }

        let mapsReady = !analysis.edgeMap.isPlaceholder
            && !analysis.gradientMap.isPlaceholder
            && !analysis.textureMap.isPlaceholder
            && !analysis.noiseMap.isPlaceholder
            && !analysis.colourContinuityMap.isPlaceholder
            && !analysis.saliencyMap.isPlaceholder
        guard mapsReady else { throw EvaluationError.incompleteAnalysis }

        guard analysis.edgeMap.width == width, analysis.edgeMap.height == height,
              analysis.gradientMap.width == width, analysis.gradientMap.height == height,
              analysis.textureMap.width == width, analysis.textureMap.height == height,
              analysis.noiseMap.width == width, analysis.noiseMap.height == height,
              analysis.colourContinuityMap.width == width,
              analysis.colourContinuityMap.height == height,
              analysis.saliencyMap.width == width, analysis.saliencyMap.height == height,
              analysis.edgeMap.strengths.count == expected,
              analysis.gradientMap.smoothnesses.count == expected,
              analysis.textureMap.densities.count == expected,
              analysis.noiseMap.likelihoods.count == expected,
              analysis.colourContinuityMap.continuities.count == expected,
              analysis.saliencyMap.scores.count == expected
        else {
            throw EvaluationError.dimensionMismatch
        }
    }

    private static func mean(_ values: [Float]) -> Float {
        guard !values.isEmpty else { return 0 }
        return values.reduce(0, +) / Float(values.count)
    }

    private static func clamp01(_ value: Float) -> Float {
        min(max(value, 0), 1)
    }
}
