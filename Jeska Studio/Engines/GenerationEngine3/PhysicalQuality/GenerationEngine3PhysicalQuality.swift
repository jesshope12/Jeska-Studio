//
//  GenerationEngine3PhysicalQuality.swift
//  Jeska Studio
//
//  Generation Engine 3 — physical quality validation policy and identities.
//
//  Physical Quality Validation observes the complete physical chain
//  (raster + palette + regions + geometry + annotations). It does not
//  generate, repair, normalise, or replace physical authority. Semantic
//  Quality Validation (E3.38) remains the owner of Annotation-readiness
//  intent; this layer does not emit Quality Validation Decisions.
//

import Foundation

/// Immutable identity of the approved physical-quality validation contract.
nonisolated struct GenerationEngine3PhysicalQualityPolicy: Sendable, Hashable, Codable {
    let identifier: String

    static let physicalQualityV1 = GenerationEngine3PhysicalQualityPolicy(
        identifier: "ge3.physical-quality.v1"
    )

    /// Maximum diagnostics retained per structured failure reason.
    /// Totals remain visible in the failure tally so systemic corruption is not hidden.
    static let maxDiagnosticsPerReason = 8
}

/// Stable identity of one intentional Physical Quality Validation pass.
///
/// Callers supply a deterministic raw value. This type never invents UUIDs,
/// timestamps, or process-order identifiers.
nonisolated struct GenerationEngine3PhysicalQualityPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3PhysicalQualityPassIdentity,
        rhs: GenerationEngine3PhysicalQualityPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Authoritative physical-quality outcome. There is no "probably valid" state.
nonisolated enum GenerationEngine3PhysicalQualityOutcome: String, Sendable, Hashable, Codable {
    /// Every required physical invariant of `ge3.physical-quality.v1` passed.
    case valid
    /// One or more required physical invariants failed. Fail closed.
    case invalid
}

/// Physical authority layer named by a diagnostic.
nonisolated enum GenerationEngine3PhysicalQualityLayer: String, Sendable, Hashable, Codable, CaseIterable {
    case raster
    case palette
    case regions
    case geometry
    case annotations
    case cardinality
    case lineage
}

/// Lineage snapshot recorded by one physical quality validation.
///
/// Identity and dimension facts only. Does not copy raster storage, region
/// membership, geometry contours, or annotation coordinates.
nonisolated struct GenerationEngine3PhysicalQualityLineage: Sendable, Hashable {
    let sourceIdentity: GenerationEngine3SourceIdentity?
    let rasterPolicy: GenerationEngine3RasterInterpretationPolicy?
    let palettePolicy: GenerationEngine3PhysicalPalettePolicy?
    let palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity?
    let regionPolicy: GenerationEngine3PhysicalRegionPolicy?
    let regionPassIdentity: GenerationEngine3PhysicalRegionPassIdentity?
    let geometryPolicy: GenerationEngine3PhysicalGeometryPolicy?
    let geometryPassIdentity: GenerationEngine3PhysicalGeometryPassIdentity?
    let annotationPolicy: GenerationEngine3PhysicalAnnotationPolicy?
    let annotationPassIdentity: GenerationEngine3PhysicalAnnotationPassIdentity?
    let decoderImplementationIdentity: String?
    let sourceColourInterpretation: GenerationEngine3SourceColourInterpretation?
    let width: Int?
    let height: Int?
    let pixelCount: Int?
    let encodedByteCount: Int?
}

/// Objective counts recorded with a physical quality result.
///
/// Diagnostics are not authority. These measurements explain the outcome;
/// they do not repair or score the artwork.
nonisolated struct GenerationEngine3PhysicalQualityMeasurements: Sendable, Hashable {
    let rasterPixelCount: Int
    let paletteColourCount: Int
    let regionCount: Int
    let geometryCount: Int
    let annotationCount: Int
    let coveredPixelCount: Int
    let failureCount: Int
    let diagnosticCount: Int
    let suppressedDiagnosticCount: Int
}

/// Fail-closed request for one Physical Quality Validation pass.
nonisolated struct GenerationEngine3PhysicalQualityRequest: Sendable {
    let decodedSource: GenerationEngine3DecodedSourceAuthority?
    let physicalPalette: GenerationEngine3PhysicalPalette?
    let physicalRegions: GenerationEngine3PhysicalRegions?
    let physicalGeometries: GenerationEngine3PhysicalGeometries?
    let physicalAnnotations: GenerationEngine3PhysicalAnnotations?
    let runIdentity: GenerationEngine3RunIdentity?
    let configurationIdentity: GenerationEngine3ConfigurationIdentity?
    let passIdentity: GenerationEngine3PhysicalQualityPassIdentity?
    let qualityPolicy: GenerationEngine3PhysicalQualityPolicy?

    init(
        decodedSource: GenerationEngine3DecodedSourceAuthority?,
        physicalPalette: GenerationEngine3PhysicalPalette?,
        physicalRegions: GenerationEngine3PhysicalRegions?,
        physicalGeometries: GenerationEngine3PhysicalGeometries?,
        physicalAnnotations: GenerationEngine3PhysicalAnnotations?,
        runIdentity: GenerationEngine3RunIdentity?,
        configurationIdentity: GenerationEngine3ConfigurationIdentity?,
        passIdentity: GenerationEngine3PhysicalQualityPassIdentity?,
        qualityPolicy: GenerationEngine3PhysicalQualityPolicy? = .physicalQualityV1
    ) {
        self.decodedSource = decodedSource
        self.physicalPalette = physicalPalette
        self.physicalRegions = physicalRegions
        self.physicalGeometries = physicalGeometries
        self.physicalAnnotations = physicalAnnotations
        self.runIdentity = runIdentity
        self.configurationIdentity = configurationIdentity
        self.passIdentity = passIdentity
        self.qualityPolicy = qualityPolicy
    }
}
