//
//  PaletteColour.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// A single colour in the paint-by-number palette produced by quantisation.
nonisolated struct PaletteColour: Identifiable, Sendable, Equatable {
    let index: Int
    let red: UInt8
    let green: UInt8
    let blue: UInt8

    var id: Int { index }
}
