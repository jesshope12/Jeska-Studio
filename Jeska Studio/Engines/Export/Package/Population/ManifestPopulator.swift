//
//  ManifestPopulator.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Populates `manifest.json` from the current export context.
nonisolated enum ManifestPopulator {
    static func populate(from context: JeskaPackageExportContext) -> JeskaPackageManifest {
        JeskaPackageManifest.makeRequired(
            formatVersion: JeskaPackageContentsBuilder.formatVersion,
            packageIdentifier: context.package.artworkIdentifier
        )
    }
}
