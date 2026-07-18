//
//  PalettePopulator.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Populates `palette.json` from the generated Stage 10 export palette.
nonisolated enum PalettePopulator {
    static func populate(from context: JeskaPackageExportContext) throws -> JeskaPackagePalette {
        let colours = context.package.palette
            .sorted { $0.paintNumber < $1.paintNumber }
            .map { colour in
                JeskaPackagePaletteColour(
                    id: "paint-\(colour.paintNumber)",
                    displayNumber: colour.paintNumber,
                    red: colour.red,
                    green: colour.green,
                    blue: colour.blue
                )
            }

        guard !colours.isEmpty else {
            throw JeskaPackageWriteError.missingRequiredContent(.palette)
        }

        return JeskaPackagePalette(colours: colours)
    }
}
