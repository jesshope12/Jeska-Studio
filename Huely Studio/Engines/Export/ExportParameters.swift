//
//  ExportParameters.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Configuration for Engine 6: Export Pipeline.
nonisolated struct ExportParameters: Sendable, Equatable {
    /// Export schema version written into the package.
    let exportSchemaVersion: String
    /// Engine version written into the package.
    let engineVersion: String
    /// Package format version.
    let exportVersion: String

    static let `default` = ExportParameters(
        exportSchemaVersion: "1.0",
        engineVersion: "6.0.0",
        exportVersion: "1.0"
    )
}
