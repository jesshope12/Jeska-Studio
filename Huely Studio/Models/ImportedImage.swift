//
//  ImportedImage.swift
//  Huely Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import CoreGraphics
import Foundation

/// A validated image imported into the generator workspace.
nonisolated struct ImportedImage: Identifiable, Equatable, Sendable {
    let id: UUID
    let cgImage: CGImage
    let sourceURL: URL?
    let pixelSize: CGSize
    let importedAt: Date

    init(
        id: UUID = UUID(),
        cgImage: CGImage,
        sourceURL: URL?,
        importedAt: Date = .now
    ) {
        self.id = id
        self.cgImage = cgImage
        self.sourceURL = sourceURL
        self.pixelSize = CGSize(
            width: cgImage.width,
            height: cgImage.height
        )
        self.importedAt = importedAt
    }

    static func == (lhs: ImportedImage, rhs: ImportedImage) -> Bool {
        lhs.id == rhs.id
    }
}
