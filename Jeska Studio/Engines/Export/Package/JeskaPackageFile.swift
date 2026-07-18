//
//  JeskaPackageFile.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Required files inside a `.jeska` package.
///
/// Contract source: `Documentation/EXPORT_FORMAT.md`.
nonisolated enum JeskaPackageFile: String, CaseIterable, Sendable {
    case manifest = "manifest.json"
    case metadata = "metadata.json"
    case palette = "palette.json"
    case geometry = "geometry.bin"
    case preview = "preview.webp"
    case lineArt = "lineart.webp"

    /// Filename written into the package directory.
    var fileName: String { rawValue }
}
