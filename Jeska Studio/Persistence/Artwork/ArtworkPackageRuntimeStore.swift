//
//  ArtworkPackageRuntimeStore.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation

/// On-disk helpers for generated painting assets inside `.artwork` packages.
///
/// Layout:
/// ```
/// <artworkID>.artwork/
///   package.json
///   assets/
///     original.<ext>     (source image — owned by ArtworkPackageAssetStore)
///     preview.webp       (generated)
///     lineart.webp       (generated)
///   runtime/
///     palette.json
///     geometry.bin
///   project/             (reserved for future editor state)
/// ```
///
/// Missing runtime assets are treated as absent (`nil` on read) so older
/// packages continue to open.
struct ArtworkPackageRuntimeStore {
    static let runtimeDirectoryName = "runtime"
    static let projectDirectoryName = "project"

    static let previewImageBaseName = "preview"
    static let lineArtImageBaseName = "lineart"
    static let previewFileName = "preview.webp"
    static let lineArtFileName = "lineart.webp"
    static let paletteFileName = "palette.json"
    static let geometryFileName = "geometry.bin"

    private let fileManager: FileManager

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    /// Writes all four runtime painting assets into the package directory.
    func write(_ assets: ArtworkRuntimeAssets, intoPackageAt packageURL: URL) throws {
        let assetsURL = assetsDirectoryURL(inPackageAt: packageURL)
        let runtimeURL = runtimeDirectoryURL(inPackageAt: packageURL)

        try ensureDirectory(at: assetsURL)
        try ensureDirectory(at: runtimeURL)

        try removeExistingNamedImages(
            baseName: Self.previewImageBaseName,
            in: assetsURL
        )
        try removeExistingNamedImages(
            baseName: Self.lineArtImageBaseName,
            in: assetsURL
        )

        try writeData(
            assets.previewData,
            to: assetsURL.appendingPathComponent(Self.previewFileName, isDirectory: false)
        )
        try writeData(
            assets.lineArtData,
            to: assetsURL.appendingPathComponent(Self.lineArtFileName, isDirectory: false)
        )
        try writeData(
            assets.paletteData,
            to: runtimeURL.appendingPathComponent(Self.paletteFileName, isDirectory: false)
        )
        try writeData(
            assets.geometryData,
            to: runtimeURL.appendingPathComponent(Self.geometryFileName, isDirectory: false)
        )
    }

    /// Loads runtime assets when the complete set is present; otherwise `nil`.
    func read(fromPackageAt packageURL: URL) -> ArtworkRuntimeAssets? {
        let assetsURL = assetsDirectoryURL(inPackageAt: packageURL)
        let runtimeURL = runtimeDirectoryURL(inPackageAt: packageURL)

        guard let previewURL = imageURL(
            baseName: Self.previewImageBaseName,
            in: assetsURL
        ),
            let lineArtURL = imageURL(
                baseName: Self.lineArtImageBaseName,
                in: assetsURL
            )
        else {
            return nil
        }

        let paletteURL = runtimeURL.appendingPathComponent(Self.paletteFileName, isDirectory: false)
        let geometryURL = runtimeURL.appendingPathComponent(Self.geometryFileName, isDirectory: false)

        guard fileManager.fileExists(atPath: paletteURL.path),
              fileManager.fileExists(atPath: geometryURL.path),
              let previewData = try? Data(contentsOf: previewURL),
              let lineArtData = try? Data(contentsOf: lineArtURL),
              let paletteData = try? Data(contentsOf: paletteURL),
              let geometryData = try? Data(contentsOf: geometryURL),
              !previewData.isEmpty,
              !lineArtData.isEmpty,
              !paletteData.isEmpty,
              !geometryData.isEmpty
        else {
            return nil
        }

        return ArtworkRuntimeAssets(
            previewData: previewData,
            lineArtData: lineArtData,
            paletteData: paletteData,
            geometryData: geometryData
        )
    }

    /// Copies the `runtime/` directory from one package into another when present.
    func copyRuntime(from sourcePackageURL: URL, to destinationPackageURL: URL) throws {
        let sourceRuntime = runtimeDirectoryURL(inPackageAt: sourcePackageURL)
        guard fileManager.fileExists(atPath: sourceRuntime.path) else { return }

        let destinationRuntime = runtimeDirectoryURL(inPackageAt: destinationPackageURL)
        if fileManager.fileExists(atPath: destinationRuntime.path) {
            do {
                try fileManager.removeItem(at: destinationRuntime)
            } catch {
                throw ArtworkPersistenceError.writeFailed(destinationRuntime)
            }
        }

        do {
            try fileManager.copyItem(at: sourceRuntime, to: destinationRuntime)
        } catch {
            throw ArtworkPersistenceError.writeFailed(destinationRuntime)
        }
    }

    /// Resolves `assets/preview.*` when present.
    func previewImageURL(inPackageAt packageURL: URL) -> URL? {
        imageURL(
            baseName: Self.previewImageBaseName,
            in: assetsDirectoryURL(inPackageAt: packageURL)
        )
    }

    /// Resolves `assets/lineart.*` when present.
    func lineArtImageURL(inPackageAt packageURL: URL) -> URL? {
        imageURL(
            baseName: Self.lineArtImageBaseName,
            in: assetsDirectoryURL(inPackageAt: packageURL)
        )
    }

    // MARK: - Private

    private func assetsDirectoryURL(inPackageAt packageURL: URL) -> URL {
        packageURL.appendingPathComponent(
            ArtworkPackageAssetStore.assetsDirectoryName,
            isDirectory: true
        )
    }

    private func runtimeDirectoryURL(inPackageAt packageURL: URL) -> URL {
        packageURL.appendingPathComponent(Self.runtimeDirectoryName, isDirectory: true)
    }

    private func imageURL(baseName: String, in directoryURL: URL) -> URL? {
        guard let contents = try? fileManager.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else {
            return nil
        }

        return contents.first { url in
            url.deletingPathExtension().lastPathComponent.lowercased() == baseName
        }
    }

    private func removeExistingNamedImages(baseName: String, in directoryURL: URL) throws {
        guard let contents = try? fileManager.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else {
            return
        }

        for url in contents
            where url.deletingPathExtension().lastPathComponent.lowercased() == baseName
        {
            do {
                try fileManager.removeItem(at: url)
            } catch {
                throw ArtworkPersistenceError.writeFailed(url)
            }
        }
    }

    private func writeData(_ data: Data, to url: URL) throws {
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            throw ArtworkPersistenceError.writeFailed(url)
        }
    }

    private func ensureDirectory(at url: URL) throws {
        var isDirectory: ObjCBool = false
        if fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory) {
            guard isDirectory.boolValue else {
                throw ArtworkPersistenceError.writeFailed(url)
            }
            return
        }
        do {
            try fileManager.createDirectory(
                at: url,
                withIntermediateDirectories: true,
                attributes: nil
            )
        } catch {
            throw ArtworkPersistenceError.writeFailed(url)
        }
    }
}
