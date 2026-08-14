//
//  GenerationEngine3PhysicalAnnotation.swift
//  Jeska Studio
//
//  Generation Engine 3 — immutable physical numeric annotation derived from
//  E3.66 physical region membership and E3.67 physical geometry.
//
//  Physical Annotation Materialization owns this representation. The physical
//  region remains the membership and paint-number authority. Physical geometry
//  remains the contour authority. This is not semantic Annotation & Label
//  Planning, not a RegionLabelMap, and not exported label coordinates.
//

import Foundation

/// Immutable identity of the approved physical-annotation materialisation contract.
nonisolated struct GenerationEngine3PhysicalAnnotationPolicy: Sendable, Hashable, Codable {
    let identifier: String

    static let physicalAnnotationV1 = GenerationEngine3PhysicalAnnotationPolicy(
        identifier: "ge3.physical-annotation.v1"
    )

    /// Pixel-centre coordinates. Raster pixel `(x, y)` is annotated at
    /// `(x + 0.5, y + 0.5)`. Origin top-left, +X right, +Y down.
    /// This is not the E3.66 integer-coordinate centroid and not the E3.67
    /// pixel-boundary (crack) convention.
    static let coordinateConvention = GenerationEngine3PhysicalAnnotationCoordinateConvention.pixelCentre

    /// Primary candidate is the integer pixel nearest the E3.66 centroid
    /// under `floor(centroid + 0.5)` per axis.
    static let primaryCandidate = GenerationEngine3PhysicalAnnotationPlacementMethod.roundedCentroid

    /// Fallback when the primary pixel is not owned by the region.
    static let fallbackCandidate = GenerationEngine3PhysicalAnnotationPlacementMethod.nearestOwnedPixel
}

/// Coordinate space of physical annotation positions under `ge3.physical-annotation.v1`.
nonisolated enum GenerationEngine3PhysicalAnnotationCoordinateConvention: String, Sendable, Hashable, Codable {
    /// Pixel-centre coordinates: raster pixel `(x, y)` maps to `(x + 0.5, y + 0.5)`.
    case pixelCentre
}

/// Deterministic candidate that produced a physical annotation position.
nonisolated enum GenerationEngine3PhysicalAnnotationPlacementMethod: String, Sendable, Hashable, Codable {
    /// Integer pixel `floor(centroid + 0.5)` on each axis, placed at that pixel centre.
    case roundedCentroid

    /// Owned pixel nearest the E3.66 centroid; ties break by raster order `(y, x)`.
    case nearestOwnedPixel
}

/// Stable identity of one intentional Physical Annotation Materialization pass.
///
/// Callers supply a deterministic raw value. This type never invents UUIDs,
/// timestamps, or process-order identifiers.
nonisolated struct GenerationEngine3PhysicalAnnotationPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3PhysicalAnnotationPassIdentity,
        rhs: GenerationEngine3PhysicalAnnotationPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Deterministic identity of one physical annotation under `ge3.physical-annotation.v1`.
///
/// Identity is the annotation policy identifier plus the bound physical region
/// identity. Identity is not a UUID, object identity, or dictionary order.
nonisolated struct GenerationEngine3PhysicalAnnotationIdentity: Hashable, Sendable, Codable, Comparable {
    let annotationPolicyIdentifier: String
    let regionIdentity: GenerationEngine3PhysicalRegionIdentity

    static func < (
        lhs: GenerationEngine3PhysicalAnnotationIdentity,
        rhs: GenerationEngine3PhysicalAnnotationIdentity
    ) -> Bool {
        if lhs.annotationPolicyIdentifier != rhs.annotationPolicyIdentifier {
            return lhs.annotationPolicyIdentifier < rhs.annotationPolicyIdentifier
        }
        return lhs.regionIdentity < rhs.regionIdentity
    }
}

/// Physical annotation coordinate in pixel-centre space.
///
/// Stored values are the physical placement, not display-rounded output.
/// For raster pixel `(x, y)` the centre is exactly `(x + 0.5, y + 0.5)`.
nonisolated struct GenerationEngine3PhysicalAnnotationCoordinate: Sendable, Hashable {
    let x: Double
    let y: Double

    var isFinite: Bool { x.isFinite && y.isFinite }
}

/// Lineage binding from materialised physical annotations to raster, palette,
/// regions, and geometry.
///
/// Stores identity and dimension facts only. Does not copy raster storage,
/// region membership, or geometry contours.
nonisolated struct GenerationEngine3PhysicalAnnotationLineage: Sendable, Hashable {
    let sourceIdentity: GenerationEngine3SourceIdentity
    let rasterPolicy: GenerationEngine3RasterInterpretationPolicy
    let palettePolicy: GenerationEngine3PhysicalPalettePolicy
    let palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity
    let regionPolicy: GenerationEngine3PhysicalRegionPolicy
    let regionPassIdentity: GenerationEngine3PhysicalRegionPassIdentity
    let geometryPolicy: GenerationEngine3PhysicalGeometryPolicy
    let geometryPassIdentity: GenerationEngine3PhysicalGeometryPassIdentity
    let decoderImplementationIdentity: String
    let sourceColourInterpretation: GenerationEngine3SourceColourInterpretation
    let width: Int
    let height: Int
    let pixelCount: Int
    let encodedByteCount: Int
}

/// Explicit validity record for one materialised physical annotation.
///
/// A successfully materialised annotation always stores all-true flags.
/// Fail-closed materialization does not emit an annotation with a false flag.
nonisolated struct GenerationEngine3PhysicalAnnotationValidity: Sendable, Hashable {
    let regionBound: Bool
    let paintNumberBound: Bool
    let positionInsideMembership: Bool
    let positionOutsideHoles: Bool
    let geometryConsistent: Bool
    let coordinatesFinite: Bool

    static let validated = GenerationEngine3PhysicalAnnotationValidity(
        regionBound: true,
        paintNumberBound: true,
        positionInsideMembership: true,
        positionOutsideHoles: true,
        geometryConsistent: true,
        coordinatesFinite: true
    )
}

/// One immutable numeric annotation bound to exactly one physical region.
///
/// The displayed number is the region's authoritative E3.65 paint number.
/// The position is a pixel-centre coordinate inside actual physical membership.
/// Collision resolution, typography, and rendering are not represented here.
nonisolated struct GenerationEngine3PhysicalAnnotation: Sendable, Hashable {
    let identity: GenerationEngine3PhysicalAnnotationIdentity
    let regionIdentity: GenerationEngine3PhysicalRegionIdentity
    let regionLabel: UInt32
    let geometryIdentity: GenerationEngine3PhysicalGeometryIdentity
    let paintNumber: Int
    let position: GenerationEngine3PhysicalAnnotationCoordinate
    let placementMethod: GenerationEngine3PhysicalAnnotationPlacementMethod
    let rasterWidth: Int
    let rasterHeight: Int
    let lineage: GenerationEngine3PhysicalAnnotationLineage
    let validity: GenerationEngine3PhysicalAnnotationValidity
}

/// Immutable physical annotation set produced from one physical region and
/// geometry collection.
nonisolated struct GenerationEngine3PhysicalAnnotations: Sendable, Hashable {
    let policy: GenerationEngine3PhysicalAnnotationPolicy
    let passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity
    let runIdentity: GenerationEngine3RunIdentity
    let configurationIdentity: GenerationEngine3ConfigurationIdentity
    let lineage: GenerationEngine3PhysicalAnnotationLineage
    let annotations: [GenerationEngine3PhysicalAnnotation]

    var annotationCount: Int { annotations.count }

    func annotation(
        regionIdentity: GenerationEngine3PhysicalRegionIdentity
    ) -> GenerationEngine3PhysicalAnnotation? {
        annotations.first { $0.regionIdentity == regionIdentity }
    }

    func annotation(regionLabel: UInt32) -> GenerationEngine3PhysicalAnnotation? {
        annotations.first { $0.regionLabel == regionLabel }
    }
}
