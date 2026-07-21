//
//  ArtworkPackage.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// In-memory representation of a Studio `.artwork` package.
///
/// An `.artwork` package is the on-disk working format for a single Studio
/// Artwork. It is distinct from player-facing `.jeska` export packages.
///
/// Sprint B2.1 defines the container and responsibilities only. Concrete file
/// layout and serialization arrive in a later sprint.
struct ArtworkPackage: Equatable {
    /// Package format version for future on-disk compatibility.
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
}
