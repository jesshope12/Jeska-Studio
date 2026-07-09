//
//  RegionLabelMap.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Per-pixel region labels produced by Engine 2.
///
/// `0` is reserved for unassigned pixels (e.g. transparent background).
/// Region IDs are 1-based values up to `regionCount`.
nonisolated struct RegionLabelMap: Sendable {
    let labels: [UInt32]
    let width: Int
    let height: Int

    init(labels: [UInt32], width: Int, height: Int) {
        self.labels = labels
        self.width = width
        self.height = height
    }

    func label(atX x: Int, y: Int) -> UInt32 {
        labels[(y * width) + x]
    }
}
