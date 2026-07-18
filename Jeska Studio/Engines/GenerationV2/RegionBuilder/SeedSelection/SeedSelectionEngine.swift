//
//  SeedSelectionEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import CoreGraphics
import Foundation

/// Selects initial region seeds before growth.
///
/// # Responsibility
///
/// Place deterministic `RegionSeed` origins using the quantised image and
/// `PaintabilityPlan`. Prefer protected structures, preferred growth, and
/// protected gradients; avoid protected boundaries and simplification zones.
/// Honour `RegionBudget` for seed count and spacing.
///
/// # Architectural rule
///
/// Receives only `RegionBuilderContext` (quantisation, plan, `DifficultyProfile`).
/// Must not read Visual Analysis maps. Sprint G4.1: profile intent is unread.
nonisolated protocol SeedSelectionEngine: Sendable {
    func selectSeeds(context: RegionBuilderContext) throws -> [RegionSeed]
}

/// Deterministic seed selection for Generation v2 Region Builder (Sprint G4.1).
///
/// # Algorithm
///
/// 1. Read RGB from the quantised image (`PixelBuffer`) and pack colour keys.
/// 2. Score every pixel from plan fields (no analysis maps):
///    ```
///    attractiveness =
///        0.40 × protectedStructures
///      + 0.25 × preferredRegionGrowth
///      + 0.20 × protectedGradients
///      + 0.15 × (1 − simplificationZones)
///    score = attractiveness × (1 − protectedBoundaries)²
///    ```
/// 3. Target seed count from `RegionBudget.target` (clamped by max); fall back
///    to `pixels / 1200` when the budget is a placeholder.
/// 4. Minimum spacing = `0.85 × √(pixels / target)` (at least 3 px).
/// 5. Sort candidates by score descending, then `(y, x)` ascending (stable ties).
/// 6. Greedy non-maximum suppression: accept a candidate if Chebyshev distance
///    to every accepted seed is ≥ spacing (consolidates nearby peaks into one).
/// 7. Assign 1-based ids in acceptance order.
///
/// Identical quantised image + plan ⇒ identical seeds. No randomness.
nonisolated struct DeterministicSeedSelectionEngine: SeedSelectionEngine {
    private static let structureWeight: Float = 0.40
    private static let growthWeight: Float = 0.25
    private static let gradientWeight: Float = 0.20
    private static let calmWeight: Float = 0.15
    private static let minimumScore: Float = 0.04
    private static let defaultPixelsPerSeed: Float = 1_200
    private static let minimumSpacingPixels = 3
    private static let spacingFactor: Float = 0.85

    enum SelectionError: Error {
        case dimensionMismatch
        case pixelExtractionFailed
    }

    func selectSeeds(context: RegionBuilderContext) throws -> [RegionSeed] {
        let plan = context.plan
        let image = context.quantisation.quantisedImage
        let width = image.width
        let height = image.height

        #if DEBUG
        HangTrace.begin(.seedSelection, detail: "\(width)×\(height)")
        print("[GenerationV2] Seed Selection BEGIN | \(width)×\(height)")
        #endif

        guard width > 0, height > 0 else {
            #if DEBUG
            HangTrace.end(.seedSelection, detail: "empty image")
            print("[GenerationV2] Seed Selection END | seeds=0")
            #endif
            return []
        }

        if plan.width != 0 || plan.height != 0 {
            guard plan.width == width, plan.height == height else {
                throw SelectionError.dimensionMismatch
            }
        }

        #if DEBUG
        HangTrace.enter("SeedSelection.extractRGB")
        #endif
        let (pixels, extractedWidth, extractedHeight) = try PixelBuffer.extractRGB(from: image)
        guard extractedWidth == width, extractedHeight == height, pixels.count == width * height else {
            throw SelectionError.dimensionMismatch
        }
        #if DEBUG
        HangTrace.leave("SeedSelection.extractRGB", detail: "pixels=\(pixels.count)")
        #endif

        let pixelCount = width * height
        let targetCount = targetSeedCount(plan: plan, pixelCount: pixelCount)
        guard targetCount > 0 else {
            #if DEBUG
            HangTrace.end(.seedSelection, detail: "targetCount=0")
            print("[GenerationV2] Seed Selection END | seeds=0")
            #endif
            return []
        }

        let spacing = minimumSpacing(pixelCount: pixelCount, targetCount: targetCount)
        #if DEBUG
        HangTrace.progress(
            "SeedSelection scoring start | target=\(targetCount) spacing=\(spacing) pixels=\(pixelCount)"
        )
        HangTrace.enter("SeedSelection.scorePixels", detail: "pixels=\(pixelCount)")
        #endif

        var candidates: [Candidate] = []
        candidates.reserveCapacity(pixelCount)

        var scoredPixels = 0
        for y in 0..<height {
            for x in 0..<width {
                let index = (y * width) + x
                scoredPixels += 1
                #if DEBUG
                HangTrace.loopTick(
                    "SeedSelection.scorePixels",
                    index: scoredPixels,
                    total: pixelCount,
                    interval: max(pixelCount / 10, 50_000)
                )
                #endif
                let structure = planValue(plan.protectedStructures, at: index)
                let growth = planValue(plan.preferredRegionGrowth, at: index)
                let gradient = planValue(plan.protectedGradients, at: index)
                let simplification = planValue(plan.simplificationZones, at: index)
                let boundary = planValue(plan.protectedBoundaries, at: index)

                let attractiveness =
                    (Self.structureWeight * structure)
                    + (Self.growthWeight * growth)
                    + (Self.gradientWeight * gradient)
                    + (Self.calmWeight * (1 - simplification))
                let open = 1 - boundary
                let score = attractiveness * open * open

                let colourKey = rgbKey(pixels[index])

                // Lattice fallback score when the plan is still a placeholder:
                // prefer colour-stable interiors via a light flatness cue (same key
                // as neighbours raises score slightly so we are not stuck at zero).
                let effectiveScore: Float
                if plan.isPlaceholder {
                    effectiveScore = latticeFallbackScore(x: x, y: y, width: width, height: height)
                } else {
                    effectiveScore = score
                }

                candidates.append(
                    Candidate(
                        x: x,
                        y: y,
                        score: effectiveScore,
                        localImportance: structure,
                        preferredGrowthStrength: growth,
                        gradientProtection: gradient,
                        quantisedColourKey: colourKey
                    )
                )
            }
        }
        #if DEBUG
        HangTrace.leave("SeedSelection.scorePixels", detail: "candidates=\(candidates.count)")
        HangTrace.enter("SeedSelection.rankAndSuppress", detail: "target=\(targetCount)")
        #endif

        // Prefer scored peaks; if almost everything is below threshold (e.g. weak
        // plan signals), still take the global ranking so we meet the budget.
        let ranked = candidates.sorted(by: Self.candidateOrder)
        let strong = ranked.filter { $0.score >= Self.minimumScore }
        let pool = strong.isEmpty ? ranked : strong

        var accepted: [Candidate] = []
        accepted.reserveCapacity(targetCount)

        var nmsIndex = 0
        for candidate in pool {
            nmsIndex += 1
            #if DEBUG
            HangTrace.loopTick(
                "SeedSelection.nms",
                index: nmsIndex,
                total: pool.count,
                interval: max(pool.count / 20, 10_000)
            )
            #endif
            if accepted.count >= targetCount { break }
            if accepted.contains(where: { chebyshev($0, candidate) < spacing }) {
                continue
            }
            accepted.append(candidate)
        }

        // If spacing was too aggressive for a sparse score field, relax once.
        if accepted.count < minimumSeedCount(plan: plan, targetCount: targetCount) {
            #if DEBUG
            HangTrace.progress(
                "SeedSelection relaxing spacing | accepted=\(accepted.count) target=\(targetCount)"
            )
            #endif
            let relaxed = max(Self.minimumSpacingPixels, spacing / 2)
            accepted.removeAll(keepingCapacity: true)
            var relaxedIndex = 0
            for candidate in pool {
                relaxedIndex += 1
                #if DEBUG
                HangTrace.loopTick(
                    "SeedSelection.nmsRelaxed",
                    index: relaxedIndex,
                    total: pool.count,
                    interval: max(pool.count / 20, 10_000)
                )
                #endif
                if accepted.count >= targetCount { break }
                if accepted.contains(where: { chebyshev($0, candidate) < relaxed }) {
                    continue
                }
                accepted.append(candidate)
            }
        }

        let seeds = accepted.enumerated().map { offset, candidate in
            RegionSeed(
                id: UInt32(offset + 1),
                x: candidate.x,
                y: candidate.y,
                confidence: clamp01(candidate.score),
                localImportance: clamp01(candidate.localImportance),
                preferredGrowthStrength: clamp01(candidate.preferredGrowthStrength),
                gradientProtection: clamp01(candidate.gradientProtection),
                quantisedColourKey: candidate.quantisedColourKey
            )
        }
        #if DEBUG
        HangTrace.leave("SeedSelection.rankAndSuppress", detail: "accepted=\(seeds.count)")
        HangTrace.end(.seedSelection, detail: "seeds=\(seeds.count) target=\(targetCount)")
        print("[GenerationV2] Seed Selection END | seeds=\(seeds.count)")
        #endif
        return seeds
    }

    // MARK: - Scoring helpers

    private struct Candidate {
        let x: Int
        let y: Int
        let score: Float
        let localImportance: Float
        let preferredGrowthStrength: Float
        let gradientProtection: Float
        let quantisedColourKey: UInt32
    }

    private static func candidateOrder(_ lhs: Candidate, _ rhs: Candidate) -> Bool {
        if lhs.score != rhs.score { return lhs.score > rhs.score }
        if lhs.y != rhs.y { return lhs.y < rhs.y }
        return lhs.x < rhs.x
    }

    private func planValue(_ field: ProtectedStructurePlan, at index: Int) -> Float {
        guard !field.isPlaceholder, index < field.strengths.count else { return 0 }
        return field.strengths[index]
    }

    private func planValue(_ field: PreferredRegionGrowthPlan, at index: Int) -> Float {
        guard !field.isPlaceholder, index < field.strengths.count else { return 0 }
        return field.strengths[index]
    }

    private func planValue(_ field: ProtectedGradientPlan, at index: Int) -> Float {
        guard !field.isPlaceholder, index < field.strengths.count else { return 0 }
        return field.strengths[index]
    }

    private func planValue(_ field: SimplificationZonePlan, at index: Int) -> Float {
        guard !field.isPlaceholder, index < field.strengths.count else { return 0 }
        return field.strengths[index]
    }

    private func planValue(_ field: ProtectedBoundaryPlan, at index: Int) -> Float {
        guard !field.isPlaceholder, index < field.strengths.count else { return 0 }
        return field.strengths[index]
    }

    /// Deterministic lattice attractiveness when plan masks are unset.
    private func latticeFallbackScore(x: Int, y: Int, width: Int, height: Int) -> Float {
        let cx = Float(width - 1) * 0.5
        let cy = Float(height - 1) * 0.5
        let dx = (Float(x) - cx) / max(cx, 1)
        let dy = (Float(y) - cy) / max(cy, 1)
        // Mild centre bias so spacing still has a stable ranking without maps.
        let centre = 1 - (0.25 * (dx * dx + dy * dy))
        return clamp01(0.55 * centre + 0.45)
    }

    private func targetSeedCount(plan: PaintabilityPlan, pixelCount: Int) -> Int {
        if let target = plan.regionBudget.targetRegionCount, !plan.regionBudget.isPlaceholder {
            let maximum = plan.regionBudget.maximumRegionCount ?? target
            return max(1, min(target, maximum))
        }
        let fallback = Int((Float(pixelCount) / Self.defaultPixelsPerSeed).rounded())
        return max(24, min(400, fallback))
    }

    private func minimumSeedCount(plan: PaintabilityPlan, targetCount: Int) -> Int {
        if let minimum = plan.regionBudget.minimumRegionCount, !plan.regionBudget.isPlaceholder {
            return min(minimum, targetCount)
        }
        return max(1, Int((Float(targetCount) * 0.5).rounded()))
    }

    private func minimumSpacing(pixelCount: Int, targetCount: Int) -> Int {
        let density = Float(pixelCount) / Float(max(targetCount, 1))
        let spacing = Int((sqrt(density) * Self.spacingFactor).rounded())
        return max(Self.minimumSpacingPixels, spacing)
    }

    private func chebyshev(_ a: Candidate, _ b: Candidate) -> Int {
        max(abs(a.x - b.x), abs(a.y - b.y))
    }

    private func rgbKey(_ pixel: PixelBuffer.RGBPixel) -> UInt32 {
        let red = UInt32(clamping: Int((pixel.x * 255).rounded()))
        let green = UInt32(clamping: Int((pixel.y * 255).rounded()))
        let blue = UInt32(clamping: Int((pixel.z * 255).rounded()))
        return (red << 16) | (green << 8) | blue
    }

    private func clamp01(_ value: Float) -> Float {
        min(max(value, 0), 1)
    }
}

/// Compatibility placeholder — forwards to `DeterministicSeedSelectionEngine`.
nonisolated struct PlaceholderSeedSelectionEngine: SeedSelectionEngine {
    private let engine = DeterministicSeedSelectionEngine()

    func selectSeeds(context: RegionBuilderContext) throws -> [RegionSeed] {
        try engine.selectSeeds(context: context)
    }
}
