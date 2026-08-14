//
//  GenerationEngine3PhysicalAnnotationMaterializer.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Physical Annotation Materialization.
//
//  Derives one numeric label position per E3.66 physical region, using E3.67
//  geometry for consistency. Physical Region remains the membership and paint-
//  number authority. This does not replace semantic Annotation & Label
//  Planning, resolve collisions, render labels, or promote Engine 1 / export
//  / preview label maps.
//

import Foundation

/// Fail-closed request for one Physical Annotation Materialization pass.
nonisolated struct GenerationEngine3PhysicalAnnotationRequest: Sendable {
    let physicalRegions: GenerationEngine3PhysicalRegions?
    let physicalGeometries: GenerationEngine3PhysicalGeometries?
    let decodedSource: GenerationEngine3DecodedSourceAuthority?
    let physicalPalette: GenerationEngine3PhysicalPalette?
    let runIdentity: GenerationEngine3RunIdentity?
    let configurationIdentity: GenerationEngine3ConfigurationIdentity?
    let passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity?
    let annotationPolicy: GenerationEngine3PhysicalAnnotationPolicy?

    init(
        physicalRegions: GenerationEngine3PhysicalRegions?,
        physicalGeometries: GenerationEngine3PhysicalGeometries?,
        decodedSource: GenerationEngine3DecodedSourceAuthority? = nil,
        physicalPalette: GenerationEngine3PhysicalPalette? = nil,
        runIdentity: GenerationEngine3RunIdentity?,
        configurationIdentity: GenerationEngine3ConfigurationIdentity?,
        passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity?,
        annotationPolicy: GenerationEngine3PhysicalAnnotationPolicy? = .physicalAnnotationV1
    ) {
        self.physicalRegions = physicalRegions
        self.physicalGeometries = physicalGeometries
        self.decodedSource = decodedSource
        self.physicalPalette = physicalPalette
        self.runIdentity = runIdentity
        self.configurationIdentity = configurationIdentity
        self.passIdentity = passIdentity
        self.annotationPolicy = annotationPolicy
    }
}

/// Physical Annotation Materialization entrypoint.
///
/// Algorithm (`ge3.physical-annotation.v1`):
/// 1. Bind physical regions and physical geometry; fail closed on missing
///    authority or lineage mismatch. Membership is not mutated.
/// 2. For each physical region, in collection order, bind the matching
///    geometry and the region's authoritative paint number.
/// 3. Primary candidate: integer pixel `(floor(cx + 0.5), floor(cy + 0.5))`
///    from the E3.66 centroid. Reject it when it is out of raster or not
///    owned by this region (holes and concave exterior).
/// 4. Fallback: the owned pixel nearest the centroid by Euclidean distance
///    on integer pixel coordinates; ties break by raster order `(y, x)`.
/// 5. Place the annotation at that pixel's centre `(x + 0.5, y + 0.5)`.
/// 6. Validate membership via the E3.66 label map. Validate geometry
///    consistency with even-odd fill of the bound contours. An owned pixel
///    whose centre is outside the bound geometry is disagreement — fail closed.
/// 7. Identity is policy + physical region identity. Order matches region order.
///
/// Collision resolution, typography, and rendering are out of scope.
nonisolated enum GenerationEngine3PhysicalAnnotationMaterializer {
    static func materialize(
        from physicalRegions: GenerationEngine3PhysicalRegions,
        physicalGeometries: GenerationEngine3PhysicalGeometries,
        decodedSource: GenerationEngine3DecodedSourceAuthority? = nil,
        physicalPalette: GenerationEngine3PhysicalPalette? = nil,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity,
        annotationPolicy: GenerationEngine3PhysicalAnnotationPolicy = .physicalAnnotationV1
    ) throws -> GenerationEngine3PhysicalAnnotations {
        try materialize(
            request: GenerationEngine3PhysicalAnnotationRequest(
                physicalRegions: physicalRegions,
                physicalGeometries: physicalGeometries,
                decodedSource: decodedSource,
                physicalPalette: physicalPalette,
                runIdentity: runIdentity,
                configurationIdentity: configurationIdentity,
                passIdentity: passIdentity,
                annotationPolicy: annotationPolicy
            )
        )
    }

    static func materialize(
        request: GenerationEngine3PhysicalAnnotationRequest
    ) throws -> GenerationEngine3PhysicalAnnotations {
        let policy = try requirePolicy(request.annotationPolicy)
        guard let regions = request.physicalRegions else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .missingPhysicalRegions,
                detail: "Physical annotation materialization requires physical region authority."
            )
        }
        guard let geometries = request.physicalGeometries else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .missingPhysicalGeometry,
                detail: "Physical annotation materialization requires physical geometry authority."
            )
        }
        guard let runIdentity = request.runIdentity,
              let passIdentity = request.passIdentity
        else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .missingLineage,
                detail: "Physical annotation materialization requires run and pass lineage."
            )
        }
        guard let configurationIdentity = request.configurationIdentity else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .missingConfiguration,
                detail: "Physical annotation materialization requires configuration identity."
            )
        }
        guard passIdentity != GenerationEngine3PhysicalAnnotationPassIdentity("") else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .missingLineage,
                detail: "Physical annotation materialization requires a non-empty physical annotation pass identity."
            )
        }

        try validateBinding(
            regions: regions,
            geometries: geometries,
            decodedSource: request.decodedSource,
            physicalPalette: request.physicalPalette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity
        )

        do {
            try GenerationEngine3PhysicalRegionMaterializer.validate(
                regions,
                palette: request.physicalPalette
            )
        } catch {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .invalidMembership,
                detail: "Physical annotation materialization requires valid physical region membership."
            )
        }

        let lineage = GenerationEngine3PhysicalAnnotationLineage(
            sourceIdentity: regions.lineage.sourceIdentity,
            rasterPolicy: regions.lineage.rasterPolicy,
            palettePolicy: regions.lineage.palettePolicy,
            palettePassIdentity: regions.lineage.palettePassIdentity,
            regionPolicy: regions.policy,
            regionPassIdentity: regions.passIdentity,
            geometryPolicy: geometries.policy,
            geometryPassIdentity: geometries.passIdentity,
            decoderImplementationIdentity: regions.lineage.decoderImplementationIdentity,
            sourceColourInterpretation: regions.lineage.sourceColourInterpretation,
            width: regions.lineage.width,
            height: regions.lineage.height,
            pixelCount: regions.lineage.pixelCount,
            encodedByteCount: regions.lineage.encodedByteCount
        )

        var annotations: [GenerationEngine3PhysicalAnnotation] = []
        annotations.reserveCapacity(regions.regionCount)

        for (offset, region) in regions.regions.enumerated() {
            guard offset < geometries.geometries.count else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .missingPhysicalGeometry,
                    detail: "Physical annotation materialization requires geometry for every physical region."
                )
            }
            let geometry = geometries.geometries[offset]
            let annotation = try materializeAnnotation(
                for: region,
                geometry: geometry,
                labelMap: regions.labelMap,
                policy: policy,
                lineage: lineage
            )
            annotations.append(annotation)
        }

        let result = GenerationEngine3PhysicalAnnotations(
            policy: policy,
            passIdentity: passIdentity,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            lineage: lineage,
            annotations: annotations
        )
        try validate(result, regions: regions, geometries: geometries)
        return result
    }

    /// Invariant check for a physical annotation collection.
    ///
    /// Used by materialization and by tests that inject invalid annotations.
    static func validate(
        _ annotations: GenerationEngine3PhysicalAnnotations,
        regions: GenerationEngine3PhysicalRegions? = nil,
        geometries: GenerationEngine3PhysicalGeometries? = nil
    ) throws {
        guard annotations.policy == .physicalAnnotationV1 else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation validation requires ge3.physical-annotation.v1."
            )
        }
        guard annotations.passIdentity != GenerationEngine3PhysicalAnnotationPassIdentity("") else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .missingLineage,
                detail: "Physical annotation validation requires a non-empty annotation pass identity."
            )
        }

        let width = annotations.lineage.width
        let height = annotations.lineage.height
        guard width > 0, height > 0 else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .invalidRasterValues,
                detail: "Physical annotation raster dimensions must be positive."
            )
        }

        if let regions {
            guard regions.regionCount == annotations.annotationCount else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical annotation count must match the bound physical region count."
                )
            }
            guard regions.runIdentity == annotations.runIdentity,
                  regions.configurationIdentity == annotations.configurationIdentity
            else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .lineageMismatch,
                    detail: "Physical annotation run or configuration identity does not match physical regions."
                )
            }
            guard regions.lineage.sourceIdentity == annotations.lineage.sourceIdentity,
                  regions.lineage.rasterPolicy == annotations.lineage.rasterPolicy,
                  regions.lineage.palettePolicy == annotations.lineage.palettePolicy,
                  regions.lineage.palettePassIdentity == annotations.lineage.palettePassIdentity,
                  regions.policy == annotations.lineage.regionPolicy,
                  regions.passIdentity == annotations.lineage.regionPassIdentity,
                  regions.lineage.width == width,
                  regions.lineage.height == height,
                  regions.lineage.pixelCount == annotations.lineage.pixelCount,
                  regions.lineage.encodedByteCount == annotations.lineage.encodedByteCount
            else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .lineageMismatch,
                    detail: "Physical annotation lineage does not match physical region lineage."
                )
            }
        }

        if let geometries {
            guard geometries.geometryCount == annotations.annotationCount else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical annotation count must match the bound physical geometry count."
                )
            }
            guard geometries.policy == annotations.lineage.geometryPolicy,
                  geometries.passIdentity == annotations.lineage.geometryPassIdentity
            else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .lineageMismatch,
                    detail: "Physical annotation geometry lineage does not match physical geometry."
                )
            }
        }

        var seenIdentities: Set<GenerationEngine3PhysicalAnnotationIdentity> = []
        seenIdentities.reserveCapacity(annotations.annotations.count)
        var seenRegionIdentities: Set<GenerationEngine3PhysicalRegionIdentity> = []

        for (offset, annotation) in annotations.annotations.enumerated() {
            guard annotation.lineage == annotations.lineage else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .lineageMismatch,
                    detail: "Physical annotation lineage does not match collection lineage."
                )
            }
            guard annotation.rasterWidth == width, annotation.rasterHeight == height else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .lineageMismatch,
                    detail: "Physical annotation raster dimensions do not match collection lineage."
                )
            }
            guard annotation.identity.annotationPolicyIdentifier == annotations.policy.identifier,
                  annotation.identity.regionIdentity == annotation.regionIdentity
            else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical annotation identity is not bound to its physical region and policy."
                )
            }
            guard seenIdentities.insert(annotation.identity).inserted else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical annotation identities must be unique."
                )
            }
            guard seenRegionIdentities.insert(annotation.regionIdentity).inserted else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical annotation must bind to exactly one physical region each."
                )
            }
            guard annotation.paintNumber >= GenerationEngine3PhysicalPalettePolicy.firstPaintNumber else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .missingPaintNumber,
                    detail: "Physical annotation paint number is not a valid authoritative paint number."
                )
            }
            guard annotation.position.isFinite else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical annotation coordinates must be finite."
                )
            }
            guard annotation.validity == .validated else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .unsatisfiableConstraints,
                    detail: "Physical annotation validity flags must be fully validated."
                )
            }

            if let regions {
                guard offset < regions.regions.count else {
                    throw GenerationEngine3ContractError.physicalAnnotationFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical annotation has no corresponding physical region."
                    )
                }
                let region = regions.regions[offset]
                guard annotation.regionIdentity == region.identity,
                      annotation.regionLabel == region.label,
                      annotation.paintNumber == region.paintNumber
                else {
                    throw GenerationEngine3ContractError.physicalAnnotationFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical annotation is not bound to the corresponding physical region paint number."
                    )
                }
                let pixel = try containingPixel(of: annotation.position)
                guard try owns(region, x: pixel.x, y: pixel.y, labelMap: regions.labelMap) else {
                    throw GenerationEngine3ContractError.physicalAnnotationFailure(
                        .invalidPosition,
                        detail: "Physical annotation position is not inside the bound physical region."
                    )
                }
            }

            if let geometries {
                guard offset < geometries.geometries.count else {
                    throw GenerationEngine3ContractError.physicalAnnotationFailure(
                        .missingPhysicalGeometry,
                        detail: "Physical annotation has no corresponding physical geometry."
                    )
                }
                let geometry = geometries.geometries[offset]
                guard annotation.geometryIdentity == geometry.identity,
                      annotation.regionIdentity == geometry.regionIdentity,
                      annotation.regionLabel == geometry.regionLabel
                else {
                    throw GenerationEngine3ContractError.physicalAnnotationFailure(
                        .unsatisfiableConstraints,
                        detail: "Physical annotation is not bound to the corresponding physical geometry."
                    )
                }
                guard geometryContains(geometry, position: annotation.position) else {
                    throw GenerationEngine3ContractError.physicalAnnotationFailure(
                        .geometryMembershipDisagreement,
                        detail: "Physical annotation position is inconsistent with the bound physical geometry."
                    )
                }
            }
        }
    }

    // MARK: - Request gates

    private static func requirePolicy(
        _ policy: GenerationEngine3PhysicalAnnotationPolicy?
    ) throws -> GenerationEngine3PhysicalAnnotationPolicy {
        guard let policy else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .missingPolicyIdentity,
                detail: "Physical annotation materialization requires an explicit annotation policy identity."
            )
        }
        guard policy == .physicalAnnotationV1 else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation materialization requires ge3.physical-annotation.v1."
            )
        }
        return policy
    }

    private static func validateBinding(
        regions: GenerationEngine3PhysicalRegions,
        geometries: GenerationEngine3PhysicalGeometries,
        decodedSource: GenerationEngine3DecodedSourceAuthority?,
        physicalPalette: GenerationEngine3PhysicalPalette?,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity
    ) throws {
        guard regions.policy == .physicalRegionsV1 else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation materialization requires ge3.physical-regions.v1."
            )
        }
        guard geometries.policy == .physicalGeometryV1 else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation materialization requires ge3.physical-geometry.v1."
            )
        }
        guard regions.lineage.rasterPolicy == .physicalRasterV1 else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation materialization requires ge3.physical-raster.v1 lineage."
            )
        }
        guard regions.lineage.palettePolicy == .physicalPaletteV1 else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation materialization requires ge3.physical-palette.v1 lineage."
            )
        }
        guard regions.runIdentity == runIdentity,
              geometries.runIdentity == runIdentity
        else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .lineageMismatch,
                detail: "Physical region or geometry run identity does not match the annotation materialization run."
            )
        }
        guard regions.configurationIdentity == configurationIdentity,
              geometries.configurationIdentity == configurationIdentity
        else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .lineageMismatch,
                detail: "Physical region or geometry configuration identity does not match the annotation materialization configuration."
            )
        }
        guard regions.regionCount == geometries.geometryCount else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation requires one geometry for every physical region."
            )
        }
        guard regions.lineage.sourceIdentity == geometries.lineage.sourceIdentity,
              regions.lineage.rasterPolicy == geometries.lineage.rasterPolicy,
              regions.lineage.palettePolicy == geometries.lineage.palettePolicy,
              regions.lineage.palettePassIdentity == geometries.lineage.palettePassIdentity,
              regions.policy == geometries.lineage.regionPolicy,
              regions.passIdentity == geometries.lineage.regionPassIdentity,
              regions.lineage.width == geometries.lineage.width,
              regions.lineage.height == geometries.lineage.height,
              regions.lineage.pixelCount == geometries.lineage.pixelCount,
              regions.lineage.encodedByteCount == geometries.lineage.encodedByteCount,
              regions.lineage.decoderImplementationIdentity == geometries.lineage.decoderImplementationIdentity,
              regions.lineage.sourceColourInterpretation == geometries.lineage.sourceColourInterpretation
        else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .lineageMismatch,
                detail: "Physical geometry lineage does not match physical region lineage."
            )
        }
        guard regions.lineage.width == regions.labelMap.width,
              regions.lineage.height == regions.labelMap.height,
              regions.lineage.width > 0,
              regions.lineage.height > 0
        else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .invalidRasterValues,
                detail: "Physical annotation raster dimensions do not match the region label map."
            )
        }

        for (offset, region) in regions.regions.enumerated() {
            let geometry = geometries.geometries[offset]
            guard geometry.regionIdentity == region.identity,
                  geometry.regionLabel == region.label,
                  geometry.identity.regionIdentity == region.identity
            else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .lineageMismatch,
                    detail: "Physical geometry is not bound to the corresponding physical region."
                )
            }
            guard geometry.validity == .validated else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .invalidGeometry,
                    detail: "Physical annotation requires validated physical geometry."
                )
            }
            guard !geometry.outerContours.isEmpty else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .invalidGeometry,
                    detail: "Physical annotation requires at least one outer contour on bound geometry."
                )
            }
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
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .lineageMismatch,
                    detail: "Physical annotation raster lineage does not match physical region lineage."
                )
            }
        }

        if let physicalPalette {
            guard physicalPalette.policy == regions.lineage.palettePolicy,
                  physicalPalette.passIdentity == regions.lineage.palettePassIdentity,
                  physicalPalette.runIdentity == regions.runIdentity,
                  physicalPalette.configurationIdentity == regions.configurationIdentity
            else {
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .lineageMismatch,
                    detail: "Physical annotation palette lineage does not match physical region lineage."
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
                throw GenerationEngine3ContractError.physicalAnnotationFailure(
                    .lineageMismatch,
                    detail: "Physical annotation palette raster binding does not match physical region lineage."
                )
            }
        }
    }

    // MARK: - Placement

    private static func materializeAnnotation(
        for region: GenerationEngine3PhysicalRegion,
        geometry: GenerationEngine3PhysicalGeometry,
        labelMap: GenerationEngine3PhysicalRegionLabelMap,
        policy: GenerationEngine3PhysicalAnnotationPolicy,
        lineage: GenerationEngine3PhysicalAnnotationLineage
    ) throws -> GenerationEngine3PhysicalAnnotation {
        guard region.paintNumber >= GenerationEngine3PhysicalPalettePolicy.firstPaintNumber else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .missingPaintNumber,
                detail: "Physical annotation requires an authoritative physical-region paint number."
            )
        }
        guard region.pixelCount > 0, !region.spans.isEmpty else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .invalidMembership,
                detail: "Physical annotation cannot place a label on an empty physical region."
            )
        }
        guard region.centroid.x.isFinite, region.centroid.y.isFinite else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation centroid is not finite."
            )
        }

        let placement = try selectPlacement(
            region: region,
            geometry: geometry,
            labelMap: labelMap
        )
        let position = try pixelCentre(x: placement.x, y: placement.y)
        guard try owns(region, x: placement.x, y: placement.y, labelMap: labelMap) else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .invalidPosition,
                detail: "Physical annotation candidate is not inside the bound physical region."
            )
        }
        guard geometryContains(geometry, position: position) else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .geometryMembershipDisagreement,
                detail: "Physical annotation membership and geometry disagree on the selected position."
            )
        }

        return GenerationEngine3PhysicalAnnotation(
            identity: GenerationEngine3PhysicalAnnotationIdentity(
                annotationPolicyIdentifier: policy.identifier,
                regionIdentity: region.identity
            ),
            regionIdentity: region.identity,
            regionLabel: region.label,
            geometryIdentity: geometry.identity,
            paintNumber: region.paintNumber,
            position: position,
            placementMethod: placement.method,
            rasterWidth: lineage.width,
            rasterHeight: lineage.height,
            lineage: lineage,
            validity: .validated
        )
    }

    private struct PixelPlacement {
        let x: Int
        let y: Int
        let method: GenerationEngine3PhysicalAnnotationPlacementMethod
    }

    private static func selectPlacement(
        region: GenerationEngine3PhysicalRegion,
        geometry: GenerationEngine3PhysicalGeometry,
        labelMap: GenerationEngine3PhysicalRegionLabelMap
    ) throws -> PixelPlacement {
        let primary = try roundedCentroidPixel(region.centroid)
        if try isOwnedCandidate(primary, region: region, labelMap: labelMap) {
            let position = try pixelCentre(x: primary.x, y: primary.y)
            if geometryContains(geometry, position: position) {
                return PixelPlacement(x: primary.x, y: primary.y, method: .roundedCentroid)
            }
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .geometryMembershipDisagreement,
                detail: "Physical annotation primary candidate is owned but inconsistent with bound geometry."
            )
        }

        guard let nearest = nearestOwnedPixel(to: region.centroid, region: region) else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .invalidPosition,
                detail: "Physical annotation could not produce a valid position inside the physical region."
            )
        }
        guard try owns(region, x: nearest.x, y: nearest.y, labelMap: labelMap) else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .invalidMembership,
                detail: "Physical region spans and label map disagree during annotation placement."
            )
        }
        let fallbackPosition = try pixelCentre(x: nearest.x, y: nearest.y)
        guard geometryContains(geometry, position: fallbackPosition) else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .geometryMembershipDisagreement,
                detail: "Physical annotation fallback candidate is owned but inconsistent with bound geometry."
            )
        }
        return PixelPlacement(x: nearest.x, y: nearest.y, method: .nearestOwnedPixel)
    }

    private static func roundedCentroidPixel(
        _ centroid: GenerationEngine3PhysicalRegionCentroid
    ) throws -> (x: Int, y: Int) {
        let x = try integerPixel(roundingCentroidComponent: centroid.x)
        let y = try integerPixel(roundingCentroidComponent: centroid.y)
        return (x, y)
    }

    private static func integerPixel(roundingCentroidComponent value: Double) throws -> Int {
        guard value.isFinite else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation centroid component is not finite."
            )
        }
        let floored = (value + 0.5).rounded(.down)
        guard floored.isFinite,
              floored >= Double(Int.min),
              floored <= Double(Int.max)
        else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation centroid rounding overflowed."
            )
        }
        return Int(floored)
    }

    private static func nearestOwnedPixel(
        to centroid: GenerationEngine3PhysicalRegionCentroid,
        region: GenerationEngine3PhysicalRegion
    ) -> (x: Int, y: Int)? {
        var bestX = 0
        var bestY = 0
        var bestDistance = Double.infinity
        var found = false
        let cx = centroid.x
        let cy = centroid.y

        for span in region.spans {
            let y = span.y
            let dy = Double(y) - cy
            let dy2 = dy * dy
            for x in span.xStart..<span.xEnd {
                let dx = Double(x) - cx
                let distance = dx * dx + dy2
                if !found
                    || distance < bestDistance
                    || (distance == bestDistance && (y < bestY || (y == bestY && x < bestX)))
                {
                    bestX = x
                    bestY = y
                    bestDistance = distance
                    found = true
                }
            }
        }
        return found ? (bestX, bestY) : nil
    }

    private static func isOwnedCandidate(
        _ pixel: (x: Int, y: Int),
        region: GenerationEngine3PhysicalRegion,
        labelMap: GenerationEngine3PhysicalRegionLabelMap
    ) throws -> Bool {
        guard pixel.x >= 0, pixel.y >= 0,
              pixel.x < labelMap.width, pixel.y < labelMap.height
        else {
            return false
        }
        return try owns(region, x: pixel.x, y: pixel.y, labelMap: labelMap)
    }

    private static func owns(
        _ region: GenerationEngine3PhysicalRegion,
        x: Int,
        y: Int,
        labelMap: GenerationEngine3PhysicalRegionLabelMap
    ) throws -> Bool {
        try labelMap.label(x: x, y: y) == region.label
    }

    private static func pixelCentre(x: Int, y: Int) throws -> GenerationEngine3PhysicalAnnotationCoordinate {
        let px = Double(x) + 0.5
        let py = Double(y) + 0.5
        guard px.isFinite, py.isFinite else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation pixel-centre coordinates are not finite."
            )
        }
        return GenerationEngine3PhysicalAnnotationCoordinate(x: px, y: py)
    }

    private static func containingPixel(
        of position: GenerationEngine3PhysicalAnnotationCoordinate
    ) throws -> (x: Int, y: Int) {
        guard position.isFinite else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation coordinates are not finite."
            )
        }
        let x = position.x.rounded(.down)
        let y = position.y.rounded(.down)
        guard x.isFinite, y.isFinite,
              x >= Double(Int.min), x <= Double(Int.max),
              y >= Double(Int.min), y <= Double(Int.max)
        else {
            throw GenerationEngine3ContractError.physicalAnnotationFailure(
                .unsatisfiableConstraints,
                detail: "Physical annotation containing-pixel conversion overflowed."
            )
        }
        return (Int(x), Int(y))
    }

    /// Even-odd fill of all bound contours. A point inside an outer ring and
    /// also inside a hole ring is outside the physical region geometry.
    private static func geometryContains(
        _ geometry: GenerationEngine3PhysicalGeometry,
        position: GenerationEngine3PhysicalAnnotationCoordinate
    ) -> Bool {
        var inside = false
        for contour in geometry.contours {
            if evenOddContains(position, vertices: contour.vertices) {
                inside.toggle()
            }
        }
        return inside
    }

    private static func evenOddContains(
        _ position: GenerationEngine3PhysicalAnnotationCoordinate,
        vertices: [GenerationEngine3PhysicalGeometryVertex]
    ) -> Bool {
        guard vertices.count >= 3 else { return false }
        var inside = false
        var j = vertices.count - 1
        for i in 0..<vertices.count {
            let yi = Double(vertices[i].y)
            let yj = Double(vertices[j].y)
            let xi = Double(vertices[i].x)
            let xj = Double(vertices[j].x)
            let intersects = (yi > position.y) != (yj > position.y)
            if intersects {
                let denominator = yj - yi
                if denominator != 0 {
                    let xIntersect = (xj - xi) * (position.y - yi) / denominator + xi
                    if position.x < xIntersect {
                        inside.toggle()
                    }
                }
            }
            j = i
        }
        return inside
    }
}
