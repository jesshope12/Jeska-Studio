//
//  LineArtAssetPopulator.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Populates `lineart.webp` bytes from the existing line-art render pipeline.
nonisolated enum LineArtAssetPopulator {
    static func populate(from context: JeskaPackageExportContext) throws -> Data {
        try WebPImageEncoder.encode(context.lineArtImage, file: .lineArt)
    }
}
