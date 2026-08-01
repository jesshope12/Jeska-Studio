//
//  GenerationEngine3SourceType.swift
//  Jeska Studio
//
//  Generation Engine 3 — Source Provider type taxonomy and declared surfaces.
//
//  Format-family identity for admitted source access. Does not decode files,
//  read pixels, or analyse artwork.
//

import Foundation

/// Format-family classification for Source Provider contracts.
///
/// Downstream subsystems reason over this taxonomy (and capabilities), not over
/// concrete codecs such as PNG, JPEG, TIFF, HEIF, SVG, or PDF.
///
/// Distinct from `GenerationEngine3SourceKind`, which is admission-policy
/// posture only.
nonisolated enum GenerationEngine3SourceType: String, Sendable, Hashable, Codable, CaseIterable {
    /// Raster plane source family (primary current case).
    case raster

    /// RAW artwork input family.
    case raw

    /// Vector artwork family.
    case vector

    /// Layered artwork family.
    case layered

    /// Multi-page artwork family.
    case multiPage
}

/// Declared capabilities of an admitted source provider.
///
/// Capability flags describe what a provider may lawfully expose later.
/// They do not imply decoding, pixel access, or observational analysis.
nonisolated struct GenerationEngine3SourceCapabilities: Sendable, Hashable, Codable {
    /// Declares a raster plane surface may be provided later.
    let declaresRasterPlane: Bool

    /// Declares layered structure may be provided later.
    let declaresLayers: Bool

    /// Declares multi-page structure may be provided later.
    let declaresMultiplePages: Bool

    /// Declares vector primitives may be provided later.
    let declaresVectorPrimitives: Bool

    init(
        declaresRasterPlane: Bool = false,
        declaresLayers: Bool = false,
        declaresMultiplePages: Bool = false,
        declaresVectorPrimitives: Bool = false
    ) {
        self.declaresRasterPlane = declaresRasterPlane
        self.declaresLayers = declaresLayers
        self.declaresMultiplePages = declaresMultiplePages
        self.declaresVectorPrimitives = declaresVectorPrimitives
    }

    /// Default capabilities for a raster source provider.
    static let raster = GenerationEngine3SourceCapabilities(declaresRasterPlane: true)

    /// Default capabilities for a RAW source provider.
    static let raw = GenerationEngine3SourceCapabilities(declaresRasterPlane: true)

    /// Default capabilities for a vector source provider.
    static let vector = GenerationEngine3SourceCapabilities(declaresVectorPrimitives: true)

    /// Default capabilities for a layered source provider.
    static let layered = GenerationEngine3SourceCapabilities(
        declaresRasterPlane: true,
        declaresLayers: true
    )

    /// Default capabilities for a multi-page source provider.
    static let multiPage = GenerationEngine3SourceCapabilities(
        declaresRasterPlane: true,
        declaresMultiplePages: true
    )
}

/// Declared, non-decoded characteristics of an admitted source.
///
/// Characteristics are Import-owned declarations carried for later domains.
/// They are not measurements derived from pixels or file parsing.
nonisolated struct GenerationEngine3SourceCharacteristics: Sendable, Hashable, Codable {
    /// Suitability declared at admission and retained for provenance continuity.
    ///
    /// Providers do not re-validate suitability.
    let suitability: GenerationEngine3SourceSuitability

    init(suitability: GenerationEngine3SourceSuitability = .suitable) {
        self.suitability = suitability
    }

    static let none = GenerationEngine3SourceCharacteristics(suitability: .suitable)
}

/// Import-owned metadata snapshot for an admitted source provider.
///
/// Value-semantic and immutable after construction. Scene Understanding and
/// later domains may read this metadata; they must not mutate provider ownership.
nonisolated struct GenerationEngine3SourceMetadata: Sendable, Hashable, Codable {
    /// Admitted Source Identity this provider represents.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Opaque external source reference (identity material only).
    let sourceReference: String

    /// Format-family classification for this provider.
    let sourceType: GenerationEngine3SourceType

    /// Ownership domain for this metadata surface.
    let owningDomain: GenerationEngine3Domain

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        sourceReference: String,
        sourceType: GenerationEngine3SourceType,
        owningDomain: GenerationEngine3Domain = .import
    ) {
        self.sourceIdentity = sourceIdentity
        self.sourceReference = sourceReference
        self.sourceType = sourceType
        self.owningDomain = owningDomain
    }
}

/// Opaque representation of admitted source content.
///
/// Holds a declared content token only. Does not contain pixels, file bytes,
/// decoded buffers, or observational evidence.
nonisolated struct GenerationEngine3SourceContent: Sendable, Hashable, Codable {
    /// Opaque content token — not file bytes and not a pixel buffer.
    let token: String

    /// Format-family of the content this token represents.
    let sourceType: GenerationEngine3SourceType

    init(token: String, sourceType: GenerationEngine3SourceType) {
        self.token = token
        self.sourceType = sourceType
    }

    /// Deterministic content token from declared source reference and type.
    static func declared(
        sourceReference: String,
        sourceType: GenerationEngine3SourceType
    ) -> GenerationEngine3SourceContent {
        GenerationEngine3SourceContent(
            token: "\(sourceType.rawValue):\(sourceReference)",
            sourceType: sourceType
        )
    }
}
