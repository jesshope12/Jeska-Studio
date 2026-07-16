//
//  PaletteAssignmentError.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

nonisolated enum PaletteAssignmentError: LocalizedError {
    case emptyRegionMap
    case invalidParameters
    case dimensionMismatch
    case paletteLookupFailed(paletteIndex: Int)
    case tooManyColours(used: Int, limit: Int)

    var errorDescription: String? {
        switch self {
        case .emptyRegionMap:
            "The region map does not contain any regions for palette assignment."
        case .invalidParameters:
            "The palette assignment parameters are invalid."
        case .dimensionMismatch:
            "The region label map does not match the expected dimensions."
        case .paletteLookupFailed(let paletteIndex):
            "No palette colour exists for quantisation index \(paletteIndex)."
        case .tooManyColours(let used, let limit):
            "Final palette requires \(used) colours, exceeding the limit of \(limit)."
        }
    }
}
