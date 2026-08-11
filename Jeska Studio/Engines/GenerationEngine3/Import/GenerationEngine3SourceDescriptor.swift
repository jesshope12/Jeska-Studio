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
///
/// ## Source-reference compatibility boundary (E3.64)
///
/// `sourceReference: String` remains required compatibility identity material for
/// completed GE3 admission, validation, provider metadata, and Source Identity
/// derivation contracts. It is never an independent physical-decode authority.
///
/// Production Import decode admission uses a validated
/// `GenerationEngine3SourceReference`. `GenerationEngine3DecodedSourceFactory`
/// requires that typed reference and rejects any String that does not exactly
/// match `canonicalString`, so the opaque String cannot bypass typed validation.
nonisolated struct GenerationEngine3SourceDescriptor: Sendable, Hashable, Codable {
    /// Compatibility identity material (path token, URI token, fixture id, or
    /// `GenerationEngine3SourceReference.canonicalString`).
    ///
    /// Treated as admission/identity material only — never opened or decoded by
    /// admission, and never sufficient alone for physical raster interpretation.
    let sourceReference: String

    /// Declared source kind for supported-kind admission checks.
    let sourceKind: GenerationEngine3SourceKind

    /// Declared suitability for beginning generation.
    let suitability: GenerationEngine3SourceSuitability

    /// Compatibility/admission constructor. Does not validate a local-file URL.
    ///
    /// Physical decode still requires a separately validated
    /// `GenerationEngine3SourceReference` at the Import factory boundary.
    init(
        sourceReference: String,
        sourceKind: GenerationEngine3SourceKind,
        suitability: GenerationEngine3SourceSuitability = .suitable
    ) {
        self.sourceReference = sourceReference
        self.sourceKind = sourceKind
        self.suitability = suitability
    }

    /// Production raster descriptor whose compatibility String is bound to a
    /// validated typed local-file reference.
    init(
        sourceReference: GenerationEngine3SourceReference,
        suitability: GenerationEngine3SourceSuitability = .suitable
    ) {
        self.init(
            sourceReference: sourceReference.canonicalString,
            sourceKind: .rasterImage,
            suitability: suitability
        )
    }

    /// Deterministic Source Identity derived from this descriptor.
    ///
    /// Same descriptor always yields the same identity. Does not inspect bytes.
    var derivedSourceIdentity: GenerationEngine3SourceIdentity {
        GenerationEngine3SourceIdentity("\(sourceKind.rawValue):\(sourceReference)")
    }
}
