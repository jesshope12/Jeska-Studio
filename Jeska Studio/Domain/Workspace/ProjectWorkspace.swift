//
//  ProjectWorkspace.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// Container for the current editing session.
///
/// Holds the active Project identity alongside session pixel data and
/// generation settings. Pipeline outputs, undo, and persistence remain
/// outside this type for now.
struct ProjectWorkspace {
    var project: Project?
    var importedImage: ImportedImage?
    var generationSettings: GenerationSettings

    init(
        project: Project? = nil,
        importedImage: ImportedImage? = nil,
        generationSettings: GenerationSettings = GenerationSettings()
    ) {
        self.project = project
        self.importedImage = importedImage
        self.generationSettings = generationSettings
    }
}
