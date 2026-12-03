//
//  GenerationEngine3PhysicalRegion.swift
//  Jeska Studio
//
//  Generation Engine 3 — immutable physical region authority.
//
//  Physical Region Materialization owns this representation. It consumes the
//  E3.64 canonical physical raster and the E3.65 physical palette and does
//  not mutate either. It is not Region Design, not a PaintableRegion wrapper,
//  and not Engine 1 connected-component output.
//

import Foundation

/// Immutable identity of the approved physical-region materialisation contract.
nonisolated struct GenerationEngine3PhysicalRegionPolicy: Sendable, Hashable, Codable {
    let identifier: String

    static let physicalRegionsV1 = GenerationEngine3PhysicalRegionPolicy(
        identifier: "ge3.physical-regions.v1"
    )

    /// Orthogonal 4-neighbourhood: `(x±1, y)` and `(x, y±1)`. Diagonals are
    /// not adjacent. This is the `ge3.physical-regions.v1` neighbourhood, not
    /// a runtime switch and not Engine 1 `PixelConnectivity`.
    static let neighbourhood = GenerationEngine3PhysicalRegionNeighbourhood.orthogonal4
}

/// Deterministic pixel neighbourhood used by `ge3.physical-regions.v1`.
nonisolated enum GenerationEngine3PhysicalRegionNeighbourhood: String, Sendable, Hashable, Codable {
    /// Cardinal neighbours only. No diagonal adjacency. No wrap-around.
    case orthogonal4
}

/// Stable identity of one intentional Physical Region Materialization pass.
///
/// Callers supply a deterministic raw value. This type never invents UUIDs,
/// timestamps, or process-order identifiers.
nonisolated struct GenerationEngine3PhysicalRegionPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3PhysicalRegionPassIdentity,
        rhs: GenerationEngine3PhysicalRegionPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Deterministic identity of one physical region under `ge3.physical-regions.v1`.
///
/// Identity is the region policy identifier, the assigned physical colour
/// identity, and the row-major seed pixel index of the first owned pixel in
/// raster scan order (`y * width + x`). Identity is not a UUID, object
/// identity, label ordinal, or dictionary order.
nonisolated struct GenerationEngine3PhysicalRegionIdentity: Hashable, Sendable, Codable, Comparable {
    let regionPolicyIdentifier: String
    let colourIdentity: GenerationEngine3PhysicalColourIdentity
    let seedPixelIndex: Int

    static func < (
        lhs: GenerationEngine3PhysicalRegionIdentity,
        rhs: GenerationEngine3PhysicalRegionIdentity
    ) -> Bool {
        if lhs.regionPolicyIdentifier != rhs.regionPolicyIdentifier {
            return lhs.regionPolicyIdentifier < rhs.regionPolicyIdentifier
        }
        if lhs.colourIdentity != rhs.colourIdentity {
            return lhs.colourIdentity < rhs.colourIdentity
        }
        return lhs.seedPixelIndex < rhs.seedPixelIndex
    }
}

/// Inclusive bounding box of owned integer pixel coordinates.
///
/// Bounds are inclusive on all four edges. Every owned pixel `(x, y)`
/// satisfies `minX <= x <= maxX` and `minY <= y <= maxY`. Coordinates use
/// the physical raster contract: origin top-left, +X right, +Y down.
nonisolated struct GenerationEngine3PhysicalRegionBounds: Sendable, Hashable {
    let minX: Int
    let minY: Int
    let maxX: Int
    let maxY: Int

    func contains(x: Int, y: Int) -> Bool {
        x >= minX && x <= maxX && y >= minY && y <= maxY
    }
}

/// Exact centroid accumulation for one physical region.
///
/// Centroid is the arithmetic mean of owned integer pixel coordinates
/// `(sumX / pixelCount, sumY / pixelCount)`. It is not the bounding-box
/// centre and not a pixel-centre (+0.5) offset. Intermediate values are not
/// rounded. Physical geometry vertices use a separate pixel-boundary
/// convention (`ge3.physical-geometry.v1`).
nonisolated struct GenerationEngine3PhysicalRegionCentroid: Sendable, Hashable {
    let sumX: Int64
    let sumY: Int64
    let pixelCount: UInt64

    var x: Double {
        Double(sumX) / Double(pixelCount)
    }

    var y: Double {
        Double(sumY) / Double(pixelCount)
    }
}

/// One half-open horizontal span of owned pixels on a single raster row.
///
/// Owns `x` in `[xStart, xEnd)` at row `y`. Spans are stored in raster order.
nonisolated struct GenerationEngine3PhysicalRegionSpan: Sendable, Hashable {
    let y: Int
    let xStart: Int
    let xEnd: Int

    var pixelCount: Int { xEnd - xStart }
}

/// Lineage binding from materialised physical regions to raster and palette.
///
/// Stores identity and dimension facts only. Does not copy raster storage.
nonisolated struct GenerationEngine3PhysicalRegionLineage: Sendable, Hashable {
    let sourceIdentity: GenerationEngine3SourceIdentity
    let rasterPolicy: GenerationEngine3RasterInterpretationPolicy
    let palettePolicy: GenerationEngine3PhysicalPalettePolicy
    let palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity
    let decoderImplementationIdentity: String
    let sourceColourInterpretation: GenerationEngine3SourceColourInterpretation
    let width: Int
    let height: Int
    let pixelCount: Int
    let encodedByteCount: Int
}

/// Authoritative row-major physical region-label map.
///
/// Index is `y * width + x`. Label `0` is uncovered. Labels `1...regionCount`
/// identify regions in the materialised collection order. Every owned pixel
/// maps to exactly one region.
nonisolated struct GenerationEngine3PhysicalRegionLabelMap: Sendable, Hashable {
    let width: Int
    let height: Int
    private let labels: [UInt32]

    var pixelCount: Int { labels.count }

    /// Row-major label storage for package serialisation. Not a second membership authority.
    var rowMajorLabels: [UInt32] { labels }

    init(width: Int, height: Int, labels: [UInt32]) throws {
        let expectedCount = width.multipliedReportingOverflow(by: height)
        guard width > 0, height > 0,
              !expectedCount.overflow,
              labels.count == expectedCount.partialValue
        else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .invalidRasterValues,
                detail: "Physical region label map dimensions and row-major storage count are inconsistent."
            )
        }
        self.width = width
        self.height = height
        self.labels = labels
    }

    func label(x: Int, y: Int) throws -> UInt32 {
        try labels[pixelIndex(x: x, y: y)]
    }

    func label(pixelIndex index: Int) throws -> UInt32 {
        guard labels.indices.contains(index) else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .invalidRasterValues,
                detail: "Physical region label map pixel index is out of bounds."
            )
        }
        return labels[index]
    }

    func pixelIndex(x: Int, y: Int) throws -> Int {
        guard x >= 0, y >= 0, x < width, y < height else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .invalidRasterValues,
                detail: "Physical region label map coordinates are out of bounds."
            )
        }
        let (rowOffset, overflow) = y.multipliedReportingOverflow(by: width)
        guard !overflow else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .unsatisfiableConstraints,
                detail: "Physical region label map row-major index overflowed."
            )
        }
        let (index, additionOverflow) = rowOffset.addingReportingOverflow(x)
        guard !additionOverflow, labels.indices.contains(index) else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .invalidRasterValues,
                detail: "Physical region label map row-major index is invalid."
            )
        }
        return index
    }
}

/// One immutable physical region: exact pixel ownership plus derived measures.
nonisolated struct GenerationEngine3PhysicalRegion: Sendable, Hashable {
    let identity: GenerationEngine3PhysicalRegionIdentity
    let label: UInt32
    let colourIdentity: GenerationEngine3PhysicalColourIdentity
    let paintNumber: Int
    let pixelCount: UInt64
    let bounds: GenerationEngine3PhysicalRegionBounds
    let centroid: GenerationEngine3PhysicalRegionCentroid
    let spans: [GenerationEngine3PhysicalRegionSpan]
    let rasterWidth: Int
    let rasterHeight: Int
    let lineage: GenerationEngine3PhysicalRegionLineage
}

/// Immutable physical region set produced from one physical raster and palette.
nonisolated struct GenerationEngine3PhysicalRegions: Sendable, Hashable {
    let policy: GenerationEngine3PhysicalRegionPolicy
    let passIdentity: GenerationEngine3PhysicalRegionPassIdentity
    let runIdentity: GenerationEngine3RunIdentity
    let configurationIdentity: GenerationEngine3ConfigurationIdentity
    let lineage: GenerationEngine3PhysicalRegionLineage
    let regions: [GenerationEngine3PhysicalRegion]
    let labelMap: GenerationEngine3PhysicalRegionLabelMap

    var regionCount: Int { regions.count }

    func region(label: UInt32) -> GenerationEngine3PhysicalRegion? {
        guard label > 0, let index = Int(exactly: label), index <= regions.count else {
            return nil
        }
        return regions[index - 1]
    }

    func region(
        identity: GenerationEngine3PhysicalRegionIdentity
    ) -> GenerationEngine3PhysicalRegion? {
        regions.first { $0.identity == identity }
    }

    /// Every region of `colourIdentity`, including disconnected components.
    ///
    /// Order is `GenerationEngine3PhysicalRegionIdentity`, not collection order.
    /// A region whose colour field and region-identity colour disagree is
    /// rejected. It is not omitted from the result. Does not copy spans or the
    /// label map into another store, and does not modify this collection.
    func regions(
        matching colourIdentity: GenerationEngine3PhysicalColourIdentity
    ) throws -> [GenerationEngine3PhysicalRegion] {
        for region in regions where region.colourIdentity != region.identity.colourIdentity {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .unsatisfiableConstraints,
                detail: "Physical region colour field does not match its region identity."
            )
        }
        return regions
            .filter { $0.colourIdentity == colourIdentity }
            .sorted { $0.identity < $1.identity }
    }

    func region(x: Int, y: Int) throws -> GenerationEngine3PhysicalRegion? {
        try self.region(label: labelMap.label(x: x, y: y))
    }
}
