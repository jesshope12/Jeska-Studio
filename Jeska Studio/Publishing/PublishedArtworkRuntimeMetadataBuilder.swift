//
//  PublishedArtworkRuntimeMetadataBuilder.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation

/// Builds player-facing `metadata.json` for a published artwork folder.
///
/// Uses the Artwork domain plus counts derived from already-persisted runtime
/// assets. Does not regenerate painting data.
enum PublishedArtworkRuntimeMetadataBuilder {
    /// Default author when neither artwork nor collection metadata provides one.
    static let defaultAuthor = "Jeska Studio"
    /// Default difficulty string when the collection does not declare one.
    static let defaultDifficulty = "classic"

    static func make(
        artwork: Artwork,
        collection: Collection,
        runtimeAssets: ArtworkRuntimeAssets
    ) throws -> JeskaArtworkMetadata {
        let colourCount: Int
        do {
            let palette = try JSONDecoder().decode(
                JeskaPackagePalette.self,
                from: runtimeAssets.paletteData
            )
            colourCount = palette.colours.count
        } catch {
            throw CollectionPublisherError.invalidRuntimeAssets(artwork.id)
        }

        let regionCount: Int
        do {
            regionCount = try PublishedGeometryHeaderReader.regionCount(
                from: runtimeAssets.geometryData
            )
        } catch {
            throw CollectionPublisherError.invalidRuntimeAssets(artwork.id)
        }

        guard colourCount > 0, regionCount > 0 else {
            throw CollectionPublisherError.invalidRuntimeAssets(artwork.id)
        }

        let author = trimmed(artwork.metadata.author)
            ?? trimmed(collection.metadata.author)
            ?? Self.defaultAuthor

        let difficulty = collection.metadata.difficulty?.rawValue ?? Self.defaultDifficulty
        let exportVersion = trimmed(artwork.metadata.version) ?? "1.0"
        let title = trimmed(artwork.name) ?? artwork.id.uuidString

        return JeskaArtworkMetadata(
            title: title,
            collection: collection.title,
            author: author,
            difficulty: difficulty,
            estimatedPaintingTimeMinutes: nil,
            regionCount: regionCount,
            colourCount: colourCount,
            exportVersion: exportVersion
        )
    }

    private static func trimmed(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
