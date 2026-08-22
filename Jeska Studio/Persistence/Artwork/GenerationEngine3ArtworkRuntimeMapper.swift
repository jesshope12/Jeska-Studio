//
//  GenerationEngine3ArtworkRuntimeMapper.swift
//  Jeska Studio
//
//  S1.0 — maps Engine 3 `JeskaPackageContents` into Studio `.artwork` runtime
//  assets. Does not reconstruct physical authority and does not call
//  `ArtworkRuntimeAssetEncoder`.
//

import Foundation

/// Studio persistence adapter for Engine 3 package contents.
///
/// Engine 3 bytes remain authoritative. This mapper only:
/// - JSON-encodes the already-projected package palette through `PaletteWriter`;
/// - copies `geometry.bin`, preview, and lineart payloads unchanged.
nonisolated enum GenerationEngine3ArtworkRuntimeMapper {
    static func map(_ contents: JeskaPackageContents) throws -> ArtworkRuntimeAssets {
        let paletteData = try PaletteWriter().encode(contents.palette)
        return ArtworkRuntimeAssets(
            previewData: contents.previewData,
            lineArtData: contents.lineArtData,
            paletteData: paletteData,
            geometryData: contents.geometryData
        )
    }
}
