//
//  NumberPlacementError.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

nonisolated enum NumberPlacementError: LocalizedError {
    case emptyRegionMap
    case invalidParameters
    case dimensionMismatch
    case missingRegionPixels(regionID: UInt32)
    case placementOutsideRegion(regionID: UInt32)

    var errorDescription: String? {
        switch self {
        case .emptyRegionMap:
            "The region map does not contain any regions for number placement."
        case .invalidParameters:
            "The number placement parameters are invalid."
        case .dimensionMismatch:
            "The region label map does not match the expected dimensions."
        case .missingRegionPixels(let regionID):
            "Region \(regionID) has no pixels in the label map."
        case .placementOutsideRegion(let regionID):
            "Computed label position for region \(regionID) lies outside the region."
        }
    }
}
