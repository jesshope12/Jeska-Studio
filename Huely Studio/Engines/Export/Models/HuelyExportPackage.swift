//
//  HuelyExportPackage.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Complete paint-by-number export package for the Huely iPad application.
///
/// Regions and palette entries are ordered stably. Encoding uses sorted JSON keys.
nonisolated struct HuelyExportPackage: Sendable, Equatable, Codable {
    let exportVersion: String
    let artworkIdentifier: String
    let width: Int
    let height: Int
    let regions: [ExportedRegion]
    let palette: [ExportedPaletteColour]
    let generationSettings: ExportGenerationSettings
    let engineVersion: String
    let timestamp: String
    let metadata: ExportMetadata
    let integrity: ExportIntegrity
}
