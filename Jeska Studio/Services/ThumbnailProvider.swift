//
//  ThumbnailProvider.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import AppKit
import Foundation
import ImageIO

/// Resolves and decodes lightweight artwork thumbnails for Studio UI.
///
/// Preference order (no regeneration):
/// 1. Generated preview image in the `.artwork` package (`assets/preview.*`), if present
/// 2. Original imported image (`assets/original.*`)
/// 3. `nil` — callers show the existing placeholder
///
/// UI-layer only. Repositories and persistence remain unchanged.
actor ThumbnailProvider {
    static let shared = ThumbnailProvider()

    private let cache: ArtworkThumbnailCache
    private let artworkRootURL: URL
    private let fileManager: FileManager

    init(
        cache: ArtworkThumbnailCache = .shared,
        artworkRootURL: URL = StudioRepositories.artworkRootURL,
        fileManager: FileManager = .default
    ) {
        self.cache = cache
        self.artworkRootURL = artworkRootURL
        self.fileManager = fileManager
    }

    /// Returns a downsampled thumbnail for the artwork, or `nil` when no image exists.
    func thumbnail(
        for artworkID: UUID,
        maxPixelSize: ThumbnailPixelSize = .compact
    ) async -> NSImage? {
        let key = ArtworkThumbnailCache.cacheKey(
            artworkID: artworkID,
            maxPixelSize: maxPixelSize.rawValue
        )

        if let cached = cache.image(for: key) {
            return cached
        }

        guard let sourceURL = resolveImageURL(for: artworkID) else {
            return nil
        }

        guard let image = Self.makeThumbnail(from: sourceURL, maxPixelSize: maxPixelSize.rawValue) else {
            return nil
        }

        cache.setImage(image, for: key)
        return image
    }

    /// Invalidates cached thumbnails after package contents change.
    func invalidate(artworkID: UUID) {
        cache.removeAll(forArtworkID: artworkID)
    }

    // MARK: - Source resolution

    /// Prefers a generated preview asset when present; otherwise the original import.
    func resolveImageURL(for artworkID: UUID) -> URL? {
        let packageURL = FileArtworkStorageLocation(rootURL: artworkRootURL)
            .packageURL(forArtworkID: artworkID)
        let assetsURL = packageURL
            .appendingPathComponent(ArtworkPackageAssetStore.assetsDirectoryName, isDirectory: true)

        guard fileManager.fileExists(atPath: assetsURL.path) else {
            return nil
        }

        guard let contents = try? fileManager.contentsOfDirectory(
            at: assetsURL,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else {
            return nil
        }

        if let preview = contents.first(where: { url in
            url.deletingPathExtension().lastPathComponent.lowercased() == Self.previewImageBaseName
        }) {
            return preview
        }

        return contents.first { url in
            url.deletingPathExtension().lastPathComponent
                == ArtworkPackageAssetStore.originalImageBaseName
        }
    }

    // MARK: - Decode

    /// Downsamples via ImageIO so large originals are never fully decoded for grids.
    nonisolated static func makeThumbnail(from url: URL, maxPixelSize: Int) -> NSImage? {
        let didStartAccessing = url.startAccessingSecurityScopedResource()
        defer {
            if didStartAccessing {
                url.stopAccessingSecurityScopedResource()
            }
        }

        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            return nil
        }

        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
            kCGImageSourceShouldCacheImmediately: true,
        ]

        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(
            source,
            0,
            options as CFDictionary
        ) else {
            return nil
        }

        return NSImage(cgImage: cgImage, size: NSSize(width: cgImage.width, height: cgImage.height))
    }

    private static let previewImageBaseName = "preview"
}
