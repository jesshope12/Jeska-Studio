//
//  ExportJSONEncoder.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Deterministic JSON encoding for Jeska export packages.
///
/// Uses sorted keys so identical packages encode to identical UTF-8 bytes.
nonisolated enum ExportJSONEncoder {
    static func encode(_ package: JeskaExportPackage) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]
        do {
            return try encoder.encode(package)
        } catch {
            throw ExportError.encodingFailed
        }
    }

    static func encodeToString(_ package: JeskaExportPackage) throws -> String {
        let data = try encode(package)
        guard let string = String(data: data, encoding: .utf8) else {
            throw ExportError.encodingFailed
        }
        return string
    }
}
