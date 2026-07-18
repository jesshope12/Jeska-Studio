//
//  LineArtWriter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Writes `lineart.webp`, a lightweight visual representation of the artwork.
///
/// Visual asset only — not a source of painting truth. Accepts pre-encoded image
/// bytes from `WebPImageEncoder` (PNG fallback in S2.2).
nonisolated struct LineArtWriter: Sendable {
    var file: JeskaPackageFile { .lineArt }

    func encode(_ lineArtData: Data) throws -> Data {
        guard !lineArtData.isEmpty else {
            throw JeskaPackageWriteError.missingRequiredContent(file)
        }
        return lineArtData
    }
}
