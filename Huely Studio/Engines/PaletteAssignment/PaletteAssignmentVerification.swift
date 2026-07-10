//
//  PaletteAssignmentVerification.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Stage 9 verification for Engine 5: Palette Assignment.
nonisolated enum PaletteAssignmentVerification {
    static func run() throws {
        try verifyEveryRegionAssigned()
        try verifyStableNumbering()
        try verifyDeterministicAssignment()
        try verifyConsecutivePaintNumbers()
        try verifyNoDuplicateRGBInFinalPalette()
        try verifySharedColourSamePaintNumber()
        try verifyDuplicateColourHandling()
        try verifyUnusedIndicesOmitted()
        try verifyPaletteSizeLimit()
        try verifyMetadataRecorded()
        try verifyDoesNotMutateUpstream()
        try verifyInputFromNumberPlacementResult()
        print("PaletteAssignmentVerification: all Stage 9 checks passed.")
    }

    // MARK: - Coverage

    private static func verifyEveryRegionAssigned() throws {
        let fixture = try makeTwoColourFixture()
        let result = try PaletteAssignmentEngine().process(
            PaletteAssignmentInput(
                placements: fixture.placements,
                regions: fixture.regions,
                regionCount: fixture.regions.count,
                labelMap: fixture.labelMap,
                palette: fixture.palette
            )
        )

        let assignmentIDs = result.assignments.map(\.regionID)
        let regionIDs = fixture.regions.map(\.id).sorted()

        guard result.assignments.count == fixture.regions.count,
              assignmentIDs == regionIDs
        else {
            throw VerificationError.incompleteCoverage(
                expected: regionIDs,
                actual: assignmentIDs
            )
        }

        // Exactly one paint number per region.
        let uniqueRegionIDs = Set(assignmentIDs)
        guard uniqueRegionIDs.count == assignmentIDs.count else {
            throw VerificationError.duplicateRegionAssignment
        }
    }

    // MARK: - Stability / determinism

    private static func verifyStableNumbering() throws {
        let fixture = try makeTwoColourFixture()
        let input = PaletteAssignmentInput(
            placements: fixture.placements,
            regions: fixture.regions,
            regionCount: fixture.regions.count,
            labelMap: fixture.labelMap,
            palette: fixture.palette
        )
        let engine = PaletteAssignmentEngine()

        let first = try engine.process(input)
        let second = try engine.process(input)

        guard first.finalPalette == second.finalPalette,
              first.assignments == second.assignments,
              first.colourCount == second.colourCount
        else {
            throw VerificationError.unstableNumbering
        }
    }

    private static func verifyDeterministicAssignment() throws {
        let fixture = try makeDuplicateRGBFixture()
        let input = PaletteAssignmentInput(
            placements: fixture.placements,
            regions: fixture.regions,
            regionCount: fixture.regions.count,
            labelMap: fixture.labelMap,
            palette: fixture.palette
        )
        let engine = PaletteAssignmentEngine()

        let first = try engine.process(input)
        let second = try engine.process(input)

        guard first.assignments.map(\.paintNumber) == second.assignments.map(\.paintNumber),
              first.finalPalette.map(\.paintNumber) == second.finalPalette.map(\.paintNumber),
              first.report == second.report
        else {
            throw VerificationError.nonDeterministicAssignment
        }
    }

    private static func verifyConsecutivePaintNumbers() throws {
        let fixture = try makeSparsePaletteFixture()
        let result = try PaletteAssignmentEngine().process(
            PaletteAssignmentInput(
                placements: fixture.placements,
                regions: fixture.regions,
                regionCount: fixture.regions.count,
                labelMap: fixture.labelMap,
                palette: fixture.palette
            )
        )

        let numbers = result.finalPalette.map(\.paintNumber)
        let expected = Array(1...result.colourCount)
        guard numbers == expected else {
            throw VerificationError.nonConsecutivePaintNumbers(
                expected: expected,
                actual: numbers
            )
        }
    }

    // MARK: - Deduplication / duplicates

    private static func verifyNoDuplicateRGBInFinalPalette() throws {
        let fixture = try makeDuplicateRGBFixture()
        let result = try PaletteAssignmentEngine().process(
            PaletteAssignmentInput(
                placements: fixture.placements,
                regions: fixture.regions,
                regionCount: fixture.regions.count,
                labelMap: fixture.labelMap,
                palette: fixture.palette
            )
        )

        var seen = Set<String>()
        for colour in result.finalPalette {
            let key = "\(colour.red),\(colour.green),\(colour.blue)"
            if !seen.insert(key).inserted {
                throw VerificationError.duplicateRGBInFinalPalette(key: key)
            }
        }
    }

    private static func verifySharedColourSamePaintNumber() throws {
        // Two regions share paletteIndex 1.
        let fixture = try makeTwoColourFixture()
        let result = try PaletteAssignmentEngine().process(
            PaletteAssignmentInput(
                placements: fixture.placements,
                regions: fixture.regions,
                regionCount: fixture.regions.count,
                labelMap: fixture.labelMap,
                palette: fixture.palette
            )
        )

        let byIndex = Dictionary(grouping: result.assignments, by: \.paletteIndex)
        for (_, group) in byIndex {
            let paintNumbers = Set(group.map(\.paintNumber))
            guard paintNumbers.count == 1 else {
                throw VerificationError.sharedColourDifferentPaintNumbers
            }
        }
    }

    private static func verifyDuplicateColourHandling() throws {
        // Palette indices 1 and 3 share identical RGB; index 2 is distinct.
        let fixture = try makeDuplicateRGBFixture()
        let result = try PaletteAssignmentEngine().process(
            PaletteAssignmentInput(
                placements: fixture.placements,
                regions: fixture.regions,
                regionCount: fixture.regions.count,
                labelMap: fixture.labelMap,
                palette: fixture.palette
            )
        )

        guard result.colourCount == 2,
              result.finalPalette.count == 2,
              result.report.duplicateRGBGroups == [[1, 3]]
        else {
            throw VerificationError.duplicateHandlingFailed(
                colourCount: result.colourCount,
                groups: result.report.duplicateRGBGroups
            )
        }

        let assignment1 = result.assignments.first { $0.regionID == 1 }
        let assignment3 = result.assignments.first { $0.regionID == 3 }
        guard let assignment1, let assignment3,
              assignment1.paintNumber == assignment3.paintNumber,
              assignment1.paintNumber == 1
        else {
            throw VerificationError.duplicateHandlingFailed(
                colourCount: result.colourCount,
                groups: result.report.duplicateRGBGroups
            )
        }
    }

    private static func verifyUnusedIndicesOmitted() throws {
        let fixture = try makeSparsePaletteFixture()
        let result = try PaletteAssignmentEngine().process(
            PaletteAssignmentInput(
                placements: fixture.placements,
                regions: fixture.regions,
                regionCount: fixture.regions.count,
                labelMap: fixture.labelMap,
                palette: fixture.palette
            )
        )

        // Source palette has indices 1…4; regions use only 1 and 3.
        guard result.colourCount == 2,
              result.report.usedQuantisationIndices == [1, 3],
              result.report.unusedQuantisationIndices == [2, 4],
              result.finalPalette.map(\.sourcePaletteIndex) == [1, 3]
        else {
            throw VerificationError.unusedIndicesNotOmitted(
                used: result.report.usedQuantisationIndices,
                unused: result.report.unusedQuantisationIndices
            )
        }
    }

    // MARK: - Size limits

    private static func verifyPaletteSizeLimit() throws {
        let fixture = try makeManyColourFixture(colourCount: 5)
        let parameters = PaletteAssignmentParameters(
            maximumPaintColours: 3,
            deduplicateByRGB: true
        )

        do {
            _ = try PaletteAssignmentEngine().process(
                PaletteAssignmentInput(
                    placements: fixture.placements,
                    regions: fixture.regions,
                    regionCount: fixture.regions.count,
                    labelMap: fixture.labelMap,
                    palette: fixture.palette,
                    parameters: parameters
                )
            )
            throw VerificationError.expectedTooManyColours
        } catch PaletteAssignmentError.tooManyColours(let used, let limit) {
            guard used == 5, limit == 3 else {
                throw VerificationError.paletteSizeLimitMismatch(used: used, limit: limit)
            }
        } catch let error as VerificationError {
            throw error
        } catch {
            throw VerificationError.expectedTooManyColours
        }
    }

    // MARK: - Metadata / immutability

    private static func verifyMetadataRecorded() throws {
        let fixture = try makeSparsePaletteFixture()
        let result = try PaletteAssignmentEngine().process(
            PaletteAssignmentInput(
                placements: fixture.placements,
                regions: fixture.regions,
                regionCount: fixture.regions.count,
                labelMap: fixture.labelMap,
                palette: fixture.palette
            )
        )

        guard result.report.deduplicatedColourCount == result.colourCount,
              !result.report.usedQuantisationIndices.isEmpty,
              result.finalPalette.count == result.colourCount
        else {
            throw VerificationError.metadataIncomplete
        }

        for assignment in result.assignments {
            guard assignment.paintNumber >= 1,
                  assignment.paintNumber <= result.colourCount
            else {
                throw VerificationError.metadataIncomplete
            }
        }
    }

    private static func verifyDoesNotMutateUpstream() throws {
        let fixture = try makeTwoColourFixture()
        let originalLabels = fixture.labelMap.labels
        let originalPlacements = fixture.placements
        let originalRegions = fixture.regions.map(\.id)

        _ = try PaletteAssignmentEngine().process(
            PaletteAssignmentInput(
                placements: fixture.placements,
                regions: fixture.regions,
                regionCount: fixture.regions.count,
                labelMap: fixture.labelMap,
                palette: fixture.palette
            )
        )

        guard fixture.labelMap.labels == originalLabels,
              fixture.placements == originalPlacements,
              fixture.regions.map(\.id) == originalRegions
        else {
            throw VerificationError.upstreamMutated
        }
    }

    private static func verifyInputFromNumberPlacementResult() throws {
        let fixture = try makeTwoColourFixture()
        let numberPlacement = NumberPlacementResult(
            placements: fixture.placements,
            regionCount: fixture.regions.count,
            labelMap: fixture.labelMap,
            regions: fixture.regions,
            palette: fixture.palette
        )

        let result = try PaletteAssignmentEngine().process(
            PaletteAssignmentInput(numberPlacementResult: numberPlacement)
        )

        guard result.assignments.count == fixture.regions.count,
              result.placements == fixture.placements,
              result.labelMap.labels == fixture.labelMap.labels
        else {
            throw VerificationError.numberPlacementInputFailed
        }
    }

    // MARK: - Fixtures

    private struct Fixture {
        let labelMap: RegionLabelMap
        let regions: [PaintableRegion]
        let placements: [RegionLabelPlacement]
        let palette: [PaletteColour]
    }

    /// Two colours, three regions (two share colour 1).
    private static func makeTwoColourFixture() throws -> Fixture {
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
        let placements = regions.map(makePlacement(from:))
        return Fixture(
            labelMap: labelMap,
            regions: regions,
            placements: placements,
            palette: palette
        )
    }

    /// Indices 1 and 3 share RGB; 2 is unique. Regions use all three indices.
    private static func makeDuplicateRGBFixture() throws -> Fixture {
        let labels: [UInt32] = [
            1, 1, 2, 2,
            3, 3, 2, 2,
        ]
        let labelMap = RegionLabelMap(labels: labels, width: 4, height: 2)
        let palette = [
            PaletteColour(index: 1, red: 10, green: 20, blue: 30),
            PaletteColour(index: 2, red: 200, green: 100, blue: 50),
            PaletteColour(index: 3, red: 10, green: 20, blue: 30), // duplicate of 1
        ]
        let regions = [
            makeRegion(id: 1, paletteIndex: 1, pixelCount: 2, x: 0.5, y: 0),
            makeRegion(id: 2, paletteIndex: 2, pixelCount: 4, x: 2.5, y: 0.5),
            makeRegion(id: 3, paletteIndex: 3, pixelCount: 2, x: 0.5, y: 1),
        ]
        return Fixture(
            labelMap: labelMap,
            regions: regions,
            placements: regions.map(makePlacement(from:)),
            palette: palette
        )
    }

    /// Full palette 1…4; regions only use 1 and 3.
    private static func makeSparsePaletteFixture() throws -> Fixture {
        let labels: [UInt32] = [
            1, 1, 2, 2,
            1, 1, 2, 2,
        ]
        let labelMap = RegionLabelMap(labels: labels, width: 4, height: 2)
        let palette = [
            PaletteColour(index: 1, red: 255, green: 0, blue: 0),
            PaletteColour(index: 2, red: 0, green: 255, blue: 0),
            PaletteColour(index: 3, red: 0, green: 0, blue: 255),
            PaletteColour(index: 4, red: 255, green: 255, blue: 0),
        ]
        let regions = [
            makeRegion(id: 1, paletteIndex: 1, pixelCount: 4, x: 0.5, y: 0.5),
            makeRegion(id: 2, paletteIndex: 3, pixelCount: 4, x: 2.5, y: 0.5),
        ]
        return Fixture(
            labelMap: labelMap,
            regions: regions,
            placements: regions.map(makePlacement(from:)),
            palette: palette
        )
    }

    /// One region per unique colour for size-limit testing.
    private static func makeManyColourFixture(colourCount: Int) throws -> Fixture {
        var labels = [UInt32](repeating: 0, count: colourCount)
        var regions: [PaintableRegion] = []
        var palette: [PaletteColour] = []

        for index in 1...colourCount {
            labels[index - 1] = UInt32(index)
            let value = UInt8(min(index * 20, 255))
            palette.append(
                PaletteColour(index: index, red: value, green: value, blue: value)
            )
            regions.append(
                makeRegion(
                    id: UInt32(index),
                    paletteIndex: index,
                    pixelCount: 1,
                    x: Double(index - 1),
                    y: 0
                )
            )
        }

        let labelMap = RegionLabelMap(labels: labels, width: colourCount, height: 1)
        return Fixture(
            labelMap: labelMap,
            regions: regions,
            placements: regions.map(makePlacement(from:)),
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

    private static func makePlacement(from region: PaintableRegion) -> RegionLabelPlacement {
        RegionLabelPlacement(
            regionID: region.id,
            paletteIndex: region.paletteIndex,
            position: region.centroid,
            qualityScore: 0.5,
            method: .fallback
        )
    }

    // MARK: - Errors

    nonisolated enum VerificationError: Error, CustomStringConvertible {
        case incompleteCoverage(expected: [UInt32], actual: [UInt32])
        case duplicateRegionAssignment
        case unstableNumbering
        case nonDeterministicAssignment
        case nonConsecutivePaintNumbers(expected: [Int], actual: [Int])
        case duplicateRGBInFinalPalette(key: String)
        case sharedColourDifferentPaintNumbers
        case duplicateHandlingFailed(colourCount: Int, groups: [[Int]])
        case unusedIndicesNotOmitted(used: [Int], unused: [Int])
        case expectedTooManyColours
        case paletteSizeLimitMismatch(used: Int, limit: Int)
        case metadataIncomplete
        case upstreamMutated
        case numberPlacementInputFailed

        var description: String {
            switch self {
            case .incompleteCoverage(let expected, let actual):
                "Expected assignments for \(expected), found \(actual)."
            case .duplicateRegionAssignment:
                "A region received more than one paint assignment."
            case .unstableNumbering:
                "Paint numbering was not stable across identical runs."
            case .nonDeterministicAssignment:
                "PaletteAssignmentEngine produced different results for identical input."
            case .nonConsecutivePaintNumbers(let expected, let actual):
                "Expected consecutive paint numbers \(expected), found \(actual)."
            case .duplicateRGBInFinalPalette(let key):
                "Final palette contains duplicate RGB \(key)."
            case .sharedColourDifferentPaintNumbers:
                "Regions sharing a palette index received different paint numbers."
            case .duplicateHandlingFailed(let colourCount, let groups):
                "Duplicate RGB handling failed; colourCount=\(colourCount), groups=\(groups)."
            case .unusedIndicesNotOmitted(let used, let unused):
                "Unused palette indices were not omitted; used=\(used), unused=\(unused)."
            case .expectedTooManyColours:
                "Expected PaletteAssignmentError.tooManyColours when exceeding the limit."
            case .paletteSizeLimitMismatch(let used, let limit):
                "tooManyColours reported used=\(used), limit=\(limit)."
            case .metadataIncomplete:
                "Palette assignment metadata was incomplete."
            case .upstreamMutated:
                "PaletteAssignmentEngine mutated upstream label map, placements, or regions."
            case .numberPlacementInputFailed:
                "PaletteAssignmentInput(numberPlacementResult:) did not produce valid output."
            }
        }
    }
}

#endif
