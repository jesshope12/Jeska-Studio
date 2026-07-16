//
//  ExportedRegion.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// A single region entry in the Jeska export package.
nonisolated struct ExportedRegion: Sendable, Equatable, Codable {
    let regionID: UInt32
    let paintNumber: Int
    let red: UInt8
    let green: UInt8
    let blue: UInt8
    let labelX: Double
    let labelY: Double
    let pixelCount: Int
}
