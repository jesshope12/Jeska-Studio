//
//  ExportGenerationStatistics.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Generation statistics recorded in the export package.
nonisolated struct ExportGenerationStatistics: Sendable, Equatable, Codable {
    let regionCount: Int
    let paletteSize: Int
    let totalPixels: Int
    let smallestRegionPixels: Int
    let largestRegionPixels: Int
}
