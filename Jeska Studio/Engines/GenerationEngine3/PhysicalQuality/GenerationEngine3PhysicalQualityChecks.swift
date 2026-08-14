//
//  GenerationEngine3PhysicalQualityChecks.swift
//  Jeska Studio
//
//  Observational physical quality checks. Does not mutate authorities.
//

import Foundation

extension GenerationEngine3PhysicalQualityValidator {
    static func validateRaster(
        _ authority: GenerationEngine3DecodedSourceAuthority?,
        collector: inout DiagnosticCollector
    ) {
        guard let authority else {
            collector.record(.missingPhysicalRaster, .raster)
            return
        }
        if authority.interpretationPolicy != .physicalRasterV1 {
            collector.record(.unknownRasterPolicy, .raster) {
                $0.expected = GenerationEngine3RasterInterpretationPolicy.physicalRasterV1.identifier
                $0.actual = authority.interpretationPolicy.identifier
            }
        }
        if authority.sourceIdentity != authority.encodedSourceSnapshot.sourceIdentity {
            collector.record(.rasterSnapshotLineageMismatch, .raster) {
                $0.expected = "sourceIdentity"
                $0.actual = "snapshotSourceIdentity"
            }
        }
        let raster = authority.raster
        if raster.width <= 0 || raster.height <= 0 {
            collector.record(.invalidRasterDimensions, .raster) {
                $0.expected = "width>0,height>0"
                $0.actual = "\(raster.width)x\(raster.height)"
            }
        }
        let expectedCount = raster.width.multipliedReportingOverflow(by: raster.height)
        if expectedCount.overflow || raster.pixelCount != expectedCount.partialValue {
            collector.record(.invalidRasterStorageCount, .raster) {
                $0.expected = expectedCount.overflow ? "no-overflow" : "\(expectedCount.partialValue)"
                $0.actual = "\(raster.pixelCount)"
            }
        }
        if authority.metrics.decodedWidth != raster.width
            || authority.metrics.decodedHeight != raster.height
            || authority.metrics.decodedPixelCount != raster.pixelCount
        {
            collector.record(.invalidRasterSourceBinding, .raster) {
                $0.expected = "\(raster.width)x\(raster.height)/\(raster.pixelCount)"
                $0.actual = "\(authority.metrics.decodedWidth)x\(authority.metrics.decodedHeight)/\(authority.metrics.decodedPixelCount)"
            }
        }
        let width = raster.width
        let height = raster.height
        guard width > 0, height > 0, raster.pixelCount == width * height else { return }
        let pixels = raster.pixels
        for y in 0..<height {
            for x in 0..<width {
                let index = y * width + x
                let pixel = pixels[index]
                for (name, value) in [("r", pixel.red), ("g", pixel.green), ("b", pixel.blue)] {
                    if !value.isFinite {
                        collector.record(.nonFiniteRasterRGB, .raster) {
                            $0.pixelIndex = index
                            $0.x = x
                            $0.y = y
                            $0.expected = "finite"
                            $0.actual = name
                        }
                    } else if value < 0 || value > 1 {
                        collector.record(.rasterRGBOutOfRange, .raster) {
                            $0.pixelIndex = index
                            $0.x = x
                            $0.y = y
                            $0.expected = "[0,1]"
                            $0.actual = name
                        }
                    } else if value == 0 && value.bitPattern != Float(0).bitPattern {
                        collector.record(.rasterNotCanonical, .raster) {
                            $0.pixelIndex = index
                            $0.x = x
                            $0.y = y
                            $0.expected = "+0"
                            $0.actual = name
                        }
                    }
                }
            }
        }
    }

    static func validatePalette(
        _ palette: GenerationEngine3PhysicalPalette?,
        rasterAuthority: GenerationEngine3DecodedSourceAuthority?,
        collector: inout DiagnosticCollector
    ) {
        guard let palette else {
            collector.record(.missingPhysicalPalette, .palette)
            return
        }
        if palette.policy != .physicalPaletteV1 {
            collector.record(.unknownPalettePolicy, .palette) {
                $0.expected = GenerationEngine3PhysicalPalettePolicy.physicalPaletteV1.identifier
                $0.actual = palette.policy.identifier
            }
        }
        if palette.colours.isEmpty {
            collector.record(.emptyPalette, .palette)
        }
        if let rasterAuthority {
            let raster = rasterAuthority.raster
            let binding = palette.rasterBinding
            if binding.sourceIdentity != rasterAuthority.sourceIdentity
                || binding.interpretationPolicy != rasterAuthority.interpretationPolicy
                || binding.decoderImplementationIdentity != rasterAuthority.decoderImplementationIdentity
                || binding.sourceColourInterpretation != rasterAuthority.sourceColourInterpretation
                || binding.width != raster.width
                || binding.height != raster.height
                || binding.pixelCount != raster.pixelCount
                || binding.encodedByteCount != rasterAuthority.encodedSourceSnapshot.encodedBytes.count
            {
                collector.record(.paletteRasterLineageMismatch, .palette) {
                    $0.expected = "\(raster.width)x\(raster.height)"
                    $0.actual = "\(binding.width)x\(binding.height)"
                }
            }
        }

        var seenIdentities: Set<GenerationEngine3PhysicalColourIdentity> = []
        var seenPaintNumbers: Set<Int> = []
        var sampleTotal: UInt64 = 0
        for (offset, colour) in palette.colours.enumerated() {
            let expectedPaint = GenerationEngine3PhysicalPalettePolicy.firstPaintNumber + offset
            if colour.paintNumber < GenerationEngine3PhysicalPalettePolicy.firstPaintNumber {
                collector.record(.invalidPaintNumber, .palette) {
                    $0.expected = ">=1"
                    $0.actual = "\(colour.paintNumber)"
                }
            }
            if colour.paintNumber != expectedPaint {
                collector.record(.nonConsecutivePaintNumbering, .palette) {
                    $0.expected = "\(expectedPaint)"
                    $0.actual = "\(colour.paintNumber)"
                }
            }
            if !seenPaintNumbers.insert(colour.paintNumber).inserted {
                collector.record(.duplicatePaintNumber, .palette) {
                    $0.expected = "unique"
                    $0.actual = "\(colour.paintNumber)"
                }
            }
            if !seenIdentities.insert(colour.identity).inserted {
                collector.record(.duplicatePaletteIdentity, .palette) {
                    $0.expected = "unique"
                    $0.actual = colour.identity.palettePolicyIdentifier
                }
            }
            if colour.identity.palettePolicyIdentifier != palette.policy.identifier {
                collector.record(.unknownPalettePolicy, .palette) {
                    $0.expected = palette.policy.identifier
                    $0.actual = colour.identity.palettePolicyIdentifier
                }
            }
            let rgb = colour.rgb
            for (name, value) in [("r", rgb.red), ("g", rgb.green), ("b", rgb.blue)] {
                if !value.isFinite {
                    collector.record(.nonFinitePaletteRGB, .palette) {
                        $0.expected = "finite"
                        $0.actual = "\(name):\(colour.paintNumber)"
                    }
                } else if value < 0 || value > 1 {
                    collector.record(.paletteRGBOutOfRange, .palette) {
                        $0.expected = "[0,1]"
                        $0.actual = "\(name):\(colour.paintNumber)"
                    }
                }
            }
            if colour.sampleCount == 0 {
                collector.record(.invalidPaletteSampleCount, .palette) {
                    $0.expected = ">0"
                    $0.actual = "0:\(colour.paintNumber)"
                }
            }
            let summed = sampleTotal.addingReportingOverflow(colour.sampleCount)
            if summed.overflow {
                collector.record(.invalidPaletteSampleCount, .palette) {
                    $0.expected = "no-overflow"
                    $0.actual = "\(colour.paintNumber)"
                }
            } else {
                sampleTotal = summed.partialValue
            }
        }
        if let rasterAuthority, sampleTotal != UInt64(rasterAuthority.raster.pixelCount) {
            collector.record(.paletteSampleCountMismatch, .palette) {
                $0.expected = "\(rasterAuthority.raster.pixelCount)"
                $0.actual = "\(sampleTotal)"
            }
        }
    }

    static func validateRasterPaletteConsistency(
        rasterAuthority: GenerationEngine3DecodedSourceAuthority?,
        palette: GenerationEngine3PhysicalPalette?,
        collector: inout DiagnosticCollector
    ) {
        guard let rasterAuthority, let palette else { return }
        let raster = rasterAuthority.raster
        guard raster.width > 0, raster.height > 0 else { return }
        var identityByKey: [GenerationEngine3PhysicalPaletteColourKey: GenerationEngine3PhysicalColourIdentity] = [:]
        for colour in palette.colours {
            if let key = try? GenerationEngine3PhysicalPaletteColourKey.make(colour.rgb) {
                identityByKey[key] = colour.identity
            }
        }
        var observedCounts: [GenerationEngine3PhysicalColourIdentity: UInt64] = [:]
        let pixels = raster.pixels
        let width = raster.width
        let height = raster.height
        for y in 0..<height {
            for x in 0..<width {
                let index = y * width + x
                let pixel = pixels[index]
                guard pixel.red.isFinite, pixel.green.isFinite, pixel.blue.isFinite,
                      (0...1).contains(pixel.red),
                      (0...1).contains(pixel.green),
                      (0...1).contains(pixel.blue),
                      let key = try? GenerationEngine3PhysicalPaletteColourKey.make(pixel)
                else { continue }
                guard let identity = identityByKey[key] else {
                    collector.record(.rasterColourMissingFromPalette, .palette) {
                        $0.pixelIndex = index
                        $0.x = x
                        $0.y = y
                        $0.expected = "palette-entry"
                        $0.actual = "missing"
                    }
                    continue
                }
                observedCounts[identity, default: 0] += 1
            }
        }
        for colour in palette.colours {
            let observed = observedCounts[colour.identity, default: 0]
            if observed != colour.sampleCount {
                collector.record(.paletteSampleCountMismatch, .palette) {
                    $0.expected = "\(colour.sampleCount)"
                    $0.actual = "\(observed):\(colour.paintNumber)"
                }
            }
        }
    }

    static func validateRegions(
        _ regions: GenerationEngine3PhysicalRegions,
        rasterAuthority: GenerationEngine3DecodedSourceAuthority?,
        palette: GenerationEngine3PhysicalPalette?,
        collector: inout DiagnosticCollector
    ) -> Int {
        if regions.policy != .physicalRegionsV1 {
            collector.record(.unknownRegionPolicy, .regions) {
                $0.expected = GenerationEngine3PhysicalRegionPolicy.physicalRegionsV1.identifier
                $0.actual = regions.policy.identifier
            }
        }
        if regions.regions.isEmpty {
            collector.record(.emptyRegions, .regions)
        }
        let width = regions.lineage.width
        let height = regions.lineage.height
        if width <= 0 || height <= 0
            || regions.labelMap.width != width
            || regions.labelMap.height != height
        {
            collector.record(.regionDimensionMismatch, .regions) {
                $0.expected = "\(width)x\(height)"
                $0.actual = "\(regions.labelMap.width)x\(regions.labelMap.height)"
            }
        }
        if let rasterAuthority {
            let raster = rasterAuthority.raster
            if regions.lineage.sourceIdentity != rasterAuthority.sourceIdentity
                || regions.lineage.rasterPolicy != rasterAuthority.interpretationPolicy
                || regions.lineage.decoderImplementationIdentity != rasterAuthority.decoderImplementationIdentity
                || regions.lineage.sourceColourInterpretation != rasterAuthority.sourceColourInterpretation
                || regions.lineage.width != raster.width
                || regions.lineage.height != raster.height
                || regions.lineage.pixelCount != raster.pixelCount
                || regions.lineage.encodedByteCount != rasterAuthority.encodedSourceSnapshot.encodedBytes.count
            {
                collector.record(.regionLineageMismatch, .regions) {
                    $0.expected = "raster-lineage"
                    $0.actual = "region-lineage"
                }
            }
        }
        if let palette {
            if regions.lineage.palettePolicy != palette.policy
                || regions.lineage.palettePassIdentity != palette.passIdentity
                || regions.runIdentity != palette.runIdentity
                || regions.configurationIdentity != palette.configurationIdentity
            {
                collector.record(.regionLineageMismatch, .regions) {
                    $0.expected = "palette-lineage"
                    $0.actual = "region-lineage"
                }
            }
        }

        var seenIdentities: Set<GenerationEngine3PhysicalRegionIdentity> = []
        var claimed = [UInt32](repeating: 0, count: max(0, regions.lineage.pixelCount))
        var colourPixelCounts: [GenerationEngine3PhysicalColourIdentity: UInt64] = [:]

        for (offset, region) in regions.regions.enumerated() {
            let expectedLabel = UInt32(offset + 1)
            if region.label != expectedLabel {
                collector.record(.invalidRegionMembership, .regions) {
                    $0.regionIdentity = region.identity
                    $0.expected = "\(expectedLabel)"
                    $0.actual = "\(region.label)"
                }
            }
            if !seenIdentities.insert(region.identity).inserted {
                collector.record(.duplicateRegionIdentity, .regions) {
                    $0.regionIdentity = region.identity
                }
            }
            if region.rasterWidth != width || region.rasterHeight != height || region.lineage != regions.lineage {
                collector.record(.regionLineageMismatch, .regions) {
                    $0.regionIdentity = region.identity
                }
            }
            if region.colourIdentity != region.identity.colourIdentity {
                collector.record(.regionPaletteColourMissing, .regions) {
                    $0.regionIdentity = region.identity
                    $0.expected = "identity-colour"
                    $0.actual = "assigned-colour"
                }
            }
            if let palette {
                if let colour = palette.colour(identity: region.colourIdentity) {
                    if colour.paintNumber != region.paintNumber {
                        collector.record(.regionPaintNumberMismatch, .regions) {
                            $0.regionIdentity = region.identity
                            $0.expected = "\(colour.paintNumber)"
                            $0.actual = "\(region.paintNumber)"
                        }
                    }
                } else {
                    collector.record(.regionPaletteColourMissing, .regions) {
                        $0.regionIdentity = region.identity
                        $0.expected = "palette-colour"
                        $0.actual = "missing"
                    }
                }
            }
            let membership = inspectMembership(
                region,
                labelMap: regions.labelMap,
                claimed: &claimed,
                collector: &collector
            )
            if membership.count != region.pixelCount {
                collector.record(.regionPixelCountMismatch, .regions) {
                    $0.regionIdentity = region.identity
                    $0.expected = "\(membership.count)"
                    $0.actual = "\(region.pixelCount)"
                }
            }
            if membership.minX != region.bounds.minX
                || membership.minY != region.bounds.minY
                || membership.maxX != region.bounds.maxX
                || membership.maxY != region.bounds.maxY
            {
                collector.record(.regionBoundsMismatch, .regions) {
                    $0.regionIdentity = region.identity
                    $0.expected = "\(membership.minX),\(membership.minY),\(membership.maxX),\(membership.maxY)"
                    $0.actual = "\(region.bounds.minX),\(region.bounds.minY),\(region.bounds.maxX),\(region.bounds.maxY)"
                }
            }
            if membership.sumX != region.centroid.sumX
                || membership.sumY != region.centroid.sumY
                || membership.count != region.centroid.pixelCount
            {
                collector.record(.regionCentroidMismatch, .regions) {
                    $0.regionIdentity = region.identity
                }
            }
            if let seed = membership.seed, seed != region.identity.seedPixelIndex {
                collector.record(.regionSeedInconsistent, .regions) {
                    $0.regionIdentity = region.identity
                    $0.pixelIndex = seed
                    $0.expected = "\(seed)"
                    $0.actual = "\(region.identity.seedPixelIndex)"
                }
            }
            colourPixelCounts[region.colourIdentity, default: 0] += region.pixelCount
        }

        var covered = 0
        if width > 0, height > 0, regions.labelMap.pixelCount == width * height {
            for y in 0..<height {
                for x in 0..<width {
                    let index = y * width + x
                    let label: UInt32
                    do {
                        label = try regions.labelMap.label(pixelIndex: index)
                    } catch {
                        collector.record(.membershipIndexOutOfRange, .regions) {
                            $0.pixelIndex = index
                            $0.x = x
                            $0.y = y
                        }
                        continue
                    }
                    if label == 0 {
                        collector.record(.uncoveredPixel, .regions) {
                            $0.pixelIndex = index
                            $0.x = x
                            $0.y = y
                            $0.expected = "owned"
                            $0.actual = "0"
                        }
                        continue
                    }
                    guard let regionIndex = Int(exactly: label),
                          regionIndex >= 1,
                          regionIndex <= regions.regionCount
                    else {
                        collector.record(.invalidRegionMembership, .regions) {
                            $0.pixelIndex = index
                            $0.x = x
                            $0.y = y
                            $0.expected = "1...\(regions.regionCount)"
                            $0.actual = "\(label)"
                        }
                        continue
                    }
                    covered += 1
                    if claimed.indices.contains(index), claimed[index] != 0, claimed[index] != label {
                        collector.record(.duplicatePixelOwnership, .regions) {
                            $0.pixelIndex = index
                            $0.x = x
                            $0.y = y
                            $0.expected = "\(claimed[index])"
                            $0.actual = "\(label)"
                        }
                    }
                }
            }
        }
        if let palette {
            for colour in palette.colours {
                let owned = colourPixelCounts[colour.identity, default: 0]
                if owned != colour.sampleCount {
                    collector.record(.paletteSampleCountMismatch, .regions) {
                        $0.expected = "\(colour.sampleCount)"
                        $0.actual = "\(owned)"
                    }
                }
            }
        }
        return covered
    }

    static func inspectMembership(
        _ region: GenerationEngine3PhysicalRegion,
        labelMap: GenerationEngine3PhysicalRegionLabelMap,
        claimed: inout [UInt32],
        collector: inout DiagnosticCollector
    ) -> MembershipInspection {
        var inspection = MembershipInspection()
        let width = labelMap.width
        let height = labelMap.height
        for span in region.spans {
            if span.xStart >= span.xEnd || span.pixelCount <= 0 {
                collector.record(.invalidRegionMembership, .regions) {
                    $0.regionIdentity = region.identity
                    $0.y = span.y
                    $0.expected = "xStart<xEnd"
                    $0.actual = "\(span.xStart)..<\(span.xEnd)"
                }
                continue
            }
            if span.y < 0 || span.y >= height || span.xStart < 0 || span.xEnd > width {
                collector.record(.membershipIndexOutOfRange, .regions) {
                    $0.regionIdentity = region.identity
                    $0.x = span.xStart
                    $0.y = span.y
                }
                continue
            }
            for x in span.xStart..<span.xEnd {
                let index = span.y * width + x
                if claimed.indices.contains(index) {
                    if claimed[index] != 0 {
                        collector.record(.duplicatePixelOwnership, .regions) {
                            $0.regionIdentity = region.identity
                            $0.pixelIndex = index
                            $0.x = x
                            $0.y = span.y
                            $0.expected = "exclusive"
                            $0.actual = "\(claimed[index])"
                        }
                    } else {
                        claimed[index] = region.label
                    }
                }
                if let mapped = try? labelMap.label(pixelIndex: index), mapped != region.label {
                    collector.record(.invalidRegionMembership, .regions) {
                        $0.regionIdentity = region.identity
                        $0.pixelIndex = index
                        $0.x = x
                        $0.y = span.y
                        $0.expected = "\(region.label)"
                        $0.actual = "\(mapped)"
                    }
                }
                if inspection.seed == nil || (inspection.seed.map { index < $0 } ?? false) {
                    inspection.seed = index
                }
                inspection.count += 1
                inspection.sumX += Int64(x)
                inspection.sumY += Int64(span.y)
                inspection.minX = min(inspection.minX, x)
                inspection.maxX = max(inspection.maxX, x)
                inspection.minY = min(inspection.minY, span.y)
                inspection.maxY = max(inspection.maxY, span.y)
            }
        }
        return inspection
    }

    struct MembershipInspection {
        var count: UInt64 = 0
        var sumX: Int64 = 0
        var sumY: Int64 = 0
        var minX = Int.max
        var minY = Int.max
        var maxX = Int.min
        var maxY = Int.min
        var seed: Int?
    }
}
