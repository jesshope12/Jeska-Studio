//
//  PaintabilityDecisionEvaluator.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Deterministic evaluator for `PaintabilityDecisionSpecification` rules R1–R8.
///
/// Operates on `VisualAnalysis` maps and interprets evidence with
/// `DifficultyProfile` intent (`detailPreservation`, `targetComplexity`).
/// Produces a `PaintabilityPlan` with no region labels, merges, or splits (R8).
///
/// Sprint G4.3: Classic intent (`0.5`) yields the same gates and strengths as
/// the pre–difficulty evaluator. No branching on `Difficulty`.
nonisolated enum PaintabilityDecisionEvaluator {
    // MARK: Classic thresholds (identity baseline at intent 0.5)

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
    ///
    /// - Parameter profile: Difficulty intent; reads `detailPreservation` and
    ///   `targetComplexity` only. Defaults to Classic (identity gates).
    static func evaluate(
        _ analysis: VisualAnalysis,
        profile: DifficultyProfile = DifficultyEngine.classic
    ) throws -> PaintabilityPlan {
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

        let detail = profile.detailPreservation
        let complexity = profile.targetComplexity

        // Pre-compute difficulty-scaled gates once (deterministic, O(1)).
        let gates = DecisionGates(detailPreservation: detail, targetComplexity: complexity)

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
                noise: noise,
                gates: gates,
                detailPreservation: detail
            )

            // R2 — protected gradients (soft continuous ramps).
            gradientStrengths[index] = rule2ProtectedGradient(
                smoothness: smooth,
                continuity: continuity,
                edge: edge,
                gates: gates,
                detailPreservation: detail
            )

            // R3 — simplification zones (busy/noisy, not salient).
            simplificationStrengths[index] = rule3SimplificationZone(
                texture: texture,
                noise: noise,
                saliency: saliency,
                gates: gates
            )

            // R6 + R7 — protected structures (noise cannot create them).
            structureStrengths[index] = rule6ProtectedStructure(
                saliency: saliency,
                edge: edge,
                noise: noise,
                gates: gates,
                detailPreservation: detail
            )
        }

        // R5 — preferred growth uses R1 boundary strengths (open surfaces only).
        for index in 0..<count {
            growthStrengths[index] = rule5PreferredGrowth(
                continuity: continuities[index],
                boundaryStrength: boundaryStrengths[index],
                gradientStrength: gradientStrengths[index],
                gates: gates
            )
        }

        // R4 — region budget from saliency mass, simplification pressure, complexity.
        let regionBudget = rule4RegionBudget(
            width: width,
            height: height,
            saliencies: saliencies,
            textures: textures,
            noises: noises,
            targetComplexity: complexity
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

    // MARK: - Difficulty-scaled gates

    /// Classic thresholds adjusted once from profile intent.
    private struct DecisionGates {
        let boundaryEdgeMinimum: Float
        let boundaryContinuityMaximum: Float
        let gradientSmoothnessMinimum: Float
        let gradientContinuityMinimum: Float
        let gradientEdgeMaximum: Float
        let simplificationTextureMinimum: Float
        let simplificationNoiseMinimum: Float
        let simplificationSaliencyMaximum: Float
        let growthContinuityMinimum: Float
        let structureSaliencyMinimum: Float

        init(detailPreservation: Double, targetComplexity: Double) {
            boundaryEdgeMinimum = PaintabilityDecisionDifficultyScaling.evidenceMinimum(
                PaintabilityDecisionEvaluator.boundaryEdgeMinimum,
                detailPreservation: detailPreservation
            )
            boundaryContinuityMaximum = PaintabilityDecisionDifficultyScaling.evidenceMaximum(
                PaintabilityDecisionEvaluator.boundaryContinuityMaximum,
                detailPreservation: detailPreservation
            )
            gradientSmoothnessMinimum = PaintabilityDecisionDifficultyScaling.evidenceMinimum(
                PaintabilityDecisionEvaluator.gradientSmoothnessMinimum,
                detailPreservation: detailPreservation
            )
            gradientContinuityMinimum = PaintabilityDecisionDifficultyScaling.evidenceMinimum(
                PaintabilityDecisionEvaluator.gradientContinuityMinimum,
                detailPreservation: detailPreservation
            )
            gradientEdgeMaximum = PaintabilityDecisionDifficultyScaling.evidenceMaximum(
                PaintabilityDecisionEvaluator.gradientEdgeMaximum,
                detailPreservation: detailPreservation
            )
            simplificationTextureMinimum = PaintabilityDecisionDifficultyScaling.simplificationMinimum(
                PaintabilityDecisionEvaluator.simplificationTextureMinimum,
                targetComplexity: targetComplexity
            )
            simplificationNoiseMinimum = PaintabilityDecisionDifficultyScaling.simplificationMinimum(
                PaintabilityDecisionEvaluator.simplificationNoiseMinimum,
                targetComplexity: targetComplexity
            )
            simplificationSaliencyMaximum = PaintabilityDecisionDifficultyScaling.simplificationSaliencyCeiling(
                PaintabilityDecisionEvaluator.simplificationSaliencyMaximum,
                targetComplexity: targetComplexity
            )
            growthContinuityMinimum = PaintabilityDecisionDifficultyScaling.evidenceMinimum(
                PaintabilityDecisionEvaluator.growthContinuityMinimum,
                detailPreservation: detailPreservation
            )
            structureSaliencyMinimum = PaintabilityDecisionDifficultyScaling.evidenceMinimum(
                PaintabilityDecisionEvaluator.structureSaliencyMinimum,
                detailPreservation: detailPreservation
            )
        }
    }

    // MARK: - Rules

    /// **R1 — Protect strong object boundaries**
    ///
    /// If edge strength is high and colour continuity is low, mark a hard cut.
    /// Strength = `edge × (1 − continuity)`, gated by difficulty-scaled thresholds,
    /// then interpreted with `detailPreservation` so weak cuts contribute less on Relax.
    /// **R7:** noise at/above `noiseStructureBlock` forces strength to `0`.
    private static func rule1ProtectedBoundary(
        edge: Float,
        continuity: Float,
        noise: Float,
        gates: DecisionGates,
        detailPreservation: Double
    ) -> Float {
        guard noise < noiseStructureBlock else { return 0 }
        guard edge >= gates.boundaryEdgeMinimum,
              continuity <= gates.boundaryContinuityMaximum
        else {
            return 0
        }
        let raw = clamp01(edge * (1 - continuity))
        return PaintabilityDecisionDifficultyScaling.interpretEvidence(
            raw,
            detailPreservation: detailPreservation
        )
    }

    /// **R2 — Protect soft gradients as continuous surfaces**
    ///
    /// If gradient smoothness and continuity are supportive, and the edge is
    /// not a hard cut, protect the ramp so palette steps stay coherent.
    /// Strength = `smoothness × continuity × (1 − edge)`, then detail-interpreted.
    private static func rule2ProtectedGradient(
        smoothness: Float,
        continuity: Float,
        edge: Float,
        gates: DecisionGates,
        detailPreservation: Double
    ) -> Float {
        guard smoothness >= gates.gradientSmoothnessMinimum,
              continuity >= gates.gradientContinuityMinimum,
              edge < gates.gradientEdgeMaximum
        else {
            return 0
        }
        let raw = clamp01(smoothness * continuity * (1 - edge))
        return PaintabilityDecisionDifficultyScaling.interpretEvidence(
            raw,
            detailPreservation: detailPreservation
        )
    }

    /// **R3 — Mark simplification zones in busy / noisy areas**
    ///
    /// If texture and/or noise is high and saliency is not protecting the
    /// location, prefer fewer larger regions. Gates scale with `targetComplexity`.
    /// Strength = `max(texture, noise) × (1 − saliency)`.
    private static func rule3SimplificationZone(
        texture: Float,
        noise: Float,
        saliency: Float,
        gates: DecisionGates
    ) -> Float {
        let busy = texture >= gates.simplificationTextureMinimum
            || noise >= gates.simplificationNoiseMinimum
        guard busy, saliency < gates.simplificationSaliencyMaximum else { return 0 }
        return clamp01(max(texture, noise) * (1 - saliency))
    }

    /// **R4 — Set a region budget from content pressure**
    ///
    /// Base target scales with pixel count. Mean saliency raises the budget;
    /// mean texture/noise (simplification pressure) lowers it.
    /// `targetComplexity` scales the final target (identity at Classic `0.5`).
    private static func rule4RegionBudget(
        width: Int,
        height: Int,
        saliencies: [Float],
        textures: [Float],
        noises: [Float],
        targetComplexity: Double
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
        let complexityFactor = PaintabilityDecisionDifficultyScaling.complexityScale(
            targetComplexity: targetComplexity
        )
        var target = Int(
            (Float(clampedBase) * saliencyFactor * simplifyFactor * complexityFactor).rounded()
        )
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
        gradientStrength: Float,
        gates: DecisionGates
    ) -> Float {
        guard continuity >= gates.growthContinuityMinimum, boundaryStrength < 0.50 else {
            return 0
        }
        let open = 1 - boundaryStrength
        let rampBoost = 0.70 + (0.30 * gradientStrength)
        return clamp01(continuity * open * rampBoost)
    }

    /// **R6 — Protect salient structures within the budget**
    ///
    /// High saliency — reinforced by edges — marks structure to preserve.
    /// Strength = `saliency × (0.60 + 0.40 × edge)`, detail-interpreted.
    /// **R7:** noise at/above `noiseStructureBlock` forces strength to `0`.
    private static func rule6ProtectedStructure(
        saliency: Float,
        edge: Float,
        noise: Float,
        gates: DecisionGates,
        detailPreservation: Double
    ) -> Float {
        guard noise < noiseStructureBlock else { return 0 }
        guard saliency >= gates.structureSaliencyMinimum else { return 0 }
        let raw = clamp01(saliency * (0.60 + 0.40 * edge))
        return PaintabilityDecisionDifficultyScaling.interpretEvidence(
            raw,
            detailPreservation: detailPreservation
        )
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
