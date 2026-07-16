//
//  ExportResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Output from Engine 6: Export Pipeline.
///
/// Upstream Engine 2–5 data is never mutated. The package and JSON payload are
/// additive artefacts produced from a validated snapshot of Stage 9 output.
nonisolated struct ExportResult: Sendable {
    let package: JeskaExportPackage
    /// Deterministic UTF-8 JSON encoding of `package`.
    let jsonData: Data
    let jsonString: String

    // Pass-through upstream Stage 9 result
    let paletteAssignment: PaletteAssignmentResult
}
