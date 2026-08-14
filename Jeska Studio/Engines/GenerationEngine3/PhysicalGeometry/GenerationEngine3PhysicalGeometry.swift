//
//  GenerationEngine3PhysicalGeometry.swift
//  Jeska Studio
//
//  Generation Engine 3 — immutable physical geometry derived from E3.66
//  physical region membership.
//
//  Physical Geometry Materialization owns this representation. Physical
//  Region membership remains the pixel-ownership authority. This is not
//  semantic Geometry Refinement, not PaintableRegion contours, and not
//  exported geometry.bin.
//

import Foundation

/// Immutable identity of the approved physical-geometry materialisation contract.
nonisolated struct GenerationEngine3PhysicalGeometryPolicy: Sendable, Hashable, Codable {
    let identifier: String

    static let physicalGeometryV1 = GenerationEngine3PhysicalGeometryPolicy(
        identifier: "ge3.physical-geometry.v1"
    )

    /// Pixel-boundary / crack coordinates. Pixel `(x, y)` occupies the unit
    /// square with corners `(x, y)`, `(x+1, y)`, `(x+1, y+1)`, `(x, y+1)`.
    /// Vertices lie on the integer dual grid `[0...width] × [0...height]`.
    /// This is not the E3.66 centroid convention (mean of integer pixel indices)
    /// and is not a pixel-centre (`+0.5`) convention.
    static let coordinateConvention = GenerationEngine3PhysicalGeometryCoordinateConvention.pixelBoundaryInteger

    /// Region interior lies to the right of each directed edge in raster
    /// coordinates (origin top-left, +X right, +Y down). Outer rings therefore
    /// have positive signed area (clockwise on screen). Hole rings have
    /// negative signed area (counter-clockwise on screen).
    static let winding = GenerationEngine3PhysicalGeometryWinding.interiorOnRight

    /// Orthogonal exposed-edge extraction only. Diagonals do not expose edges.
    static let neighbourhood = GenerationEngine3PhysicalRegionNeighbourhood.orthogonal4

    /// Exact crack geometry. No simplification tolerance is applied.
    static let simplification = GenerationEngine3PhysicalGeometrySimplification.exactBoundary
}

/// Coordinate space of physical geometry vertices under `ge3.physical-geometry.v1`.
nonisolated enum GenerationEngine3PhysicalGeometryCoordinateConvention: String, Sendable, Hashable, Codable {
    /// Integer pixel-boundary coordinates on the dual grid.
    case pixelBoundaryInteger
}

/// Contour winding under `ge3.physical-geometry.v1` in the raster Y-down space.
nonisolated enum GenerationEngine3PhysicalGeometryWinding: String, Sendable, Hashable, Codable {
    /// Physical-region interior is on the right of every directed edge.
    case interiorOnRight
}

/// Simplification behaviour recorded by the physical geometry policy.
nonisolated enum GenerationEngine3PhysicalGeometrySimplification: String, Sendable, Hashable, Codable {
    /// Authoritative derived geometry is the exact exposed-edge boundary.
    case exactBoundary
}

/// Stable identity of one intentional Physical Geometry Materialization pass.
///
/// Callers supply a deterministic raw value. This type never invents UUIDs,
/// timestamps, or process-order identifiers.
nonisolated struct GenerationEngine3PhysicalGeometryPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3PhysicalGeometryPassIdentity,
        rhs: GenerationEngine3PhysicalGeometryPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Deterministic identity of one physical geometry under `ge3.physical-geometry.v1`.
///
/// Identity is the geometry policy identifier plus the bound physical region
/// identity. Identity is not a UUID, object identity, or dictionary order.
nonisolated struct GenerationEngine3PhysicalGeometryIdentity: Hashable, Sendable, Codable, Comparable {
    let geometryPolicyIdentifier: String
    let regionIdentity: GenerationEngine3PhysicalRegionIdentity

    static func < (
        lhs: GenerationEngine3PhysicalGeometryIdentity,
        rhs: GenerationEngine3PhysicalGeometryIdentity
    ) -> Bool {
        if lhs.geometryPolicyIdentifier != rhs.geometryPolicyIdentifier {
            return lhs.geometryPolicyIdentifier < rhs.geometryPolicyIdentifier
        }
        return lhs.regionIdentity < rhs.regionIdentity
    }
}

/// Integer vertex on the pixel-boundary dual grid.
///
/// Coordinates are pixel-boundary, not pixel centres and not E3.66 centroid
/// coordinates. Comparison is raster order: `y` then `x`.
nonisolated struct GenerationEngine3PhysicalGeometryVertex: Sendable, Hashable, Comparable {
    let x: Int
    let y: Int

    static func < (
        lhs: GenerationEngine3PhysicalGeometryVertex,
        rhs: GenerationEngine3PhysicalGeometryVertex
    ) -> Bool {
        if lhs.y != rhs.y { return lhs.y < rhs.y }
        return lhs.x < rhs.x
    }
}

/// Inclusive bounding box of geometry vertices in pixel-boundary coordinates.
///
/// Every vertex `(x, y)` satisfies `minX <= x <= maxX` and `minY <= y <= maxY`.
/// For a region whose owned pixels span inclusive pixel bounds
/// `(pixelMinX, pixelMinY, pixelMaxX, pixelMaxY)`, the geometry box is
/// `(pixelMinX, pixelMinY, pixelMaxX + 1, pixelMaxY + 1)`.
nonisolated struct GenerationEngine3PhysicalGeometryBounds: Sendable, Hashable {
    let minX: Int
    let minY: Int
    let maxX: Int
    let maxY: Int

    func contains(_ vertex: GenerationEngine3PhysicalGeometryVertex) -> Bool {
        vertex.x >= minX && vertex.x <= maxX && vertex.y >= minY && vertex.y <= maxY
    }
}

/// Kind of one closed contour ring.
nonisolated enum GenerationEngine3PhysicalGeometryRingKind: String, Sendable, Hashable, Codable {
    /// Positive signed area. Region interior is inside this ring.
    case outer
    /// Negative signed area. Region interior is outside this ring (a hole).
    case hole
}

/// One ordered closed contour of pixel-boundary vertices.
///
/// Vertices do not repeat the start vertex; the ring is closed by the implied
/// edge from the last vertex to the first. Order is deterministic: the
/// lexicographically smallest vertex (y, then x) is first, then the
/// policy winding is followed. Collinear crack vertices are preserved.
nonisolated struct GenerationEngine3PhysicalGeometryContour: Sendable, Hashable {
    let kind: GenerationEngine3PhysicalGeometryRingKind
    let vertices: [GenerationEngine3PhysicalGeometryVertex]
}

/// Lineage binding from materialised physical geometry to raster, palette, and regions.
///
/// Stores identity and dimension facts only. Does not copy raster storage or
/// region membership.
nonisolated struct GenerationEngine3PhysicalGeometryLineage: Sendable, Hashable {
    let sourceIdentity: GenerationEngine3SourceIdentity
    let rasterPolicy: GenerationEngine3RasterInterpretationPolicy
    let palettePolicy: GenerationEngine3PhysicalPalettePolicy
    let palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity
    let regionPolicy: GenerationEngine3PhysicalRegionPolicy
    let regionPassIdentity: GenerationEngine3PhysicalRegionPassIdentity
    let decoderImplementationIdentity: String
    let sourceColourInterpretation: GenerationEngine3SourceColourInterpretation
    let width: Int
    let height: Int
    let pixelCount: Int
    let encodedByteCount: Int
}

/// Explicit validity record for one materialised physical geometry.
///
/// A successfully materialised geometry always stores all-true flags.
/// Fail-closed materialization does not emit a geometry with a false flag.
nonisolated struct GenerationEngine3PhysicalGeometryValidity: Sendable, Hashable {
    let contoursClosed: Bool
    let nonEmpty: Bool
    let boundsConsistent: Bool
    let regionBound: Bool
    let windingMatchesPolicy: Bool
    let holesAssociated: Bool
    let orderingDeterministic: Bool
    let nonSelfIntersecting: Bool

    static let validated = GenerationEngine3PhysicalGeometryValidity(
        contoursClosed: true,
        nonEmpty: true,
        boundsConsistent: true,
        regionBound: true,
        windingMatchesPolicy: true,
        holesAssociated: true,
        orderingDeterministic: true,
        nonSelfIntersecting: true
    )
}

/// One immutable physical geometry derived from exactly one physical region.
///
/// Binds to the source physical region identity. Does not copy pixel spans or
/// the label map. Physical region membership remains the coverage authority.
nonisolated struct GenerationEngine3PhysicalGeometry: Sendable, Hashable {
    let identity: GenerationEngine3PhysicalGeometryIdentity
    let regionIdentity: GenerationEngine3PhysicalRegionIdentity
    let regionLabel: UInt32
    let contours: [GenerationEngine3PhysicalGeometryContour]
    let bounds: GenerationEngine3PhysicalGeometryBounds
    let rasterWidth: Int
    let rasterHeight: Int
    let lineage: GenerationEngine3PhysicalGeometryLineage
    let validity: GenerationEngine3PhysicalGeometryValidity

    var outerContours: [GenerationEngine3PhysicalGeometryContour] {
        contours.filter { $0.kind == .outer }
    }

    var holeContours: [GenerationEngine3PhysicalGeometryContour] {
        contours.filter { $0.kind == .hole }
    }
}

/// Immutable physical geometry set produced from one physical region collection.
nonisolated struct GenerationEngine3PhysicalGeometries: Sendable, Hashable {
    let policy: GenerationEngine3PhysicalGeometryPolicy
    let passIdentity: GenerationEngine3PhysicalGeometryPassIdentity
    let runIdentity: GenerationEngine3RunIdentity
    let configurationIdentity: GenerationEngine3ConfigurationIdentity
    let lineage: GenerationEngine3PhysicalGeometryLineage
    let geometries: [GenerationEngine3PhysicalGeometry]

    var geometryCount: Int { geometries.count }

    func geometry(
        regionIdentity: GenerationEngine3PhysicalRegionIdentity
    ) -> GenerationEngine3PhysicalGeometry? {
        geometries.first { $0.regionIdentity == regionIdentity }
    }

    func geometry(regionLabel: UInt32) -> GenerationEngine3PhysicalGeometry? {
        geometries.first { $0.regionLabel == regionLabel }
    }
}
