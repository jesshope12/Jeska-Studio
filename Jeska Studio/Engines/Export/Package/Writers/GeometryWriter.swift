//
//  GeometryWriter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Writes `geometry.bin`, the authoritative painting data for a `.jeska` package.
///
/// Binary layout is intentionally opaque until a published format version defines
/// a concrete contract. This writer validates presence and persists the payload.
nonisolated struct GeometryWriter: Sendable {
    var file: JeskaPackageFile { .geometry }

    func encode(_ geometryData: Data) throws -> Data {
        guard !geometryData.isEmpty else {
            throw JeskaPackageWriteError.missingRequiredContent(file)
        }
        return geometryData
    }
}
