//
//  PaletteAssignmentEngine.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Engine 5 — assigns stable paint numbers and final palette colours.
nonisolated protocol PaletteAssigning: GeneratorEngine
where Input == PaletteAssignmentInput, Output == PaletteAssignmentResult {}

/// Stage 9 — Palette Assignment Engine.
///
/// Builds the final export palette from quantised colours used by surviving
/// regions:
/// 1. Collect used quantisation indices
/// 2. Deduplicate identical RGB entries
/// 3. Assign consecutive paint numbers in deterministic order
/// 4. Map every region to exactly one paint number and RGB colour
///
/// Upstream Engine 2–4 output is never mutated.
nonisolated struct PaletteAssignmentEngine: PaletteAssigning {
    func process(_ input: PaletteAssignmentInput) throws -> PaletteAssignmentResult {
        try validate(input)

        let sourceLabels = input.labelMap.labels
        let sortedRegions = input.regions.sorted { $0.id < $1.id }

        let paletteByIndex = Dictionary(
            uniqueKeysWithValues: input.palette.map { ($0.index, $0) }
        )

        // 1. Collect used quantisation indices and resolve RGB.
        var usedIndices = Set<Int>()
        for region in sortedRegions {
            guard paletteByIndex[region.paletteIndex] != nil else {
                throw PaletteAssignmentError.paletteLookupFailed(
                    paletteIndex: region.paletteIndex
                )
            }
            usedIndices.insert(region.paletteIndex)
        }

        let usedSorted = usedIndices.sorted()
        let allPaletteIndices = Set(input.palette.map(\.index))
        let unusedSorted = allPaletteIndices.subtracting(usedIndices).sorted()

        // 2. Deduplicate by RGB when enabled.
        let (representativeByIndex, duplicateGroups) = buildDeduplicationMaps(
            usedIndices: usedSorted,
            paletteByIndex: paletteByIndex,
            deduplicateByRGB: input.parameters.deduplicateByRGB
        )

        // Unique representatives ordered by ascending source palette index.
        var seenRepresentatives = Set<Int>()
        var orderedRepresentatives: [Int] = []
        for index in usedSorted {
            let representative = representativeByIndex[index] ?? index
            if seenRepresentatives.insert(representative).inserted {
                orderedRepresentatives.append(representative)
            }
        }

        // 3. Enforce palette size limit.
        if orderedRepresentatives.count > input.parameters.maximumPaintColours {
            throw PaletteAssignmentError.tooManyColours(
                used: orderedRepresentatives.count,
                limit: input.parameters.maximumPaintColours
            )
        }

        // 4. Assign consecutive paint numbers.
        var paintNumberByRepresentative: [Int: Int] = [:]
        var finalPalette: [FinalPaletteColour] = []
        finalPalette.reserveCapacity(orderedRepresentatives.count)

        for (offset, representative) in orderedRepresentatives.enumerated() {
            let paintNumber = offset + 1
            guard let colour = paletteByIndex[representative] else {
                throw PaletteAssignmentError.paletteLookupFailed(
                    paletteIndex: representative
                )
            }

            paintNumberByRepresentative[representative] = paintNumber
            finalPalette.append(
                FinalPaletteColour(
                    paintNumber: paintNumber,
                    red: colour.red,
                    green: colour.green,
                    blue: colour.blue,
                    sourcePaletteIndex: representative
                )
            )
        }

        // 5. Emit one assignment per region.
        var assignments: [RegionPaintAssignment] = []
        assignments.reserveCapacity(sortedRegions.count)

        for region in sortedRegions {
            let representative = representativeByIndex[region.paletteIndex]
                ?? region.paletteIndex
            guard let paintNumber = paintNumberByRepresentative[representative],
                  let colour = paletteByIndex[representative]
            else {
                throw PaletteAssignmentError.paletteLookupFailed(
                    paletteIndex: region.paletteIndex
                )
            }

            assignments.append(
                RegionPaintAssignment(
                    regionID: region.id,
                    paintNumber: paintNumber,
                    paletteIndex: region.paletteIndex,
                    red: colour.red,
                    green: colour.green,
                    blue: colour.blue
                )
            )
        }

        let report = PaletteAssignmentReport(
            usedQuantisationIndices: usedSorted,
            unusedQuantisationIndices: unusedSorted,
            deduplicatedColourCount: finalPalette.count,
            duplicateRGBGroups: duplicateGroups
        )

        assert(
            input.labelMap.labels == sourceLabels,
            "PaletteAssignmentEngine must not mutate the source label map."
        )

        return PaletteAssignmentResult(
            assignments: assignments,
            finalPalette: finalPalette,
            colourCount: finalPalette.count,
            report: report,
            placements: input.placements,
            labelMap: input.labelMap,
            regions: input.regions,
            palette: input.palette
        )
    }

    // MARK: - Deduplication

    /// Maps each used quantisation index to its representative (lowest index
    /// sharing the same RGB when deduplication is enabled).
    private func buildDeduplicationMaps(
        usedIndices: [Int],
        paletteByIndex: [Int: PaletteColour],
        deduplicateByRGB: Bool
    ) -> (representativeByIndex: [Int: Int], duplicateGroups: [[Int]]) {
        guard deduplicateByRGB else {
            let identity = Dictionary(uniqueKeysWithValues: usedIndices.map { ($0, $0) })
            return (identity, [])
        }

        var indicesByRGB: [RGBKey: [Int]] = [:]
        for index in usedIndices {
            guard let colour = paletteByIndex[index] else { continue }
            let key = RGBKey(red: colour.red, green: colour.green, blue: colour.blue)
            indicesByRGB[key, default: []].append(index)
        }

        var representativeByIndex: [Int: Int] = [:]
        var duplicateGroups: [[Int]] = []

        let orderedKeys = indicesByRGB.keys.sorted()
        for key in orderedKeys {
            guard var group = indicesByRGB[key] else { continue }
            group.sort()
            let representative = group[0]
            for index in group {
                representativeByIndex[index] = representative
            }
            if group.count > 1 {
                duplicateGroups.append(group)
            }
        }

        duplicateGroups.sort { ($0.first ?? 0) < ($1.first ?? 0) }
        return (representativeByIndex, duplicateGroups)
    }

    // MARK: - Validation

    private func validate(_ input: PaletteAssignmentInput) throws {
        guard input.regionCount > 0, !input.regions.isEmpty else {
            throw PaletteAssignmentError.emptyRegionMap
        }

        guard input.labelMap.labels.count == input.labelMap.width * input.labelMap.height else {
            throw PaletteAssignmentError.dimensionMismatch
        }

        guard input.parameters.maximumPaintColours > 0 else {
            throw PaletteAssignmentError.invalidParameters
        }
    }
}

/// Deterministic RGB grouping key for palette deduplication.
private struct RGBKey: Hashable, Comparable, Sendable {
    let red: UInt8
    let green: UInt8
    let blue: UInt8

    static func < (lhs: RGBKey, rhs: RGBKey) -> Bool {
        if lhs.red != rhs.red { return lhs.red < rhs.red }
        if lhs.green != rhs.green { return lhs.green < rhs.green }
        return lhs.blue < rhs.blue
    }
}
