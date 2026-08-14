//
//  JeskaArtworkPhysicalLineage.swift
//  Jeska Studio
//
//  Additive Engine 3 physical lineage recorded in `metadata.json`.
//  This is package provenance, not a new physical authority.
//

import Foundation

/// Traceability from Source → Raster → Palette → Regions → Geometry →
/// Annotations → Quality → Publication for an Engine 3 physical `.jeska` package.
nonisolated struct JeskaArtworkPhysicalLineage: Sendable, Equatable, Codable {
    /// Constant Engine 3 generation identity recorded in physical packages.
    static let generationEngineIdentity = "generation-engine-3"

    /// Versioned physical export schema identity.
    static let exportSchemaIdentity = "ge3.physical-export.v1"

    let generationEngine: String
    let exportSchema: String
    let artworkIdentity: GenerationEngine3ArtworkIdentity
    let sourceIdentity: GenerationEngine3SourceIdentity
    let runIdentity: GenerationEngine3RunIdentity
    let configurationIdentity: GenerationEngine3ConfigurationIdentity
    let publicationPassIdentity: GenerationEngine3PublicationPassIdentity
    let rasterPolicy: String
    let palettePolicy: String
    let regionPolicy: String
    let geometryPolicy: String
    let annotationPolicy: String
    let qualityPolicy: String
    let palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity
    let regionPassIdentity: GenerationEngine3PhysicalRegionPassIdentity
    let geometryPassIdentity: GenerationEngine3PhysicalGeometryPassIdentity
    let annotationPassIdentity: GenerationEngine3PhysicalAnnotationPassIdentity
    let qualityPassIdentity: GenerationEngine3PhysicalQualityPassIdentity
}
