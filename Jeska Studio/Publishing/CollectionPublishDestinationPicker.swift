//
//  CollectionPublishDestinationPicker.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 24/07/2026.
//

import AppKit
import UniformTypeIdentifiers

/// Presents an `NSSavePanel` for choosing where to write a Collection `.jeska` package.
enum CollectionPublishDestinationPicker {
    /// Result of the save panel interaction.
    enum Choice {
        case cancelled
        case selected(URL)
    }

    /// Shows a save panel pre-filled with `<collectionTitle>.jeska` under the preferred exports folder.
    @MainActor
    static func choosePackageURL(collectionTitle: String) -> Choice {
        do {
            try JeskaExportLocation.ensureDefaultExportsDirectoryExists()
        } catch {
            // Panel can still open; directory creation may succeed after user selection.
        }

        let panel = NSSavePanel()
        panel.title = "Publish Collection"
        panel.message = "Choose where to save the Collection.jeska package."
        panel.prompt = "Publish"
        panel.nameFieldLabel = "Export As:"
        panel.canCreateDirectories = true
        panel.isExtensionHidden = false
        panel.directoryURL = JeskaExportLocation.preferredDirectoryURL
        panel.nameFieldStringValue = defaultPackageFileName(for: collectionTitle)

        if let jeskaType = UTType(filenameExtension: "jeska") {
            panel.allowedContentTypes = [jeskaType]
        } else {
            panel.allowedContentTypes = [.data]
        }

        let response = panel.runModal()
        guard response == .OK, let url = panel.url else {
            return .cancelled
        }

        let packageURL: URL
        if url.pathExtension.lowercased() == "jeska" {
            packageURL = url
        } else {
            packageURL = url.appendingPathExtension("jeska")
        }

        return .selected(packageURL)
    }

    static func defaultPackageFileName(for collectionTitle: String) -> String {
        let trimmed = collectionTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let base = trimmed.isEmpty ? "Collection" : trimmed
        let sanitized = base.map { character -> Character in
            if character.isLetter || character.isNumber || character == "-" || character == "_" || character == " " {
                return character
            }
            return "-"
        }
        let collapsed = String(sanitized)
            .replacingOccurrences(of: " +", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let fileBase = collapsed.isEmpty ? "Collection" : collapsed
        return "\(fileBase).jeska"
    }
}
