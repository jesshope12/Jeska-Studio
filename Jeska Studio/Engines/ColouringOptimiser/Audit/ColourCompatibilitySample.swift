//
//  ColourCompatibilitySample.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Perceptual quality band for a normalised colour-compatibility score.
///
/// Diagnostics only — never used by merge scoring or acceptance.
nonisolated enum ColourCompatibilityCategory: String, Sendable, Equatable, CaseIterable, Identifiable {
    case excellent
    case veryGood
    case good
    case fair
    case poor
    case veryPoor

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .excellent: "Excellent"
        case .veryGood: "Very Good"
        case .good: "Good"
        case .fair: "Fair"
        case .poor: "Poor"
        case .veryPoor: "Very Poor"
        }
    }

    var rangeLabel: String {
        switch self {
        case .excellent: "0.90–1.00"
        case .veryGood: "0.80–0.90"
        case .good: "0.70–0.80"
        case .fair: "0.50–0.70"
        case .poor: "0.20–0.50"
        case .veryPoor: "0.00–0.20"
        }
    }

    static func categorising(_ compatibility: Double) -> ColourCompatibilityCategory {
        let value = min(max(compatibility, 0), 1)
        if value >= 0.90 { return .excellent }
        if value >= 0.80 { return .veryGood }
        if value >= 0.70 { return .good }
        if value >= 0.50 { return .fair }
        if value >= 0.20 { return .poor }
        return .veryPoor
    }
}

/// Immutable colour-compatibility diagnostics for one evaluated merge candidate.
///
/// Observation only — does not affect scoring, acceptance, or merge execution.
nonisolated struct ColourCompatibilitySample: Sendable, Equatable, Identifiable {
    let candidateID: String
    let passIndex: Int
    let regionA: UInt32
    let regionB: UInt32
    let paletteIndexA: Int
    let paletteIndexB: Int
    let redA: UInt8
    let greenA: UInt8
    let blueA: UInt8
    let redB: UInt8
    let greenB: UInt8
    let blueB: UInt8
    /// Euclidean RGB distance (same formula as merge scoring).
    let rgbDistance: Int
    /// Difficulty `maximumPaletteDistance` threshold used by scoring.
    let paletteDistance: Int
    /// Active strategy used when this sample was scored.
    let strategy: ColourCompatibilityStrategy
    /// Normalised compatibility from `MergeScore.colourCompatibility` (active strategy).
    let normalisedCompatibility: Double
    /// Compatibility under legacy linear (diagnostic A/B; may differ from active).
    let legacyCompatibility: Double
    /// Compatibility under perceptual calibrated (diagnostic A/B; may differ from active).
    let perceptualCompatibility: Double
    /// Absolute circular hue difference in degrees (0…180).
    let hueDifference: Double
    /// Absolute saturation difference (0…1).
    let saturationDifference: Double
    /// Absolute brightness / value difference (0…1).
    let brightnessDifference: Double
    let accepted: Bool
    let category: ColourCompatibilityCategory

    var id: String { candidateID }

    func involves(regionID: UInt32) -> Bool {
        regionA == regionID || regionB == regionID
    }

    func neighbour(of regionID: UInt32) -> UInt32? {
        if regionA == regionID { return regionB }
        if regionB == regionID { return regionA }
        return nil
    }
}
