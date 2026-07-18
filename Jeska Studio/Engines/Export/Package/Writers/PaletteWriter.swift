//
//  PaletteWriter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Writes `palette.json` for the `.jeska` package.
nonisolated struct PaletteWriter: Sendable {
    var file: JeskaPackageFile { .palette }

    func encode(_ palette: JeskaPackagePalette) throws -> Data {
        guard !palette.colours.isEmpty else {
            throw JeskaPackageWriteError.missingRequiredContent(file)
        }

        return try PackageJSONEncoder.encode(palette, file: file)
    }
}
