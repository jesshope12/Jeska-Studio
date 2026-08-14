//
//  GenerationEngine3PhysicalQualityFailure.swift
//  Jeska Studio
//
//  Generation Engine 3 — structured physical quality failure reasons.
//
//  Diagnostics explain an invalid outcome. They are not physical authority
//  and must not be used to repair the artwork.
//

import Foundation

/// Structured reason for one physical quality invariant failure.
///
/// Reasons are versioned by `ge3.physical-quality.v1`. They are not free-form
/// strings, aesthetic scores, or publication status.
nonisolated enum GenerationEngine3PhysicalQualityFailureReason: String, Sendable, Hashable, Codable, CaseIterable {
    case missingPhysicalRaster
    case invalidRasterDimensions
    case invalidRasterStorageCount
    case nonFiniteRasterRGB
    case rasterRGBOutOfRange
    case rasterNotCanonical
    case unknownRasterPolicy
    case invalidRasterSourceBinding
    case rasterSnapshotLineageMismatch

    case missingPhysicalPalette
    case emptyPalette
    case duplicatePaletteIdentity
    case invalidPaintNumber
    case duplicatePaintNumber
    case nonConsecutivePaintNumbering
    case nonFinitePaletteRGB
    case paletteRGBOutOfRange
    case unknownPalettePolicy
    case paletteRasterLineageMismatch
    case invalidPaletteSampleCount
    case paletteSampleCountMismatch
    case rasterColourMissingFromPalette

    case missingPhysicalRegions
    case emptyRegions
    case duplicateRegionIdentity
    case regionPaletteColourMissing
    case regionPaintNumberMismatch
    case regionDimensionMismatch
    case invalidRegionMembership
    case membershipIndexOutOfRange
    case duplicatePixelOwnership
    case uncoveredPixel
    case regionPixelCountMismatch
    case regionBoundsMismatch
    case regionCentroidMismatch
    case regionSeedInconsistent
    case unknownRegionPolicy
    case regionLineageMismatch

    case missingPhysicalGeometry
    case duplicateGeometryIdentity
    case geometryRegionBindingMismatch
    case unknownGeometryPolicy
    case geometryLineageMismatch
    case geometryDimensionMismatch
    case missingOuterContour
    case openContour
    case contourVertexOutOfBounds
    case windingMismatch
    case holeNotAssociated
    case selfIntersectingContour
    case invalidGeometryTopology
    case geometryBoundsMismatch
    case geometryBoundaryMismatch

    case missingPhysicalAnnotation
    case duplicateAnnotationIdentity
    case annotationRegionBindingMismatch
    case annotationGeometryBindingMismatch
    case annotationPaintNumberMismatch
    case nonFiniteAnnotationPosition
    case annotationCoordinateConventionMismatch
    case annotationOutsideRegion
    case annotationInsideHole
    case unknownAnnotationPolicy
    case annotationLineageMismatch
    case annotationGeometryDisagreement

    case regionGeometryCardinalityMismatch
    case regionAnnotationCardinalityMismatch

    case sourceIdentityMismatch
    case runIdentityMismatch
    case configurationIdentityMismatch
    case policyIdentityMismatch
    case passIdentityMismatch
    case dimensionBindingMismatch
    case unknownQualityPolicy
    case missingQualityPassIdentity
    case missingRunIdentity
    case missingConfigurationIdentity
}

/// One deterministic diagnostic for a physical quality failure.
nonisolated struct GenerationEngine3PhysicalQualityDiagnostic: Sendable, Hashable {
    let reason: GenerationEngine3PhysicalQualityFailureReason
    let layer: GenerationEngine3PhysicalQualityLayer
    let regionIdentity: GenerationEngine3PhysicalRegionIdentity?
    let geometryIdentity: GenerationEngine3PhysicalGeometryIdentity?
    let annotationIdentity: GenerationEngine3PhysicalAnnotationIdentity?
    let pixelIndex: Int?
    let x: Int?
    let y: Int?
    let expected: String?
    let actual: String?

    init(
        reason: GenerationEngine3PhysicalQualityFailureReason,
        layer: GenerationEngine3PhysicalQualityLayer,
        regionIdentity: GenerationEngine3PhysicalRegionIdentity? = nil,
        geometryIdentity: GenerationEngine3PhysicalGeometryIdentity? = nil,
        annotationIdentity: GenerationEngine3PhysicalAnnotationIdentity? = nil,
        pixelIndex: Int? = nil,
        x: Int? = nil,
        y: Int? = nil,
        expected: String? = nil,
        actual: String? = nil
    ) {
        self.reason = reason
        self.layer = layer
        self.regionIdentity = regionIdentity
        self.geometryIdentity = geometryIdentity
        self.annotationIdentity = annotationIdentity
        self.pixelIndex = pixelIndex
        self.x = x
        self.y = y
        self.expected = expected
        self.actual = actual
    }
}

/// Deterministic tally of how many times a structured reason occurred.
nonisolated struct GenerationEngine3PhysicalQualityFailureTally: Sendable, Hashable {
    let reason: GenerationEngine3PhysicalQualityFailureReason
    let count: Int
}
