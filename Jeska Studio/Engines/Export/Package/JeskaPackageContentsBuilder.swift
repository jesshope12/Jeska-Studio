//
//  JeskaPackageContentsBuilder.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Assembles `JeskaPackageContents` by populating each package file from real
/// generation/export data. Writer interfaces remain unchanged.
nonisolated enum JeskaPackageContentsBuilder {
    /// Shared package format version aligned with `Documentation/EXPORT_FORMAT.md`.
    static let formatVersion = "0.1.0"

    static func build(from context: JeskaPackageExportContext) throws -> JeskaPackageContents {
        let manifest = ManifestPopulator.populate(from: context)
        let metadata = MetadataPopulator.populate(from: context)
        let palette = try PalettePopulator.populate(from: context)
        let geometryData = try GeometryPopulator.populate(from: context)
        let previewData = try PreviewAssetPopulator.populate(from: context)
        let lineArtData = try LineArtAssetPopulator.populate(from: context)

        return JeskaPackageContents(
            manifest: manifest,
            metadata: metadata,
            palette: palette,
            geometryData: geometryData,
            previewData: previewData,
            lineArtData: lineArtData
        )
    }
}
