//
//  PublishedJeskaManifest.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// `manifest.json` for a published Collection `.jeska` package.
///
/// Provides package identity and enough membership fields for a consumer to
/// enumerate artworks without opening every nested folder first.
struct PublishedJeskaManifest: Codable, Equatable, Sendable {
    var formatVersion: String
    var packageKind: String
    var packageIdentifier: String
    var title: String
    var coverArtworkID: UUID?
    /// Member artwork identities in publish order.
    var artworkIDs: [UUID]
    var files: [String]

    static let currentFormatVersion = "0.2.0"
    static let packageKindCollection = "collection"

    static func make(
        collection: Collection,
        artworkIDs: [UUID]
    ) -> PublishedJeskaManifest {
        var files = [
            PublishedJeskaPackageLayout.manifestFileName,
            PublishedJeskaPackageLayout.collectionFileName,
        ]
        for artworkID in artworkIDs {
            files.append(contentsOf: PublishedJeskaPackageLayout.artworkRelativePaths(for: artworkID))
        }

        return PublishedJeskaManifest(
            formatVersion: currentFormatVersion,
            packageKind: packageKindCollection,
            packageIdentifier: collection.id.uuidString,
            title: collection.title,
            coverArtworkID: collection.coverArtworkID,
            artworkIDs: artworkIDs,
            files: files
        )
    }
}
