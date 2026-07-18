//
//  JeskaPackagePaletteColour.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// One palette entry written to `palette.json`.
///
/// Field names are provisional until `EXPORT_FORMAT.md` defines an exact schema.
/// Conceptual responsibilities: identifier, display number, and display colour.
nonisolated struct JeskaPackagePaletteColour: Sendable, Equatable, Codable {
    let id: String
    let displayNumber: Int
    let red: UInt8
    let green: UInt8
    let blue: UInt8
}
