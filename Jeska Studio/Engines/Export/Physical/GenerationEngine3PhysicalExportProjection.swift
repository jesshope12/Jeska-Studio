//
//  GenerationEngine3PhysicalExportProjection.swift
//  Jeska Studio
//
//  Immutable package projection derived from an admitted physical Publication
//  payload. This is serialisation input, not a new physical authority.
//

import Foundation

/// Caller-supplied presentation assets required by the existing `.jeska` contract.
///
/// Preview and lineart are visual derivatives only. They are never palette,
/// region, geometry, annotation, or quality authority.
nonisolated struct GenerationEngine3PhysicalExportPresentation: Sendable, Hashable {
    let previewData: Data
    let lineArtData: Data
    let artworkTitle: String
    let collection: String
    let author: String

    init(
        previewData: Data,
        lineArtData: Data,
        artworkTitle: String,
        collection: String = "",
        author: String = "Jeska Studio"
    ) {
        self.previewData = previewData
        self.lineArtData = lineArtData
        self.artworkTitle = artworkTitle
        self.collection = collection
        self.author = author
    }
}

/// Deterministic in-memory projection of physical Publication into package fields.
nonisolated struct GenerationEngine3PhysicalExportProjection: Sendable {
    let manifest: JeskaPackageManifest
    let metadata: JeskaArtworkMetadata
    let palette: JeskaPackagePalette
    let geometryData: Data
    let previewData: Data
    let lineArtData: Data
    let lineage: JeskaArtworkPhysicalLineage

    var contents: JeskaPackageContents {
        JeskaPackageContents(
            manifest: manifest,
            metadata: metadata,
            palette: palette,
            geometryData: geometryData,
            previewData: previewData,
            lineArtData: lineArtData
        )
    }
}

/// Builds the physical export projection from admitted physical Publication.
nonisolated enum GenerationEngine3PhysicalExportProjector {
    static func project(
        payload: GenerationEngine3PhysicalPublicationPayload,
        publication: GenerationEngine3Publication,
        presentation: GenerationEngine3PhysicalExportPresentation
    ) throws -> GenerationEngine3PhysicalExportProjection {
        let palette = try projectPalette(payload.physicalPalette)
        let geometryData = try PhysicalGeometryBinaryCodec.encode(payload: payload)
        let lineage = lineage(from: payload, publication: publication)
        let title = resolvedTitle(
            presentationTitle: presentation.artworkTitle,
            artworkIdentity: publication.context.artworkIdentity
        )
        let metadata = JeskaArtworkMetadata(
            title: title,
            collection: presentation.collection,
            author: presentation.author,
            difficulty: "",
            estimatedPaintingTimeMinutes: nil,
            regionCount: payload.physicalRegions.regionCount,
            colourCount: payload.physicalPalette.colourCount,
            exportVersion: JeskaArtworkPhysicalLineage.exportSchemaIdentity,
            physicalLineage: lineage
        )
        let manifest = JeskaPackageManifest.makeRequired(
            formatVersion: JeskaPackageContentsBuilder.formatVersion,
            packageIdentifier: publication.context.artworkIdentity.provenanceString
        )
        return GenerationEngine3PhysicalExportProjection(
            manifest: manifest,
            metadata: metadata,
            palette: palette,
            geometryData: geometryData,
            previewData: presentation.previewData,
            lineArtData: presentation.lineArtData,
            lineage: lineage
        )
    }

    private static func projectPalette(
        _ palette: GenerationEngine3PhysicalPalette
    ) throws -> JeskaPackagePalette {
        let colours = palette.colours
            .sorted { $0.paintNumber < $1.paintNumber }
            .map { colour in
                JeskaPackagePaletteColour(
                    id: "paint-\(colour.paintNumber)",
                    displayNumber: colour.paintNumber,
                    red: GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.red),
                    green: GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.green),
                    blue: GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.blue),
                    redBits: colour.identity.redBits,
                    greenBits: colour.identity.greenBits,
                    blueBits: colour.identity.blueBits
                )
            }

        guard !colours.isEmpty else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidSerialisationContract,
                detail: "Physical palette.json requires at least one E3.65 colour."
            )
        }

        return JeskaPackagePalette(colours: colours)
    }

    private static func lineage(
        from payload: GenerationEngine3PhysicalPublicationPayload,
        publication: GenerationEngine3Publication
    ) -> JeskaArtworkPhysicalLineage {
        JeskaArtworkPhysicalLineage(
            generationEngine: JeskaArtworkPhysicalLineage.generationEngineIdentity,
            exportSchema: JeskaArtworkPhysicalLineage.exportSchemaIdentity,
            artworkIdentity: publication.context.artworkIdentity,
            sourceIdentity: payload.sourceIdentity,
            runIdentity: payload.runIdentity,
            configurationIdentity: payload.configurationIdentity,
            publicationPassIdentity: payload.publicationPassIdentity,
            rasterPolicy: payload.rasterPolicy.identifier,
            palettePolicy: payload.palettePolicy.identifier,
            regionPolicy: payload.regionPolicy.identifier,
            geometryPolicy: payload.geometryPolicy.identifier,
            annotationPolicy: payload.annotationPolicy.identifier,
            qualityPolicy: payload.qualityPolicy.identifier,
            palettePassIdentity: payload.physicalPalette.passIdentity,
            regionPassIdentity: payload.physicalRegions.passIdentity,
            geometryPassIdentity: payload.physicalGeometries.passIdentity,
            annotationPassIdentity: payload.physicalAnnotations.passIdentity,
            qualityPassIdentity: payload.physicalQuality.passIdentity
        )
    }

    private static func resolvedTitle(
        presentationTitle: String,
        artworkIdentity: GenerationEngine3ArtworkIdentity
    ) -> String {
        let trimmed = presentationTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            return trimmed
        }
        let identifier = artworkIdentity.provenanceString
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return identifier.isEmpty ? "Untitled Artwork" : identifier
    }
}
