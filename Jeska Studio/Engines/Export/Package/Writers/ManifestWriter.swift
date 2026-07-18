//
//  ManifestWriter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Writes `manifest.json`, the `.jeska` package entry point.
nonisolated struct ManifestWriter: Sendable {
    var file: JeskaPackageFile { .manifest }

    func encode(_ manifest: JeskaPackageManifest) throws -> Data {
        guard !manifest.formatVersion.isEmpty,
              !manifest.packageIdentifier.isEmpty,
              !manifest.files.isEmpty
        else {
            throw JeskaPackageWriteError.missingRequiredContent(file)
        }

        return try PackageJSONEncoder.encode(manifest, file: file)
    }
}
