//
//  CollectionPersistenceError.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Failures raised by Collection persistence infrastructure.
enum CollectionPersistenceError: Error, Equatable, Sendable {
    /// The URL is not a valid `.collection` package location.
    case invalidPackageURL(URL)
    /// No package exists at the expected location.
    case packageNotFound(URL)
    /// A package already exists where create was requested.
    case packageAlreadyExists(URL)
    /// Package contents are missing or structurally invalid.
    case invalidPackageContents(URL)
    /// Failed to encode package contents.
    case encodingFailed
    /// Failed to decode package contents.
    case decodingFailed
    /// Failed to write package files to disk.
    case writeFailed(URL)
    /// Failed to read package files from disk.
    case readFailed(URL)
    /// Failed to delete a package from disk.
    case deleteFailed(URL)
}
