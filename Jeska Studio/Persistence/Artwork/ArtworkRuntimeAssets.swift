//
//  ArtworkRuntimeAssets.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation

/// Encoded runtime painting assets stored inside a Studio `.artwork` package.
///
/// These bytes are produced once after successful generation and reused by
/// future publishing — they are never regenerated during ordinary save.
struct ArtworkRuntimeAssets: Equatable, Sendable {
    /// `assets/preview.webp` payload.
    let previewData: Data
    /// `assets/lineart.webp` payload.
    let lineArtData: Data
    /// `runtime/palette.json` payload.
    let paletteData: Data
    /// `runtime/geometry.bin` payload.
    let geometryData: Data
}
