//
//  GenerationEngine3PhysicalRegionMaterializer.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Physical Region Materialization.
//
//  Owns physical pixel membership. Consumes the E3.64 canonical physical
//  raster and E3.65 physical palette without mutating either. Does not write
//  Region Design, refine geometry, or promote Engine 1 / legacy segmentation.
//

import Foundation

/// Fail-closed request for one Physical Region Materialization pass.
nonisolated struct GenerationEngine3PhysicalRegionRequest: Sendable {
    let decodedSource: GenerationEngine3DecodedSourceAuthority?
    let physicalPalette: GenerationEngine3PhysicalPalette?
    let runIdentity: GenerationEngine3RunIdentity?
    let configurationIdentity: GenerationEngine3ConfigurationIdentity?
    let passIdentity: GenerationEngine3PhysicalRegionPassIdentity?
    let regionPolicy: GenerationEngine3PhysicalRegionPolicy?

    init(
        decodedSource: GenerationEngine3DecodedSourceAuthority?,
        physicalPalette: GenerationEngine3PhysicalPalette?,
        runIdentity: GenerationEngine3RunIdentity?,
        configurationIdentity: GenerationEngine3ConfigurationIdentity?,
        passIdentity: GenerationEngine3PhysicalRegionPassIdentity?,
        regionPolicy: GenerationEngine3PhysicalRegionPolicy? = .physicalRegionsV1
    ) {
        self.decodedSource = decodedSource
        self.physicalPalette = physicalPalette
        self.runIdentity = runIdentity
        self.configurationIdentity = configurationIdentity
        self.passIdentity = passIdentity
        self.regionPolicy = regionPolicy
    }
}

/// Physical Region Materialization entrypoint.
///
/// Algorithm (`ge3.physical-regions.v1`):
/// 1. Bind the canonical raster to the physical palette; fail closed on
///    missing authority or lineage mismatch.
/// 2. Scan pixels top-to-bottom, left-to-right, index `y * width + x`.
/// 3. Assign each pixel the existing physical-palette colour with bit-exact
///    RGB equality. Do not create colours. Do not use nearest-colour.
/// 4. Group pixels into orthogonally connected components of identical
///    palette colour. Neighbours are `(x±1, y)` and `(x, y±1)` only.
/// 5. Derive pixel count, inclusive bounds, and integer-coordinate centroid
///    from exact membership.
/// 6. Identify each region by policy + colour identity + seed pixel index.
/// 7. Order by minY, minX, paint number, pixel count descending, identity.
/// 8. Write a row-major label map in that order. Every pixel is owned.
///
/// This is physical pixel ownership. It is not Region Design, not semantic
/// merge/split/budget, and not Engine 1 connected-component labelling.
/// Semantic Region Construction remains the owner of authored region
/// behaviour and is not applied as a pixel algorithm here because those
/// decisions do not specify pixel extents, merge, split, or budget rules.
nonisolated enum GenerationEngine3PhysicalRegionMaterializer {
    static func materialize(
        from decodedSource: GenerationEngine3DecodedSourceAuthority,
        physicalPalette: GenerationEngine3PhysicalPalette,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        passIdentity: GenerationEngine3PhysicalRegionPassIdentity,
        regionPolicy: GenerationEngine3PhysicalRegionPolicy = .physicalRegionsV1
    ) throws -> GenerationEngine3ValidatedPhysicalRegions {
        try materialize(
            request: GenerationEngine3PhysicalRegionRequest(
                decodedSource: decodedSource,
                physicalPalette: physicalPalette,
                runIdentity: runIdentity,
                configurationIdentity: configurationIdentity,
                passIdentity: passIdentity,
                regionPolicy: regionPolicy
            )
        )
    }

    static func materialize(
        request: GenerationEngine3PhysicalRegionRequest
    ) throws -> GenerationEngine3ValidatedPhysicalRegions {
        let policy = try requirePolicy(request.regionPolicy)
        guard let decodedSource = request.decodedSource else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .missingPhysicalRaster,
                detail: "Physical region materialization requires decoded physical raster authority."
            )
        }
        guard let palette = request.physicalPalette else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .missingPhysicalPalette,
                detail: "Physical region materialization requires physical palette authority."
            )
        }
        guard let runIdentity = request.runIdentity,
              let passIdentity = request.passIdentity
        else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .missingLineage,
                detail: "Physical region materialization requires run and pass lineage."
            )
        }
        guard let configurationIdentity = request.configurationIdentity else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .missingConfiguration,
                detail: "Physical region materialization requires configuration identity."
            )
        }
        guard passIdentity != GenerationEngine3PhysicalRegionPassIdentity("") else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .missingSemanticRegionAuthority,
                detail: "Physical region materialization requires a non-empty physical region pass identity."
            )
        }

        try validateBinding(
            decodedSource: decodedSource,
            palette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity
        )

        let raster = decodedSource.raster
        #if DEBUG
        GenerationEngine3PhysicalRegionProbe.reset()
        GenerationEngine3PhysicalRegionProbe.recordInput(
            width: raster.width,
            height: raster.height,
            pixelCount: raster.pixelCount,
            paletteSize: palette.colourCount
        )
        GenerationEngine3StudioStageLog.regionNote(
            GenerationEngine3PhysicalRegionProbe.inputSnapshot()
        )
        #endif
        let colourIndexByPixel = try GenerationEngine3StudioStageLog.regionSubstage(
            "assignPaletteIndices"
        ) {
            try assignPaletteIndices(from: raster, palette: palette)
        }
        let components = try GenerationEngine3StudioStageLog.regionSubstage(
            "collectComponents"
        ) {
            try collectComponents(
                colourIndexByPixel: colourIndexByPixel,
                palette: palette,
                width: raster.width,
                height: raster.height
            )
        }
        #if DEBUG
        GenerationEngine3PhysicalRegionProbe.recordComponents(
            count: components.count,
            totalSpans: components.reduce(0) { $0 + $1.spans.count },
            maxSpans: components.map(\.spans.count).max() ?? 0,
            singletonPixelComponents: components.filter { $0.pixelCount == 1 }.count
        )
        GenerationEngine3StudioStageLog.regionNote(
            GenerationEngine3PhysicalRegionProbe.componentSnapshot()
        )
        #endif
        let lineage = GenerationEngine3PhysicalRegionLineage(
            sourceIdentity: decodedSource.sourceIdentity,
            rasterPolicy: decodedSource.interpretationPolicy,
            palettePolicy: palette.policy,
            palettePassIdentity: palette.passIdentity,
            decoderImplementationIdentity: decodedSource.decoderImplementationIdentity,
            sourceColourInterpretation: decodedSource.sourceColourInterpretation,
            width: raster.width,
            height: raster.height,
            pixelCount: raster.pixelCount,
            encodedByteCount: decodedSource.encodedSourceSnapshot.encodedByteCount
        )
        let ordered = try GenerationEngine3StudioStageLog.regionSubstage("makeRegions") {
            try makeRegions(
                components: components,
                palette: palette,
                policy: policy,
                lineage: lineage
            )
        }
        let labelMap = try GenerationEngine3StudioStageLog.regionSubstage("makeLabelMap") {
            try makeLabelMap(
                regions: ordered,
                width: raster.width,
                height: raster.height
            )
        }
        let result = GenerationEngine3PhysicalRegions(
            policy: policy,
            passIdentity: passIdentity,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            lineage: lineage,
            regions: ordered,
            labelMap: labelMap
        )
        #if DEBUG
        GenerationEngine3PhysicalRegionProbe.recordFinalRegionCount(result.regionCount)
        GenerationEngine3StudioStageLog.regionNote(
            GenerationEngine3PhysicalRegionProbe.finalSnapshot()
        )
        #endif
        try GenerationEngine3StudioStageLog.regionSubstage("validate") {
            try validate(result, palette: palette)
        }
        #if DEBUG
        GenerationEngine3StudioStageLog.regionNote(
            GenerationEngine3PhysicalRegionProbe.validationSnapshot()
        )
        #endif
        return GenerationEngine3ValidatedPhysicalRegions(afterValidation: result)
    }

    /// Invariant check for a physical region collection.
    ///
    /// Used by materialization and by tests that inject invalid ownership.
    static func validate(
        _ regions: GenerationEngine3PhysicalRegions,
        palette: GenerationEngine3PhysicalPalette? = nil
    ) throws {
        let width = regions.lineage.width
        let height = regions.lineage.height
        guard width > 0, height > 0,
              regions.labelMap.width == width,
              regions.labelMap.height == height
        else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .invalidRasterValues,
                detail: "Physical region raster dimensions must match the label map."
            )
        }

        try verifySpanExclusivity(regions)

        var seenIdentities: Set<GenerationEngine3PhysicalRegionIdentity> = []
        seenIdentities.reserveCapacity(regions.regions.count)
        var claimedPixels = 0
        var colourPixelCounts: [GenerationEngine3PhysicalColourIdentity: UInt64] = [:]
        #if DEBUG
        var paletteLookupSeconds: CFAbsoluteTime = 0
        var membershipSeconds: CFAbsoluteTime = 0
        var paletteLookupCount = 0
        #endif

        for (offset, region) in regions.regions.enumerated() {
            let expectedLabel = UInt32(offset + 1)
            guard region.label == expectedLabel else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical region labels must be consecutive starting at 1 in collection order."
                )
            }
            guard seenIdentities.insert(region.identity).inserted else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical region identities must be unique."
                )
            }
            guard region.rasterWidth == width, region.rasterHeight == height else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .lineageMismatch,
                    detail: "Physical region raster dimensions do not match collection lineage."
                )
            }
            guard region.lineage == regions.lineage else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .lineageMismatch,
                    detail: "Physical region lineage does not match collection lineage."
                )
            }
            guard region.colourIdentity == region.identity.colourIdentity else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical region identity colour does not match assigned palette colour."
                )
            }
            if let palette {
                #if DEBUG
                let lookupStarted = CFAbsoluteTimeGetCurrent()
                paletteLookupCount += 1
                #endif
                guard let colour = palette.colour(identity: region.colourIdentity),
                      colour.paintNumber == region.paintNumber
                else {
                    throw GenerationEngine3ContractError.physicalRegionFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical region references a colour that is absent from the physical palette."
                    )
                }
                #if DEBUG
                paletteLookupSeconds += CFAbsoluteTimeGetCurrent() - lookupStarted
                #endif
            }

            #if DEBUG
            let membershipStarted = CFAbsoluteTimeGetCurrent()
            #endif
            let membershipCount = try countAndVerifyMembership(
                region,
                labelMap: regions.labelMap,
                expectedLabel: expectedLabel
            )
            #if DEBUG
            membershipSeconds += CFAbsoluteTimeGetCurrent() - membershipStarted
            #endif
            guard membershipCount == region.pixelCount else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical region stored pixel count does not match membership."
                )
            }
            let (nextClaimed, overflow) = claimedPixels.addingReportingOverflow(Int(membershipCount))
            guard !overflow else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical region pixel-count accumulation overflowed."
                )
            }
            claimedPixels = nextClaimed

            let current = colourPixelCounts[region.colourIdentity, default: 0]
            let summed = current.addingReportingOverflow(region.pixelCount)
            guard !summed.overflow else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical region colour sample accumulation overflowed."
                )
            }
            colourPixelCounts[region.colourIdentity] = summed.partialValue
        }

        #if DEBUG
        GenerationEngine3PhysicalRegionProbe.recordValidationLoop(
            paletteLookupCount: paletteLookupCount,
            paletteLookupSeconds: paletteLookupSeconds,
            membershipSeconds: membershipSeconds
        )
        #endif

        try verifyExclusiveCoverage(
            labelMap: regions.labelMap,
            regionCount: regions.regionCount,
            expectedPixelCount: regions.lineage.pixelCount
        )
        guard claimedPixels == regions.lineage.pixelCount else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .unassignedPixel,
                detail: "Physical region membership does not cover every raster pixel exactly once."
            )
        }

        if let palette {
            for colour in palette.colours {
                let owned = colourPixelCounts[colour.identity, default: 0]
                guard owned == colour.sampleCount else {
                    throw GenerationEngine3ContractError.physicalRegionFailure(
                        .lineageMismatch,
                        detail: "Physical region pixel counts do not match physical palette sample counts."
                    )
                }
            }
            guard colourPixelCounts.count == palette.colourCount else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .lineageMismatch,
                    detail: "Physical regions reference a different colour set than the physical palette."
                )
            }
        }
    }

    // MARK: - Request gates

    private static func requirePolicy(
        _ policy: GenerationEngine3PhysicalRegionPolicy?
    ) throws -> GenerationEngine3PhysicalRegionPolicy {
        guard let policy else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .missingPolicyIdentity,
                detail: "Physical region materialization requires an explicit region policy identity."
            )
        }
        guard policy == .physicalRegionsV1 else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .unsatisfiableConstraints,
                detail: "Physical region materialization requires ge3.physical-regions.v1."
            )
        }
        return policy
    }

    private static func validateBinding(
        decodedSource: GenerationEngine3DecodedSourceAuthority,
        palette: GenerationEngine3PhysicalPalette,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity
    ) throws {
        guard decodedSource.interpretationPolicy == .physicalRasterV1 else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .unsatisfiableConstraints,
                detail: "Physical region materialization requires ge3.physical-raster.v1 decoded authority."
            )
        }
        guard palette.policy == .physicalPaletteV1 else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .unsatisfiableConstraints,
                detail: "Physical region materialization requires ge3.physical-palette.v1."
            )
        }
        guard palette.runIdentity == runIdentity else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .lineageMismatch,
                detail: "Physical palette run identity does not match the region materialization run."
            )
        }
        guard palette.configurationIdentity == configurationIdentity else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .lineageMismatch,
                detail: "Physical palette configuration identity does not match the region materialization configuration."
            )
        }

        let binding = palette.rasterBinding
        let raster = decodedSource.raster
        guard binding.sourceIdentity == decodedSource.sourceIdentity,
              binding.interpretationPolicy == decodedSource.interpretationPolicy,
              binding.decoderImplementationIdentity == decodedSource.decoderImplementationIdentity,
              binding.sourceColourInterpretation == decodedSource.sourceColourInterpretation,
              binding.width == raster.width,
              binding.height == raster.height,
              binding.pixelCount == raster.pixelCount,
              binding.encodedByteCount == decodedSource.encodedSourceSnapshot.encodedByteCount
        else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .lineageMismatch,
                detail: "Physical palette raster binding does not match decoded physical raster authority."
            )
        }
        guard !palette.colours.isEmpty else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .missingPhysicalPalette,
                detail: "Physical region materialization requires a non-empty physical palette."
            )
        }
    }

    // MARK: - Palette assignment

    private static func assignPaletteIndices(
        from raster: GenerationEngine3PhysicalRaster,
        palette: GenerationEngine3PhysicalPalette
    ) throws -> [Int] {
        var colourByKey: [GenerationEngine3PhysicalPaletteColourKey: Int] = [:]
        colourByKey.reserveCapacity(palette.colourCount)
        for (offset, colour) in palette.colours.enumerated() {
            let key = GenerationEngine3PhysicalPaletteColourKey(
                redBits: colour.identity.redBits,
                greenBits: colour.identity.greenBits,
                blueBits: colour.identity.blueBits
            )
            guard colourByKey.updateValue(offset, forKey: key) == nil else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical palette identities must be unique during region assignment."
                )
            }
        }

        var indices = [Int](repeating: -1, count: raster.pixelCount)
        for y in 0..<raster.height {
            for x in 0..<raster.width {
                let pixel = try raster.pixel(x: x, y: y)
                let key = try GenerationEngine3PhysicalPaletteColourKey.make(pixel)
                guard let colourIndex = colourByKey[key] else {
                    throw GenerationEngine3ContractError.physicalRegionFailure(
                        .unassignedPixel,
                        detail: "A physical raster pixel has no matching physical palette colour."
                    )
                }
                let (rowOffset, overflow) = y.multipliedReportingOverflow(by: raster.width)
                guard !overflow else {
                    throw GenerationEngine3ContractError.physicalRegionFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical region raster index overflowed during palette assignment."
                    )
                }
                indices[rowOffset + x] = colourIndex
            }
        }
        return indices
    }

    // MARK: - Connected components

    private struct AccumulatedComponent {
        let colourIndex: Int
        var pixelCount: UInt64
        var minX: Int
        var minY: Int
        var maxX: Int
        var maxY: Int
        var sumX: Int64
        var sumY: Int64
        var seedPixelIndex: Int
        var spans: [GenerationEngine3PhysicalRegionSpan]
        var openSpanY: Int
        var openSpanStart: Int
        var openSpanEnd: Int

        var centroid: GenerationEngine3PhysicalRegionCentroid {
            GenerationEngine3PhysicalRegionCentroid(
                sumX: sumX,
                sumY: sumY,
                pixelCount: pixelCount
            )
        }

        mutating func consume(x: Int, y: Int, pixelIndex: Int) throws {
            let nextCount = pixelCount.addingReportingOverflow(1)
            guard !nextCount.overflow else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical region pixel count overflowed."
                )
            }
            pixelCount = nextCount.partialValue

            let nextSumX = sumX.addingReportingOverflow(Int64(x))
            let nextSumY = sumY.addingReportingOverflow(Int64(y))
            guard !nextSumX.overflow, !nextSumY.overflow else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical region centroid accumulation overflowed."
                )
            }
            sumX = nextSumX.partialValue
            sumY = nextSumY.partialValue

            minX = min(minX, x)
            maxX = max(maxX, x)
            minY = min(minY, y)
            maxY = max(maxY, y)

            if pixelCount == 1 {
                seedPixelIndex = pixelIndex
                openSpanY = y
                openSpanStart = x
                openSpanEnd = x + 1
                return
            }

            if y == openSpanY, x == openSpanEnd {
                openSpanEnd = x + 1
            } else {
                spans.append(
                    GenerationEngine3PhysicalRegionSpan(
                        y: openSpanY,
                        xStart: openSpanStart,
                        xEnd: openSpanEnd
                    )
                )
                openSpanY = y
                openSpanStart = x
                openSpanEnd = x + 1
            }
        }

        mutating func closeOpenSpan() {
            guard pixelCount > 0, openSpanEnd > openSpanStart else { return }
            spans.append(
                GenerationEngine3PhysicalRegionSpan(
                    y: openSpanY,
                    xStart: openSpanStart,
                    xEnd: openSpanEnd
                )
            )
            openSpanEnd = openSpanStart
        }
    }

    /// Orthogonal 4-connectivity of identical palette colour.
    ///
    /// Union-find unites each pixel with its right and down neighbours when
    /// they share a palette colour. That is equivalent to the four-neighbour
    /// definition and does not use diagonal adjacency.
    private static func collectComponents(
        colourIndexByPixel: [Int],
        palette: GenerationEngine3PhysicalPalette,
        width: Int,
        height: Int
    ) throws -> [AccumulatedComponent] {
        var unionFind = UnionFind(count: colourIndexByPixel.count)
        #if DEBUG
        let unionFindStarted = CFAbsoluteTimeGetCurrent()
        #endif
        for y in 0..<height {
            for x in 0..<width {
                let index = y * width + x
                let colourIndex = colourIndexByPixel[index]
                if x + 1 < width {
                    let right = index + 1
                    if colourIndexByPixel[right] == colourIndex {
                        unionFind.union(index, right)
                    }
                }
                if y + 1 < height {
                    let down = index + width
                    if colourIndexByPixel[down] == colourIndex {
                        unionFind.union(index, down)
                    }
                }
            }
        }
        #if DEBUG
        GenerationEngine3PhysicalRegionProbe.recordUnionFindSeconds(
            CFAbsoluteTimeGetCurrent() - unionFindStarted
        )
        let accumulateStarted = CFAbsoluteTimeGetCurrent()
        #endif

        var componentsByRoot: [Int: AccumulatedComponent] = [:]
        var firstSeenRoots: [Int] = []
        for y in 0..<height {
            for x in 0..<width {
                let index = y * width + x
                let root = unionFind.find(index)
                if var existing = componentsByRoot[root] {
                    try existing.consume(x: x, y: y, pixelIndex: index)
                    componentsByRoot[root] = existing
                } else {
                    var created = AccumulatedComponent(
                        colourIndex: colourIndexByPixel[index],
                        pixelCount: 0,
                        minX: x,
                        minY: y,
                        maxX: x,
                        maxY: y,
                        sumX: 0,
                        sumY: 0,
                        seedPixelIndex: index,
                        spans: [],
                        openSpanY: y,
                        openSpanStart: x,
                        openSpanEnd: x
                    )
                    try created.consume(x: x, y: y, pixelIndex: index)
                    componentsByRoot[root] = created
                    firstSeenRoots.append(root)
                }
            }
        }

        var components: [AccumulatedComponent] = []
        components.reserveCapacity(firstSeenRoots.count)
        for root in firstSeenRoots {
            guard var component = componentsByRoot[root] else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical region component root was lost during accumulation."
                )
            }
            component.closeOpenSpan()
            guard palette.colours.indices.contains(component.colourIndex) else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unassignedPixel,
                    detail: "Physical region component references an invalid palette index."
                )
            }
            components.append(component)
        }
        #if DEBUG
        GenerationEngine3PhysicalRegionProbe.recordAccumulateSeconds(
            CFAbsoluteTimeGetCurrent() - accumulateStarted
        )
        #endif
        return components
    }

    private static func makeRegions(
        components: [AccumulatedComponent],
        palette: GenerationEngine3PhysicalPalette,
        policy: GenerationEngine3PhysicalRegionPolicy,
        lineage: GenerationEngine3PhysicalRegionLineage
    ) throws -> [GenerationEngine3PhysicalRegion] {
        var unsorted: [GenerationEngine3PhysicalRegion] = []
        unsorted.reserveCapacity(components.count)

        for component in components {
            guard palette.colours.indices.contains(component.colourIndex) else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unassignedPixel,
                    detail: "Physical region component references an invalid palette index."
                )
            }
            let colour = palette.colours[component.colourIndex]
            guard component.pixelCount > 0,
                  component.centroid.pixelCount == component.pixelCount
            else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical region centroid accumulation does not match pixel count."
                )
            }
            unsorted.append(
                GenerationEngine3PhysicalRegion(
                    identity: GenerationEngine3PhysicalRegionIdentity(
                        regionPolicyIdentifier: policy.identifier,
                        colourIdentity: colour.identity,
                        seedPixelIndex: component.seedPixelIndex
                    ),
                    label: 0,
                    colourIdentity: colour.identity,
                    paintNumber: colour.paintNumber,
                    pixelCount: component.pixelCount,
                    bounds: GenerationEngine3PhysicalRegionBounds(
                        minX: component.minX,
                        minY: component.minY,
                        maxX: component.maxX,
                        maxY: component.maxY
                    ),
                    centroid: component.centroid,
                    spans: component.spans,
                    rasterWidth: lineage.width,
                    rasterHeight: lineage.height,
                    lineage: lineage
                )
            )
        }

        let ordered: [GenerationEngine3PhysicalRegion]
        #if DEBUG
        let sortStarted = CFAbsoluteTimeGetCurrent()
        ordered = unsorted.sorted(by: Self.isOrderedBefore)
        GenerationEngine3PhysicalRegionProbe.recordSort(
            regionCount: unsorted.count,
            seconds: CFAbsoluteTimeGetCurrent() - sortStarted
        )
        #else
        ordered = unsorted.sorted(by: Self.isOrderedBefore)
        #endif
        var labelled: [GenerationEngine3PhysicalRegion] = []
        labelled.reserveCapacity(ordered.count)
        for (offset, region) in ordered.enumerated() {
            guard offset < Int(UInt32.max) else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical region label numbering overflowed."
                )
            }
            let label = UInt32(offset + 1)
            labelled.append(
                GenerationEngine3PhysicalRegion(
                    identity: region.identity,
                    label: label,
                    colourIdentity: region.colourIdentity,
                    paintNumber: region.paintNumber,
                    pixelCount: region.pixelCount,
                    bounds: region.bounds,
                    centroid: region.centroid,
                    spans: region.spans,
                    rasterWidth: region.rasterWidth,
                    rasterHeight: region.rasterHeight,
                    lineage: region.lineage
                )
            )
        }
        return labelled
    }

    private static func isOrderedBefore(
        _ lhs: GenerationEngine3PhysicalRegion,
        _ rhs: GenerationEngine3PhysicalRegion
    ) -> Bool {
        if lhs.bounds.minY != rhs.bounds.minY {
            return lhs.bounds.minY < rhs.bounds.minY
        }
        if lhs.bounds.minX != rhs.bounds.minX {
            return lhs.bounds.minX < rhs.bounds.minX
        }
        if lhs.paintNumber != rhs.paintNumber {
            return lhs.paintNumber < rhs.paintNumber
        }
        if lhs.pixelCount != rhs.pixelCount {
            return lhs.pixelCount > rhs.pixelCount
        }
        return lhs.identity < rhs.identity
    }

    private static func makeLabelMap(
        regions: [GenerationEngine3PhysicalRegion],
        width: Int,
        height: Int
    ) throws -> GenerationEngine3PhysicalRegionLabelMap {
        let pixelCount = width.multipliedReportingOverflow(by: height)
        guard !pixelCount.overflow else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .unsatisfiableConstraints,
                detail: "Physical region label map size overflowed."
            )
        }
        var labels = [UInt32](repeating: 0, count: pixelCount.partialValue)
        for region in regions {
            for span in region.spans {
                guard span.y >= 0, span.y < height,
                      span.xStart >= 0, span.xEnd <= width, span.xStart < span.xEnd
                else {
                    throw GenerationEngine3ContractError.physicalRegionFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical region span is outside the raster."
                    )
                }
                let rowOffset = span.y * width
                for x in span.xStart..<span.xEnd {
                    let index = rowOffset + x
                    guard labels[index] == 0 else {
                        throw GenerationEngine3ContractError.physicalRegionFailure(
                            .duplicateOwnership,
                            detail: "A raster pixel was assigned to more than one physical region."
                        )
                    }
                    labels[index] = region.label
                }
            }
        }
        return try GenerationEngine3PhysicalRegionLabelMap(
            width: width,
            height: height,
            labels: labels
        )
    }

    private static func countAndVerifyMembership(
        _ region: GenerationEngine3PhysicalRegion,
        labelMap: GenerationEngine3PhysicalRegionLabelMap,
        expectedLabel: UInt32
    ) throws -> UInt64 {
        var count: UInt64 = 0
        var sumX: Int64 = 0
        var sumY: Int64 = 0
        var minX = Int.max
        var minY = Int.max
        var maxX = Int.min
        var maxY = Int.min
        var seed: Int?

        for span in region.spans {
            guard span.xStart < span.xEnd, span.pixelCount > 0 else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical region spans must be non-empty and half-open."
                )
            }
            for x in span.xStart..<span.xEnd {
                guard region.bounds.contains(x: x, y: span.y) else {
                    throw GenerationEngine3ContractError.physicalRegionFailure(
                        .unsatisfiableConstraints,
                        detail: "A physical region pixel lies outside its stored bounds."
                    )
                }
                let index = try labelMap.pixelIndex(x: x, y: span.y)
                let mapped = try labelMap.label(pixelIndex: index)
                guard mapped == expectedLabel else {
                    throw GenerationEngine3ContractError.physicalRegionFailure(
                        .duplicateOwnership,
                        detail: "Physical region membership disagrees with the label map."
                    )
                }
                if seed == nil {
                    seed = index
                }
                let nextCount = count.addingReportingOverflow(1)
                guard !nextCount.overflow else {
                    throw GenerationEngine3ContractError.physicalRegionFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical region membership count overflowed."
                    )
                }
                count = nextCount.partialValue
                let nextSumX = sumX.addingReportingOverflow(Int64(x))
                let nextSumY = sumY.addingReportingOverflow(Int64(span.y))
                guard !nextSumX.overflow, !nextSumY.overflow else {
                    throw GenerationEngine3ContractError.physicalRegionFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical region centroid accumulation overflowed."
                    )
                }
                sumX = nextSumX.partialValue
                sumY = nextSumY.partialValue
                minX = min(minX, x)
                maxX = max(maxX, x)
                minY = min(minY, span.y)
                maxY = max(maxY, span.y)
            }
        }

        guard count == region.centroid.pixelCount,
              sumX == region.centroid.sumX,
              sumY == region.centroid.sumY
        else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .unsatisfiableConstraints,
                detail: "Physical region centroid does not correspond to membership."
            )
        }
        guard minX == region.bounds.minX,
              minY == region.bounds.minY,
              maxX == region.bounds.maxX,
              maxY == region.bounds.maxY
        else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .unsatisfiableConstraints,
                detail: "Physical region bounds do not match owned pixels."
            )
        }
        guard seed == region.identity.seedPixelIndex else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .unsatisfiableConstraints,
                detail: "Physical region seed pixel is not the first owned pixel in raster order."
            )
        }
        return count
    }

    private static func verifySpanExclusivity(
        _ regions: GenerationEngine3PhysicalRegions
    ) throws {
        let pixelCount = regions.lineage.pixelCount
        var claimed = [UInt32](repeating: 0, count: pixelCount)
        for region in regions.regions {
            for span in region.spans {
                guard span.y >= 0, span.y < regions.lineage.height,
                      span.xStart >= 0, span.xEnd <= regions.lineage.width,
                      span.xStart < span.xEnd
                else {
                    throw GenerationEngine3ContractError.physicalRegionFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical region span is outside the raster."
                    )
                }
                let rowOffset = span.y * regions.lineage.width
                for x in span.xStart..<span.xEnd {
                    let index = rowOffset + x
                    guard claimed[index] == 0 else {
                        throw GenerationEngine3ContractError.physicalRegionFailure(
                            .duplicateOwnership,
                            detail: "A raster pixel was assigned to more than one physical region."
                        )
                    }
                    claimed[index] = region.label
                }
            }
        }
    }

    private static func verifyExclusiveCoverage(
        labelMap: GenerationEngine3PhysicalRegionLabelMap,
        regionCount: Int,
        expectedPixelCount: Int
    ) throws {
        guard labelMap.pixelCount == expectedPixelCount else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .invalidRasterValues,
                detail: "Physical region label map pixel count does not match the raster."
            )
        }
        var seen = [UInt64](repeating: 0, count: regionCount + 1)
        for y in 0..<labelMap.height {
            for x in 0..<labelMap.width {
                let label = try labelMap.label(x: x, y: y)
                guard label > 0, Int(label) <= regionCount else {
                    throw GenerationEngine3ContractError.physicalRegionFailure(
                        .unassignedPixel,
                        detail: "A raster pixel is uncovered or maps to an unknown physical region."
                    )
                }
                seen[Int(label)] += 1
            }
        }
        guard regionCount > 0 else {
            throw GenerationEngine3ContractError.physicalRegionFailure(
                .unassignedPixel,
                detail: "Physical region materialization produced no regions for a declared physical raster."
            )
        }
        for label in 1...regionCount {
            guard seen[label] > 0 else {
                throw GenerationEngine3ContractError.physicalRegionFailure(
                    .unassignedPixel,
                    detail: "A physical region label is unused in the label map."
                )
            }
        }
    }

    // MARK: - Union-Find

    private struct UnionFind {
        private var parent: [Int]
        private var rank: [UInt8]

        init(count: Int) {
            parent = Array(0..<count)
            rank = [UInt8](repeating: 0, count: count)
        }

        mutating func find(_ index: Int) -> Int {
            var current = index
            while parent[current] != current {
                parent[current] = parent[parent[current]]
                current = parent[current]
            }
            return current
        }

        mutating func union(_ lhs: Int, _ rhs: Int) {
            let left = find(lhs)
            let right = find(rhs)
            guard left != right else { return }
            if rank[left] < rank[right] {
                parent[left] = right
            } else if rank[left] > rank[right] {
                parent[right] = left
            } else {
                parent[right] = left
                rank[left] += 1
            }
        }
    }
}

#if DEBUG
/// DEBUG-only Physical Region Materialization accounting.
/// Does not change production region behaviour.
nonisolated enum GenerationEngine3PhysicalRegionProbe {
    private static let lock = NSLock()
    private static var width = 0
    private static var height = 0
    private static var pixelCount = 0
    private static var paletteSize = 0
    private static var componentCount = 0
    private static var totalSpans = 0
    private static var maxSpans = 0
    private static var singletonPixelComponents = 0
    private static var finalRegionCount = 0
    private static var unionFindSeconds: CFAbsoluteTime = 0
    private static var accumulateSeconds: CFAbsoluteTime = 0
    private static var sortSeconds: CFAbsoluteTime = 0
    private static var sortRegionCount = 0
    private static var paletteLookupCount = 0
    private static var paletteLookupSeconds: CFAbsoluteTime = 0
    private static var membershipSeconds: CFAbsoluteTime = 0

    static func reset() {
        lock.lock()
        width = 0
        height = 0
        pixelCount = 0
        paletteSize = 0
        componentCount = 0
        totalSpans = 0
        maxSpans = 0
        singletonPixelComponents = 0
        finalRegionCount = 0
        unionFindSeconds = 0
        accumulateSeconds = 0
        sortSeconds = 0
        sortRegionCount = 0
        paletteLookupCount = 0
        paletteLookupSeconds = 0
        membershipSeconds = 0
        lock.unlock()
    }

    static func recordInput(width: Int, height: Int, pixelCount: Int, paletteSize: Int) {
        lock.lock()
        self.width = width
        self.height = height
        self.pixelCount = pixelCount
        self.paletteSize = paletteSize
        lock.unlock()
    }

    static func recordComponents(
        count: Int,
        totalSpans: Int,
        maxSpans: Int,
        singletonPixelComponents: Int
    ) {
        lock.lock()
        componentCount = count
        self.totalSpans = totalSpans
        self.maxSpans = maxSpans
        self.singletonPixelComponents = singletonPixelComponents
        lock.unlock()
    }

    static func recordFinalRegionCount(_ count: Int) {
        lock.lock()
        finalRegionCount = count
        lock.unlock()
    }

    static func recordUnionFindSeconds(_ seconds: CFAbsoluteTime) {
        lock.lock()
        unionFindSeconds = seconds
        lock.unlock()
    }

    static func recordAccumulateSeconds(_ seconds: CFAbsoluteTime) {
        lock.lock()
        accumulateSeconds = seconds
        lock.unlock()
    }

    static func recordSort(regionCount: Int, seconds: CFAbsoluteTime) {
        lock.lock()
        sortRegionCount = regionCount
        sortSeconds = seconds
        lock.unlock()
    }

    static func recordValidationLoop(
        paletteLookupCount: Int,
        paletteLookupSeconds: CFAbsoluteTime,
        membershipSeconds: CFAbsoluteTime
    ) {
        lock.lock()
        self.paletteLookupCount = paletteLookupCount
        self.paletteLookupSeconds = paletteLookupSeconds
        self.membershipSeconds = membershipSeconds
        lock.unlock()
    }

    static func inputSnapshot() -> String {
        lock.lock()
        let text = "input | width=\(width) height=\(height) pixels=\(pixelCount) paletteSize=\(paletteSize)"
        lock.unlock()
        return text
    }

    static func componentSnapshot() -> String {
        lock.lock()
        let product = componentCount * paletteSize
        let text = [
            "components | seeds=\(componentCount)",
            "candidateRegions=\(componentCount)",
            "totalSpans=\(totalSpans)",
            "maxSpans=\(maxSpans)",
            "singletonPixelComponents=\(singletonPixelComponents)",
            "unionFind=\(formatMilliseconds(unionFindSeconds))",
            "accumulate=\(formatMilliseconds(accumulateSeconds))",
            "regionTimesPalette=\(product)",
        ].joined(separator: " ")
        lock.unlock()
        return text
    }

    static func finalSnapshot() -> String {
        lock.lock()
        let text = [
            "final | regions=\(finalRegionCount)",
            "seeds=\(componentCount)",
            "sort=\(formatMilliseconds(sortSeconds))",
            "sortedRegions=\(sortRegionCount)",
            "fullImageScans=7",
        ].joined(separator: " ")
        lock.unlock()
        return text
    }

    static func validationSnapshot() -> String {
        lock.lock()
        let text = [
            "validate | paletteLookups=\(paletteLookupCount)",
            "palette.colour(identity:) first(where:)=\(formatMilliseconds(paletteLookupSeconds))",
            "countAndVerifyMembership=\(formatMilliseconds(membershipSeconds))",
            "complexity=O(regions*paletteSize)=\(finalRegionCount)*\(paletteSize)",
        ].joined(separator: " ")
        lock.unlock()
        return text
    }

    static func snapshot() -> String {
        [
            inputSnapshot(),
            componentSnapshot(),
            finalSnapshot(),
            validationSnapshot(),
        ].joined(separator: " ; ")
    }

    static var lastWidth: Int { locked { width } }
    static var lastHeight: Int { locked { height } }
    static var lastPixelCount: Int { locked { pixelCount } }
    static var lastPaletteSize: Int { locked { paletteSize } }
    static var lastComponentCount: Int { locked { componentCount } }
    static var lastFinalRegionCount: Int { locked { finalRegionCount } }
    static var lastPaletteLookupCount: Int { locked { paletteLookupCount } }
    static var lastPaletteLookupSeconds: CFAbsoluteTime { locked { paletteLookupSeconds } }
    static var lastMembershipSeconds: CFAbsoluteTime { locked { membershipSeconds } }
    static var lastUnionFindSeconds: CFAbsoluteTime { locked { unionFindSeconds } }
    static var lastAccumulateSeconds: CFAbsoluteTime { locked { accumulateSeconds } }
    static var lastSortSeconds: CFAbsoluteTime { locked { sortSeconds } }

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

/// Physical region collection that has already passed membership validation.
///
/// Produced only by a successful `PhysicalRegionMaterializer.materialize`
/// pass, or by the throwing initializer that runs `validate`. Geometry
/// materialization accepts this type without repeating membership
/// validation. Unvalidated `PhysicalRegions` still fail closed through the
/// public geometry API.
nonisolated struct GenerationEngine3ValidatedPhysicalRegions: Sendable, Hashable {
    let regions: GenerationEngine3PhysicalRegions

    /// Fail-closed wrap of an externally supplied collection.
    init(
        _ regions: GenerationEngine3PhysicalRegions,
        palette: GenerationEngine3PhysicalPalette? = nil
    ) throws {
        try GenerationEngine3PhysicalRegionMaterializer.validate(regions, palette: palette)
        self.regions = regions
    }

    fileprivate init(afterValidation regions: GenerationEngine3PhysicalRegions) {
        self.regions = regions
    }
}

