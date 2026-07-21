//
//  ArtworkPackageJSONCoding.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Shared JSON coding for Studio `.artwork` `package.json` files.
enum ArtworkPackageJSONCoding {
    static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    static func encode(_ package: ArtworkPackage) throws -> Data {
        do {
            return try makeEncoder().encode(package)
        } catch {
            throw ArtworkPersistenceError.encodingFailed
        }
    }

    static func decode(_ data: Data) throws -> ArtworkPackage {
        do {
            return try makeDecoder().decode(ArtworkPackage.self, from: data)
        } catch {
            throw ArtworkPersistenceError.decodingFailed
        }
    }
}
