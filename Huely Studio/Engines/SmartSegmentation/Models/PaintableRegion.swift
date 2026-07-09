//
//  PaintableRegion.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Structural metadata for a single connected paintable region.
nonisolated struct PaintableRegion: Sendable, Identifiable, Equatable {
    let id: UInt32
    let paletteIndex: Int
    let pixelCount: Int
    let boundingBox: CGRect
    let centroid: CGPoint
    let neighborRegionIDs: [UInt32]
}
