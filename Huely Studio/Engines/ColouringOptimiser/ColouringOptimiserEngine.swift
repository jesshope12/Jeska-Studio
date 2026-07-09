//
//  ColouringOptimiserEngine.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

nonisolated enum ColouringOptimisationError: LocalizedError {
    case emptyRegionMap
    case invalidParameters
    case dimensionMismatch

    var errorDescription: String? {
        switch self {
        case .emptyRegionMap:
            "The region map does not contain any regions to optimise."
        case .invalidParameters:
            "The colouring optimisation parameters are invalid."
        case .dimensionMismatch:
            "The region label map does not match the image dimensions."
        }
    }
}

/// Engine 3 — improves the colouring experience by simplifying the region map.
///
/// The objective is to maximise colouring quality. Region count is only
/// one contributing factor. Engine 3 does not detect regions; it consumes
/// the structural output of Engine 2 and produces an optimised region map.
nonisolated protocol ColouringOptimising: GeneratorEngine
where Input == ColouringOptimisationInput, Output == ColouringOptimisationResult {}
