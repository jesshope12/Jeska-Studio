//
//  JeskaPackageContents.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// In-memory contents required to write a complete `.jeska` package.
///
/// Visual assets and geometry are supplied as opaque `Data` so later sprints
/// can fill encoding details without changing the package writer architecture.
/// `geometry.bin` remains the authoritative painting representation.
nonisolated struct JeskaPackageContents: Sendable {
    let manifest: JeskaPackageManifest
    let metadata: JeskaArtworkMetadata
    let palette: JeskaPackagePalette
    /// Opaque authoritative painting data for `geometry.bin`.
    let geometryData: Data
    /// Encoded `preview.webp` bytes.
    let previewData: Data
    /// Encoded `lineart.webp` bytes.
    let lineArtData: Data
}
