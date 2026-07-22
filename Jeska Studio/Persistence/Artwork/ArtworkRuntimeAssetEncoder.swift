//
//  ArtworkRuntimeAssetEncoder.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import CoreGraphics
import Foundation

/// Encodes in-memory Stage 10 export results into `.artwork` runtime asset bytes.
///
/// Reuses the existing `.jeska` populators / writers so Studio persistence and
/// player export stay byte-compatible. Does not re-run generation algorithms.
nonisolated enum ArtworkRuntimeAssetEncoder {
    /// Builds runtime asset payloads from a completed export + preview render.
    static func encode(
        exportResult: ExportResult,
        previewImage: CGImage,
        artworkTitle: String
    ) throws -> ArtworkRuntimeAssets {
        let lineArtImage = try PaintByNumberPreviewRenderer.renderLineArt(
            package: exportResult.package,
            labelMap: exportResult.paletteAssignment.labelMap
        )

        let context = JeskaPackageExportContext(
            exportResult: exportResult,
            previewImage: previewImage,
            lineArtImage: lineArtImage,
            artworkTitle: artworkTitle
        )

        let palette = try PalettePopulator.populate(from: context)
        let paletteData = try PaletteWriter().encode(palette)
        let geometryData = try GeometryPopulator.populate(from: context)
        let previewData = try PreviewAssetPopulator.populate(from: context)
        let lineArtData = try LineArtAssetPopulator.populate(from: context)

        return ArtworkRuntimeAssets(
            previewData: previewData,
            lineArtData: lineArtData,
            paletteData: paletteData,
            geometryData: geometryData
        )
    }
}
