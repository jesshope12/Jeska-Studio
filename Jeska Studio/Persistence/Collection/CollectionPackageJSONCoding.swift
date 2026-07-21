//
//  CollectionPackageJSONCoding.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Shared JSON coding for Studio `.collection` `package.json` files.
enum CollectionPackageJSONCoding {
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

    static func encode(_ package: CollectionPackage) throws -> Data {
        do {
            return try makeEncoder().encode(package)
        } catch {
            throw CollectionPersistenceError.encodingFailed
        }
    }

    static func decode(_ data: Data) throws -> CollectionPackage {
        do {
            return try makeDecoder().decode(CollectionPackage.self, from: data)
        } catch {
            throw CollectionPersistenceError.decodingFailed
        }
    }
}
