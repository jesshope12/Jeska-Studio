//
//  PreviewWriter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Writes `preview.webp` for Home, Collection, and artwork previews.
///
/// Accepts pre-encoded WebP bytes. Encoding artwork into WebP is deferred to a
/// later sprint; this component owns package placement only.
nonisolated struct PreviewWriter: Sendable {
    var file: JeskaPackageFile { .preview }

    func encode(_ previewData: Data) throws -> Data {
        guard !previewData.isEmpty else {
            throw JeskaPackageWriteError.missingRequiredContent(file)
        }
        return previewData
    }
}
