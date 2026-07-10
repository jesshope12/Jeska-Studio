//
//  ExportInput.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Input for Engine 6: Export Pipeline.
///
/// Consumes Engine 5 palette-assignment output without mutating it.
nonisolated struct ExportInput: Sendable {
    let paletteAssignment: PaletteAssignmentResult
    let artworkIdentifier: String
    let difficulty: Difficulty
    let requestedColourCount: Int
    /// ISO-8601 timestamp. Injected for deterministic exports.
    let timestamp: String
    let parameters: ExportParameters

    init(
        paletteAssignmentResult: PaletteAssignmentResult,
        artworkIdentifier: String,
        difficulty: Difficulty = .classic,
        requestedColourCount: Int = 16,
        timestamp: String,
        parameters: ExportParameters = .default
    ) {
        self.paletteAssignment = paletteAssignmentResult
        self.artworkIdentifier = artworkIdentifier
        self.difficulty = difficulty
        self.requestedColourCount = requestedColourCount
        self.timestamp = timestamp
        self.parameters = parameters
    }
}
