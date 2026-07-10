//
//  ExportIntegrity.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Integrity information for verifying export package contents.
nonisolated struct ExportIntegrity: Sendable, Equatable, Codable {
    /// SHA-256 hex digest of the canonical export payload (excluding this field).
    let contentHash: String
    let algorithm: String
}
