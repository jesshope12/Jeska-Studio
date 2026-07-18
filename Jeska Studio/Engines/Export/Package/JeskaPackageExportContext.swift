//
//  JeskaPackageExportContext.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import CoreGraphics
import Foundation

/// Real generation/export inputs used to populate a `.jeska` package.
///
/// Carries Stage 10 export data plus rendered visual assets and presentation
/// metadata. Upstream generation results are never mutated.
nonisolated struct JeskaPackageExportContext: Sendable {
    let exportResult: ExportResult
    let previewImage: CGImage
    let lineArtImage: CGImage
    /// Display title for `metadata.json` (typically the source artwork filename).
    let artworkTitle: String
    let collection: String
    let author: String

    init(
        exportResult: ExportResult,
        previewImage: CGImage,
        lineArtImage: CGImage,
        artworkTitle: String,
        collection: String = "",
        author: String = "Jeska Studio"
    ) {
        self.exportResult = exportResult
        self.previewImage = previewImage
        self.lineArtImage = lineArtImage
        self.artworkTitle = artworkTitle
        self.collection = collection
        self.author = author
    }

    var package: JeskaExportPackage { exportResult.package }

    var labelMap: RegionLabelMap { exportResult.paletteAssignment.labelMap }

    var regions: [PaintableRegion] { exportResult.paletteAssignment.regions }
}
