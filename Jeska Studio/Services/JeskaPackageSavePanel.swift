//
//  JeskaPackageSavePanel.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 19/07/2026.
//

import AppKit
import Foundation
import UniformTypeIdentifiers

/// Presents a standard macOS save dialog for user-initiated `.jeska` exports.
@MainActor
enum JeskaPackageSavePanel {
    /// Shows an `NSSavePanel` defaulting to `<artworkIdentifier>.jeska`.
    ///
    /// - Returns: The user-selected package URL, or `nil` if the dialog was cancelled.
    static func present(defaultArtworkIdentifier: String) -> URL? {
        let panel = NSSavePanel()
        panel.title = "Export Jeska Package"
        panel.message = "Choose where to save the .jeska package."
        panel.canCreateDirectories = true
        panel.isExtensionHidden = false
        panel.allowsOtherFileTypes = false
        panel.nameFieldStringValue = defaultFileName(for: defaultArtworkIdentifier)

        if let jeskaType = UTType(filenameExtension: "jeska") {
            panel.allowedContentTypes = [jeskaType]
        }

        guard panel.runModal() == .OK, var url = panel.url else {
            return nil
        }

        if url.pathExtension.lowercased() != "jeska" {
            url = url.appendingPathExtension("jeska")
        }

        return url
    }

    // MARK: - Private

    private static func defaultFileName(for artworkIdentifier: String) -> String {
        sanitizedFileName(from: artworkIdentifier) + ".jeska"
    }

    private static func sanitizedFileName(from artworkIdentifier: String) -> String {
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
