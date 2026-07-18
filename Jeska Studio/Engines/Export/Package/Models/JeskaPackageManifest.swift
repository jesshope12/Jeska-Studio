//
//  JeskaPackageManifest.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Package entry point content for `manifest.json`.
///
/// Field names are provisional until `EXPORT_FORMAT.md` defines an exact schema.
/// Conceptual responsibilities match the shared format contract: format version,
/// package identifier, and the file list of package contents.
nonisolated struct JeskaPackageManifest: Sendable, Equatable, Codable {
    let formatVersion: String
    let packageIdentifier: String
    let files: [String]

    /// Builds a manifest that lists every required `.jeska` package file.
    static func makeRequired(
        formatVersion: String,
        packageIdentifier: String
    ) -> JeskaPackageManifest {
        JeskaPackageManifest(
            formatVersion: formatVersion,
            packageIdentifier: packageIdentifier,
            files: JeskaPackageFile.allCases.map(\.fileName)
        )
    }
}
