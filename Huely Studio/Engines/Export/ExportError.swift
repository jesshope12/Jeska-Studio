//
//  ExportError.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

nonisolated enum ExportError: LocalizedError {
    case emptyRegionMap
    case invalidParameters
    case dimensionMismatch
    case missingPaintAssignment(regionID: UInt32)
    case missingLabelPlacement(regionID: UInt32)
    case duplicateRegionID(regionID: UInt32)
    case paletteColourMissing(paintNumber: Int)
    case missingMetadata
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .emptyRegionMap:
            "The export input does not contain any regions."
        case .invalidParameters:
            "The export parameters are invalid."
        case .dimensionMismatch:
            "The region label map does not match the expected dimensions."
        case .missingPaintAssignment(let regionID):
            "Region \(regionID) is missing a paint assignment."
        case .missingLabelPlacement(let regionID):
            "Region \(regionID) is missing a label placement."
        case .duplicateRegionID(let regionID):
            "Duplicate region ID \(regionID) found during export validation."
        case .paletteColourMissing(let paintNumber):
            "Paint number \(paintNumber) is referenced by a region but missing from the palette."
        case .missingMetadata:
            "Required export metadata is missing."
        case .encodingFailed:
            "The export package could not be encoded as JSON."
        }
    }
}
