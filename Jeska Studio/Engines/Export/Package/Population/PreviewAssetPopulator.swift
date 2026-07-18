//
//  PreviewAssetPopulator.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Populates `preview.webp` bytes from the existing paint-by-number preview image.
nonisolated enum PreviewAssetPopulator {
    static func populate(from context: JeskaPackageExportContext) throws -> Data {
        try WebPImageEncoder.encode(context.previewImage, file: .preview)
    }
}
