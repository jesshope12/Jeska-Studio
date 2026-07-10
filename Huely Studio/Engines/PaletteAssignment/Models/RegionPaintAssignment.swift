//
//  RegionPaintAssignment.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Final paint assignment for a single paintable region.
///
/// `paintNumber` is the consecutive player-facing colour number.
/// `paletteIndex` preserves the original quantisation slot for traceability.
nonisolated struct RegionPaintAssignment: Sendable, Identifiable, Equatable {
    let regionID: UInt32
    let paintNumber: Int
    let paletteIndex: Int
    let red: UInt8
    let green: UInt8
    let blue: UInt8

    var id: UInt32 { regionID }
}
