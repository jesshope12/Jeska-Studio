//
//  ArtworkPackageAssetStore.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation

/// On-disk helpers for source images stored inside `.artwork` packages.
///
/// Layout (source image portion of `assets/`):
/// ```
/// <artworkID>.artwork/
///   package.json
///   assets/
///     original.<ext>
///     preview.webp / lineart.webp   (see ArtworkPackageRuntimeStore)
///   runtime/                        (see ArtworkPackageRuntimeStore)
/// ```
struct ArtworkPackageAssetStore {
    static let assetsDirectoryName = "assets"
    static let originalImageBaseName = "original"

    private let fileManager: FileManager

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    /// Copies a user-selected source image into the package `assets` folder.
    func copySourceImage(from sourceURL: URL, intoPackageAt packageURL: URL) throws {
        let assetsURL = assetsDirectoryURL(inPackageAt: packageURL)
        try ensureDirectory(at: assetsURL)
        try removeExistingOriginalImages(in: assetsURL)

        let ext = normalizedExtension(for: sourceURL)
        let destinationURL = assetsURL
            .appendingPathComponent(Self.originalImageBaseName, isDirectory: false)
            .appendingPathExtension(ext)

        do {
            try fileManager.copyItem(at: sourceURL, to: destinationURL)
        } catch {
            throw ArtworkPersistenceError.writeFailed(destinationURL)
        }
    }

    /// Copies all assets from one package directory into another.
    func copyAssets(from sourcePackageURL: URL, to destinationPackageURL: URL) throws {
        let sourceAssets = assetsDirectoryURL(inPackageAt: sourcePackageURL)
        guard fileManager.fileExists(atPath: sourceAssets.path) else { return }

        let destinationAssets = assetsDirectoryURL(inPackageAt: destinationPackageURL)
        if fileManager.fileExists(atPath: destinationAssets.path) {
            do {
                try fileManager.removeItem(at: destinationAssets)
            } catch {
                throw ArtworkPersistenceError.writeFailed(destinationAssets)
            }
        }

        do {
            try fileManager.copyItem(at: sourceAssets, to: destinationAssets)
        } catch {
            throw ArtworkPersistenceError.writeFailed(destinationAssets)
        }
    }

    /// Resolves the stored original image URL inside a package, if present.
    func sourceImageURL(inPackageAt packageURL: URL) -> URL? {
        let assetsURL = assetsDirectoryURL(inPackageAt: packageURL)
        guard let contents = try? fileManager.contentsOfDirectory(
            at: assetsURL,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else {
            return nil
        }

        return contents.first { url in
            url.deletingPathExtension().lastPathComponent == Self.originalImageBaseName
        }
    }

    // MARK: - Private

    private func assetsDirectoryURL(inPackageAt packageURL: URL) -> URL {
        packageURL.appendingPathComponent(Self.assetsDirectoryName, isDirectory: true)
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

    private func removeExistingOriginalImages(in assetsURL: URL) throws {
        guard let contents = try? fileManager.contentsOfDirectory(
            at: assetsURL,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else {
            return
        }

        for url in contents where url.deletingPathExtension().lastPathComponent == Self.originalImageBaseName {
            do {
                try fileManager.removeItem(at: url)
            } catch {
                throw ArtworkPersistenceError.writeFailed(url)
            }
        }
    }

    private func normalizedExtension(for sourceURL: URL) -> String {
        let ext = sourceURL.pathExtension.lowercased()
        switch ext {
        case "jpg", "jpeg":
            return "jpg"
        case "png":
            return "png"
        default:
            return ext.isEmpty ? "png" : ext
        }
    }
}
