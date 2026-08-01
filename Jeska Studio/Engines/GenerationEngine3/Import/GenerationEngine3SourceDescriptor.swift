//
//  GenerationEngine3SourceDescriptor.swift
//  Jeska Studio
//
//  Generation Engine 3 — candidate source descriptor for Import admission.
//
//  Declared admission metadata only. Does not decode files, read pixels,
//  or analyse artwork.
//

import Foundation

/// Supported external source kinds for Generation Engine 3 admission.
///
/// Kind identity for admission posture only. Does not imply decoding or
/// observational behaviour.
nonisolated enum GenerationEngine3SourceKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Raster image source (primary admitted kind).
    case rasterImage

    /// Placeholder unsupported kind for fail-closed admission tests/extension.
    case unsupported
}

/// Declared suitability flags for admission — not artistic quality judgement.
nonisolated struct GenerationEngine3SourceSuitability: Sendable, Hashable, Codable {
    /// Whether the candidate is declared suitable to begin generation.
    let isSuitable: Bool

    init(isSuitable: Bool) {
        self.isSuitable = isSuitable
    }

    static let suitable = GenerationEngine3SourceSuitability(isSuitable: true)
    static let unsuitable = GenerationEngine3SourceSuitability(isSuitable: false)
}

/// Candidate external source presented to Import for admission.
///
/// Describes provenance identity material and admission-relevant declarations.
/// Does not carry pixels, decoded buffers, visual evidence, or artistic intent.
nonisolated struct GenerationEngine3SourceDescriptor: Sendable, Hashable, Codable {
    /// Opaque external source reference (path token, URI token, fixture id, etc.).
    ///
    /// Treated as identity material only — never opened or decoded by admission.
    let sourceReference: String

    /// Declared source kind for supported-kind admission checks.
    let sourceKind: GenerationEngine3SourceKind

    /// Declared suitability for beginning generation.
    let suitability: GenerationEngine3SourceSuitability

    init(
        sourceReference: String,
        sourceKind: GenerationEngine3SourceKind,
        suitability: GenerationEngine3SourceSuitability = .suitable
    ) {
        self.sourceReference = sourceReference
        self.sourceKind = sourceKind
        self.suitability = suitability
    }

    /// Deterministic Source Identity derived from this descriptor.
    ///
    /// Same descriptor always yields the same identity. Does not inspect bytes.
    var derivedSourceIdentity: GenerationEngine3SourceIdentity {
        GenerationEngine3SourceIdentity("\(sourceKind.rawValue):\(sourceReference)")
    }
}
