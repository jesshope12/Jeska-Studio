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
/// Populates every package file from real Stage 10 export data and rendered
/// assets, then writes via `JeskaPackageWriter`. Does not alter `ExportEngine`
/// JSON packaging.
///
/// Callers supply the destination URL (typically from `JeskaPackageSavePanel`).
nonisolated struct JeskaPackageExporter: Sendable {
    private let packageWriter: JeskaPackageWriter

    init(packageWriter: JeskaPackageWriter = JeskaPackageWriter()) {
        self.packageWriter = packageWriter
    }

    /// Populates package contents from the export context and writes to disk.
    func export(
        context: JeskaPackageExportContext,
        to packageURL: URL
    ) throws -> JeskaPackageWriteResult {
        let contents = try JeskaPackageContentsBuilder.build(from: context)
        return try packageWriter.write(contents, to: packageURL)
    }

    /// Builds context from Stage 10 export data and writes to `packageURL`.
    func export(
        exportResult: ExportResult,
        previewImage: CGImage,
        lineArtImage: CGImage,
        artworkTitle: String,
        to packageURL: URL
    ) throws -> JeskaPackageWriteResult {
        let context = JeskaPackageExportContext(
            exportResult: exportResult,
            previewImage: previewImage,
            lineArtImage: lineArtImage,
            artworkTitle: artworkTitle
        )
        return try export(context: context, to: packageURL)
    }
}
