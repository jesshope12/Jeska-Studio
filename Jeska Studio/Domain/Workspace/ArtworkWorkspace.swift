//
//  ArtworkWorkspace.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// Container for the current editing session.
///
/// Holds the active Artwork identity alongside session pixel data and
/// generation settings. Pipeline outputs, undo, and persistence remain
/// outside this type for now.
struct ArtworkWorkspace {
    var artwork: Artwork?
    var importedImage: ImportedImage?
    var generationSettings: GenerationSettings

    init(
        artwork: Artwork? = nil,
        importedImage: ImportedImage? = nil,
        generationSettings: GenerationSettings = GenerationSettings()
    ) {
        self.artwork = artwork
        self.importedImage = importedImage
        self.generationSettings = generationSettings
    }
}
