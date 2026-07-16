//
//  ColourQuantisationEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

nonisolated enum ColourQuantisationError: LocalizedError {
    case invalidColourCount
    case pixelExtractionFailed
    case imageCreationFailed

    var errorDescription: String? {
        switch self {
        case .invalidColourCount:
            "Colour count must be between 8 and 36."
        case .pixelExtractionFailed:
            "The artwork pixels could not be read."
        case .imageCreationFailed:
            "The quantised preview could not be created."
        }
    }
}

/// Engine 1 — reduces a full-colour illustration to a fixed palette.
nonisolated protocol ColourQuantisationEngine: GeneratorEngine
where Input == ColourQuantisationInput, Output == ColourQuantisationResult {}
