//
//  MetadataPopulator.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Populates `metadata.json` from real Stage 10 export artwork metadata.
nonisolated enum MetadataPopulator {
    static func populate(from context: JeskaPackageExportContext) -> JeskaArtworkMetadata {
        let package = context.package
        let title = resolvedTitle(from: context)

        return JeskaArtworkMetadata(
            title: title,
            collection: context.collection,
            author: context.author,
            difficulty: package.generationSettings.difficulty,
            estimatedPaintingTimeMinutes: estimatedPaintingTimeMinutes(
                regionCount: package.regions.count,
                colourCount: package.palette.count
            ),
            regionCount: package.regions.count,
            colourCount: package.palette.count,
            exportVersion: package.exportVersion
        )
    }

    // MARK: - Private

    private static func resolvedTitle(from context: JeskaPackageExportContext) -> String {
        let trimmed = context.artworkTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            return trimmed
        }
        let identifier = context.package.artworkIdentifier
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return identifier.isEmpty ? "Untitled Artwork" : identifier
    }

    /// Deterministic estimate derived from generated region and colour counts.
    private static func estimatedPaintingTimeMinutes(
        regionCount: Int,
        colourCount: Int
    ) -> Int {
        // Rough colouring pace: ~12 regions/minute, plus palette setup time.
        let regionMinutes = Int(ceil(Double(max(regionCount, 1)) / 12.0))
        let paletteMinutes = max(1, colourCount / 4)
        return max(5, regionMinutes + paletteMinutes)
    }
}
