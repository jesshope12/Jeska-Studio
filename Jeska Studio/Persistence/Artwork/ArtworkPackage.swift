//
//  ArtworkPackage.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// In-memory representation of a Studio `.artwork` package.
///
/// On-disk layout:
/// ```
/// <artworkID>.artwork/
///   package.json
///   assets/
///     original.<ext>   (optional source image)
///     preview.webp     (generated after successful generation)
///     lineart.webp     (generated after successful generation)
///   runtime/
///     palette.json
///     geometry.bin
///   project/           (reserved for future editor state)
/// ```
///
/// `package.json` encodes `formatVersion` and the domain `Artwork`.
/// Runtime painting assets are written once after generation and become the
/// canonical source for future publishing. An `.artwork` package is the Studio
/// working format — distinct from player-facing `.jeska` export packages.
struct ArtworkPackage: Codable, Equatable {
    /// Package format version for on-disk compatibility.
    var formatVersion: String
    /// Domain artwork carried by this package.
    var artwork: Artwork

    init(
        formatVersion: String = ArtworkPackage.currentFormatVersion,
        artwork: Artwork
    ) {
        self.formatVersion = formatVersion
        self.artwork = artwork
    }

    /// Format version written by the current Studio persistence architecture.
    static let currentFormatVersion = "0.1.0"

    /// JSON file name inside an `.artwork` package directory.
    static let packageJSONFileName = "package.json"
}
