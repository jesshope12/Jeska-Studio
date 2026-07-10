//
//  ExportVerification.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Stage 10 verification for Engine 6: Export Pipeline.
nonisolated enum ExportVerification {
    static func run() throws {
        try verifySuccessfulExport()
        try verifyDeterministicExport()
        try verifyJSONEncoding()
        try verifyStableOrdering()
        try verifyValidationMissingAssignment()
        try verifyValidationMissingPlacement()
        try verifyValidationDuplicateRegionID()
        try verifyValidationMissingPaletteColour()
        try verifyDoesNotMutateUpstream()
        try verifyIntegrityPresent()
        print("ExportVerification: all Stage 10 checks passed.")
    }

    // MARK: - Success / determinism

    private static func verifySuccessfulExport() throws {
        let fixture = try makeValidFixture()
        let result = try ExportEngine().process(makeInput(from: fixture))

        guard result.package.regions.count == fixture.regions.count,
              result.package.palette.count == fixture.finalPalette.count,
              result.package.width == fixture.labelMap.width,
              result.package.height == fixture.labelMap.height,
              !result.jsonData.isEmpty,
              !result.jsonString.isEmpty,
              result.package.metadata.regionCount == fixture.regions.count,
              result.package.metadata.paletteSize == fixture.finalPalette.count
        else {
            throw VerificationError.exportFailed
        }
    }

    private static func verifyDeterministicExport() throws {
        let fixture = try makeValidFixture()
        let input = makeInput(from: fixture)
        let engine = ExportEngine()

        let first = try engine.process(input)
        let second = try engine.process(input)

        guard first.package == second.package,
              first.jsonData == second.jsonData,
              first.jsonString == second.jsonString,
              first.package.integrity.contentHash == second.package.integrity.contentHash
        else {
            throw VerificationError.nonDeterministicExport
        }
    }

    private static func verifyJSONEncoding() throws {
        let fixture = try makeValidFixture()
        let result = try ExportEngine().process(makeInput(from: fixture))

        guard let object = try JSONSerialization.jsonObject(with: result.jsonData) as? [String: Any],
              object["exportVersion"] as? String == result.package.exportVersion,
              object["artworkIdentifier"] as? String == result.package.artworkIdentifier,
              let regions = object["regions"] as? [[String: Any]],
              regions.count == result.package.regions.count,
              let palette = object["palette"] as? [[String: Any]],
              palette.count == result.package.palette.count
        else {
            throw VerificationError.jsonEncodingInvalid
        }

        // Sorted-keys encoding places artworkIdentifier first alphabetically.
        let trimmed = result.jsonString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("{\n  \"artworkIdentifier\"")
            || trimmed.hasPrefix("{\"artworkIdentifier\"")
        else {
            throw VerificationError.jsonKeysUnstable
        }
    }

    private static func verifyStableOrdering() throws {
        let fixture = try makeValidFixture()
        let result = try ExportEngine().process(makeInput(from: fixture))

        let regionIDs = result.package.regions.map(\.regionID)
        guard regionIDs == regionIDs.sorted() else {
            throw VerificationError.unstableRegionOrdering
        }

        let paintNumbers = result.package.palette.map(\.paintNumber)
        guard paintNumbers == Array(1...paintNumbers.count) else {
            throw VerificationError.unstablePaletteOrdering
        }
    }

    // MARK: - Validation failures

    private static func verifyValidationMissingAssignment() throws {
        var fixture = try makeValidFixture()
        fixture.assignments = fixture.assignments.filter { $0.regionID != 2 }

        do {
            _ = try ExportEngine().process(makeInput(from: fixture))
            throw VerificationError.expectedValidationFailure
        } catch ExportError.missingPaintAssignment(let regionID) {
            guard regionID == 2 else {
                throw VerificationError.unexpectedValidationError
            }
        } catch let error as VerificationError {
            throw error
        } catch {
            throw VerificationError.unexpectedValidationError
        }
    }

    private static func verifyValidationMissingPlacement() throws {
        var fixture = try makeValidFixture()
        fixture.placements = fixture.placements.filter { $0.regionID != 1 }

        do {
            _ = try ExportEngine().process(makeInput(from: fixture))
            throw VerificationError.expectedValidationFailure
        } catch ExportError.missingLabelPlacement(let regionID) {
            guard regionID == 1 else {
                throw VerificationError.unexpectedValidationError
            }
        } catch let error as VerificationError {
            throw error
        } catch {
            throw VerificationError.unexpectedValidationError
        }
    }

    private static func verifyValidationDuplicateRegionID() throws {
        var fixture = try makeValidFixture()
        let duplicate = fixture.regions[0]
        fixture.regions.append(
            PaintableRegion(
                id: duplicate.id,
                paletteIndex: duplicate.paletteIndex,
                pixelCount: duplicate.pixelCount,
                boundingBox: duplicate.boundingBox,
                centroid: duplicate.centroid,
                neighborRegionIDs: []
            )
        )

        do {
            _ = try ExportEngine().process(makeInput(from: fixture))
            throw VerificationError.expectedValidationFailure
        } catch ExportError.duplicateRegionID(let regionID) {
            guard regionID == duplicate.id else {
                throw VerificationError.unexpectedValidationError
            }
        } catch let error as VerificationError {
            throw error
        } catch {
            throw VerificationError.unexpectedValidationError
        }
    }

    private static func verifyValidationMissingPaletteColour() throws {
        var fixture = try makeValidFixture()
        // Drop paint number 2 from the final palette while regions still reference it.
        fixture.finalPalette = fixture.finalPalette.filter { $0.paintNumber != 2 }

        do {
            _ = try ExportEngine().process(makeInput(from: fixture))
            throw VerificationError.expectedValidationFailure
        } catch ExportError.paletteColourMissing(let paintNumber) {
            guard paintNumber == 2 else {
                throw VerificationError.unexpectedValidationError
            }
        } catch let error as VerificationError {
            throw error
        } catch {
            throw VerificationError.unexpectedValidationError
        }
    }

    // MARK: - Immutability / integrity

    private static func verifyDoesNotMutateUpstream() throws {
        let fixture = try makeValidFixture()
        let originalLabels = fixture.labelMap.labels
        let originalAssignments = fixture.assignments
        let originalPlacements = fixture.placements

        let paletteAssignment = makePaletteAssignment(from: fixture)
        _ = try ExportEngine().process(
            ExportInput(
                paletteAssignmentResult: paletteAssignment,
                artworkIdentifier: "test-artwork",
                difficulty: .classic,
                requestedColourCount: 16,
                timestamp: "2026-07-10T12:00:00Z"
            )
        )

        guard paletteAssignment.labelMap.labels == originalLabels,
              paletteAssignment.assignments == originalAssignments,
              paletteAssignment.placements == originalPlacements
        else {
            throw VerificationError.upstreamMutated
        }
    }

    private static func verifyIntegrityPresent() throws {
        let fixture = try makeValidFixture()
        let result = try ExportEngine().process(makeInput(from: fixture))

        guard result.package.integrity.algorithm == "SHA-256",
              result.package.integrity.contentHash.count == 64,
              result.package.integrity.contentHash.allSatisfy({ $0.isHexDigit })
        else {
            throw VerificationError.integrityMissing
        }
    }

    // MARK: - Fixtures

    private struct Fixture {
        var labelMap: RegionLabelMap
        var regions: [PaintableRegion]
        var placements: [RegionLabelPlacement]
        var assignments: [RegionPaintAssignment]
        var finalPalette: [FinalPaletteColour]
        var palette: [PaletteColour]
    }

    private static func makeValidFixture() throws -> Fixture {
        let labels: [UInt32] = [
            1, 1, 2, 2,
            1, 1, 3, 3,
        ]
        let labelMap = RegionLabelMap(labels: labels, width: 4, height: 2)
        let palette = [
            PaletteColour(index: 1, red: 200, green: 80, blue: 90),
            PaletteColour(index: 2, red: 40, green: 120, blue: 200),
        ]
        let regions = [
            makeRegion(id: 1, paletteIndex: 1, pixelCount: 4, x: 0.5, y: 0.5),
            makeRegion(id: 2, paletteIndex: 2, pixelCount: 2, x: 2.5, y: 0),
            makeRegion(id: 3, paletteIndex: 1, pixelCount: 2, x: 2.5, y: 1),
        ]
        let placements = [
            RegionLabelPlacement(regionID: 1, paletteIndex: 1, position: CGPoint(x: 0, y: 0), qualityScore: 0.8, method: .primary),
            RegionLabelPlacement(regionID: 2, paletteIndex: 2, position: CGPoint(x: 2, y: 0), qualityScore: 0.5, method: .fallback),
            RegionLabelPlacement(regionID: 3, paletteIndex: 1, position: CGPoint(x: 2, y: 1), qualityScore: 0.5, method: .fallback),
        ]
        let assignments = [
            RegionPaintAssignment(regionID: 1, paintNumber: 1, paletteIndex: 1, red: 200, green: 80, blue: 90),
            RegionPaintAssignment(regionID: 2, paintNumber: 2, paletteIndex: 2, red: 40, green: 120, blue: 200),
            RegionPaintAssignment(regionID: 3, paintNumber: 1, paletteIndex: 1, red: 200, green: 80, blue: 90),
        ]
        let finalPalette = [
            FinalPaletteColour(paintNumber: 1, red: 200, green: 80, blue: 90, sourcePaletteIndex: 1),
            FinalPaletteColour(paintNumber: 2, red: 40, green: 120, blue: 200, sourcePaletteIndex: 2),
        ]

        return Fixture(
            labelMap: labelMap,
            regions: regions,
            placements: placements,
            assignments: assignments,
            finalPalette: finalPalette,
            palette: palette
        )
    }

    private static func makeRegion(
        id: UInt32,
        paletteIndex: Int,
        pixelCount: Int,
        x: Double,
        y: Double
    ) -> PaintableRegion {
        PaintableRegion(
            id: id,
            paletteIndex: paletteIndex,
            pixelCount: pixelCount,
            boundingBox: CGRect(x: x, y: y, width: 1, height: 1),
            centroid: CGPoint(x: x, y: y),
            neighborRegionIDs: []
        )
    }

    private static func makePaletteAssignment(from fixture: Fixture) -> PaletteAssignmentResult {
        PaletteAssignmentResult(
            assignments: fixture.assignments,
            finalPalette: fixture.finalPalette,
            colourCount: fixture.finalPalette.count,
            report: PaletteAssignmentReport(
                usedQuantisationIndices: fixture.finalPalette.map(\.sourcePaletteIndex),
                unusedQuantisationIndices: [],
                deduplicatedColourCount: fixture.finalPalette.count,
                duplicateRGBGroups: []
            ),
            placements: fixture.placements,
            labelMap: fixture.labelMap,
            regions: fixture.regions,
            palette: fixture.palette
        )
    }

    private static func makeInput(from fixture: Fixture) -> ExportInput {
        ExportInput(
            paletteAssignmentResult: makePaletteAssignment(from: fixture),
            artworkIdentifier: "fixture-artwork",
            difficulty: .classic,
            requestedColourCount: 16,
            timestamp: "2026-07-10T12:00:00Z"
        )
    }

    // MARK: - Errors

    nonisolated enum VerificationError: Error, CustomStringConvertible {
        case exportFailed
        case nonDeterministicExport
        case jsonEncodingInvalid
        case jsonKeysUnstable
        case unstableRegionOrdering
        case unstablePaletteOrdering
        case expectedValidationFailure
        case unexpectedValidationError
        case upstreamMutated
        case integrityMissing

        var description: String {
            switch self {
            case .exportFailed:
                "ExportEngine failed to produce a valid export package."
            case .nonDeterministicExport:
                "ExportEngine produced different packages for identical input."
            case .jsonEncodingInvalid:
                "Export JSON could not be decoded or was missing required fields."
            case .jsonKeysUnstable:
                "Export JSON keys were not stably ordered."
            case .unstableRegionOrdering:
                "Exported regions were not ordered by ascending region ID."
            case .unstablePaletteOrdering:
                "Exported palette was not ordered by consecutive paint numbers."
            case .expectedValidationFailure:
                "Export validation should have failed but succeeded."
            case .unexpectedValidationError:
                "Export validation failed with an unexpected error."
            case .upstreamMutated:
                "ExportEngine mutated upstream Stage 9 data."
            case .integrityMissing:
                "Export package integrity hash was missing or malformed."
            }
        }
    }
}

#endif
