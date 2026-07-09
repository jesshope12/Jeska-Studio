//
//  SmartSegmentationEngine.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

nonisolated enum SmartSegmentationError: LocalizedError {
    case emptyPalette
    case pixelExtractionFailed
    case dimensionMismatch
    case previewCreationFailed

    var errorDescription: String? {
        switch self {
        case .emptyPalette:
            "The palette does not contain any colours to segment."
        case .pixelExtractionFailed:
            "The quantised artwork pixels could not be read."
        case .dimensionMismatch:
            "The segmentation label map does not match the image dimensions."
        case .previewCreationFailed:
            "The region preview could not be created."
        }
    }
}

/// Engine 2 — identifies and describes connected paintable regions.
nonisolated protocol SmartSegmentationEngine: GeneratorEngine
where Input == SmartSegmentationInput, Output == SmartSegmentationResult {}
