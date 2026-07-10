//
//  ExportGenerationSettings.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Generation settings recorded in the export package for compatibility.
nonisolated struct ExportGenerationSettings: Sendable, Equatable, Codable {
    let difficulty: String
    let requestedColourCount: Int
    let finalColourCount: Int
}
