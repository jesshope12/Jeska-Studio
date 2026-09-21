//
//  GenerationEngine3PhysicalGeometryMaterializer.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Physical Geometry Materialization.
//
//  Derives ordered contour geometry from E3.66 physical region membership.
//  Physical Region remains the pixel-ownership authority. This does not
//  replace semantic Geometry Refinement, simplify boundaries, place labels,
//  or promote Engine 1 / export / preview contours.
//

import Foundation

/// Fail-closed request for one Physical Geometry Materialization pass.
nonisolated struct GenerationEngine3PhysicalGeometryRequest: Sendable {
    let physicalRegions: GenerationEngine3PhysicalRegions?
    let decodedSource: GenerationEngine3DecodedSourceAuthority?
    let physicalPalette: GenerationEngine3PhysicalPalette?
    let runIdentity: GenerationEngine3RunIdentity?
    let configurationIdentity: GenerationEngine3ConfigurationIdentity?
    let passIdentity: GenerationEngine3PhysicalGeometryPassIdentity?
    let geometryPolicy: GenerationEngine3PhysicalGeometryPolicy?

    init(
        physicalRegions: GenerationEngine3PhysicalRegions?,
        decodedSource: GenerationEngine3DecodedSourceAuthority? = nil,
        physicalPalette: GenerationEngine3PhysicalPalette? = nil,
        runIdentity: GenerationEngine3RunIdentity?,
        configurationIdentity: GenerationEngine3ConfigurationIdentity?,
        passIdentity: GenerationEngine3PhysicalGeometryPassIdentity?,
        geometryPolicy: GenerationEngine3PhysicalGeometryPolicy? = .physicalGeometryV1
    ) {
        self.physicalRegions = physicalRegions
        self.decodedSource = decodedSource
        self.physicalPalette = physicalPalette
        self.runIdentity = runIdentity
        self.configurationIdentity = configurationIdentity
        self.passIdentity = passIdentity
        self.geometryPolicy = geometryPolicy
    }
}

/// Physical Geometry Materialization entrypoint.
///
/// Algorithm (`ge3.physical-geometry.v1`):
/// 1. Bind the physical region collection; fail closed on missing authority
///    or lineage mismatch. Region membership is not mutated.
/// 2. Scan the authoritative label map once. For each owned pixel, emit a
///    directed crack edge for every orthogonally exposed side.
/// 3. An edge is exposed when the orthogonal neighbour is outside the raster
///    or belongs to a different physical region. Diagonals are ignored.
/// 4. Edges are oriented clockwise around the owned pixel so the region
///    interior lies to the right in raster coordinates (+Y down).
/// 5. Link unused edges into closed contours. At a degree-4 saddle, take the
///    right-most unused turn (right-hand rule), then straight, then left,
///    then reverse; break remaining ties by successor vertex `(y, x)`.
/// 6. Classify rings by signed shoelace area: positive = outer, negative = hole.
/// 7. Rotate each ring so the lexicographically smallest vertex `(y, x)` is
///    first. Order outers then holes, each by vertex sequence.
/// 8. Exact crack vertices are kept. No simplification is applied.
/// 9. Bind each geometry to its region and derive bounds from vertices.
/// 10. Authoritative collection validate() enforces closed rings, winding,
///     canonical starts, self-intersection, hole association, identity,
///     and lineage. Construction does not repeat contour validation.
/// 11. Region membership is not re-validated when the caller supplies a
///     `GenerationEngine3ValidatedPhysicalRegions` produced by region
///     materialization. Unvalidated collections still fail closed.
///
/// This is derived geometry. It is not Region Design, not semantic Geometry
/// Refinement, and not Engine 1 / export / preview contours.
nonisolated enum GenerationEngine3PhysicalGeometryMaterializer {
    static func materialize(
        from physicalRegions: GenerationEngine3PhysicalRegions,
        decodedSource: GenerationEngine3DecodedSourceAuthority? = nil,
        physicalPalette: GenerationEngine3PhysicalPalette? = nil,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        passIdentity: GenerationEngine3PhysicalGeometryPassIdentity,
        geometryPolicy: GenerationEngine3PhysicalGeometryPolicy = .physicalGeometryV1
    ) throws -> GenerationEngine3PhysicalGeometries {
        try materialize(
            request: GenerationEngine3PhysicalGeometryRequest(
                physicalRegions: physicalRegions,
                decodedSource: decodedSource,
                physicalPalette: physicalPalette,
                runIdentity: runIdentity,
                configurationIdentity: configurationIdentity,
                passIdentity: passIdentity,
                geometryPolicy: geometryPolicy
            )
        )
    }

    static func materialize(
        from physicalRegions: GenerationEngine3ValidatedPhysicalRegions,
        decodedSource: GenerationEngine3DecodedSourceAuthority? = nil,
        physicalPalette: GenerationEngine3PhysicalPalette? = nil,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        passIdentity: GenerationEngine3PhysicalGeometryPassIdentity,
        geometryPolicy: GenerationEngine3PhysicalGeometryPolicy = .physicalGeometryV1
    ) throws -> GenerationEngine3PhysicalGeometries {
        try materialize(
            request: GenerationEngine3PhysicalGeometryRequest(
                physicalRegions: physicalRegions.regions,
                decodedSource: decodedSource,
                physicalPalette: physicalPalette,
                runIdentity: runIdentity,
                configurationIdentity: configurationIdentity,
                passIdentity: passIdentity,
                geometryPolicy: geometryPolicy
            ),
            regionMembership: physicalRegions
        )
    }

    static func materialize(
        request: GenerationEngine3PhysicalGeometryRequest
    ) throws -> GenerationEngine3PhysicalGeometries {
        try materialize(request: request, regionMembership: nil)
    }

    private static func materialize(
        request: GenerationEngine3PhysicalGeometryRequest,
        regionMembership: GenerationEngine3ValidatedPhysicalRegions?
    ) throws -> GenerationEngine3PhysicalGeometries {
        let policy = try requirePolicy(request.geometryPolicy)
        guard let regions = request.physicalRegions else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingPhysicalRegions,
                detail: "Physical geometry materialization requires physical region authority."
            )
        }
        guard let runIdentity = request.runIdentity,
              let passIdentity = request.passIdentity
        else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingLineage,
                detail: "Physical geometry materialization requires run and pass lineage."
            )
        }
        guard let configurationIdentity = request.configurationIdentity else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingConfiguration,
                detail: "Physical geometry materialization requires configuration identity."
            )
        }
        guard passIdentity != GenerationEngine3PhysicalGeometryPassIdentity("") else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingLineage,
                detail: "Physical geometry materialization requires a non-empty physical geometry pass identity."
            )
        }

        #if DEBUG
        GenerationEngine3PhysicalGeometryProbe.reset()
        GenerationEngine3PhysicalGeometryProbe.recordInput(
            width: regions.lineage.width,
            height: regions.lineage.height,
            pixelCount: regions.lineage.pixelCount,
            regionCount: regions.regionCount,
            paletteSize: request.physicalPalette?.colourCount ?? 0
        )
        GenerationEngine3StudioStageLog.geometryNote(
            GenerationEngine3PhysicalGeometryProbe.inputSnapshot()
        )
        #endif

        try GenerationEngine3StudioStageLog.geometrySubstage("validateBinding") {
            try validateBinding(
                regions: regions,
                decodedSource: request.decodedSource,
                physicalPalette: request.physicalPalette,
                runIdentity: runIdentity,
                configurationIdentity: configurationIdentity
            )
        }

        try GenerationEngine3StudioStageLog.geometrySubstage("validateRegions") {
            guard regionMembership == nil else { return }
            do {
                try GenerationEngine3PhysicalRegionMaterializer.validate(
                    regions,
                    palette: request.physicalPalette
                )
            } catch {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .invalidMembership,
                    detail: "Physical geometry materialization requires valid physical region membership."
                )
            }
        }
        #if DEBUG
        if regionMembership != nil {
            GenerationEngine3StudioStageLog.geometryNote(
                "validateRegions skipped | membership already validated by Physical Region Materialization"
            )
        }
        #endif

        let lineage = GenerationEngine3PhysicalGeometryLineage(
            sourceIdentity: regions.lineage.sourceIdentity,
            rasterPolicy: regions.lineage.rasterPolicy,
            palettePolicy: regions.lineage.palettePolicy,
            palettePassIdentity: regions.lineage.palettePassIdentity,
            regionPolicy: regions.policy,
            regionPassIdentity: regions.passIdentity,
            decoderImplementationIdentity: regions.lineage.decoderImplementationIdentity,
            sourceColourInterpretation: regions.lineage.sourceColourInterpretation,
            width: regions.lineage.width,
            height: regions.lineage.height,
            pixelCount: regions.lineage.pixelCount,
            encodedByteCount: regions.lineage.encodedByteCount
        )

        let edgesByLabel = try GenerationEngine3StudioStageLog.geometrySubstage(
            "collectExposedEdges"
        ) {
            try collectExposedEdges(from: regions)
        }
        #if DEBUG
        GenerationEngine3PhysicalGeometryProbe.recordEdgeBuckets(
            bucketCount: edgesByLabel.count,
            totalEdges: edgesByLabel.reduce(0) { $0 + $1.count },
            maxEdges: edgesByLabel.map(\.count).max() ?? 0,
            emptyBuckets: edgesByLabel.dropFirst().filter(\.isEmpty).count
        )
        GenerationEngine3StudioStageLog.geometryNote(
            GenerationEngine3PhysicalGeometryProbe.edgeSnapshot()
        )
        #endif

        let geometries = try GenerationEngine3StudioStageLog.geometrySubstage(
            "materializePerRegion"
        ) {
            var geometries: [GenerationEngine3PhysicalGeometry] = []
            geometries.reserveCapacity(regions.regionCount)

            for region in regions.regions {
                let geometry = try materializeGeometry(
                    for: region,
                    edges: edgesByLabel[Int(region.label)],
                    policy: policy,
                    lineage: lineage
                )
                geometries.append(geometry)
            }
            return geometries
        }

        let result = GenerationEngine3PhysicalGeometries(
            policy: policy,
            passIdentity: passIdentity,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            lineage: lineage,
            geometries: geometries
        )
        try GenerationEngine3StudioStageLog.geometrySubstage("validateGeometries") {
            try validate(result, regions: regions)
        }
        #if DEBUG
        GenerationEngine3StudioStageLog.geometryNote(
            GenerationEngine3PhysicalGeometryProbe.snapshot()
        )
        #endif
        return result
    }

    /// Invariant check for a physical geometry collection.
    ///
    /// Used by materialization and by tests that inject invalid geometry.
    static func validate(
        _ geometries: GenerationEngine3PhysicalGeometries,
        regions: GenerationEngine3PhysicalRegions? = nil
    ) throws {
        guard geometries.policy == .physicalGeometryV1 else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .unsatisfiableConstraints,
                detail: "Physical geometry validation requires ge3.physical-geometry.v1."
            )
        }
        guard geometries.passIdentity != GenerationEngine3PhysicalGeometryPassIdentity("") else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingLineage,
                detail: "Physical geometry validation requires a non-empty geometry pass identity."
            )
        }

        let width = geometries.lineage.width
        let height = geometries.lineage.height
        guard width > 0, height > 0 else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .invalidRasterValues,
                detail: "Physical geometry raster dimensions must be positive."
            )
        }

        if let regions {
            guard regions.regionCount == geometries.geometryCount else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical geometry count must match the bound physical region count."
                )
            }
            guard regions.runIdentity == geometries.runIdentity,
                  regions.configurationIdentity == geometries.configurationIdentity
            else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .lineageMismatch,
                    detail: "Physical geometry run or configuration identity does not match physical regions."
                )
            }
            guard regions.lineage.sourceIdentity == geometries.lineage.sourceIdentity,
                  regions.lineage.rasterPolicy == geometries.lineage.rasterPolicy,
                  regions.lineage.palettePolicy == geometries.lineage.palettePolicy,
                  regions.lineage.palettePassIdentity == geometries.lineage.palettePassIdentity,
                  regions.policy == geometries.lineage.regionPolicy,
                  regions.passIdentity == geometries.lineage.regionPassIdentity,
                  regions.lineage.width == width,
                  regions.lineage.height == height,
                  regions.lineage.pixelCount == geometries.lineage.pixelCount,
                  regions.lineage.encodedByteCount == geometries.lineage.encodedByteCount
            else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .lineageMismatch,
                    detail: "Physical geometry lineage does not match physical region lineage."
                )
            }
        }

        var seenIdentities: Set<GenerationEngine3PhysicalGeometryIdentity> = []
        seenIdentities.reserveCapacity(geometries.geometries.count)
        var seenRegionIdentities: Set<GenerationEngine3PhysicalRegionIdentity> = []

        for (offset, geometry) in geometries.geometries.enumerated() {
            guard geometry.lineage == geometries.lineage else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .lineageMismatch,
                    detail: "Physical geometry lineage does not match collection lineage."
                )
            }
            guard geometry.rasterWidth == width, geometry.rasterHeight == height else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .lineageMismatch,
                    detail: "Physical geometry raster dimensions do not match collection lineage."
                )
            }
            guard geometry.identity.geometryPolicyIdentifier == geometries.policy.identifier,
                  geometry.identity.regionIdentity == geometry.regionIdentity
            else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical geometry identity is not bound to its physical region and policy."
                )
            }
            guard seenIdentities.insert(geometry.identity).inserted else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical geometry identities must be unique."
                )
            }
            guard seenRegionIdentities.insert(geometry.regionIdentity).inserted else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical geometry must bind to exactly one physical region each."
                )
            }
            if let regions {
                guard offset < regions.regions.count else {
                    throw GenerationEngine3ContractError.physicalGeometryFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical geometry has no corresponding physical region."
                    )
                }
                let region = regions.regions[offset]
                guard geometry.regionIdentity == region.identity,
                      geometry.regionLabel == region.label
                else {
                    throw GenerationEngine3ContractError.physicalGeometryFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical geometry is not bound to the corresponding physical region."
                    )
                }
            }
            try validateGeometry(geometry, width: width, height: height)
        }
    }

    // MARK: - Request gates

    private static func requirePolicy(
        _ policy: GenerationEngine3PhysicalGeometryPolicy?
    ) throws -> GenerationEngine3PhysicalGeometryPolicy {
        guard let policy else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingPolicyIdentity,
                detail: "Physical geometry materialization requires an explicit geometry policy identity."
            )
        }
        guard policy == .physicalGeometryV1 else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .unsatisfiableConstraints,
                detail: "Physical geometry materialization requires ge3.physical-geometry.v1."
            )
        }
        return policy
    }

    private static func validateBinding(
        regions: GenerationEngine3PhysicalRegions,
        decodedSource: GenerationEngine3DecodedSourceAuthority?,
        physicalPalette: GenerationEngine3PhysicalPalette?,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity
    ) throws {
        guard regions.policy == .physicalRegionsV1 else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .unsatisfiableConstraints,
                detail: "Physical geometry materialization requires ge3.physical-regions.v1."
            )
        }
        guard regions.lineage.rasterPolicy == .physicalRasterV1 else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .unsatisfiableConstraints,
                detail: "Physical geometry materialization requires ge3.physical-raster.v1 lineage."
            )
        }
        guard regions.lineage.palettePolicy == .physicalPaletteV1 else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .unsatisfiableConstraints,
                detail: "Physical geometry materialization requires ge3.physical-palette.v1 lineage."
            )
        }
        guard regions.runIdentity == runIdentity else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .lineageMismatch,
                detail: "Physical region run identity does not match the geometry materialization run."
            )
        }
        guard regions.configurationIdentity == configurationIdentity else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .lineageMismatch,
                detail: "Physical region configuration identity does not match the geometry materialization configuration."
            )
        }
        guard regions.lineage.width == regions.labelMap.width,
              regions.lineage.height == regions.labelMap.height,
              regions.lineage.width > 0,
              regions.lineage.height > 0
        else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .invalidRasterValues,
                detail: "Physical geometry raster dimensions do not match the region label map."
            )
        }

        if let decodedSource {
            let raster = decodedSource.raster
            guard decodedSource.sourceIdentity == regions.lineage.sourceIdentity,
                  decodedSource.interpretationPolicy == regions.lineage.rasterPolicy,
                  decodedSource.decoderImplementationIdentity == regions.lineage.decoderImplementationIdentity,
                  decodedSource.sourceColourInterpretation == regions.lineage.sourceColourInterpretation,
                  raster.width == regions.lineage.width,
                  raster.height == regions.lineage.height,
                  raster.pixelCount == regions.lineage.pixelCount,
                  decodedSource.encodedSourceSnapshot.encodedByteCount == regions.lineage.encodedByteCount
            else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .lineageMismatch,
                    detail: "Physical geometry raster lineage does not match physical region lineage."
                )
            }
        }

        if let physicalPalette {
            guard physicalPalette.policy == regions.lineage.palettePolicy,
                  physicalPalette.passIdentity == regions.lineage.palettePassIdentity,
                  physicalPalette.runIdentity == regions.runIdentity,
                  physicalPalette.configurationIdentity == regions.configurationIdentity
            else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .lineageMismatch,
                    detail: "Physical geometry palette lineage does not match physical region lineage."
                )
            }
            let binding = physicalPalette.rasterBinding
            guard binding.sourceIdentity == regions.lineage.sourceIdentity,
                  binding.interpretationPolicy == regions.lineage.rasterPolicy,
                  binding.decoderImplementationIdentity == regions.lineage.decoderImplementationIdentity,
                  binding.sourceColourInterpretation == regions.lineage.sourceColourInterpretation,
                  binding.width == regions.lineage.width,
                  binding.height == regions.lineage.height,
                  binding.pixelCount == regions.lineage.pixelCount,
                  binding.encodedByteCount == regions.lineage.encodedByteCount
            else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .lineageMismatch,
                    detail: "Physical geometry palette raster binding does not match physical region lineage."
                )
            }
        }
    }

    // MARK: - Boundary extraction

    private static func collectExposedEdges(
        from regions: GenerationEngine3PhysicalRegions
    ) throws -> [[DirectedCrack]] {
        let width = regions.labelMap.width
        let height = regions.labelMap.height
        let regionCount = regions.regionCount
        #if DEBUG
        let allocateStarted = CFAbsoluteTimeGetCurrent()
        #endif
        var edgesByLabel = Array(
            repeating: [DirectedCrack](),
            count: regionCount + 1
        )
        #if DEBUG
        GenerationEngine3PhysicalGeometryProbe.addAllocateEdgeBucketsSeconds(
            CFAbsoluteTimeGetCurrent() - allocateStarted
        )
        let scanStarted = CFAbsoluteTimeGetCurrent()
        #endif

        for y in 0..<height {
            for x in 0..<width {
                let label = try regions.labelMap.label(x: x, y: y)
                guard label > 0, Int(label) <= regionCount else {
                    throw GenerationEngine3ContractError.physicalGeometryFailure(
                        .invalidMembership,
                        detail: "Physical geometry encountered a label map value that is not a physical region."
                    )
                }
                let index = Int(label)
                if try isExposed(regions: regions, x: x, y: y, dx: 0, dy: -1, label: label) {
                    edgesByLabel[index].append(
                        DirectedCrack(x0: x, y0: y, x1: x + 1, y1: y)
                    )
                }
                if try isExposed(regions: regions, x: x, y: y, dx: 1, dy: 0, label: label) {
                    edgesByLabel[index].append(
                        DirectedCrack(x0: x + 1, y0: y, x1: x + 1, y1: y + 1)
                    )
                }
                if try isExposed(regions: regions, x: x, y: y, dx: 0, dy: 1, label: label) {
                    edgesByLabel[index].append(
                        DirectedCrack(x0: x + 1, y0: y + 1, x1: x, y1: y + 1)
                    )
                }
                if try isExposed(regions: regions, x: x, y: y, dx: -1, dy: 0, label: label) {
                    edgesByLabel[index].append(
                        DirectedCrack(x0: x, y0: y + 1, x1: x, y1: y)
                    )
                }
            }
        }
        #if DEBUG
        GenerationEngine3PhysicalGeometryProbe.addScanExposedEdgesSeconds(
            CFAbsoluteTimeGetCurrent() - scanStarted
        )
        #endif
        return edgesByLabel
    }

    private static func isExposed(
        regions: GenerationEngine3PhysicalRegions,
        x: Int,
        y: Int,
        dx: Int,
        dy: Int,
        label: UInt32
    ) throws -> Bool {
        let nx = x + dx
        let ny = y + dy
        if nx < 0 || ny < 0 || nx >= regions.labelMap.width || ny >= regions.labelMap.height {
            return true
        }
        return try regions.labelMap.label(x: nx, y: ny) != label
    }

    // MARK: - Contour construction

    private static func materializeGeometry(
        for region: GenerationEngine3PhysicalRegion,
        edges: [DirectedCrack],
        policy: GenerationEngine3PhysicalGeometryPolicy,
        lineage: GenerationEngine3PhysicalGeometryLineage
    ) throws -> GenerationEngine3PhysicalGeometry {
        guard !edges.isEmpty else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingBoundary,
                detail: "A valid physical region produced no exposed boundary."
            )
        }

        #if DEBUG
        let traceStarted = CFAbsoluteTimeGetCurrent()
        #endif
        let contours = try traceContours(edges: edges)
        #if DEBUG
        GenerationEngine3PhysicalGeometryProbe.addTraceSeconds(
            CFAbsoluteTimeGetCurrent() - traceStarted
        )
        let orderStarted = CFAbsoluteTimeGetCurrent()
        #endif
        let ordered = try orderContours(contours)
        #if DEBUG
        GenerationEngine3PhysicalGeometryProbe.addOrderSeconds(
            CFAbsoluteTimeGetCurrent() - orderStarted
        )
        let boundsStarted = CFAbsoluteTimeGetCurrent()
        #endif

        let bounds = try geometryBounds(
            contours: ordered,
            region: region,
            width: lineage.width,
            height: lineage.height
        )
        #if DEBUG
        GenerationEngine3PhysicalGeometryProbe.addBoundsSeconds(
            CFAbsoluteTimeGetCurrent() - boundsStarted
        )
        GenerationEngine3PhysicalGeometryProbe.recordRegionGeometry(
            pixelCount: region.pixelCount,
            edgeCount: edges.count,
            contourCount: ordered.count,
            vertexCount: ordered.reduce(0) { $0 + $1.vertices.count },
            holeCount: ordered.filter { $0.kind == .hole }.count
        )
        #endif

        return GenerationEngine3PhysicalGeometry(
            identity: GenerationEngine3PhysicalGeometryIdentity(
                geometryPolicyIdentifier: policy.identifier,
                regionIdentity: region.identity
            ),
            regionIdentity: region.identity,
            regionLabel: region.label,
            contours: ordered,
            bounds: bounds,
            rasterWidth: lineage.width,
            rasterHeight: lineage.height,
            lineage: lineage,
            validity: .validated
        )
    }

    private static func traceContours(
        edges: [DirectedCrack]
    ) throws -> [TracedRing] {
        #if DEBUG
        let outgoingStarted = CFAbsoluteTimeGetCurrent()
        #endif
        var outgoing: [GenerationEngine3PhysicalGeometryVertex: [GenerationEngine3PhysicalGeometryVertex]] = [:]
        outgoing.reserveCapacity(edges.count)
        for edge in edges {
            outgoing[edge.start, default: []].append(edge.end)
        }
        #if DEBUG
        GenerationEngine3PhysicalGeometryProbe.addOutgoingSeconds(
            CFAbsoluteTimeGetCurrent() - outgoingStarted
        )
        #endif

        var used: Set<DirectedCrack> = []
        used.reserveCapacity(edges.count)
        #if DEBUG
        let sortStarted = CFAbsoluteTimeGetCurrent()
        #endif
        let startOrder = edges.sorted()
        #if DEBUG
        GenerationEngine3PhysicalGeometryProbe.addEdgeSortSeconds(
            CFAbsoluteTimeGetCurrent() - sortStarted
        )
        let walkStarted = CFAbsoluteTimeGetCurrent()
        #endif
        var rings: [TracedRing] = []

        for startEdge in startOrder {
            if used.contains(startEdge) { continue }
            let ring = try walkRing(
                startEdge: startEdge,
                outgoing: outgoing,
                used: &used,
                edgeCount: edges.count
            )
            rings.append(ring)
        }
        #if DEBUG
        GenerationEngine3PhysicalGeometryProbe.addWalkSeconds(
            CFAbsoluteTimeGetCurrent() - walkStarted
        )
        #endif

        guard used.count == edges.count else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .contradictoryTopology,
                detail: "Physical geometry contour tracing left unused boundary edges."
            )
        }
        return rings
    }

    private static func walkRing(
        startEdge: DirectedCrack,
        outgoing: [GenerationEngine3PhysicalGeometryVertex: [GenerationEngine3PhysicalGeometryVertex]],
        used: inout Set<DirectedCrack>,
        edgeCount: Int
    ) throws -> TracedRing {
        used.insert(startEdge)
        var vertices = [startEdge.start, startEdge.end]
        var current = startEdge.end
        var incoming = try cardinal(from: startEdge.start, to: startEdge.end)
        let origin = startEdge.start
        var guardCount = 0
        let limit = edgeCount + 2

        while current != origin {
            guardCount += 1
            guard guardCount <= limit else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .contradictoryTopology,
                    detail: "Physical geometry contour tracing failed to close deterministically."
                )
            }
            let candidates = (outgoing[current] ?? []).filter { successor in
                !used.contains(DirectedCrack(start: current, end: successor))
            }
            let next = try chooseSuccessor(
                from: current,
                incoming: incoming,
                candidates: candidates
            )
            let edge = DirectedCrack(start: current, end: next)
            used.insert(edge)
            incoming = try cardinal(from: current, to: next)
            current = next
            if current != origin {
                vertices.append(current)
            }
        }

        guard vertices.count >= 4 else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingBoundary,
                detail: "Physical geometry produced a degenerate contour."
            )
        }
        let rotated = try rotateToCanonicalStart(vertices)
        let twiceArea = try signedTwiceArea(rotated)
        guard twiceArea != 0 else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .contradictoryTopology,
                detail: "Physical geometry produced a zero-area contour."
            )
        }
        let kind: GenerationEngine3PhysicalGeometryRingKind = twiceArea > 0 ? .outer : .hole
        return TracedRing(kind: kind, vertices: rotated, twiceArea: twiceArea)
    }

    /// Degree-4 saddle rule: keep the region interior on the right by preferring
    /// the right-most unused turn, then straight, then left, then reverse.
    /// Remaining ties use successor vertex order `(y, x)`. Dictionary order is
    /// never used.
    private static func chooseSuccessor(
        from current: GenerationEngine3PhysicalGeometryVertex,
        incoming: Cardinal,
        candidates: [GenerationEngine3PhysicalGeometryVertex]
    ) throws -> GenerationEngine3PhysicalGeometryVertex {
        guard !candidates.isEmpty else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .contradictoryTopology,
                detail: "Physical geometry contour tracing encountered a vertex with no unused successor."
            )
        }
        if candidates.count == 1 {
            return candidates[0]
        }
        var best = candidates[0]
        var bestRank = turnRank(
            incoming: incoming,
            outgoing: try cardinal(from: current, to: best)
        )
        for index in 1..<candidates.count {
            let candidate = candidates[index]
            let rank = turnRank(
                incoming: incoming,
                outgoing: try cardinal(from: current, to: candidate)
            )
            if rank < bestRank || (rank == bestRank && candidate < best) {
                best = candidate
                bestRank = rank
            }
        }
        return best
    }

    private static func rotateToCanonicalStart(
        _ vertices: [GenerationEngine3PhysicalGeometryVertex]
    ) throws -> [GenerationEngine3PhysicalGeometryVertex] {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer {
            GenerationEngine3PhysicalGeometryProbe.addRotateSeconds(
                CFAbsoluteTimeGetCurrent() - started
            )
        }
        #endif
        guard let minimum = vertices.min() else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingBoundary,
                detail: "Physical geometry contour has no vertices."
            )
        }
        var bestIndex = 0
        var found = false
        for (index, vertex) in vertices.enumerated() {
            guard vertex == minimum else { continue }
            if !found {
                bestIndex = index
                found = true
                continue
            }
            let currentNext = vertices[(bestIndex + 1) % vertices.count]
            let candidateNext = vertices[(index + 1) % vertices.count]
            if candidateNext < currentNext {
                bestIndex = index
            } else if candidateNext == currentNext {
                let currentPrev = vertices[(bestIndex + vertices.count - 1) % vertices.count]
                let candidatePrev = vertices[(index + vertices.count - 1) % vertices.count]
                if candidatePrev < currentPrev {
                    bestIndex = index
                }
            }
        }
        if bestIndex == 0 { return vertices }
        return Array(vertices[bestIndex...]) + Array(vertices[..<bestIndex])
    }

    private static func orderContours(
        _ rings: [TracedRing]
    ) throws -> [GenerationEngine3PhysicalGeometryContour] {
        let outers = rings.filter { $0.kind == .outer }.sorted(by: ringLess)
        let holes = rings.filter { $0.kind == .hole }.sorted(by: ringLess)
        guard !outers.isEmpty else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingBoundary,
                detail: "Physical geometry produced no outer contour."
            )
        }
        return (outers + holes).map {
            GenerationEngine3PhysicalGeometryContour(kind: $0.kind, vertices: $0.vertices)
        }
    }

    private static func ringLess(_ lhs: TracedRing, _ rhs: TracedRing) -> Bool {
        let left = lhs.vertices
        let right = rhs.vertices
        let count = min(left.count, right.count)
        for index in 0..<count {
            if left[index] != right[index] {
                return left[index] < right[index]
            }
        }
        return left.count < right.count
    }

    // MARK: - Geometry validation

    private static func validateGeometry(
        _ geometry: GenerationEngine3PhysicalGeometry,
        width: Int,
        height: Int
    ) throws {
        guard geometry.validity == .validated else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .unsatisfiableConstraints,
                detail: "Physical geometry validity record is not the validated contract record."
            )
        }
        guard !geometry.contours.isEmpty else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingBoundary,
                detail: "Physical geometry has no contours."
            )
        }
        #if DEBUG
        let collectionValidateStarted = CFAbsoluteTimeGetCurrent()
        #endif
        try validateContours(geometry.contours, width: width, height: height)
        #if DEBUG
        GenerationEngine3PhysicalGeometryProbe.addCollectionValidateSeconds(
            CFAbsoluteTimeGetCurrent() - collectionValidateStarted
        )
        #endif
        for vertex in geometry.contours.flatMap(\.vertices) {
            guard geometry.bounds.contains(vertex) else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical geometry vertex lies outside stored geometry bounds."
                )
            }
        }
    }

    private static func validateContours(
        _ contours: [GenerationEngine3PhysicalGeometryContour],
        width: Int,
        height: Int
    ) throws {
        var sawOuter = false
        var holeInteriorPoints: [(Double, Double)] = []
        var outerRings: [[GenerationEngine3PhysicalGeometryVertex]] = []
        var undirectedEdges: Set<UndirectedCrack> = []

        var expectedKind: GenerationEngine3PhysicalGeometryRingKind = .outer
        for contour in contours {
            if contour.kind == .outer {
                guard expectedKind == .outer else {
                    throw GenerationEngine3ContractError.physicalGeometryFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical geometry outer contours must precede holes."
                    )
                }
                sawOuter = true
            } else {
                expectedKind = .hole
            }

            #if DEBUG
            let closedRingStarted = CFAbsoluteTimeGetCurrent()
            #endif
            try validateClosedRing(contour.vertices, width: width, height: height)
            #if DEBUG
            GenerationEngine3PhysicalGeometryProbe.addClosedRingSeconds(
                CFAbsoluteTimeGetCurrent() - closedRingStarted
            )
            #endif
            let twiceArea = try signedTwiceArea(contour.vertices)
            switch contour.kind {
            case .outer:
                guard twiceArea > 0 else {
                    throw GenerationEngine3ContractError.physicalGeometryFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical geometry outer contour winding does not match interior-on-right."
                    )
                }
                outerRings.append(contour.vertices)
            case .hole:
                guard twiceArea < 0 else {
                    throw GenerationEngine3ContractError.physicalGeometryFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical geometry hole contour winding does not match interior-on-right."
                    )
                }
                holeInteriorPoints.append(try vertexCentroid(contour.vertices))
            }

            let canonical = try rotateToCanonicalStart(contour.vertices)
            guard canonical == contour.vertices else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical geometry contour start vertex is not the canonical (y, x) minimum."
                )
            }

            try rejectSelfIntersection(contour.vertices)

            var ringEdges: [UndirectedCrack] = []
            ringEdges.reserveCapacity(contour.vertices.count)
            for index in 0..<contour.vertices.count {
                let start = contour.vertices[index]
                let end = contour.vertices[(index + 1) % contour.vertices.count]
                let key = UndirectedCrack(start, end)
                guard undirectedEdges.insert(key).inserted else {
                    throw GenerationEngine3ContractError.physicalGeometryFailure(
                        .selfIntersection,
                        detail: "Physical geometry contours share a boundary edge."
                    )
                }
                ringEdges.append(key)
            }
        }

        guard sawOuter else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingBoundary,
                detail: "Physical geometry has no outer contour."
            )
        }

        for point in holeInteriorPoints {
            #if DEBUG
            let holeStarted = CFAbsoluteTimeGetCurrent()
            #endif
            let contained = outerRings.contains { ring in
                pointInRing(point.0, point.1, vertices: ring)
            }
            #if DEBUG
            GenerationEngine3PhysicalGeometryProbe.addHoleAssociationSeconds(
                CFAbsoluteTimeGetCurrent() - holeStarted
            )
            #endif
            guard contained else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .contradictoryTopology,
                    detail: "Physical geometry hole is not associated with an outer contour of the same region."
                )
            }
        }

        try rejectCrossContourIntersection(contours)
    }

    private static func validateClosedRing(
        _ vertices: [GenerationEngine3PhysicalGeometryVertex],
        width: Int,
        height: Int
    ) throws {
        guard vertices.count >= 4 else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingBoundary,
                detail: "Physical geometry contour must contain at least four vertices."
            )
        }
        var seen = Set<GenerationEngine3PhysicalGeometryVertex>()
        seen.reserveCapacity(vertices.count)
        for (index, vertex) in vertices.enumerated() {
            guard vertex.x >= 0, vertex.y >= 0, vertex.x <= width, vertex.y <= height else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical geometry vertex lies outside the raster dual grid."
                )
            }
            let next = vertices[(index + 1) % vertices.count]
            guard Cardinal.of(from: vertex, to: next) != nil else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .contradictoryTopology,
                    detail: "Physical geometry contour edge is not a unit orthogonal crack."
                )
            }
            // A pinch may repeat a vertex, but consecutive vertices must differ.
            guard vertex != next else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .contradictoryTopology,
                    detail: "Physical geometry contour contains a zero-length edge."
                )
            }
            _ = seen.insert(vertex)
        }
        guard seen.count >= 3 else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .contradictoryTopology,
                detail: "Physical geometry contour does not close over distinct vertices."
            )
        }
    }

    private static func geometryBounds(
        contours: [GenerationEngine3PhysicalGeometryContour],
        region: GenerationEngine3PhysicalRegion,
        width: Int,
        height: Int
    ) throws -> GenerationEngine3PhysicalGeometryBounds {
        let vertices = contours.flatMap(\.vertices)
        guard let first = vertices.first else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .missingBoundary,
                detail: "Physical geometry has no vertices from which to derive bounds."
            )
        }
        var minX = first.x
        var minY = first.y
        var maxX = first.x
        var maxY = first.y
        for vertex in vertices.dropFirst() {
            minX = min(minX, vertex.x)
            minY = min(minY, vertex.y)
            maxX = max(maxX, vertex.x)
            maxY = max(maxY, vertex.y)
        }
        let expected = GenerationEngine3PhysicalGeometryBounds(
            minX: region.bounds.minX,
            minY: region.bounds.minY,
            maxX: region.bounds.maxX + 1,
            maxY: region.bounds.maxY + 1
        )
        let bounds = GenerationEngine3PhysicalGeometryBounds(
            minX: minX,
            minY: minY,
            maxX: maxX,
            maxY: maxY
        )
        guard bounds == expected else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .unsatisfiableConstraints,
                detail: "Physical geometry bounds are inconsistent with physical region pixel bounds."
            )
        }
        guard bounds.minX >= 0, bounds.minY >= 0,
              bounds.maxX <= width, bounds.maxY <= height
        else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .unsatisfiableConstraints,
                detail: "Physical geometry bounds exceed the raster dual grid."
            )
        }
        return bounds
    }

    private static func rejectSelfIntersection(
        _ vertices: [GenerationEngine3PhysicalGeometryVertex]
    ) throws {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer {
            GenerationEngine3PhysicalGeometryProbe.addSelfIntersectionSeconds(
                CFAbsoluteTimeGetCurrent() - started
            )
        }
        #endif
        let count = vertices.count
        for i in 0..<count {
            let a1 = vertices[i]
            let a2 = vertices[(i + 1) % count]
            for j in (i + 1)..<count {
                let b1 = vertices[j]
                let b2 = vertices[(j + 1) % count]
                let adjacent = (j == i + 1) || (i == 0 && j == count - 1)
                if adjacent { continue }
                if properIntersection(a1, a2, b1, b2) {
                    throw GenerationEngine3ContractError.physicalGeometryFailure(
                        .selfIntersection,
                        detail: "Physical geometry contour is self-intersecting."
                    )
                }
            }
        }
    }

    private static func rejectCrossContourIntersection(
        _ contours: [GenerationEngine3PhysicalGeometryContour]
    ) throws {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer {
            GenerationEngine3PhysicalGeometryProbe.addCrossContourSeconds(
                CFAbsoluteTimeGetCurrent() - started
            )
        }
        #endif
        for i in 0..<contours.count {
            for j in (i + 1)..<contours.count {
                let left = contours[i].vertices
                let right = contours[j].vertices
                for a in 0..<left.count {
                    let a1 = left[a]
                    let a2 = left[(a + 1) % left.count]
                    for b in 0..<right.count {
                        let b1 = right[b]
                        let b2 = right[(b + 1) % right.count]
                        if properIntersection(a1, a2, b1, b2) {
                            throw GenerationEngine3ContractError.physicalGeometryFailure(
                                .selfIntersection,
                                detail: "Physical geometry contours of one region improperly intersect."
                            )
                        }
                    }
                }
            }
        }
    }

    // MARK: - Arithmetic

    private static func signedTwiceArea(
        _ vertices: [GenerationEngine3PhysicalGeometryVertex]
    ) throws -> Int64 {
        var sum: Int64 = 0
        for index in 0..<vertices.count {
            let current = vertices[index]
            let next = vertices[(index + 1) % vertices.count]
            let xi = Int64(current.x)
            let yi = Int64(current.y)
            let xj = Int64(next.x)
            let yj = Int64(next.y)
            let left = xi.multipliedReportingOverflow(by: yj)
            let right = xj.multipliedReportingOverflow(by: yi)
            guard !left.overflow, !right.overflow else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical geometry shoelace multiplication overflowed."
                )
            }
            let term = left.partialValue.subtractingReportingOverflow(right.partialValue)
            guard !term.overflow else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical geometry shoelace subtraction overflowed."
                )
            }
            let accumulated = sum.addingReportingOverflow(term.partialValue)
            guard !accumulated.overflow else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical geometry shoelace accumulation overflowed."
                )
            }
            sum = accumulated.partialValue
        }
        return sum
    }

    private static func vertexCentroid(
        _ vertices: [GenerationEngine3PhysicalGeometryVertex]
    ) throws -> (Double, Double) {
        var sumX: Int64 = 0
        var sumY: Int64 = 0
        for vertex in vertices {
            let x = sumX.addingReportingOverflow(Int64(vertex.x))
            let y = sumY.addingReportingOverflow(Int64(vertex.y))
            guard !x.overflow, !y.overflow else {
                throw GenerationEngine3ContractError.physicalGeometryFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical geometry centroid accumulation overflowed."
                )
            }
            sumX = x.partialValue
            sumY = y.partialValue
        }
        let count = Double(vertices.count)
        guard count > 0, sumX.isMultiple(of: 1) else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .unsatisfiableConstraints,
                detail: "Physical geometry hole centroid is not finite."
            )
        }
        let x = Double(sumX) / count
        let y = Double(sumY) / count
        guard x.isFinite, y.isFinite else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .unsatisfiableConstraints,
                detail: "Physical geometry produced a non-finite vertex value."
            )
        }
        return (x, y)
    }

    private static func pointInRing(
        _ px: Double,
        _ py: Double,
        vertices: [GenerationEngine3PhysicalGeometryVertex]
    ) -> Bool {
        var inside = false
        var j = vertices.count - 1
        for i in 0..<vertices.count {
            let xi = Double(vertices[i].x)
            let yi = Double(vertices[i].y)
            let xj = Double(vertices[j].x)
            let yj = Double(vertices[j].y)
            if (yi > py) != (yj > py) {
                let intersectX = (xj - xi) * (py - yi) / (yj - yi) + xi
                if px < intersectX {
                    inside.toggle()
                }
            }
            j = i
        }
        return inside
    }

    private static func properIntersection(
        _ a1: GenerationEngine3PhysicalGeometryVertex,
        _ a2: GenerationEngine3PhysicalGeometryVertex,
        _ b1: GenerationEngine3PhysicalGeometryVertex,
        _ b2: GenerationEngine3PhysicalGeometryVertex
    ) -> Bool {
        if a1 == b1 || a1 == b2 || a2 == b1 || a2 == b2 {
            return false
        }
        let o1 = orientation(a1, a2, b1)
        let o2 = orientation(a1, a2, b2)
        let o3 = orientation(b1, b2, a1)
        let o4 = orientation(b1, b2, a2)
        if o1 != 0, o2 != 0, o3 != 0, o4 != 0 {
            return o1 != o2 && o3 != o4
        }
        return collinearOverlap(a1, a2, b1, b2)
    }

    private static func orientation(
        _ p: GenerationEngine3PhysicalGeometryVertex,
        _ q: GenerationEngine3PhysicalGeometryVertex,
        _ r: GenerationEngine3PhysicalGeometryVertex
    ) -> Int {
        let px = Int64(p.x)
        let py = Int64(p.y)
        let qx = Int64(q.x)
        let qy = Int64(q.y)
        let rx = Int64(r.x)
        let ry = Int64(r.y)
        let left = (qy - py) * (rx - qx)
        let right = (qx - px) * (ry - qy)
        if left > right { return 1 }
        if left < right { return -1 }
        return 0
    }

    private static func collinearOverlap(
        _ a1: GenerationEngine3PhysicalGeometryVertex,
        _ a2: GenerationEngine3PhysicalGeometryVertex,
        _ b1: GenerationEngine3PhysicalGeometryVertex,
        _ b2: GenerationEngine3PhysicalGeometryVertex
    ) -> Bool {
        func onSegment(
            _ p: GenerationEngine3PhysicalGeometryVertex,
            _ q: GenerationEngine3PhysicalGeometryVertex,
            _ r: GenerationEngine3PhysicalGeometryVertex
        ) -> Bool {
            min(p.x, r.x) < q.x && q.x < max(p.x, r.x)
                || min(p.y, r.y) < q.y && q.y < max(p.y, r.y)
        }
        if orientation(a1, a2, b1) != 0 || orientation(a1, a2, b2) != 0 {
            return false
        }
        return onSegment(a1, b1, a2)
            || onSegment(a1, b2, a2)
            || onSegment(b1, a1, b2)
            || onSegment(b1, a2, b2)
    }

    private static func cardinal(
        from: GenerationEngine3PhysicalGeometryVertex,
        to: GenerationEngine3PhysicalGeometryVertex
    ) throws -> Cardinal {
        guard let direction = Cardinal.of(from: from, to: to) else {
            throw GenerationEngine3ContractError.physicalGeometryFailure(
                .contradictoryTopology,
                detail: "Physical geometry edge is not a unit orthogonal crack."
            )
        }
        return direction
    }

    private static func turnRank(incoming: Cardinal, outgoing: Cardinal) -> Int {
        switch (outgoing.rawValue - incoming.rawValue + 4) % 4 {
        case 1: return 0
        case 0: return 1
        case 3: return 2
        default: return 3
        }
    }
}

// MARK: - Private tracing types

nonisolated private struct DirectedCrack: Hashable, Comparable {
    let x0: Int
    let y0: Int
    let x1: Int
    let y1: Int

    var start: GenerationEngine3PhysicalGeometryVertex {
        GenerationEngine3PhysicalGeometryVertex(x: x0, y: y0)
    }

    var end: GenerationEngine3PhysicalGeometryVertex {
        GenerationEngine3PhysicalGeometryVertex(x: x1, y: y1)
    }

    init(x0: Int, y0: Int, x1: Int, y1: Int) {
        self.x0 = x0
        self.y0 = y0
        self.x1 = x1
        self.y1 = y1
    }

    init(start: GenerationEngine3PhysicalGeometryVertex, end: GenerationEngine3PhysicalGeometryVertex) {
        self.x0 = start.x
        self.y0 = start.y
        self.x1 = end.x
        self.y1 = end.y
    }

    static func < (lhs: DirectedCrack, rhs: DirectedCrack) -> Bool {
        if lhs.y0 != rhs.y0 { return lhs.y0 < rhs.y0 }
        if lhs.x0 != rhs.x0 { return lhs.x0 < rhs.x0 }
        if lhs.y1 != rhs.y1 { return lhs.y1 < rhs.y1 }
        return lhs.x1 < rhs.x1
    }
}

nonisolated private struct UndirectedCrack: Hashable {
    let ax: Int
    let ay: Int
    let bx: Int
    let by: Int

    init(_ a: GenerationEngine3PhysicalGeometryVertex, _ b: GenerationEngine3PhysicalGeometryVertex) {
        if a < b {
            ax = a.x
            ay = a.y
            bx = b.x
            by = b.y
        } else {
            ax = b.x
            ay = b.y
            bx = a.x
            by = a.y
        }
    }
}

nonisolated private struct TracedRing {
    let kind: GenerationEngine3PhysicalGeometryRingKind
    let vertices: [GenerationEngine3PhysicalGeometryVertex]
    let twiceArea: Int64
}

nonisolated private enum Cardinal: Int {
    case east = 0
    case south = 1
    case west = 2
    case north = 3

    static func of(
        from: GenerationEngine3PhysicalGeometryVertex,
        to: GenerationEngine3PhysicalGeometryVertex
    ) -> Cardinal? {
        switch (to.x - from.x, to.y - from.y) {
        case (1, 0): return .east
        case (0, 1): return .south
        case (-1, 0): return .west
        case (0, -1): return .north
        default: return nil
        }
    }
}

#if DEBUG
/// DEBUG-only Physical Geometry Materialization accounting.
/// Does not change production geometry behaviour.
nonisolated enum GenerationEngine3PhysicalGeometryProbe {
    private static let lock = NSLock()
    private static var width = 0
    private static var height = 0
    private static var pixelCount = 0
    private static var regionCount = 0
    private static var paletteSize = 0
    private static var bucketCount = 0
    private static var totalEdges = 0
    private static var maxEdges = 0
    private static var emptyBuckets = 0
    private static var singletonPixelRegions = 0
    private static var totalContours = 0
    private static var totalVertices = 0
    private static var totalHoles = 0
    private static var maxVertices = 0
    private static var recordedRegions = 0
    private static var allocateEdgeBucketsSeconds: CFAbsoluteTime = 0
    private static var scanExposedEdgesSeconds: CFAbsoluteTime = 0
    private static var traceSeconds: CFAbsoluteTime = 0
    private static var outgoingSeconds: CFAbsoluteTime = 0
    private static var edgeSortSeconds: CFAbsoluteTime = 0
    private static var walkSeconds: CFAbsoluteTime = 0
    private static var orderSeconds: CFAbsoluteTime = 0
    private static var constructionValidateSeconds: CFAbsoluteTime = 0
    private static var collectionValidateSeconds: CFAbsoluteTime = 0
    private static var boundsSeconds: CFAbsoluteTime = 0
    private static var selfIntersectionSeconds: CFAbsoluteTime = 0
    private static var crossContourSeconds: CFAbsoluteTime = 0
    private static var rotateSeconds: CFAbsoluteTime = 0
    private static var closedRingSeconds: CFAbsoluteTime = 0
    private static var holeAssociationSeconds: CFAbsoluteTime = 0

    static func reset() {
        lock.lock()
        width = 0
        height = 0
        pixelCount = 0
        regionCount = 0
        paletteSize = 0
        bucketCount = 0
        totalEdges = 0
        maxEdges = 0
        emptyBuckets = 0
        singletonPixelRegions = 0
        totalContours = 0
        totalVertices = 0
        totalHoles = 0
        maxVertices = 0
        recordedRegions = 0
        allocateEdgeBucketsSeconds = 0
        scanExposedEdgesSeconds = 0
        traceSeconds = 0
        outgoingSeconds = 0
        edgeSortSeconds = 0
        walkSeconds = 0
        orderSeconds = 0
        constructionValidateSeconds = 0
        collectionValidateSeconds = 0
        boundsSeconds = 0
        selfIntersectionSeconds = 0
        crossContourSeconds = 0
        rotateSeconds = 0
        closedRingSeconds = 0
        holeAssociationSeconds = 0
        lock.unlock()
    }

    static func recordInput(
        width: Int,
        height: Int,
        pixelCount: Int,
        regionCount: Int,
        paletteSize: Int
    ) {
        lock.lock()
        self.width = width
        self.height = height
        self.pixelCount = pixelCount
        self.regionCount = regionCount
        self.paletteSize = paletteSize
        lock.unlock()
    }

    static func recordEdgeBuckets(
        bucketCount: Int,
        totalEdges: Int,
        maxEdges: Int,
        emptyBuckets: Int
    ) {
        lock.lock()
        self.bucketCount = bucketCount
        self.totalEdges = totalEdges
        self.maxEdges = maxEdges
        self.emptyBuckets = emptyBuckets
        lock.unlock()
    }

    static func recordRegionGeometry(
        pixelCount: UInt64,
        edgeCount: Int,
        contourCount: Int,
        vertexCount: Int,
        holeCount: Int
    ) {
        recordedRegions += 1
        if pixelCount == 1 { singletonPixelRegions += 1 }
        totalContours += contourCount
        totalVertices += vertexCount
        totalHoles += holeCount
        maxVertices = max(maxVertices, vertexCount)
        _ = edgeCount
    }

    // Single-threaded materialization. Hot-path adds are unlocked so lock
    // overhead does not dominate 1M-region diagnosis timings.
    static func addAllocateEdgeBucketsSeconds(_ seconds: CFAbsoluteTime) {
        allocateEdgeBucketsSeconds += seconds
    }
    static func addScanExposedEdgesSeconds(_ seconds: CFAbsoluteTime) {
        scanExposedEdgesSeconds += seconds
    }
    static func addTraceSeconds(_ seconds: CFAbsoluteTime) {
        traceSeconds += seconds
    }
    static func addOutgoingSeconds(_ seconds: CFAbsoluteTime) {
        outgoingSeconds += seconds
    }
    static func addEdgeSortSeconds(_ seconds: CFAbsoluteTime) {
        edgeSortSeconds += seconds
    }
    static func addWalkSeconds(_ seconds: CFAbsoluteTime) {
        walkSeconds += seconds
    }
    static func addOrderSeconds(_ seconds: CFAbsoluteTime) {
        orderSeconds += seconds
    }
    static func addConstructionValidateSeconds(_ seconds: CFAbsoluteTime) {
        constructionValidateSeconds += seconds
    }
    static func addCollectionValidateSeconds(_ seconds: CFAbsoluteTime) {
        collectionValidateSeconds += seconds
    }
    static func addBoundsSeconds(_ seconds: CFAbsoluteTime) {
        boundsSeconds += seconds
    }
    static func addSelfIntersectionSeconds(_ seconds: CFAbsoluteTime) {
        selfIntersectionSeconds += seconds
    }
    static func addCrossContourSeconds(_ seconds: CFAbsoluteTime) {
        crossContourSeconds += seconds
    }
    static func addRotateSeconds(_ seconds: CFAbsoluteTime) {
        rotateSeconds += seconds
    }
    static func addClosedRingSeconds(_ seconds: CFAbsoluteTime) {
        closedRingSeconds += seconds
    }
    static func addHoleAssociationSeconds(_ seconds: CFAbsoluteTime) {
        holeAssociationSeconds += seconds
    }

    static func inputSnapshot() -> String {
        lock.lock()
        let text = "input | width=\(width) height=\(height) pixels=\(pixelCount) regions=\(regionCount) paletteSize=\(paletteSize)"
        lock.unlock()
        return text
    }

    static func edgeSnapshot() -> String {
        lock.lock()
        let text = [
            "edges | buckets=\(bucketCount)",
            "totalEdges=\(totalEdges)",
            "maxEdges=\(maxEdges)",
            "emptyBuckets=\(emptyBuckets)",
            "allocate=\(formatMilliseconds(allocateEdgeBucketsSeconds))",
            "scan=\(formatMilliseconds(scanExposedEdgesSeconds))",
        ].joined(separator: " ")
        lock.unlock()
        return text
    }

    static func snapshot() -> String {
        lock.lock()
        let text = [
            inputSnapshotUnlocked(),
            edgeSnapshotUnlocked(),
            [
                "perRegion | recorded=\(recordedRegions)",
                "singletons=\(singletonPixelRegions)",
                "contours=\(totalContours)",
                "vertices=\(totalVertices)",
                "holes=\(totalHoles)",
                "maxVertices=\(maxVertices)",
                "trace=\(formatMilliseconds(traceSeconds))",
                "outgoing=\(formatMilliseconds(outgoingSeconds))",
                "edgeSort=\(formatMilliseconds(edgeSortSeconds))",
                "walk=\(formatMilliseconds(walkSeconds))",
                "order=\(formatMilliseconds(orderSeconds))",
                "constructionValidate=\(formatMilliseconds(constructionValidateSeconds))",
                "bounds=\(formatMilliseconds(boundsSeconds))",
            ].joined(separator: " "),
            [
                "validate | collectionValidate=\(formatMilliseconds(collectionValidateSeconds))",
                "selfIntersection=\(formatMilliseconds(selfIntersectionSeconds))",
                "crossContour=\(formatMilliseconds(crossContourSeconds))",
                "rotate=\(formatMilliseconds(rotateSeconds))",
                "closedRing=\(formatMilliseconds(closedRingSeconds))",
                "holeAssociation=\(formatMilliseconds(holeAssociationSeconds))",
            ].joined(separator: " "),
        ].joined(separator: " ; ")
        lock.unlock()
        return text
    }

    static var lastWidth: Int { locked { width } }
    static var lastHeight: Int { locked { height } }
    static var lastPixelCount: Int { locked { pixelCount } }
    static var lastRegionCount: Int { locked { regionCount } }
    static var lastPaletteSize: Int { locked { paletteSize } }
    static var lastTotalEdges: Int { locked { totalEdges } }
    static var lastTotalVertices: Int { locked { totalVertices } }
    static var lastTotalContours: Int { locked { totalContours } }
    static var lastSingletonPixelRegions: Int { locked { singletonPixelRegions } }
    static var lastMaxVertices: Int { locked { maxVertices } }
    static var lastTotalHoles: Int { locked { totalHoles } }
    static var lastAllocateEdgeBucketsSeconds: CFAbsoluteTime { locked { allocateEdgeBucketsSeconds } }
    static var lastScanExposedEdgesSeconds: CFAbsoluteTime { locked { scanExposedEdgesSeconds } }
    static var lastTraceSeconds: CFAbsoluteTime { locked { traceSeconds } }
    static var lastOutgoingSeconds: CFAbsoluteTime { locked { outgoingSeconds } }
    static var lastEdgeSortSeconds: CFAbsoluteTime { locked { edgeSortSeconds } }
    static var lastWalkSeconds: CFAbsoluteTime { locked { walkSeconds } }
    static var lastOrderSeconds: CFAbsoluteTime { locked { orderSeconds } }
    static var lastConstructionValidateSeconds: CFAbsoluteTime { locked { constructionValidateSeconds } }
    static var lastCollectionValidateSeconds: CFAbsoluteTime { locked { collectionValidateSeconds } }
    static var lastBoundsSeconds: CFAbsoluteTime { locked { boundsSeconds } }
    static var lastSelfIntersectionSeconds: CFAbsoluteTime { locked { selfIntersectionSeconds } }
    static var lastCrossContourSeconds: CFAbsoluteTime { locked { crossContourSeconds } }
    static var lastRotateSeconds: CFAbsoluteTime { locked { rotateSeconds } }
    static var lastClosedRingSeconds: CFAbsoluteTime { locked { closedRingSeconds } }
    static var lastHoleAssociationSeconds: CFAbsoluteTime { locked { holeAssociationSeconds } }

    private static func inputSnapshotUnlocked() -> String {
        "input | width=\(width) height=\(height) pixels=\(pixelCount) regions=\(regionCount) paletteSize=\(paletteSize)"
    }

    private static func edgeSnapshotUnlocked() -> String {
        [
            "edges | buckets=\(bucketCount)",
            "totalEdges=\(totalEdges)",
            "maxEdges=\(maxEdges)",
            "emptyBuckets=\(emptyBuckets)",
            "allocate=\(formatMilliseconds(allocateEdgeBucketsSeconds))",
            "scan=\(formatMilliseconds(scanExposedEdgesSeconds))",
        ].joined(separator: " ")
    }

    private static func locked<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    private static func formatMilliseconds(_ seconds: CFAbsoluteTime) -> String {
        String(format: "%.0fms", seconds * 1000)
    }
}
#endif

