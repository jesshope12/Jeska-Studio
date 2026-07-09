//
//  StudioWorkflow.swift
//  Huely Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import Foundation

/// The primary creative workflow of Huely Studio.
///
/// Import → Create → Preview → Refine → Save → Export
///
/// Manual editing exists only to refine automatically generated artwork.
/// The generator remains the heart of the application.
nonisolated enum StudioWorkflowStage: Int, CaseIterable, Sendable {
    case importArtwork
    case createPaintByNumber
    case preview
    case refine
    case save
    case export

    var title: String {
        switch self {
        case .importArtwork: "Import Artwork"
        case .createPaintByNumber: "Create Paint by Number"
        case .preview: "Preview"
        case .refine: "Refine"
        case .save: "Save"
        case .export: "Export"
        }
    }
}
