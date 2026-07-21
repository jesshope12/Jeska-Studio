//
//  CollectionJeskaPackageWriter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Writes a published Collection `.jeska` package (v0.1.0 layout).
///
/// ```
/// <CollectionName>.jeska/
///   manifest.json
///   collection.json
///   artwork/<artwork-id>/package.json
/// ```
///
/// Nested artwork payloads reuse `ArtworkPackageWriter` (Studio `.artwork`
/// representation). Does not call Export or invent new asset formats.
struct CollectionJeskaPackageWriter {
    private let artworkPackageWriter: ArtworkPackageWriter
    private let fileManager: FileManager

    init(
        artworkPackageWriter: ArtworkPackageWriter = FileArtworkPackageWriter(),
        fileManager: FileManager = .default
    ) {
        self.artworkPackageWriter = artworkPackageWriter
        self.fileManager = fileManager
    }

    /// Writes the `.jeska` package for `plan` into `destinationDirectoryURL`.
    /// - Returns: URL of the created `<Name>.jeska` directory.
    func write(
        plan: CollectionPublishPlan,
        toDestinationDirectory destinationDirectoryURL: URL
    ) throws -> URL {
        let packageURL = destinationDirectoryURL.appendingPathComponent(
            Self.packageDirectoryName(for: plan.collection),
            isDirectory: true
        )

        do {
            try preparePackageDirectory(at: packageURL)
            try writeManifest(plan: plan, packageURL: packageURL)
            try writeCollectionDocument(plan: plan, packageURL: packageURL)
            try writeArtworkPackages(plan: plan, packageURL: packageURL)
        } catch let error as CollectionPublisherError {
            throw error
        } catch {
            throw CollectionPublisherError.failedToWritePackage
        }

        return packageURL
    }

    // MARK: - Package name

    static func packageDirectoryName(for collection: Collection) -> String {
        let trimmed = collection.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let base = trimmed.isEmpty ? collection.id.uuidString : trimmed
        let sanitized = base.map { character -> Character in
            if character.isLetter || character.isNumber || character == "-" || character == "_" || character == " " {
                return character
            }
            return "-"
        }
        let collapsed = String(sanitized)
            .replacingOccurrences(of: " +", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let fileBase = collapsed.isEmpty ? collection.id.uuidString : collapsed
        return "\(fileBase).jeska"
    }

    // MARK: - Write steps

    private func preparePackageDirectory(at packageURL: URL) throws {
        if fileManager.fileExists(atPath: packageURL.path) {
            try fileManager.removeItem(at: packageURL)
        }
        try fileManager.createDirectory(
            at: packageURL,
            withIntermediateDirectories: true,
            attributes: nil
        )
        try fileManager.createDirectory(
            at: packageURL.appendingPathComponent("artwork", isDirectory: true),
            withIntermediateDirectories: true,
            attributes: nil
        )
    }

    private func writeManifest(plan: CollectionPublishPlan, packageURL: URL) throws {
        let manifest = PublishedJeskaManifest.make(
            collectionID: plan.collection.id,
            artworkIDs: plan.artworkIDs
        )
        try writeJSON(manifest, to: packageURL.appendingPathComponent("manifest.json"))
    }

    private func writeCollectionDocument(plan: CollectionPublishPlan, packageURL: URL) throws {
        let document = PublishedCollectionDocument(collection: plan.collection)
        try writeJSON(document, to: packageURL.appendingPathComponent("collection.json"))
    }

    private func writeArtworkPackages(plan: CollectionPublishPlan, packageURL: URL) throws {
        let artworkRoot = packageURL.appendingPathComponent("artwork", isDirectory: true)
        for artwork in plan.artworks {
            let artworkFolder = artworkRoot.appendingPathComponent(
                artwork.id.uuidString,
                isDirectory: true
            )
            try embedArtworkPackage(artwork, into: artworkFolder)
        }
    }

    /// Uses `ArtworkPackageWriter` to serialize an ArtworkPackage, then places
    /// `package.json` at `artwork/<id>/package.json` inside the `.jeska`.
    private func embedArtworkPackage(_ artwork: Artwork, into artworkFolder: URL) throws {
        let tempRoot = fileManager.temporaryDirectory
            .appendingPathComponent("jeska-publish-\(UUID().uuidString)", isDirectory: true)
        defer { try? fileManager.removeItem(at: tempRoot) }

        try fileManager.createDirectory(at: tempRoot, withIntermediateDirectories: true)
        let temporaryArtworkPackageURL = tempRoot
            .appendingPathComponent(artwork.id.uuidString, isDirectory: false)
            .appendingPathExtension("artwork")

        do {
            try artworkPackageWriter.write(
                ArtworkPackage(artwork: artwork),
                to: temporaryArtworkPackageURL
            )
        } catch {
            throw CollectionPublisherError.failedToWritePackage
        }

        let sourceJSON = temporaryArtworkPackageURL.appendingPathComponent(
            ArtworkPackage.packageJSONFileName,
            isDirectory: false
        )
        guard fileManager.fileExists(atPath: sourceJSON.path) else {
            throw CollectionPublisherError.failedToWritePackage
        }

        do {
            try fileManager.createDirectory(
                at: artworkFolder,
                withIntermediateDirectories: true,
                attributes: nil
            )
            let destinationJSON = artworkFolder.appendingPathComponent(
                ArtworkPackage.packageJSONFileName,
                isDirectory: false
            )
            if fileManager.fileExists(atPath: destinationJSON.path) {
                try fileManager.removeItem(at: destinationJSON)
            }
            try fileManager.copyItem(at: sourceJSON, to: destinationJSON)
        } catch {
            throw CollectionPublisherError.failedToWritePackage
        }
    }

    private func writeJSON<T: Encodable>(_ value: T, to fileURL: URL) throws {
        let data = try PublishedJeskaJSONCoding.encode(value)
        do {
            try data.write(to: fileURL, options: .atomic)
        } catch {
            throw CollectionPublisherError.failedToWritePackage
        }
    }
}
