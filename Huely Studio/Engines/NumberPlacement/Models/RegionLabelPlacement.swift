//
//  RegionLabelPlacement.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

/// Label placement metadata for a single paintable region.
///
/// `position` uses the same pixel coordinate space as `PaintableRegion.centroid`
/// (integer pixel indices stored as `CGPoint`).
nonisolated struct RegionLabelPlacement: Sendable, Identifiable, Equatable {
    let regionID: UInt32
    let paletteIndex: Int
    let position: CGPoint
    /// Composite placement quality in the range 0.0…1.0.
    let qualityScore: Double
    let method: PlacementMethod

    var id: UInt32 { regionID }
}
