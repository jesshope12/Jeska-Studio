//
//  RegionQuality.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

/// Deterministic quality classification for a final paint-by-number region.
///
/// Exactly one classification is assigned per region. Ordering of evaluation is
/// fixed so identical inputs always produce identical labels.
enum RegionQualityClassification: String, Sendable, Equatable, CaseIterable, Identifiable {
    case healthy
    case small
    case tiny
    case thinSliver
    case difficultNumberPlacement

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .healthy:
            "Healthy"
        case .small:
            "Small"
        case .tiny:
            "Tiny"
        case .thinSliver:
            "Thin / Sliver"
        case .difficultNumberPlacement:
            "Difficult Number Placement"
        }
    }
}

/// Immutable per-region quality metrics and classification.
///
/// Analysis-only — never fed back into engines or export.
struct RegionQuality: Sendable, Equatable, Identifiable {
    let regionID: UInt32
    let pixelArea: Int
    let perimeter: Int
    let compactness: Double
    let aspectRatio: Double
    let boundingBoxWidth: Int
    let boundingBoxHeight: Int
    /// Estimated suitability for number placement in the range 0.0…1.0.
    let numberPlacementSuitability: Double
    let classification: RegionQualityClassification

    var id: UInt32 { regionID }
}

/// Aggregate statistics for one completed generation’s region quality analysis.
struct RegionQualityReport: Sendable, Equatable {
    let qualities: [RegionQuality]
    let totalRegions: Int
    let healthyCount: Int
    let smallCount: Int
    let tinyCount: Int
    let thinSliverCount: Int
    let difficultNumberPlacementCount: Int
    let largestRegionArea: Int
    let smallestRegionArea: Int
    let averageRegionArea: Double

    var qualitiesByRegionID: [UInt32: RegionQuality] {
        Dictionary(uniqueKeysWithValues: qualities.map { ($0.regionID, $0) })
    }

    static func make(from qualities: [RegionQuality]) -> RegionQualityReport {
        let sorted = qualities.sorted { $0.regionID < $1.regionID }
        let areas = sorted.map(\.pixelArea)
        let total = sorted.count
        let sum = areas.reduce(0, +)

        return RegionQualityReport(
            qualities: sorted,
            totalRegions: total,
            healthyCount: sorted.filter { $0.classification == .healthy }.count,
            smallCount: sorted.filter { $0.classification == .small }.count,
            tinyCount: sorted.filter { $0.classification == .tiny }.count,
            thinSliverCount: sorted.filter { $0.classification == .thinSliver }.count,
            difficultNumberPlacementCount: sorted.filter {
                $0.classification == .difficultNumberPlacement
            }.count,
            largestRegionArea: areas.max() ?? 0,
            smallestRegionArea: areas.min() ?? 0,
            averageRegionArea: total > 0 ? Double(sum) / Double(total) : 0
        )
    }
}

/// Fixed thresholds for deterministic classification.
enum RegionQualityThresholds {
    /// Regions at or below this area are Tiny.
    static let tinyMaxPixels = 24
    /// Regions at or below this area (and not Tiny / Thin) are Small.
    static let smallMaxPixels = 120
    /// Bounding-box aspect ratio at or above this is Thin / Sliver.
    static let thinAspectRatio = 4.0
    /// Thinness ratio (`perimeter² / area`) at or above this is Thin / Sliver.
    static let thinThinnessRatio = 40.0
    /// Compactness at or below this is Thin / Sliver.
    static let thinMaxCompactness = 0.25
    /// Placement suitability at or below this is Difficult Number Placement.
    static let difficultPlacementMaxSuitability = 0.35
}
