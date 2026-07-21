//
//  ArtworkPersistenceError.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Failures raised by Artwork persistence infrastructure.
enum ArtworkPersistenceError: Error, Equatable, Sendable {
    /// Serialization / deserialization is not implemented yet (architecture stub).
    case notImplemented
    /// The URL is not a valid `.artwork` package location.
    case invalidPackageURL(URL)
    /// No package exists at the expected location.
    case packageNotFound(URL)
}
