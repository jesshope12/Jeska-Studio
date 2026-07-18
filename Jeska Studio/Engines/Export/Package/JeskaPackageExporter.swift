//
//  JeskaPackageExporter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import CoreGraphics
import Foundation

/// Functional `.jeska` package export built on the Sprint S2.1 writer architecture.
///
/// Consumes Stage 10 `ExportResult` plus rendered visual assets, then writes a
/// complete package via `JeskaPackageWriter`. Does not alter `ExportEngine`
/// JSON packaging.
nonisolated struct JeskaPackageExporter: Sendable {
    private let packageWriter: JeskaPackageWriter

    init(packageWriter: JeskaPackageWriter = JeskaPackageWriter()) {
        self.packageWriter = packageWriter
    }

    /// Builds package contents and writes `Artwork.jeska` to disk.
    func export(
        exportResult: ExportResult,
        previewImage: CGImage,
        lineArtImage: CGImage,
        to packageURL: URL
    ) throws -> JeskaPackageWriteResult {
        let contents = try JeskaPackageContentsBuilder.build(
            from: exportResult,
            previewImage: previewImage,
            lineArtImage: lineArtImage
        )
        return try packageWriter.write(contents, to: packageURL)
    }

    /// Convenience: write to the default `Exports/<id>.jeska` location.
    func export(
        exportResult: ExportResult,
        previewImage: CGImage,
        lineArtImage: CGImage
    ) throws -> JeskaPackageWriteResult {
        let packageURL = JeskaPackageExportLocation.packageURL(
            forArtworkIdentifier: exportResult.package.artworkIdentifier
        )
        return try export(
            exportResult: exportResult,
            previewImage: previewImage,
            lineArtImage: lineArtImage,
            to: packageURL
        )
    }
}
