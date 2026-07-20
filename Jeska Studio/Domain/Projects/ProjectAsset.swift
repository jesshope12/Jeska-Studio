//
//  ProjectAsset.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// Domain metadata for the original imported artwork.
///
/// Stores identity and filename only. Image bytes, URLs, and file paths belong
/// to infrastructure services — not this model.
struct ProjectAsset: Codable, Hashable {
    var originalFilename: String?
    var sourceImageIdentifier: UUID?

    init(
        originalFilename: String? = nil,
        sourceImageIdentifier: UUID? = nil
    ) {
        self.originalFilename = originalFilename
        self.sourceImageIdentifier = sourceImageIdentifier
    }
}
