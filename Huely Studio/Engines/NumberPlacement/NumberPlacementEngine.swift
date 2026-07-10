//
//  NumberPlacementEngine.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

/// Engine 4 — calculates a readable label position for every paintable region.
nonisolated protocol NumberPlacing: GeneratorEngine
where Input == NumberPlacementInput, Output == NumberPlacementResult {}

/// Stage 8 — Number Placement Engine.
///
/// For each region:
/// 1. Collect interior candidate pixels (`RegionInteriorAnalyzer`)
/// 2. Score candidates for edge clearance and centre proximity (`LabelPositionScorer`)
/// 3. Prefer maximum clearance, then closest to the visual centre
/// 4. Fall back deterministically for tiny / fully-boundary regions
///
/// Upstream Engine 2/3 output is never mutated. Placement is fully deterministic.
nonisolated struct NumberPlacementEngine: NumberPlacing {
    func process(_ input: NumberPlacementInput) throws -> NumberPlacementResult {
        try validate(input)

        let sourceLabels = input.labelMap.labels
        let sortedRegions = input.regions.sorted { $0.id < $1.id }

        var placements: [RegionLabelPlacement] = []
        placements.reserveCapacity(sortedRegions.count)

        for region in sortedRegions {
            let placement = try placeLabel(
                for: region,
                labelMap: input.labelMap,
                parameters: input.parameters
            )
            placements.append(placement)
        }

        // Engine 2/3 immutability: input label map must be unchanged.
        assert(
            input.labelMap.labels == sourceLabels,
            "NumberPlacementEngine must not mutate the source label map."
        )

        return NumberPlacementResult(
            placements: placements,
            regionCount: placements.count,
            labelMap: input.labelMap,
            regions: input.regions,
            palette: input.palette
        )
    }

    // MARK: - Placement

    private func placeLabel(
        for region: PaintableRegion,
        labelMap: RegionLabelMap,
        parameters: NumberPlacementParameters
    ) throws -> RegionLabelPlacement {
        let candidates = RegionInteriorAnalyzer.candidates(
            labelMap: labelMap,
            regionID: region.id
        )

        guard !candidates.isEmpty else {
            throw NumberPlacementError.missingRegionPixels(regionID: region.id)
        }

        // Prefer the structural centroid from Engine 2/3 as the visual centre.
        // For concave regions the centroid may lie outside; scoring still ranks
        // only valid interior candidates, so the chosen pixel remains inside.
        let centre = region.centroid

        guard let selection = LabelPositionScorer.selectBest(
            candidates: candidates,
            centre: centre,
            parameters: parameters
        ) else {
            throw NumberPlacementError.missingRegionPixels(regionID: region.id)
        }

        let position = CGPoint(
            x: Double(selection.candidate.x),
            y: Double(selection.candidate.y)
        )

        // Hard guarantee: chosen pixel must belong to the region.
        let placedLabel = labelMap.label(
            atX: selection.candidate.x,
            y: selection.candidate.y
        )
        guard placedLabel == region.id else {
            throw NumberPlacementError.placementOutsideRegion(regionID: region.id)
        }

        return RegionLabelPlacement(
            regionID: region.id,
            paletteIndex: region.paletteIndex,
            position: position,
            qualityScore: selection.qualityScore,
            method: selection.method
        )
    }

    // MARK: - Validation

    private func validate(_ input: NumberPlacementInput) throws {
        guard input.regionCount > 0, !input.regions.isEmpty else {
            throw NumberPlacementError.emptyRegionMap
        }

        guard input.labelMap.labels.count == input.labelMap.width * input.labelMap.height else {
            throw NumberPlacementError.dimensionMismatch
        }

        let parameters = input.parameters
        guard parameters.clearanceWeight >= 0,
              parameters.centreWeight >= 0,
              (parameters.clearanceWeight + parameters.centreWeight) > 0,
              parameters.smallRegionPixelThreshold >= 1
        else {
            throw NumberPlacementError.invalidParameters
        }
    }
}
