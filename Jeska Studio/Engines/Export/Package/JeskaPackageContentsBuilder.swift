//
//  JeskaPackageContentsBuilder.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import CoreGraphics
import Foundation

/// Builds `JeskaPackageContents` from Stage 10 export data and rendered assets.
///
/// Does not mutate upstream generation, optimisation, or numbering results.
nonisolated enum JeskaPackageContentsBuilder {
    /// Shared package format version aligned with `Documentation/EXPORT_FORMAT.md`.
    static let formatVersion = "0.1.0"

    static func build(
        from exportResult: ExportResult,
        previewImage: CGImage,
        lineArtImage: CGImage,
        collection: String = "",
        author: String = "Jeska Studio"
    ) throws -> JeskaPackageContents {
        let package = exportResult.package
        let labelMap = exportResult.paletteAssignment.labelMap

        let manifest = JeskaPackageManifest.makeRequired(
            formatVersion: formatVersion,
            packageIdentifier: package.artworkIdentifier
        )

        let metadata = JeskaArtworkMetadata(
            title: package.artworkIdentifier,
            collection: collection,
            author: author,
            difficulty: package.generationSettings.difficulty,
            estimatedPaintingTimeMinutes: nil,
            regionCount: package.regions.count,
            colourCount: package.palette.count,
            exportVersion: package.exportVersion
        )

        let palette = JeskaPackagePalette(
            colours: package.palette
                .sorted { $0.paintNumber < $1.paintNumber }
                .map { colour in
                    JeskaPackagePaletteColour(
                        id: "paint-\(colour.paintNumber)",
                        displayNumber: colour.paintNumber,
                        red: colour.red,
                        green: colour.green,
                        blue: colour.blue
                    )
                }
        )

        let geometryData = try GeometryBinaryEncoder.encode(
            package: package,
            labelMap: labelMap
        )
        let previewData = try WebPImageEncoder.encode(previewImage, file: .preview)
        let lineArtData = try WebPImageEncoder.encode(lineArtImage, file: .lineArt)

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
