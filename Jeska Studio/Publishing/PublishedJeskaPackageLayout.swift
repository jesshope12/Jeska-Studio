//
//  PublishedJeskaPackageLayout.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation

/// On-disk names for published Collection `.jeska` runtime packages.
enum PublishedJeskaPackageLayout {
    static let artworksDirectoryName = "artworks"
    static let manifestFileName = "manifest.json"
    static let collectionFileName = "collection.json"
    static let metadataFileName = "metadata.json"
    static let previewFileName = "preview.webp"
    static let lineArtFileName = "lineart.webp"
    static let paletteFileName = "palette.json"
    static let geometryFileName = "geometry.bin"

    /// Relative paths written under `artworks/<artwork-id>/` for one member.
    static func artworkRelativePaths(for artworkID: UUID) -> [String] {
        let folder = "\(artworksDirectoryName)/\(artworkID.uuidString)"
        return [
            "\(folder)/\(metadataFileName)",
            "\(folder)/\(previewFileName)",
            "\(folder)/\(lineArtFileName)",
            "\(folder)/\(paletteFileName)",
            "\(folder)/\(geometryFileName)",
        ]
    }
}
