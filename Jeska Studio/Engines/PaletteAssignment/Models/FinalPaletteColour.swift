//
//  FinalPaletteColour.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// One entry in the ordered final paint-by-number palette.
///
/// Paint numbers are consecutive starting at 1 with no gaps and no duplicate RGB.
nonisolated struct FinalPaletteColour: Sendable, Identifiable, Equatable {
    let paintNumber: Int
    let red: UInt8
    let green: UInt8
    let blue: UInt8
    /// Lowest quantisation palette index that maps to this final colour.
    let sourcePaletteIndex: Int

    var id: Int { paintNumber }
}
