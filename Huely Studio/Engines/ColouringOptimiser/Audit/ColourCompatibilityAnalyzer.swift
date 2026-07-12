//
//  ColourCompatibilityAnalyzer.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Builds colour-compatibility diagnostics from already-scored merge candidates.
///
/// Diagnostics only — never scores, never accepts/rejects, never mutates
/// optimisation behaviour. RGB distance mirrors `MergeScoringEngine` so
/// normalisation checks remain meaningful.
nonisolated enum ColourCompatibilityAnalyzer {
    /// Records one colour-compatibility sample per scored candidate.
    static func analyse(
        scored: [ScoredMergeCandidate],
        passIndex: Int,
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters
    ) -> [ColourCompatibilitySample] {
        let maximumPaletteDistance = parameters.maximumPaletteDistance
        let strategy = parameters.colourCompatibilityStrategy

        return scored.map { entry in
            let regionA = entry.candidate.regionA
            let regionB = entry.candidate.regionB
            let idA = regionA.id
            let idB = regionB.id
            let lo = min(idA, idB)
            let hi = max(idA, idB)
            let candidateID = "p\(passIndex):\(lo)-\(hi)"

            let indexA = regionA.region.paletteIndex
            let indexB = regionB.region.paletteIndex
            let colourA = palette.first(where: { $0.index == indexA })
            let colourB = palette.first(where: { $0.index == indexB })

            let redA = colourA?.red ?? 0
            let greenA = colourA?.green ?? 0
            let blueA = colourA?.blue ?? 0
            let redB = colourB?.red ?? 0
            let greenB = colourB?.green ?? 0
            let blueB = colourB?.blue ?? 0

            let distance: Int
            if indexA == indexB {
                distance = 0
            } else if colourA != nil, colourB != nil {
                distance = rgbDistance(
                    redA: redA, greenA: greenA, blueA: blueA,
                    redB: redB, greenB: greenB, blueB: blueB
                )
            } else {
                distance = Int.max
            }

            let storedDistance = distance == Int.max
                ? maximumPaletteDistance + 1
                : distance

            let hsvA = hsv(red: redA, green: greenA, blue: blueA)
            let hsvB = hsv(red: redB, green: greenB, blue: blueB)
            let hueDifference = circularHueDifferenceDegrees(hsvA.hue, hsvB.hue)
            let saturationDifference = abs(hsvA.saturation - hsvB.saturation)
            let brightnessDifference = abs(hsvA.value - hsvB.value)

            let compatibility = entry.score.colourCompatibility
            let legacy = ColourCompatibilityModel.compatibility(
                strategy: .legacyLinear,
                rgbDistance: storedDistance,
                paletteIndexA: indexA,
                paletteIndexB: indexB,
                maximumPaletteDistance: maximumPaletteDistance
            )
            let perceptual = ColourCompatibilityModel.compatibility(
                strategy: .perceptualCalibrated,
                rgbDistance: storedDistance,
                paletteIndexA: indexA,
                paletteIndexB: indexB,
                maximumPaletteDistance: maximumPaletteDistance
            )

            return ColourCompatibilitySample(
                candidateID: candidateID,
                passIndex: passIndex,
                regionA: idA,
                regionB: idB,
                paletteIndexA: indexA,
                paletteIndexB: indexB,
                redA: redA,
                greenA: greenA,
                blueA: blueA,
                redB: redB,
                greenB: greenB,
                blueB: blueB,
                rgbDistance: storedDistance,
                paletteDistance: maximumPaletteDistance,
                strategy: strategy,
                normalisedCompatibility: compatibility,
                legacyCompatibility: legacy,
                perceptualCompatibility: perceptual,
                hueDifference: hueDifference,
                saturationDifference: saturationDifference,
                brightnessDifference: brightnessDifference,
                accepted: entry.score.accepted,
                category: ColourCompatibilityCategory.categorising(compatibility)
            )
        }
    }

    /// True when `sample.normalisedCompatibility` matches the active strategy formula.
    static func normalisationMatchesScore(_ sample: ColourCompatibilitySample) -> Bool {
        let expected = expectedNormalisedCompatibility(
            strategy: sample.strategy,
            rgbDistance: sample.rgbDistance,
            paletteIndexA: sample.paletteIndexA,
            paletteIndexB: sample.paletteIndexB,
            maximumPaletteDistance: sample.paletteDistance
        )
        return abs(expected - sample.normalisedCompatibility) < 0.000_1
    }

    /// Replicates colour-compatibility normalisation for the given strategy.
    static func expectedNormalisedCompatibility(
        strategy: ColourCompatibilityStrategy,
        rgbDistance: Int,
        paletteIndexA: Int,
        paletteIndexB: Int,
        maximumPaletteDistance: Int
    ) -> Double {
        ColourCompatibilityModel.compatibility(
            strategy: strategy,
            rgbDistance: rgbDistance,
            paletteIndexA: paletteIndexA,
            paletteIndexB: paletteIndexB,
            maximumPaletteDistance: maximumPaletteDistance
        )
    }

    /// Legacy overload kept for call sites that only exercise the linear model.
    static func expectedNormalisedCompatibility(
        rgbDistance: Int,
        paletteIndexA: Int,
        paletteIndexB: Int,
        maximumPaletteDistance: Int
    ) -> Double {
        expectedNormalisedCompatibility(
            strategy: .legacyLinear,
            rgbDistance: rgbDistance,
            paletteIndexA: paletteIndexA,
            paletteIndexB: paletteIndexB,
            maximumPaletteDistance: maximumPaletteDistance
        )
    }

    // MARK: - Colour math (diagnostics)

    /// Euclidean RGB distance — identical to merge scoring.
    static func rgbDistance(
        redA: UInt8, greenA: UInt8, blueA: UInt8,
        redB: UInt8, greenB: UInt8, blueB: UInt8
    ) -> Int {
        let dr = Int(redA) - Int(redB)
        let dg = Int(greenA) - Int(greenB)
        let db = Int(blueA) - Int(blueB)
        return Int((Double(dr * dr + dg * dg + db * db)).squareRoot().rounded())
    }

    /// HSV from sRGB bytes. Hue in degrees [0, 360), S/V in [0, 1].
    static func hsv(red: UInt8, green: UInt8, blue: UInt8) -> (hue: Double, saturation: Double, value: Double) {
        let r = Double(red) / 255.0
        let g = Double(green) / 255.0
        let b = Double(blue) / 255.0
        let maxC = max(r, max(g, b))
        let minC = min(r, min(g, b))
        let delta = maxC - minC

        let value = maxC
        let saturation = maxC == 0 ? 0 : delta / maxC

        let hue: Double
        if delta == 0 {
            hue = 0
        } else if maxC == r {
            var sector = (g - b) / delta
            sector = sector.truncatingRemainder(dividingBy: 6)
            if sector < 0 { sector += 6 }
            hue = 60 * sector
        } else if maxC == g {
            hue = 60 * (((b - r) / delta) + 2)
        } else {
            hue = 60 * (((r - g) / delta) + 4)
        }

        let normalisedHue = hue.truncatingRemainder(dividingBy: 360)
        let wrappedHue = normalisedHue < 0 ? normalisedHue + 360 : normalisedHue
        return (wrappedHue, saturation, value)
    }

    /// Smallest absolute hue difference on the colour wheel (0…180°).
    static func circularHueDifferenceDegrees(_ a: Double, _ b: Double) -> Double {
        let raw = abs(a - b).truncatingRemainder(dividingBy: 360)
        return min(raw, 360 - raw)
    }
}
