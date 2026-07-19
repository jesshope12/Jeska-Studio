//
//  JeskaPackageWriter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Assembles a complete `.jeska` package on disk.
///
/// Orchestrates reusable component writers so future sprints can supply full
/// content without changing package layout or file responsibilities.
///
/// Package shape (see `Documentation/EXPORT_FORMAT.md`):
/// ```
/// Artwork.jeska/
///   manifest.json
///   metadata.json
///   palette.json
///   geometry.bin
///   preview.webp
///   lineart.webp
/// ```
///
/// This writer does not run generation, mutation of upstream pipeline results,
/// or painting. It only packages provided contents.
nonisolated struct JeskaPackageWriter: Sendable {
    private let manifestWriter: ManifestWriter
    private let metadataWriter: MetadataWriter
    private let paletteWriter: PaletteWriter
    private let geometryWriter: GeometryWriter
    private let previewWriter: PreviewWriter
    private let lineArtWriter: LineArtWriter

    init(
        manifestWriter: ManifestWriter = ManifestWriter(),
        metadataWriter: MetadataWriter = MetadataWriter(),
        paletteWriter: PaletteWriter = PaletteWriter(),
        geometryWriter: GeometryWriter = GeometryWriter(),
        previewWriter: PreviewWriter = PreviewWriter(),
        lineArtWriter: LineArtWriter = LineArtWriter()
    ) {
        self.manifestWriter = manifestWriter
        self.metadataWriter = metadataWriter
        self.paletteWriter = paletteWriter
        self.geometryWriter = geometryWriter
        self.previewWriter = previewWriter
        self.lineArtWriter = lineArtWriter
    }

    /// Writes a `.jeska` package directory containing all required files.
    ///
    /// - Parameters:
    ///   - contents: In-memory package contents.
    ///   - packageURL: Destination path ending in `.jeska`.
    /// - Returns: URLs of the package root and every written file.
    func write(
        _ contents: JeskaPackageContents,
        to packageURL: URL
    ) throws -> JeskaPackageWriteResult {
        try validatePackageURL(packageURL)
        try preparePackageDirectory(at: packageURL)

        let encodedFiles: [(JeskaPackageFile, Data)] = [
            (.manifest, try manifestWriter.encode(contents.manifest)),
            (.metadata, try metadataWriter.encode(contents.metadata)),
            (.palette, try paletteWriter.encode(contents.palette)),
            (.geometry, try geometryWriter.encode(contents.geometryData)),
            (.preview, try previewWriter.encode(contents.previewData)),
            (.lineArt, try lineArtWriter.encode(contents.lineArtData)),
        ]

        var writtenFiles: [URL] = []
        writtenFiles.reserveCapacity(encodedFiles.count)

        for (file, data) in encodedFiles {
            let fileURL = packageURL.appendingPathComponent(file.fileName, isDirectory: false)
            do {
                try data.write(to: fileURL, options: .atomic)
            } catch {
                throw JeskaPackageWriteError.writeFailed(file)
            }
            writtenFiles.append(fileURL)
        }

        return JeskaPackageWriteResult(
            packageURL: packageURL,
            writtenFiles: writtenFiles
        )
    }

    // MARK: - Private

    private func validatePackageURL(_ packageURL: URL) throws {
        let pathExtension = packageURL.pathExtension.lowercased()
        guard pathExtension == "jeska",
              !packageURL.lastPathComponent.isEmpty,
              packageURL.lastPathComponent != ".jeska"
        else {
            throw JeskaPackageWriteError.invalidPackageURL
        }
    }

    private func preparePackageDirectory(at packageURL: URL) throws {
        let fileManager = FileManager.default
        do {
            if fileManager.fileExists(atPath: packageURL.path) {
                try fileManager.removeItem(at: packageURL)
            }
            try fileManager.createDirectory(
                at: packageURL,
                withIntermediateDirectories: true,
                attributes: nil
            )
        } catch {
            let path = packageURL.path
            let underlying = error.localizedDescription
            print(
                "[JeskaPackageWriter] preparePackageDirectory failed | path=\(path) | error=\(error)"
            )
            throw JeskaPackageWriteError.packageCreationFailed(
                path: path,
                underlying: underlying
            )
        }
    }
}
