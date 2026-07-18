//
//  GenerationV2TailAdapter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import CoreGraphics
import Foundation

/// Bridges Generation Engine v2 regions into the shared Number Placement → Export tail.
///
/// Converts `[BuiltRegion]` into a v1-compatible `RegionLabelMap` + `[PaintableRegion]`
/// without changing Number Placement, Palette Assignment, Export, or preview.
/// Generation v1 types are used only as a handoff contract — v1 engines are not run.
///
/// Sprint G4.1: `GenerationV2Result.difficultyProfile` is available on the handoff
/// payload; placement still receives explicit `NumberPlacementParameters` from the
/// caller so behaviour stays unchanged.
nonisolated enum GenerationV2TailAdapter {
    enum AdapterError: Error, LocalizedError {
        case emptyRegions
        case dimensionMismatch
        case outOfRangePixel(regionID: UInt32, index: Int)
        case overlappingOwnership(index: Int, existing: UInt32, incoming: UInt32)
        case incompleteCoverage(unassignedPixels: Int)
        case unknownColourKey(UInt32)
        case emptyRegion(UInt32)

        var errorDescription: String? {
            switch self {
            case .emptyRegions:
                "Generation v2 produced no regions to hand off."
            case .dimensionMismatch:
                "Generation v2 region dimensions do not match the quantised image."
            case .outOfRangePixel(let regionID, let index):
                "Generation v2 region \(regionID) owns out-of-range pixel index \(index)."
            case .overlappingOwnership(let index, let existing, let incoming):
                "Generation v2 overlapping ownership at \(index): \(existing) vs \(incoming)."
            case .incompleteCoverage(let unassigned):
                "Generation v2 coverage incomplete — \(unassigned) unassigned pixels."
            case .unknownColourKey(let key):
                "Generation v2 colour key 0x\(String(key, radix: 16)) missing from palette."
            case .emptyRegion(let id):
                "Generation v2 region \(id) has no pixels."
            }
        }
    }

    /// Builds `NumberPlacementInput` from a completed Generation v2 run.
    static func makeNumberPlacementInput(
        from generation: GenerationV2Result,
        parameters: NumberPlacementParameters = .default
    ) throws -> NumberPlacementInput {
        try makeNumberPlacementInput(
            refinement: generation.refinement,
            parameters: parameters
        )
    }

    /// Builds `NumberPlacementInput` from Region Refinement output.
    static func makeNumberPlacementInput(
        refinement: RegionRefinementResult,
        parameters: NumberPlacementParameters = .default
    ) throws -> NumberPlacementInput {
        let image = refinement.quantisation.quantisedImage
        let width = image.width
        let height = image.height
        let pixelCount = width * height
        let builtRegions = refinement.regions

        #if DEBUG
        HangTrace.begin(
            .generationV2TailAdapter,
            detail: "\(width)×\(height) regions=\(builtRegions.count)"
        )
        print(
            "[GenerationV2] TailAdapter BEGIN | \(width)×\(height) "
                + "regions=\(builtRegions.count)"
        )
        #endif

        guard width > 0, height > 0 else {
            throw AdapterError.dimensionMismatch
        }
        guard !builtRegions.isEmpty else {
            throw AdapterError.emptyRegions
        }

        if refinement.plan.width != 0 || refinement.plan.height != 0 {
            guard refinement.plan.width == width, refinement.plan.height == height else {
                throw AdapterError.dimensionMismatch
            }
        }

        let paletteLookup = try paletteKeyLookup(refinement.quantisation.palette)
        var labels = [UInt32](repeating: 0, count: pixelCount)
        var paintable: [PaintableRegion] = []
        paintable.reserveCapacity(builtRegions.count)

        #if DEBUG
        HangTrace.enter(
            "GenerationV2TailAdapter.writeLabels",
            detail: "regions=\(builtRegions.count)"
        )
        var regionOrdinal = 0
        #endif

        for built in builtRegions.sorted(by: { $0.id < $1.id }) {
            #if DEBUG
            regionOrdinal += 1
            HangTrace.loopTick(
                "GenerationV2TailAdapter.regions",
                index: regionOrdinal,
                total: builtRegions.count,
                interval: max(builtRegions.count / 20, 1)
            )
            #endif
            guard !built.pixelIndices.isEmpty else {
                throw AdapterError.emptyRegion(built.id)
            }

            guard let paletteIndex = paletteLookup[built.quantisedColourKey] else {
                throw AdapterError.unknownColourKey(built.quantisedColourKey)
            }

            var sumX = 0
            var sumY = 0

            for index in built.pixelIndices {
                guard index >= 0, index < pixelCount else {
                    throw AdapterError.outOfRangePixel(regionID: built.id, index: index)
                }
                let existing = labels[index]
                if existing != 0 {
                    throw AdapterError.overlappingOwnership(
                        index: index,
                        existing: existing,
                        incoming: built.id
                    )
                }
                labels[index] = built.id
                sumX += index % width
                sumY += index / width
            }

            let count = built.pixelCount
            let boundingBox = CGRect(
                x: built.minX,
                y: built.minY,
                width: built.maxX - built.minX + 1,
                height: built.maxY - built.minY + 1
            )
            let centroid = CGPoint(
                x: CGFloat(sumX) / CGFloat(count),
                y: CGFloat(sumY) / CGFloat(count)
            )

            paintable.append(
                PaintableRegion(
                    id: built.id,
                    paletteIndex: paletteIndex,
                    pixelCount: count,
                    boundingBox: boundingBox,
                    centroid: centroid,
                    neighborRegionIDs: built.neighbourRegionIDs
                )
            )
        }

        #if DEBUG
        HangTrace.leave(
            "GenerationV2TailAdapter.writeLabels",
            detail: "paintable=\(paintable.count)"
        )
        HangTrace.enter("GenerationV2TailAdapter.validateCoverage")
        #endif

        let unassigned = labels.reduce(0) { partial, label in
            partial + (label == 0 ? 1 : 0)
        }
        guard unassigned == 0 else {
            throw AdapterError.incompleteCoverage(unassignedPixels: unassigned)
        }

        let labelMap = RegionLabelMap(labels: labels, width: width, height: height)
        let input = NumberPlacementInput(
            labelMap: labelMap,
            regions: paintable,
            regionCount: paintable.count,
            palette: refinement.quantisation.palette,
            parameters: parameters
        )
        #if DEBUG
        HangTrace.leave("GenerationV2TailAdapter.validateCoverage", detail: "unassigned=0")
        HangTrace.end(
            .generationV2TailAdapter,
            detail: "regions=\(paintable.count) pixels=\(pixelCount)"
        )
        print(
            "[GenerationV2] TailAdapter END | regions=\(paintable.count) "
                + "pixels=\(pixelCount)"
        )
        #endif
        return input
    }

    private static func paletteKeyLookup(_ palette: [PaletteColour]) throws -> [UInt32: Int] {
        var lookup: [UInt32: Int] = [:]
        lookup.reserveCapacity(palette.count)
        for colour in palette {
            let key =
                (UInt32(colour.red) << 16)
                | (UInt32(colour.green) << 8)
                | UInt32(colour.blue)
            // First index wins if duplicate RGB entries exist (deterministic).
            if lookup[key] == nil {
                lookup[key] = colour.index
            }
        }
        return lookup
    }
}
