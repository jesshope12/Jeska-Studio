//
//  CollectionJeskaPackageWriter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Assembles a published Collection `.jeska` package from existing runtime assets.
///
/// ```
/// <CollectionName>.jeska/
///   manifest.json
///   collection.json
///   artworks/<artwork-id>/
///     metadata.json
///     preview.webp
///     lineart.webp
///     palette.json
///     geometry.bin
/// ```
///
/// Copies already-persisted painting assets. Does not call Generation or Export.
struct CollectionJeskaPackageWriter {
    private let fileManager: FileManager

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    /// Writes the `.jeska` package for `plan` to `packageURL`.
    ///
    /// - Parameter packageURL: Full destination ending in `.jeska` (directory package).
    /// - Returns: The same `packageURL` after a successful write.
    func write(
        plan: CollectionPublishPlan,
        toPackageURL packageURL: URL
    ) throws -> URL {
        guard packageURL.pathExtension.lowercased() == "jeska",
              !packageURL.lastPathComponent.isEmpty,
              packageURL.lastPathComponent != ".jeska"
        else {
            throw CollectionPublisherError.failedToWritePackage
        }

        do {
            try preparePackageDirectory(at: packageURL)
            try writeManifest(plan: plan, packageURL: packageURL)
            try writeCollectionDocument(plan: plan, packageURL: packageURL)
            try writeArtworkRuntimeFolders(plan: plan, packageURL: packageURL)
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
            at: packageURL.appendingPathComponent(
                PublishedJeskaPackageLayout.artworksDirectoryName,
                isDirectory: true
            ),
            withIntermediateDirectories: true,
            attributes: nil
        )
    }

    private func writeManifest(plan: CollectionPublishPlan, packageURL: URL) throws {
        let manifest = PublishedJeskaManifest.make(
            collection: plan.collection,
            artworkIDs: plan.artworkIDs
        )
        try writeJSON(
            manifest,
            to: packageURL.appendingPathComponent(PublishedJeskaPackageLayout.manifestFileName)
        )
    }

    private func writeCollectionDocument(plan: CollectionPublishPlan, packageURL: URL) throws {
        let document = PublishedCollectionDocument(collection: plan.collection)
        try writeJSON(
            document,
            to: packageURL.appendingPathComponent(PublishedJeskaPackageLayout.collectionFileName)
        )
    }

    private func writeArtworkRuntimeFolders(
        plan: CollectionPublishPlan,
        packageURL: URL
    ) throws {
        let artworksRoot = packageURL.appendingPathComponent(
            PublishedJeskaPackageLayout.artworksDirectoryName,
            isDirectory: true
        )

        for payload in plan.payloads {
            let artworkFolder = artworksRoot.appendingPathComponent(
                payload.artwork.id.uuidString,
                isDirectory: true
            )
            try writeArtworkRuntimeFolder(
                payload: payload,
                collection: plan.collection,
                into: artworkFolder
            )
        }
    }

    private func writeArtworkRuntimeFolder(
        payload: CollectionPublishArtworkPayload,
        collection: Collection,
        into artworkFolder: URL
    ) throws {
        try fileManager.createDirectory(
            at: artworkFolder,
            withIntermediateDirectories: true,
            attributes: nil
        )

        let metadata = try PublishedArtworkRuntimeMetadataBuilder.make(
            artwork: payload.artwork,
            collection: collection,
            runtimeAssets: payload.runtimeAssets
        )
        try writeJSON(
            metadata,
            to: artworkFolder.appendingPathComponent(PublishedJeskaPackageLayout.metadataFileName)
        )

        try writeData(
            payload.runtimeAssets.previewData,
            to: artworkFolder.appendingPathComponent(PublishedJeskaPackageLayout.previewFileName)
        )
        try writeData(
            payload.runtimeAssets.lineArtData,
            to: artworkFolder.appendingPathComponent(PublishedJeskaPackageLayout.lineArtFileName)
        )
        try writeData(
            payload.runtimeAssets.paletteData,
            to: artworkFolder.appendingPathComponent(PublishedJeskaPackageLayout.paletteFileName)
        )
        try writeData(
            payload.runtimeAssets.geometryData,
            to: artworkFolder.appendingPathComponent(PublishedJeskaPackageLayout.geometryFileName)
        )
    }

    private func writeJSON<T: Encodable>(_ value: T, to fileURL: URL) throws {
        let data = try PublishedJeskaJSONCoding.encode(value)
        try writeData(data, to: fileURL)
    }

    private func writeData(_ data: Data, to fileURL: URL) throws {
        do {
            try data.write(to: fileURL, options: .atomic)
        } catch {
            throw CollectionPublisherError.failedToWritePackage
        }
    }
}
