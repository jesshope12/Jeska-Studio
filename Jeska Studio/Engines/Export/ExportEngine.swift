//
//  ExportEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CryptoKit
import Foundation

/// Engine 6 — packages a complete paint-by-number project for Jeska.
nonisolated protocol Exporting: GeneratorEngine
where Input == ExportInput, Output == ExportResult {}

/// Stage 10 — Export Pipeline.
///
/// Consumes Stage 9 (`PaletteAssignmentResult`), validates completeness, builds a
/// strongly typed export package, and encodes deterministic JSON. Upstream engine
/// results are never mutated.
nonisolated struct ExportEngine: Exporting {
    func process(_ input: ExportInput) throws -> ExportResult {
        #if DEBUG
        HangTrace.begin(
            .export,
            detail: "regions=\(input.paletteAssignment.regions.count)"
        )
        #endif
        try ExportValidator.validate(input)

        let assignment = input.paletteAssignment
        let sourceLabels = assignment.labelMap.labels
        let sourceAssignments = assignment.assignments
        let sourcePlacements = assignment.placements

        let package = try buildPackage(from: input)

        let jsonData = try ExportJSONEncoder.encode(package)
        let jsonString = try ExportJSONEncoder.encodeToString(package)

        assert(
            assignment.labelMap.labels == sourceLabels,
            "ExportEngine must not mutate the source label map."
        )
        assert(
            assignment.assignments == sourceAssignments,
            "ExportEngine must not mutate paint assignments."
        )
        assert(
            assignment.placements == sourcePlacements,
            "ExportEngine must not mutate label placements."
        )

        let result = ExportResult(
            package: package,
            jsonData: jsonData,
            jsonString: jsonString,
            paletteAssignment: assignment,
            jeskaPackageWriteResult: nil
        )
        #if DEBUG
        HangTrace.end(.export, detail: "jsonBytes=\(jsonData.count)")
        #endif
        return result
    }

    // MARK: - Package construction

    private func buildPackage(from input: ExportInput) throws -> JeskaExportPackage {
        let assignment = input.paletteAssignment
        let parameters = input.parameters

        let assignmentsByID = Dictionary(
            uniqueKeysWithValues: assignment.assignments.map { ($0.regionID, $0) }
        )
        let placementsByID = Dictionary(
            uniqueKeysWithValues: assignment.placements.map { ($0.regionID, $0) }
        )

        // Stable region ordering by ascending region ID.
        let sortedRegions = assignment.regions.sorted { $0.id < $1.id }
        var exportedRegions: [ExportedRegion] = []
        exportedRegions.reserveCapacity(sortedRegions.count)

        for region in sortedRegions {
            guard let paint = assignmentsByID[region.id] else {
                throw ExportError.missingPaintAssignment(regionID: region.id)
            }
            guard let placement = placementsByID[region.id] else {
                throw ExportError.missingLabelPlacement(regionID: region.id)
            }

            exportedRegions.append(
                ExportedRegion(
                    regionID: region.id,
                    paintNumber: paint.paintNumber,
                    red: paint.red,
                    green: paint.green,
                    blue: paint.blue,
                    labelX: placement.position.x,
                    labelY: placement.position.y,
                    pixelCount: region.pixelCount
                )
            )
        }

        // Stable palette ordering by ascending paint number.
        let exportedPalette = assignment.finalPalette
            .sorted { $0.paintNumber < $1.paintNumber }
            .map {
                ExportedPaletteColour(
                    paintNumber: $0.paintNumber,
                    red: $0.red,
                    green: $0.green,
                    blue: $0.blue
                )
            }

        let pixelCounts = sortedRegions.map(\.pixelCount)
        let totalPixels = pixelCounts.reduce(0, +)
        let smallest = pixelCounts.min() ?? 0
        let largest = pixelCounts.max() ?? 0

        let statistics = ExportGenerationStatistics(
            regionCount: sortedRegions.count,
            paletteSize: exportedPalette.count,
            totalPixels: totalPixels,
            smallestRegionPixels: smallest,
            largestRegionPixels: largest
        )

        let generationSettings = ExportGenerationSettings(
            difficulty: input.difficulty.rawValue,
            requestedColourCount: input.requestedColourCount,
            finalColourCount: assignment.colourCount
        )

        let metadata = ExportMetadata(
            exportSchemaVersion: parameters.exportSchemaVersion,
            engineVersion: parameters.engineVersion,
            paletteSize: exportedPalette.count,
            regionCount: sortedRegions.count,
            difficulty: input.difficulty.rawValue,
            generationStatistics: statistics
        )

        let integrity = try makeIntegrity(
            artworkIdentifier: input.artworkIdentifier,
            width: assignment.labelMap.width,
            height: assignment.labelMap.height,
            regions: exportedRegions,
            palette: exportedPalette,
            generationSettings: generationSettings,
            engineVersion: parameters.engineVersion,
            timestamp: input.timestamp,
            metadata: metadata,
            exportVersion: parameters.exportVersion
        )

        return JeskaExportPackage(
            exportVersion: parameters.exportVersion,
            artworkIdentifier: input.artworkIdentifier,
            width: assignment.labelMap.width,
            height: assignment.labelMap.height,
            regions: exportedRegions,
            palette: exportedPalette,
            generationSettings: generationSettings,
            engineVersion: parameters.engineVersion,
            timestamp: input.timestamp,
            metadata: metadata,
            integrity: integrity
        )
    }

    // MARK: - Integrity

    /// Hashes a canonical payload excluding the integrity field itself.
    private func makeIntegrity(
        artworkIdentifier: String,
        width: Int,
        height: Int,
        regions: [ExportedRegion],
        palette: [ExportedPaletteColour],
        generationSettings: ExportGenerationSettings,
        engineVersion: String,
        timestamp: String,
        metadata: ExportMetadata,
        exportVersion: String
    ) throws -> ExportIntegrity {
        struct CanonicalPayload: Encodable {
            let artworkIdentifier: String
            let engineVersion: String
            let exportVersion: String
            let generationSettings: ExportGenerationSettings
            let height: Int
            let metadata: ExportMetadata
            let palette: [ExportedPaletteColour]
            let regions: [ExportedRegion]
            let timestamp: String
            let width: Int
        }

        let payload = CanonicalPayload(
            artworkIdentifier: artworkIdentifier,
            engineVersion: engineVersion,
            exportVersion: exportVersion,
            generationSettings: generationSettings,
            height: height,
            metadata: metadata,
            palette: palette,
            regions: regions,
            timestamp: timestamp,
            width: width
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data: Data
        do {
            data = try encoder.encode(payload)
        } catch {
            throw ExportError.encodingFailed
        }

        let digest = SHA256.hash(data: data)
        let hex = digest.map { String(format: "%02x", $0) }.joined()

        return ExportIntegrity(
            contentHash: hex,
            algorithm: "SHA-256"
        )
    }
}
