//
//  PublishedJeskaManifest.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// `manifest.json` for a published Collection `.jeska` package (v0.1.0).
struct PublishedJeskaManifest: Codable, Equatable, Sendable {
    var formatVersion: String
    var packageIdentifier: String
    var packageKind: String
    var files: [String]

    static let currentFormatVersion = "0.1.0"
    static let packageKindCollection = "collection"

    static func make(
        collectionID: UUID,
        artworkIDs: [UUID]
    ) -> PublishedJeskaManifest {
        var files = [
            "manifest.json",
            "collection.json",
        ]
        for artworkID in artworkIDs {
            files.append("artwork/\(artworkID.uuidString)/package.json")
        }
        return PublishedJeskaManifest(
            formatVersion: currentFormatVersion,
            packageIdentifier: collectionID.uuidString,
            packageKind: packageKindCollection,
            files: files
        )
    }
}
