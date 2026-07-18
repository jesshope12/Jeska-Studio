//
//  JeskaPackageExportLocation.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Resolves on-disk destinations for `.jeska` packages.
nonisolated enum JeskaPackageExportLocation {
    /// Project `Exports/` directory beside the Jeska Studio source root.
    static var exportsDirectoryURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // Package
            .deletingLastPathComponent() // Export
            .deletingLastPathComponent() // Engines
            .deletingLastPathComponent() // Jeska Studio (sources)
            .deletingLastPathComponent() // project root
            .appendingPathComponent("Exports", isDirectory: true)
    }

    /// Builds `Exports/<sanitizedIdentifier>.jeska`.
    static func packageURL(forArtworkIdentifier artworkIdentifier: String) -> URL {
        let fileName = sanitizedFileName(from: artworkIdentifier) + ".jeska"
        return exportsDirectoryURL.appendingPathComponent(fileName, isDirectory: true)
    }

    static func sanitizedFileName(from artworkIdentifier: String) -> String {
        let trimmed = artworkIdentifier.trimmingCharacters(in: .whitespacesAndNewlines)
        let base = trimmed.isEmpty ? "Artwork" : trimmed
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        let scalars = base.unicodeScalars.map { allowed.contains($0) ? Character($0) : Character("-") }
        let collapsed = String(scalars)
            .replacingOccurrences(of: "-+", with: "-", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return collapsed.isEmpty ? "Artwork" : collapsed
    }
}
