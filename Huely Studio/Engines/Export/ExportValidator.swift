//
//  ExportValidator.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Validates Stage 9 output before packaging for export.
nonisolated enum ExportValidator {
    static func validate(_ input: ExportInput) throws {
        let assignment = input.paletteAssignment

        guard !assignment.regions.isEmpty else {
            throw ExportError.emptyRegionMap
        }

        guard assignment.labelMap.labels.count
            == assignment.labelMap.width * assignment.labelMap.height
        else {
            throw ExportError.dimensionMismatch
        }

        let parameters = input.parameters
        guard !input.artworkIdentifier.isEmpty,
              !input.timestamp.isEmpty,
              !parameters.exportVersion.isEmpty,
              !parameters.exportSchemaVersion.isEmpty,
              !parameters.engineVersion.isEmpty,
              input.requestedColourCount > 0
        else {
            throw ExportError.missingMetadata
        }

        // Every region ID must be unique.
        var seenRegionIDs = Set<UInt32>()
        for region in assignment.regions {
            if !seenRegionIDs.insert(region.id).inserted {
                throw ExportError.duplicateRegionID(regionID: region.id)
            }
        }

        let assignmentsByID = Dictionary(
            uniqueKeysWithValues: assignment.assignments.map { ($0.regionID, $0) }
        )
        let placementsByID = Dictionary(
            uniqueKeysWithValues: assignment.placements.map { ($0.regionID, $0) }
        )
        let paletteByPaintNumber = Dictionary(
            uniqueKeysWithValues: assignment.finalPalette.map { ($0.paintNumber, $0) }
        )

        // Every region has exactly one paint assignment and one label.
        for region in assignment.regions {
            guard assignmentsByID[region.id] != nil else {
                throw ExportError.missingPaintAssignment(regionID: region.id)
            }
            guard placementsByID[region.id] != nil else {
                throw ExportError.missingLabelPlacement(regionID: region.id)
            }
        }

        guard assignment.assignments.count == assignment.regions.count,
              assignment.placements.count == assignment.regions.count
        else {
            let regionIDs = Set(assignment.regions.map(\.id))
            if let orphan = assignment.assignments.first(where: { !regionIDs.contains($0.regionID) }) {
                throw ExportError.duplicateRegionID(regionID: orphan.regionID)
            }
            if let orphan = assignment.placements.first(where: { !regionIDs.contains($0.regionID) }) {
                throw ExportError.duplicateRegionID(regionID: orphan.regionID)
            }
            throw ExportError.missingMetadata
        }

        // Palette contains every referenced paint number with matching RGB.
        for paintAssignment in assignment.assignments {
            guard let colour = paletteByPaintNumber[paintAssignment.paintNumber] else {
                throw ExportError.paletteColourMissing(paintNumber: paintAssignment.paintNumber)
            }
            guard colour.red == paintAssignment.red,
                  colour.green == paintAssignment.green,
                  colour.blue == paintAssignment.blue
            else {
                throw ExportError.paletteColourMissing(paintNumber: paintAssignment.paintNumber)
            }
        }
    }
}
