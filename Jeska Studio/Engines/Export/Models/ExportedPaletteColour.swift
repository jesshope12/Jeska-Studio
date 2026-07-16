//
//  ExportedPaletteColour.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// One ordered palette entry in the Jeska export package.
nonisolated struct ExportedPaletteColour: Sendable, Equatable, Codable {
    let paintNumber: Int
    let red: UInt8
    let green: UInt8
    let blue: UInt8
}
