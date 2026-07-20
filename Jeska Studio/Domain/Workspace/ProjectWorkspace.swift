//
//  ProjectWorkspace.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// Container for the current editing session.
///
/// Holds the active Project identity alongside session pixel data.
/// Generation state, undo, and persistence are intentionally out of scope.
struct ProjectWorkspace {
    var project: Project?
    var importedImage: ImportedImage?

    init(
        project: Project? = nil,
        importedImage: ImportedImage? = nil
    ) {
        self.project = project
        self.importedImage = importedImage
    }
}
