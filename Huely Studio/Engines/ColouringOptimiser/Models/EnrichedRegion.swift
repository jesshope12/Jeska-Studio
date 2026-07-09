//
//  EnrichedRegion.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Shape and quality metrics derived from a region's label-map footprint.
///
/// Populated in Stage 2. Included in Stage 1 so downstream types are stable.
nonisolated struct RegionShapeMetrics: Sendable, Equatable {
    let perimeter: Int
    let thinnessRatio: Double
    let compactness: Double
    let boundingBoxAspectRatio: Double
}

/// A paintable region enriched with shape metrics for merge evaluation.
nonisolated struct EnrichedRegion: Sendable, Identifiable, Equatable {
    let region: PaintableRegion
    let shapeMetrics: RegionShapeMetrics

    var id: UInt32 { region.id }
}
