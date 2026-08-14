//
//  GenerationEngine3PhysicalQualityCrossLayerChecks.swift
//  Jeska Studio
//
//  Geometry, annotation, cardinality, and lineage checks.
//

import Foundation

extension GenerationEngine3PhysicalQualityValidator {
    static func validateGeometry(
        _ geometries: GenerationEngine3PhysicalGeometries?,
        regions: GenerationEngine3PhysicalRegions?,
        rasterAuthority: GenerationEngine3DecodedSourceAuthority?,
        palette: GenerationEngine3PhysicalPalette?,
        collector: inout DiagnosticCollector
    ) {
        guard let geometries else {
            collector.record(.missingPhysicalGeometry, .geometry)
            return
        }
        if geometries.policy != .physicalGeometryV1 {
            collector.record(.unknownGeometryPolicy, .geometry) {
                $0.expected = GenerationEngine3PhysicalGeometryPolicy.physicalGeometryV1.identifier
                $0.actual = geometries.policy.identifier
            }
        }
        let width = geometries.lineage.width
        let height = geometries.lineage.height
        if width <= 0 || height <= 0 {
            collector.record(.geometryDimensionMismatch, .geometry) {
                $0.expected = "width>0,height>0"
                $0.actual = "\(width)x\(height)"
            }
        }
        if let rasterAuthority {
            let raster = rasterAuthority.raster
            if geometries.lineage.width != raster.width || geometries.lineage.height != raster.height {
                collector.record(.geometryDimensionMismatch, .geometry) {
                    $0.expected = "\(raster.width)x\(raster.height)"
                    $0.actual = "\(width)x\(height)"
                }
            }
        }
        if let regions {
            if geometries.runIdentity != regions.runIdentity
                || geometries.configurationIdentity != regions.configurationIdentity
                || geometries.lineage.sourceIdentity != regions.lineage.sourceIdentity
                || geometries.lineage.rasterPolicy != regions.lineage.rasterPolicy
                || geometries.lineage.palettePolicy != regions.lineage.palettePolicy
                || geometries.lineage.palettePassIdentity != regions.lineage.palettePassIdentity
                || geometries.lineage.regionPolicy != regions.policy
                || geometries.lineage.regionPassIdentity != regions.passIdentity
                || geometries.lineage.width != regions.lineage.width
                || geometries.lineage.height != regions.lineage.height
            {
                collector.record(.geometryLineageMismatch, .geometry) {
                    $0.expected = "region-lineage"
                    $0.actual = "geometry-lineage"
                }
            }
        }
        if let palette, geometries.lineage.palettePassIdentity != palette.passIdentity {
            collector.record(.geometryLineageMismatch, .geometry) {
                $0.expected = "palette-pass"
                $0.actual = "geometry-palette-pass"
            }
        }

        var seenIdentities: Set<GenerationEngine3PhysicalGeometryIdentity> = []
        var seenRegionIdentities: Set<GenerationEngine3PhysicalRegionIdentity> = []
        let exposed = regions.flatMap { try? exposedDirectedEdges(from: $0) }

        for (offset, geometry) in geometries.geometries.enumerated() {
            if geometry.lineage != geometries.lineage
                || geometry.rasterWidth != width
                || geometry.rasterHeight != height
            {
                collector.record(.geometryLineageMismatch, .geometry) {
                    $0.geometryIdentity = geometry.identity
                    $0.regionIdentity = geometry.regionIdentity
                }
            }
            if geometry.identity.geometryPolicyIdentifier != geometries.policy.identifier
                || geometry.identity.regionIdentity != geometry.regionIdentity
            {
                collector.record(.geometryRegionBindingMismatch, .geometry) {
                    $0.geometryIdentity = geometry.identity
                    $0.regionIdentity = geometry.regionIdentity
                }
            }
            if !seenIdentities.insert(geometry.identity).inserted {
                collector.record(.duplicateGeometryIdentity, .geometry) {
                    $0.geometryIdentity = geometry.identity
                }
            }
            if !seenRegionIdentities.insert(geometry.regionIdentity).inserted {
                collector.record(.regionGeometryCardinalityMismatch, .cardinality) {
                    $0.geometryIdentity = geometry.identity
                    $0.regionIdentity = geometry.regionIdentity
                }
            }
            if let regions {
                guard offset < regions.regions.count else {
                    collector.record(.regionGeometryCardinalityMismatch, .cardinality) {
                        $0.geometryIdentity = geometry.identity
                    }
                    validateGeometryTopology(geometry, width: width, height: height, collector: &collector)
                    continue
                }
                let region = regions.regions[offset]
                if geometry.regionIdentity != region.identity || geometry.regionLabel != region.label {
                    collector.record(.geometryRegionBindingMismatch, .geometry) {
                        $0.geometryIdentity = geometry.identity
                        $0.regionIdentity = geometry.regionIdentity
                        $0.expected = region.identity.regionPolicyIdentifier
                        $0.actual = geometry.regionIdentity.regionPolicyIdentifier
                    }
                }
                let expectedBounds = GenerationEngine3PhysicalGeometryBounds(
                    minX: region.bounds.minX,
                    minY: region.bounds.minY,
                    maxX: region.bounds.maxX + 1,
                    maxY: region.bounds.maxY + 1
                )
                if geometry.bounds != expectedBounds {
                    collector.record(.geometryBoundsMismatch, .geometry) {
                        $0.geometryIdentity = geometry.identity
                        $0.regionIdentity = region.identity
                        $0.expected = "\(expectedBounds.minX),\(expectedBounds.minY),\(expectedBounds.maxX),\(expectedBounds.maxY)"
                        $0.actual = "\(geometry.bounds.minX),\(geometry.bounds.minY),\(geometry.bounds.maxX),\(geometry.bounds.maxY)"
                    }
                }
                if let exposed, let expectedEdges = exposed[Int(region.label)] {
                    let actualEdges = directedEdges(from: geometry)
                    if actualEdges != expectedEdges {
                        collector.record(.geometryBoundaryMismatch, .geometry) {
                            $0.geometryIdentity = geometry.identity
                            $0.regionIdentity = region.identity
                            $0.expected = "\(expectedEdges.count)"
                            $0.actual = "\(actualEdges.count)"
                        }
                    }
                }
            }
            validateGeometryTopology(geometry, width: width, height: height, collector: &collector)
        }
    }

    static func validateGeometryTopology(
        _ geometry: GenerationEngine3PhysicalGeometry,
        width: Int,
        height: Int,
        collector: inout DiagnosticCollector
    ) {
        if geometry.contours.isEmpty {
            collector.record(.missingOuterContour, .geometry) {
                $0.geometryIdentity = geometry.identity
                $0.regionIdentity = geometry.regionIdentity
            }
            return
        }
        var sawOuter = false
        var expectedKind = GenerationEngine3PhysicalGeometryRingKind.outer
        var outerRings: [[GenerationEngine3PhysicalGeometryVertex]] = []
        var holePoints: [(Double, Double, GenerationEngine3PhysicalGeometryIdentity)] = []
        var undirected = Set<PhysicalQualityUndirectedCrack>()

        for contour in geometry.contours {
            if contour.kind == .outer {
                if expectedKind != .outer {
                    collector.record(.invalidGeometryTopology, .geometry) {
                        $0.geometryIdentity = geometry.identity
                        $0.regionIdentity = geometry.regionIdentity
                        $0.expected = "outers-before-holes"
                        $0.actual = contour.kind.rawValue
                    }
                }
                sawOuter = true
            } else {
                expectedKind = .hole
            }
            validateClosedRing(contour, geometry: geometry, width: width, height: height, collector: &collector)
            let twiceArea = signedTwiceArea(contour.vertices)
            switch contour.kind {
            case .outer:
                if twiceArea <= 0 {
                    collector.record(.windingMismatch, .geometry) {
                        $0.geometryIdentity = geometry.identity
                        $0.regionIdentity = geometry.regionIdentity
                        $0.expected = "outer-positive"
                        $0.actual = "\(twiceArea)"
                    }
                }
                outerRings.append(contour.vertices)
            case .hole:
                if twiceArea >= 0 {
                    collector.record(.windingMismatch, .geometry) {
                        $0.geometryIdentity = geometry.identity
                        $0.regionIdentity = geometry.regionIdentity
                        $0.expected = "hole-negative"
                        $0.actual = "\(twiceArea)"
                    }
                }
                if let centroid = vertexCentroid(contour.vertices) {
                    holePoints.append((centroid.0, centroid.1, geometry.identity))
                }
            }
            if rotateToCanonicalStart(contour.vertices) != contour.vertices {
                collector.record(.invalidGeometryTopology, .geometry) {
                    $0.geometryIdentity = geometry.identity
                    $0.regionIdentity = geometry.regionIdentity
                    $0.expected = "canonical-start"
                    $0.actual = "rotated"
                }
            }
            if hasSelfIntersection(contour.vertices) {
                collector.record(.selfIntersectingContour, .geometry) {
                    $0.geometryIdentity = geometry.identity
                    $0.regionIdentity = geometry.regionIdentity
                }
            }
            for index in 0..<contour.vertices.count {
                let start = contour.vertices[index]
                let end = contour.vertices[(index + 1) % contour.vertices.count]
                if !undirected.insert(PhysicalQualityUndirectedCrack(start, end)).inserted {
                    collector.record(.selfIntersectingContour, .geometry) {
                        $0.geometryIdentity = geometry.identity
                        $0.regionIdentity = geometry.regionIdentity
                        $0.x = start.x
                        $0.y = start.y
                        $0.expected = "exclusive-edge"
                        $0.actual = "shared"
                    }
                }
            }
        }
        if !sawOuter {
            collector.record(.missingOuterContour, .geometry) {
                $0.geometryIdentity = geometry.identity
                $0.regionIdentity = geometry.regionIdentity
            }
        }
        for point in holePoints {
            let contained = outerRings.contains { ring in
                pointInRing(point.0, point.1, vertices: ring)
            }
            if !contained {
                collector.record(.holeNotAssociated, .geometry) {
                    $0.geometryIdentity = point.2
                    $0.regionIdentity = geometry.regionIdentity
                }
            }
        }
        if hasCrossContourIntersection(geometry.contours) {
            collector.record(.selfIntersectingContour, .geometry) {
                $0.geometryIdentity = geometry.identity
                $0.regionIdentity = geometry.regionIdentity
                $0.expected = "no-crossings"
                $0.actual = "cross-contour"
            }
        }
    }

    static func validateClosedRing(
        _ contour: GenerationEngine3PhysicalGeometryContour,
        geometry: GenerationEngine3PhysicalGeometry,
        width: Int,
        height: Int,
        collector: inout DiagnosticCollector
    ) {
        if contour.vertices.count < 4 {
            collector.record(.openContour, .geometry) {
                $0.geometryIdentity = geometry.identity
                $0.regionIdentity = geometry.regionIdentity
                $0.expected = ">=4"
                $0.actual = "\(contour.vertices.count)"
            }
            return
        }
        for (index, vertex) in contour.vertices.enumerated() {
            if vertex.x < 0 || vertex.y < 0 || vertex.x > width || vertex.y > height {
                collector.record(.contourVertexOutOfBounds, .geometry) {
                    $0.geometryIdentity = geometry.identity
                    $0.regionIdentity = geometry.regionIdentity
                    $0.x = vertex.x
                    $0.y = vertex.y
                    $0.expected = "[0...\(width)]x[0...\(height)]"
                    $0.actual = "\(vertex.x),\(vertex.y)"
                }
            }
            if !geometry.bounds.contains(vertex) {
                collector.record(.geometryBoundsMismatch, .geometry) {
                    $0.geometryIdentity = geometry.identity
                    $0.regionIdentity = geometry.regionIdentity
                    $0.x = vertex.x
                    $0.y = vertex.y
                }
            }
            let next = contour.vertices[(index + 1) % contour.vertices.count]
            if PhysicalQualityCardinal.of(from: vertex, to: next) == nil {
                collector.record(.openContour, .geometry) {
                    $0.geometryIdentity = geometry.identity
                    $0.regionIdentity = geometry.regionIdentity
                    $0.x = vertex.x
                    $0.y = vertex.y
                    $0.expected = "unit-orthogonal"
                    $0.actual = "\(next.x),\(next.y)"
                }
            }
            if vertex == next {
                collector.record(.invalidGeometryTopology, .geometry) {
                    $0.geometryIdentity = geometry.identity
                    $0.regionIdentity = geometry.regionIdentity
                    $0.expected = "nonzero-edge"
                    $0.actual = "zero-length"
                }
            }
        }
    }

    static func validateAnnotations(
        _ annotations: GenerationEngine3PhysicalAnnotations?,
        regions: GenerationEngine3PhysicalRegions?,
        geometries: GenerationEngine3PhysicalGeometries?,
        rasterAuthority: GenerationEngine3DecodedSourceAuthority?,
        palette: GenerationEngine3PhysicalPalette?,
        collector: inout DiagnosticCollector
    ) {
        guard let annotations else {
            collector.record(.missingPhysicalAnnotation, .annotations)
            return
        }
        if annotations.policy != .physicalAnnotationV1 {
            collector.record(.unknownAnnotationPolicy, .annotations) {
                $0.expected = GenerationEngine3PhysicalAnnotationPolicy.physicalAnnotationV1.identifier
                $0.actual = annotations.policy.identifier
            }
        }
        let width = annotations.lineage.width
        let height = annotations.lineage.height
        if let regions {
            if annotations.runIdentity != regions.runIdentity
                || annotations.configurationIdentity != regions.configurationIdentity
                || annotations.lineage.sourceIdentity != regions.lineage.sourceIdentity
                || annotations.lineage.regionPolicy != regions.policy
                || annotations.lineage.regionPassIdentity != regions.passIdentity
                || annotations.lineage.width != regions.lineage.width
                || annotations.lineage.height != regions.lineage.height
            {
                collector.record(.annotationLineageMismatch, .annotations) {
                    $0.expected = "region-lineage"
                    $0.actual = "annotation-lineage"
                }
            }
        }
        if let geometries {
            if annotations.lineage.geometryPolicy != geometries.policy
                || annotations.lineage.geometryPassIdentity != geometries.passIdentity
            {
                collector.record(.annotationLineageMismatch, .annotations) {
                    $0.expected = "geometry-lineage"
                    $0.actual = "annotation-lineage"
                }
            }
        }
        if let rasterAuthority, annotations.lineage.width != rasterAuthority.raster.width {
            collector.record(.annotationLineageMismatch, .annotations) {
                $0.expected = "raster-width"
                $0.actual = "\(annotations.lineage.width)"
            }
        }
        if let palette, annotations.lineage.palettePassIdentity != palette.passIdentity {
            collector.record(.annotationLineageMismatch, .annotations) {
                $0.expected = "palette-pass"
                $0.actual = "annotation-palette-pass"
            }
        }

        var seenIdentities: Set<GenerationEngine3PhysicalAnnotationIdentity> = []
        var seenRegionIdentities: Set<GenerationEngine3PhysicalRegionIdentity> = []
        for (offset, annotation) in annotations.annotations.enumerated() {
            if annotation.lineage != annotations.lineage
                || annotation.rasterWidth != width
                || annotation.rasterHeight != height
            {
                collector.record(.annotationLineageMismatch, .annotations) {
                    $0.annotationIdentity = annotation.identity
                    $0.regionIdentity = annotation.regionIdentity
                }
            }
            if annotation.identity.annotationPolicyIdentifier != annotations.policy.identifier
                || annotation.identity.regionIdentity != annotation.regionIdentity
            {
                collector.record(.annotationRegionBindingMismatch, .annotations) {
                    $0.annotationIdentity = annotation.identity
                    $0.regionIdentity = annotation.regionIdentity
                }
            }
            if !seenIdentities.insert(annotation.identity).inserted {
                collector.record(.duplicateAnnotationIdentity, .annotations) {
                    $0.annotationIdentity = annotation.identity
                }
            }
            if !seenRegionIdentities.insert(annotation.regionIdentity).inserted {
                collector.record(.regionAnnotationCardinalityMismatch, .cardinality) {
                    $0.annotationIdentity = annotation.identity
                    $0.regionIdentity = annotation.regionIdentity
                }
            }
            if annotation.paintNumber < GenerationEngine3PhysicalPalettePolicy.firstPaintNumber {
                collector.record(.annotationPaintNumberMismatch, .annotations) {
                    $0.annotationIdentity = annotation.identity
                    $0.regionIdentity = annotation.regionIdentity
                    $0.expected = ">=1"
                    $0.actual = "\(annotation.paintNumber)"
                }
            }
            if !annotation.position.isFinite {
                collector.record(.nonFiniteAnnotationPosition, .annotations) {
                    $0.annotationIdentity = annotation.identity
                    $0.regionIdentity = annotation.regionIdentity
                }
                continue
            }
            let containing = containingPixel(annotation.position)
            if let containing {
                let expectedX = Double(containing.x) + 0.5
                let expectedY = Double(containing.y) + 0.5
                if annotation.position.x != expectedX || annotation.position.y != expectedY {
                    collector.record(.annotationCoordinateConventionMismatch, .annotations) {
                        $0.annotationIdentity = annotation.identity
                        $0.regionIdentity = annotation.regionIdentity
                        $0.x = containing.x
                        $0.y = containing.y
                        $0.expected = "\(expectedX),\(expectedY)"
                        $0.actual = "\(annotation.position.x),\(annotation.position.y)"
                    }
                }
            } else {
                collector.record(.nonFiniteAnnotationPosition, .annotations) {
                    $0.annotationIdentity = annotation.identity
                    $0.regionIdentity = annotation.regionIdentity
                }
                continue
            }

            let region: GenerationEngine3PhysicalRegion?
            if let regions, offset < regions.regions.count {
                region = regions.regions[offset]
            } else if let regions {
                region = regions.region(identity: annotation.regionIdentity)
            } else {
                region = nil
            }
            if let regions, let region {
                if annotation.regionIdentity != region.identity || annotation.regionLabel != region.label {
                    collector.record(.annotationRegionBindingMismatch, .annotations) {
                        $0.annotationIdentity = annotation.identity
                        $0.regionIdentity = annotation.regionIdentity
                        $0.expected = "\(region.label)"
                        $0.actual = "\(annotation.regionLabel)"
                    }
                }
                if annotation.paintNumber != region.paintNumber {
                    collector.record(.annotationPaintNumberMismatch, .annotations) {
                        $0.annotationIdentity = annotation.identity
                        $0.regionIdentity = region.identity
                        $0.expected = "\(region.paintNumber)"
                        $0.actual = "\(annotation.paintNumber)"
                    }
                }
                if let pixel = containing {
                    let owned: Bool
                    if let mapped = try? regions.labelMap.label(x: pixel.x, y: pixel.y) {
                        owned = mapped == region.label
                    } else {
                        owned = false
                        collector.record(.annotationOutsideRegion, .annotations) {
                            $0.annotationIdentity = annotation.identity
                            $0.regionIdentity = region.identity
                            $0.x = pixel.x
                            $0.y = pixel.y
                        }
                    }
                    if !owned {
                        let geometry = geometries?.geometry(regionIdentity: region.identity)
                            ?? (offset < (geometries?.geometries.count ?? 0) ? geometries?.geometries[offset] : nil)
                        if let geometry, isInsideHole(annotation.position, geometry: geometry) {
                            collector.record(.annotationInsideHole, .annotations) {
                                $0.annotationIdentity = annotation.identity
                                $0.regionIdentity = region.identity
                                $0.geometryIdentity = geometry.identity
                                $0.x = pixel.x
                                $0.y = pixel.y
                            }
                        } else {
                            collector.record(.annotationOutsideRegion, .annotations) {
                                $0.annotationIdentity = annotation.identity
                                $0.regionIdentity = region.identity
                                $0.x = pixel.x
                                $0.y = pixel.y
                            }
                        }
                    }
                }
            }

            let geometry: GenerationEngine3PhysicalGeometry?
            if let geometries, offset < geometries.geometries.count {
                geometry = geometries.geometries[offset]
            } else {
                geometry = geometries?.geometry(regionIdentity: annotation.regionIdentity)
            }
            if let geometry {
                if annotation.geometryIdentity != geometry.identity
                    || annotation.regionIdentity != geometry.regionIdentity
                {
                    collector.record(.annotationGeometryBindingMismatch, .annotations) {
                        $0.annotationIdentity = annotation.identity
                        $0.geometryIdentity = annotation.geometryIdentity
                        $0.regionIdentity = annotation.regionIdentity
                    }
                }
                if annotation.position.isFinite {
                    let geometryContains = evenOddContains(annotation.position, geometry: geometry)
                    let membershipOwns: Bool
                    if let regions, let pixel = containing,
                       let mapped = try? regions.labelMap.label(x: pixel.x, y: pixel.y)
                    {
                        membershipOwns = mapped == annotation.regionLabel
                    } else {
                        membershipOwns = false
                    }
                    if membershipOwns && !geometryContains {
                        collector.record(.annotationGeometryDisagreement, .annotations) {
                            $0.annotationIdentity = annotation.identity
                            $0.geometryIdentity = geometry.identity
                            $0.regionIdentity = annotation.regionIdentity
                        }
                    }
                }
            }
        }
    }

    static func validateCardinality(
        regions: GenerationEngine3PhysicalRegions?,
        geometries: GenerationEngine3PhysicalGeometries?,
        annotations: GenerationEngine3PhysicalAnnotations?,
        collector: inout DiagnosticCollector
    ) {
        guard let regions else { return }
        if let geometries {
            if regions.regionCount != geometries.geometryCount {
                collector.record(.regionGeometryCardinalityMismatch, .cardinality) {
                    $0.expected = "\(regions.regionCount)"
                    $0.actual = "\(geometries.geometryCount)"
                }
            }
            for region in regions.regions {
                let matches = geometries.geometries.filter { $0.regionIdentity == region.identity }
                if matches.count != 1 {
                    collector.record(.regionGeometryCardinalityMismatch, .cardinality) {
                        $0.regionIdentity = region.identity
                        $0.expected = "1"
                        $0.actual = "\(matches.count)"
                    }
                }
            }
            for geometry in geometries.geometries {
                if regions.region(identity: geometry.regionIdentity) == nil {
                    collector.record(.regionGeometryCardinalityMismatch, .cardinality) {
                        $0.geometryIdentity = geometry.identity
                        $0.regionIdentity = geometry.regionIdentity
                        $0.expected = "region"
                        $0.actual = "missing"
                    }
                }
            }
        }
        if let annotations {
            if regions.regionCount != annotations.annotationCount {
                collector.record(.regionAnnotationCardinalityMismatch, .cardinality) {
                    $0.expected = "\(regions.regionCount)"
                    $0.actual = "\(annotations.annotationCount)"
                }
            }
            for region in regions.regions {
                let matches = annotations.annotations.filter { $0.regionIdentity == region.identity }
                if matches.count != 1 {
                    collector.record(.regionAnnotationCardinalityMismatch, .cardinality) {
                        $0.regionIdentity = region.identity
                        $0.expected = "1"
                        $0.actual = "\(matches.count)"
                    }
                }
            }
            for annotation in annotations.annotations {
                if regions.region(identity: annotation.regionIdentity) == nil {
                    collector.record(.regionAnnotationCardinalityMismatch, .cardinality) {
                        $0.annotationIdentity = annotation.identity
                        $0.regionIdentity = annotation.regionIdentity
                        $0.expected = "region"
                        $0.actual = "missing"
                    }
                }
            }
        }
    }

    static func validateLineage(
        request: GenerationEngine3PhysicalQualityRequest,
        collector: inout DiagnosticCollector
    ) {
        var sources: [GenerationEngine3SourceIdentity] = []
        var runs: [GenerationEngine3RunIdentity] = []
        var configs: [GenerationEngine3ConfigurationIdentity] = []
        var widths: [Int] = []
        var heights: [Int] = []
        var pixels: [Int] = []
        if let raster = request.decodedSource {
            sources.append(raster.sourceIdentity)
            widths.append(raster.raster.width)
            heights.append(raster.raster.height)
            pixels.append(raster.raster.pixelCount)
        }
        if let palette = request.physicalPalette {
            sources.append(palette.rasterBinding.sourceIdentity)
            runs.append(palette.runIdentity)
            configs.append(palette.configurationIdentity)
            widths.append(palette.rasterBinding.width)
            heights.append(palette.rasterBinding.height)
            pixels.append(palette.rasterBinding.pixelCount)
        }
        if let regions = request.physicalRegions {
            sources.append(regions.lineage.sourceIdentity)
            runs.append(regions.runIdentity)
            configs.append(regions.configurationIdentity)
            widths.append(regions.lineage.width)
            heights.append(regions.lineage.height)
            pixels.append(regions.lineage.pixelCount)
        }
        if let geometries = request.physicalGeometries {
            sources.append(geometries.lineage.sourceIdentity)
            runs.append(geometries.runIdentity)
            configs.append(geometries.configurationIdentity)
            widths.append(geometries.lineage.width)
            heights.append(geometries.lineage.height)
            pixels.append(geometries.lineage.pixelCount)
        }
        if let annotations = request.physicalAnnotations {
            sources.append(annotations.lineage.sourceIdentity)
            runs.append(annotations.runIdentity)
            configs.append(annotations.configurationIdentity)
            widths.append(annotations.lineage.width)
            heights.append(annotations.lineage.height)
            pixels.append(annotations.lineage.pixelCount)
        }
        if let requested = request.runIdentity {
            runs.append(requested)
        }
        if let requested = request.configurationIdentity {
            configs.append(requested)
        }
        if let first = sources.first, sources.contains(where: { $0 != first }) {
            collector.record(.sourceIdentityMismatch, .lineage)
        }
        if let first = runs.first, runs.contains(where: { $0 != first }) {
            collector.record(.runIdentityMismatch, .lineage)
        }
        if let first = configs.first, configs.contains(where: { $0 != first }) {
            collector.record(.configurationIdentityMismatch, .lineage)
        }
        if let firstW = widths.first, widths.contains(where: { $0 != firstW })
            || (heights.first.map { firstH in heights.contains(where: { $0 != firstH }) } ?? false)
            || (pixels.first.map { firstP in pixels.contains(where: { $0 != firstP }) } ?? false)
        {
            collector.record(.dimensionBindingMismatch, .lineage)
        }
        if let regions = request.physicalRegions, let palette = request.physicalPalette,
           regions.lineage.palettePassIdentity != palette.passIdentity
        {
            collector.record(.passIdentityMismatch, .lineage) {
                $0.expected = "palette-pass"
                $0.actual = "region-palette-pass"
            }
        }
        if let geometries = request.physicalGeometries, let regions = request.physicalRegions,
           geometries.lineage.regionPassIdentity != regions.passIdentity
        {
            collector.record(.passIdentityMismatch, .lineage) {
                $0.expected = "region-pass"
                $0.actual = "geometry-region-pass"
            }
        }
        if let annotations = request.physicalAnnotations, let geometries = request.physicalGeometries,
           annotations.lineage.geometryPassIdentity != geometries.passIdentity
        {
            collector.record(.passIdentityMismatch, .lineage) {
                $0.expected = "geometry-pass"
                $0.actual = "annotation-geometry-pass"
            }
        }
    }

    static func assembleLineage(
        request: GenerationEngine3PhysicalQualityRequest
    ) -> GenerationEngine3PhysicalQualityLineage {
        let raster = request.decodedSource
        let palette = request.physicalPalette
        let regions = request.physicalRegions
        let geometries = request.physicalGeometries
        let annotations = request.physicalAnnotations
        return GenerationEngine3PhysicalQualityLineage(
            sourceIdentity: raster?.sourceIdentity
                ?? palette?.rasterBinding.sourceIdentity
                ?? regions?.lineage.sourceIdentity
                ?? geometries?.lineage.sourceIdentity
                ?? annotations?.lineage.sourceIdentity,
            rasterPolicy: raster?.interpretationPolicy
                ?? palette?.rasterBinding.interpretationPolicy
                ?? regions?.lineage.rasterPolicy,
            palettePolicy: palette?.policy ?? regions?.lineage.palettePolicy,
            palettePassIdentity: palette?.passIdentity ?? regions?.lineage.palettePassIdentity,
            regionPolicy: regions?.policy ?? geometries?.lineage.regionPolicy,
            regionPassIdentity: regions?.passIdentity ?? geometries?.lineage.regionPassIdentity,
            geometryPolicy: geometries?.policy ?? annotations?.lineage.geometryPolicy,
            geometryPassIdentity: geometries?.passIdentity ?? annotations?.lineage.geometryPassIdentity,
            annotationPolicy: annotations?.policy,
            annotationPassIdentity: annotations?.passIdentity,
            decoderImplementationIdentity: raster?.decoderImplementationIdentity
                ?? palette?.rasterBinding.decoderImplementationIdentity
                ?? regions?.lineage.decoderImplementationIdentity,
            sourceColourInterpretation: raster?.sourceColourInterpretation
                ?? palette?.rasterBinding.sourceColourInterpretation
                ?? regions?.lineage.sourceColourInterpretation,
            width: raster?.raster.width ?? palette?.rasterBinding.width ?? regions?.lineage.width,
            height: raster?.raster.height ?? palette?.rasterBinding.height ?? regions?.lineage.height,
            pixelCount: raster?.raster.pixelCount ?? palette?.rasterBinding.pixelCount ?? regions?.lineage.pixelCount,
            encodedByteCount: raster?.encodedSourceSnapshot.encodedBytes.count
                ?? palette?.rasterBinding.encodedByteCount
                ?? regions?.lineage.encodedByteCount
        )
    }

    static func exposedDirectedEdges(
        from regions: GenerationEngine3PhysicalRegions
    ) throws -> [Int: Set<PhysicalQualityDirectedCrack>] {
        let width = regions.labelMap.width
        let height = regions.labelMap.height
        var edges: [Int: Set<PhysicalQualityDirectedCrack>] = [:]
        for region in regions.regions {
            edges[Int(region.label)] = []
        }
        for y in 0..<height {
            for x in 0..<width {
                let label = try regions.labelMap.label(x: x, y: y)
                guard label > 0 else { continue }
                let index = Int(label)
                if try isExposed(regions: regions, x: x, y: y, dx: 0, dy: -1, label: label) {
                    edges[index, default: []].insert(PhysicalQualityDirectedCrack(x0: x, y0: y, x1: x + 1, y1: y))
                }
                if try isExposed(regions: regions, x: x, y: y, dx: 1, dy: 0, label: label) {
                    edges[index, default: []].insert(PhysicalQualityDirectedCrack(x0: x + 1, y0: y, x1: x + 1, y1: y + 1))
                }
                if try isExposed(regions: regions, x: x, y: y, dx: 0, dy: 1, label: label) {
                    edges[index, default: []].insert(PhysicalQualityDirectedCrack(x0: x + 1, y0: y + 1, x1: x, y1: y + 1))
                }
                if try isExposed(regions: regions, x: x, y: y, dx: -1, dy: 0, label: label) {
                    edges[index, default: []].insert(PhysicalQualityDirectedCrack(x0: x, y0: y + 1, x1: x, y1: y))
                }
            }
        }
        return edges
    }

    static func isExposed(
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

    static func directedEdges(
        from geometry: GenerationEngine3PhysicalGeometry
    ) -> Set<PhysicalQualityDirectedCrack> {
        var edges: Set<PhysicalQualityDirectedCrack> = []
        for contour in geometry.contours {
            guard !contour.vertices.isEmpty else { continue }
            for index in 0..<contour.vertices.count {
                let start = contour.vertices[index]
                let end = contour.vertices[(index + 1) % contour.vertices.count]
                edges.insert(PhysicalQualityDirectedCrack(start: start, end: end))
            }
        }
        return edges
    }

    static func signedTwiceArea(_ vertices: [GenerationEngine3PhysicalGeometryVertex]) -> Int64 {
        guard vertices.count >= 3 else { return 0 }
        var area: Int64 = 0
        for index in 0..<vertices.count {
            let a = vertices[index]
            let b = vertices[(index + 1) % vertices.count]
            area += Int64(a.x) * Int64(b.y) - Int64(b.x) * Int64(a.y)
        }
        return area
    }

    static func rotateToCanonicalStart(
        _ vertices: [GenerationEngine3PhysicalGeometryVertex]
    ) -> [GenerationEngine3PhysicalGeometryVertex] {
        guard let first = vertices.enumerated().min(by: { lhs, rhs in
            if lhs.element.y != rhs.element.y { return lhs.element.y < rhs.element.y }
            return lhs.element.x < rhs.element.x
        }) else { return vertices }
        if first.offset == 0 { return vertices }
        return Array(vertices[first.offset...]) + Array(vertices[..<first.offset])
    }

    static func vertexCentroid(
        _ vertices: [GenerationEngine3PhysicalGeometryVertex]
    ) -> (Double, Double)? {
        guard !vertices.isEmpty else { return nil }
        var sumX: Int64 = 0
        var sumY: Int64 = 0
        for vertex in vertices {
            sumX += Int64(vertex.x)
            sumY += Int64(vertex.y)
        }
        let count = Double(vertices.count)
        return (Double(sumX) / count, Double(sumY) / count)
    }

    static func hasSelfIntersection(
        _ vertices: [GenerationEngine3PhysicalGeometryVertex]
    ) -> Bool {
        let count = vertices.count
        guard count >= 4 else { return false }
        for i in 0..<count {
            let a1 = vertices[i]
            let a2 = vertices[(i + 1) % count]
            for j in (i + 1)..<count {
                if abs(i - j) <= 1 || (i == 0 && j == count - 1) { continue }
                let b1 = vertices[j]
                let b2 = vertices[(j + 1) % count]
                if properIntersection(a1, a2, b1, b2) {
                    return true
                }
            }
        }
        return false
    }

    static func hasCrossContourIntersection(
        _ contours: [GenerationEngine3PhysicalGeometryContour]
    ) -> Bool {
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
                            return true
                        }
                    }
                }
            }
        }
        return false
    }

    static func properIntersection(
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

    static func orientation(
        _ p: GenerationEngine3PhysicalGeometryVertex,
        _ q: GenerationEngine3PhysicalGeometryVertex,
        _ r: GenerationEngine3PhysicalGeometryVertex
    ) -> Int {
        let left = (Int64(q.y) - Int64(p.y)) * (Int64(r.x) - Int64(q.x))
        let right = (Int64(q.x) - Int64(p.x)) * (Int64(r.y) - Int64(q.y))
        if left > right { return 1 }
        if left < right { return -1 }
        return 0
    }

    static func collinearOverlap(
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

    static func pointInRing(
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

    static func evenOddContains(
        _ position: GenerationEngine3PhysicalAnnotationCoordinate,
        geometry: GenerationEngine3PhysicalGeometry
    ) -> Bool {
        var inside = false
        for contour in geometry.contours {
            if pointInRing(position.x, position.y, vertices: contour.vertices) {
                inside.toggle()
            }
        }
        return inside
    }

    static func isInsideHole(
        _ position: GenerationEngine3PhysicalAnnotationCoordinate,
        geometry: GenerationEngine3PhysicalGeometry
    ) -> Bool {
        let inOuter = geometry.outerContours.contains {
            pointInRing(position.x, position.y, vertices: $0.vertices)
        }
        let inHole = geometry.holeContours.contains {
            pointInRing(position.x, position.y, vertices: $0.vertices)
        }
        return inOuter && inHole
    }

    static func containingPixel(
        _ position: GenerationEngine3PhysicalAnnotationCoordinate
    ) -> (x: Int, y: Int)? {
        guard position.isFinite else { return nil }
        let x = position.x.rounded(.down)
        let y = position.y.rounded(.down)
        guard x >= Double(Int.min), x <= Double(Int.max),
              y >= Double(Int.min), y <= Double(Int.max)
        else { return nil }
        return (Int(x), Int(y))
    }
}
