//
//  JeskaPackagePalette.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Colour palette written to `palette.json`.
nonisolated struct JeskaPackagePalette: Sendable, Equatable, Codable {
    let colours: [JeskaPackagePaletteColour]
}
