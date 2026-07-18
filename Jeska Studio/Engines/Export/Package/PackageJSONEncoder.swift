//
//  PackageJSONEncoder.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Deterministic JSON encoding for `.jeska` package JSON files.
///
/// Sorted keys keep identical content byte-identical across exports.
nonisolated enum PackageJSONEncoder {
    static func encode<T: Encodable>(_ value: T, file: JeskaPackageFile) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]
        do {
            return try encoder.encode(value)
        } catch {
            throw JeskaPackageWriteError.encodingFailed(file)
        }
    }
}
