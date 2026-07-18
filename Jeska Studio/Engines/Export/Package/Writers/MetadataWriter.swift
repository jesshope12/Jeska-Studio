//
//  MetadataWriter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Writes `metadata.json` artwork information for the `.jeska` package.
nonisolated struct MetadataWriter: Sendable {
    var file: JeskaPackageFile { .metadata }

    func encode(_ metadata: JeskaArtworkMetadata) throws -> Data {
        guard !metadata.title.isEmpty,
              !metadata.exportVersion.isEmpty,
              metadata.regionCount > 0,
              metadata.colourCount > 0
        else {
            throw JeskaPackageWriteError.missingRequiredContent(file)
        }

        return try PackageJSONEncoder.encode(metadata, file: file)
    }
}
