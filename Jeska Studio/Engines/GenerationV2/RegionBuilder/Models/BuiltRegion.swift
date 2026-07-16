//
//  BuiltRegion.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// A paintable region produced by Region Builder (Engine 4).
///
/// Sprint G4.0 defines the type only. Geometry, labels, and palette membership
/// will be filled when seed selection and growth are implemented. Distinct from
/// Generation v1 `PaintableRegion` so v2 can evolve independently.
nonisolated struct BuiltRegion: Sendable, Equatable, Identifiable {
    /// Stable region identifier (1-based when generation lands).
    let id: UInt32
    /// Number of pixels owned by this region. Zero in the architectural scaffold.
    let pixelCount: Int

    /// Empty scaffold region used until generation is implemented.
    static func placeholder(id: UInt32) -> BuiltRegion {
        BuiltRegion(id: id, pixelCount: 0)
    }
}
