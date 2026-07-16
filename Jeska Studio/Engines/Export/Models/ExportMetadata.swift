//
//  ExportMetadata.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Compatibility metadata for a Jeska export package.
nonisolated struct ExportMetadata: Sendable, Equatable, Codable {
    let exportSchemaVersion: String
    let engineVersion: String
    let paletteSize: Int
    let regionCount: Int
    let difficulty: String
    let generationStatistics: ExportGenerationStatistics
}
