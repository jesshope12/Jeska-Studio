//
//  CollectionPersistenceError.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Failures raised by Collection persistence infrastructure.
enum CollectionPersistenceError: Error, Equatable, Sendable {
    /// Serialization / deserialization is not implemented yet (architecture stub).
    case notImplemented
    /// The URL is not a valid `.collection` package location.
    case invalidPackageURL(URL)
    /// No package exists at the expected location.
    case packageNotFound(URL)
}
