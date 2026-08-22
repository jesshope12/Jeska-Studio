//
//  GenerationEngine3PhysicalPublicationAdmission.swift
//  Jeska Studio
//
//  Generation Engine 3 — physical publication admission (E3.70).
//
//  Extends the existing Publication → Export admission policy. Does not create
//  a second Publication architecture, generate physical data, or execute Export.
//

import Foundation

extension GenerationEngine3PublicationExportAdmissionPolicy {
    /// Admits a Publication together with a complete, quality-gated physical
    /// artwork binding.
    ///
    /// Semantic `publicationReady` remains required. A valid E3.69 result is
    /// also required and must bind to these exact physical authorities.
    /// Does not repair, regenerate, or fill missing layers from legacy output.
    static func admit(
        source: GenerationEngine3PublicationExportSource,
        physical: GenerationEngine3PhysicalPublicationRequest,
        expecting identities: GenerationEngine3PublicationExportIdentityExpectation? = nil,
        requiringNonEmptyPublication: Bool = true
    ) -> GenerationEngine3PublicationExportAdmissionResult {
        admit(
            publication: source.publication,
            physical: physical,
            expecting: identities,
            requiringNonEmptyPublication: requiringNonEmptyPublication
        )
    }

    /// Admits a Publication Assembly together with a complete physical binding.
    static func admit(
        assembly: GenerationEngine3PublicationAssembly,
        physical: GenerationEngine3PhysicalPublicationRequest,
        requiringNonEmptyPublication: Bool = true
    ) -> GenerationEngine3PublicationExportAdmissionResult {
        let semantic = GenerationEngine3StudioStageLog.publicationSubstage(
            "semanticReadinessAdmission"
        ) {
            admit(
                assembly: assembly,
                requiringNonEmptyPublication: requiringNonEmptyPublication
            )
        }
        guard case .admitted = semantic else {
            return semantic
        }
        return GenerationEngine3StudioStageLog.publicationSubstage("physicalAdmission") {
            admit(
                publication: assembly.publication,
                physical: physical,
                expecting: GenerationEngine3PublicationExportIdentityExpectation(
                    artworkIdentity: assembly.publication.context.artworkIdentity,
                    runIdentity: assembly.publication.context.runIdentity,
                    sourceIdentity: assembly.publication.context.sourceIdentity,
                    configurationIdentity: assembly.publication.context.configurationIdentity,
                    authoringPassIdentity: assembly.publication.context.authoringPassIdentity,
                    constructionPassIdentity: assembly.publication.context.constructionPassIdentity,
                    refinementPassIdentity: assembly.publication.context.refinementPassIdentity,
                    evaluationPassIdentity: assembly.publication.context.evaluationPassIdentity,
                    validationPassIdentity: assembly.publication.context.validationPassIdentity,
                    planningPassIdentity: assembly.publication.context.planningPassIdentity,
                    publicationPassIdentity: assembly.publication.context.publicationPassIdentity
                ),
                requiringNonEmptyPublication: requiringNonEmptyPublication
            )
        }
    }

    /// Admits a Publication product with a physical artwork binding.
    static func admit(
        publication: GenerationEngine3Publication,
        physical: GenerationEngine3PhysicalPublicationRequest,
        expecting identities: GenerationEngine3PublicationExportIdentityExpectation? = nil,
        requiringNonEmptyPublication: Bool = true
    ) -> GenerationEngine3PublicationExportAdmissionResult {
        let semantic = GenerationEngine3StudioStageLog.publicationSubstage(
            "semanticReadinessAdmission.publicationProduct"
        ) {
            admit(
                publication: publication,
                expecting: identities,
                requiringNonEmptyPublication: requiringNonEmptyPublication
            )
        }
        guard case let .admitted(semanticContract) = semantic else {
            return semantic
        }

        if let failure = physicalAdmissionFailure(
            publication: publication,
            physical: physical
        ) {
            return .rejected(failure)
        }

        let payload = GenerationEngine3StudioStageLog.publicationSubstage(
            "physicalPayloadAssembly"
        ) {
            GenerationEngine3PhysicalPublicationPayload(
                decodedSource: physical.decodedSource!,
                physicalPalette: physical.physicalPalette!,
                physicalRegions: physical.physicalRegions!,
                physicalGeometries: physical.physicalGeometries!,
                physicalAnnotations: physical.physicalAnnotations!,
                physicalQuality: physical.physicalQuality!,
                publicationPassIdentity: physical.publicationPassIdentity!
            )
        }
        let contract = GenerationEngine3PublicationExportContract(
            source: semanticContract.source,
            requiredProjectionComponents: semanticContract.requiredProjectionComponents,
            physicalPayload: payload
        )
        return .admitted(contract)
    }

    private static func physicalAdmissionFailure(
        publication: GenerationEngine3Publication,
        physical: GenerationEngine3PhysicalPublicationRequest
    ) -> GenerationEngine3ContractError? {
        let publicationPass = physical.publicationPassIdentity
        if publicationPass == nil
            || publicationPass == GenerationEngine3PublicationPassIdentity("")
            || publicationPass != publication.context.publicationPassIdentity
        {
            return GenerationEngine3ContractError.physicalPublicationFailure(
                .invalidPublicationIdentity,
                detail: "Physical publication requires the existing Publication pass identity; empty, missing, or mismatched identities are rejected."
            )
        }

        guard let decodedSource = physical.decodedSource else {
            return missing(.missingPhysicalRaster, "physical raster")
        }
        guard let palette = physical.physicalPalette else {
            return missing(.missingPhysicalPalette, "physical palette")
        }
        guard let regions = physical.physicalRegions else {
            return missing(.missingPhysicalRegions, "physical regions")
        }
        guard let geometries = physical.physicalGeometries else {
            return missing(.missingPhysicalGeometry, "physical geometry")
        }
        guard let annotations = physical.physicalAnnotations else {
            return missing(.missingPhysicalAnnotations, "physical annotations")
        }
        guard let quality = physical.physicalQuality else {
            return missing(.missingPhysicalQualityResult, "physical quality result")
        }

        if let unknown = unknownPolicy(
            decodedSource: decodedSource,
            palette: palette,
            regions: regions,
            geometries: geometries,
            annotations: annotations,
            quality: quality
        ) {
            return unknown
        }

        if let mismatch = GenerationEngine3StudioStageLog.publicationSubstage(
            "identityLineageValidation.identities",
            {
                identityMismatch(
                    publication: publication,
                    decodedSource: decodedSource,
                    palette: palette,
                    regions: regions,
                    geometries: geometries,
                    annotations: annotations,
                    quality: quality
                )
            }
        ) {
            return mismatch
        }

        if quality.outcome != .valid {
            return GenerationEngine3ContractError.physicalPublicationFailure(
                .invalidPhysicalQualityResult,
                detail: "Physical publication requires a valid E3.69 physical quality result."
            )
        }

        if let lineage = GenerationEngine3StudioStageLog.publicationSubstage(
            "identityLineageValidation",
            {
                qualityBindingFailure(
                    decodedSource: decodedSource,
                    palette: palette,
                    regions: regions,
                    geometries: geometries,
                    annotations: annotations,
                    quality: quality
                )
            }
        ) {
            return lineage
        }

        if let dimensions = GenerationEngine3StudioStageLog.publicationSubstage(
            "dimensionValidation",
            {
                dimensionMismatch(
                    decodedSource: decodedSource,
                    palette: palette,
                    regions: regions,
                    geometries: geometries,
                    annotations: annotations,
                    quality: quality
                )
            }
        ) {
            return dimensions
        }

        if let cardinality = GenerationEngine3StudioStageLog.publicationSubstage(
            "sortingMaterialisation.cardinality",
            {
                cardinalityFailure(
                    palette: palette,
                    regions: regions,
                    geometries: geometries,
                    annotations: annotations
                )
            }
        ) {
            return cardinality
        }

        let recomputed = GenerationEngine3StudioStageLog.publicationSubstage(
            "physicalQualityRevalidation"
        ) {
            GenerationEngine3PhysicalQualityValidator.validate(
                decodedSource: decodedSource,
                physicalPalette: palette,
                physicalRegions: regions,
                physicalGeometries: geometries,
                physicalAnnotations: annotations,
                runIdentity: quality.runIdentity,
                configurationIdentity: quality.configurationIdentity,
                passIdentity: quality.passIdentity,
                qualityPolicy: quality.policy
            )
        }
        let qualityMatches = GenerationEngine3StudioStageLog.publicationSubstage(
            "physicalQualityEquality"
        ) {
            recomputed == quality
        }
        if !qualityMatches {
            return GenerationEngine3ContractError.physicalPublicationFailure(
                .qualityLineageMismatch,
                detail: "Physical quality result does not bind to the exact physical authorities being published."
            )
        }

        return nil
    }

    private static func missing(
        _ reason: GenerationEngine3PhysicalPublicationFailureReason,
        _ layer: String
    ) -> GenerationEngine3ContractError {
        GenerationEngine3ContractError.physicalPublicationFailure(
            reason,
            detail: "Physical publication is missing \(layer). Legacy palette, PaintableRegion, RegionLabelMap, preview, lineart, and Export artefacts are not substitutes."
        )
    }

    private static func unknownPolicy(
        decodedSource: GenerationEngine3DecodedSourceAuthority,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        geometries: GenerationEngine3PhysicalGeometries,
        annotations: GenerationEngine3PhysicalAnnotations,
        quality: GenerationEngine3PhysicalQualityValidationResult
    ) -> GenerationEngine3ContractError? {
        if decodedSource.interpretationPolicy != .physicalRasterV1
            || palette.policy != .physicalPaletteV1
            || regions.policy != .physicalRegionsV1
            || geometries.policy != .physicalGeometryV1
            || annotations.policy != .physicalAnnotationV1
            || quality.policy != .physicalQualityV1
        {
            return GenerationEngine3ContractError.physicalPublicationFailure(
                .unknownPhysicalPolicy,
                detail: "Physical publication requires the known Engine 3 physical policy identities."
            )
        }
        return nil
    }

    private static func identityMismatch(
        publication: GenerationEngine3Publication,
        decodedSource: GenerationEngine3DecodedSourceAuthority,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        geometries: GenerationEngine3PhysicalGeometries,
        annotations: GenerationEngine3PhysicalAnnotations,
        quality: GenerationEngine3PhysicalQualityValidationResult
    ) -> GenerationEngine3ContractError? {
        let context = publication.context
        let sources: [GenerationEngine3SourceIdentity] = [
            decodedSource.sourceIdentity,
            palette.rasterBinding.sourceIdentity,
            regions.lineage.sourceIdentity,
            geometries.lineage.sourceIdentity,
            annotations.lineage.sourceIdentity
        ]
        if sources.contains(where: { $0 != context.sourceIdentity })
            || quality.lineage.sourceIdentity != context.sourceIdentity
        {
            return GenerationEngine3ContractError.physicalPublicationFailure(
                .sourceIdentityMismatch,
                detail: "Physical publication source identity does not match Publication context."
            )
        }

        let runs = [
            palette.runIdentity,
            regions.runIdentity,
            geometries.runIdentity,
            annotations.runIdentity
        ]
        if runs.contains(where: { $0 != context.runIdentity })
            || quality.runIdentity != context.runIdentity
        {
            return GenerationEngine3ContractError.physicalPublicationFailure(
                .runIdentityMismatch,
                detail: "Physical publication run identity does not match Publication context."
            )
        }

        let configs = [
            palette.configurationIdentity,
            regions.configurationIdentity,
            geometries.configurationIdentity,
            annotations.configurationIdentity
        ]
        if configs.contains(where: { $0 != context.configurationIdentity })
            || quality.configurationIdentity != context.configurationIdentity
        {
            return GenerationEngine3ContractError.physicalPublicationFailure(
                .configurationIdentityMismatch,
                detail: "Physical publication configuration identity does not match Publication context."
            )
        }
        return nil
    }

    private static func qualityBindingFailure(
        decodedSource: GenerationEngine3DecodedSourceAuthority,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        geometries: GenerationEngine3PhysicalGeometries,
        annotations: GenerationEngine3PhysicalAnnotations,
        quality: GenerationEngine3PhysicalQualityValidationResult
    ) -> GenerationEngine3ContractError? {
        let lineage = quality.lineage
        if lineage.sourceIdentity != decodedSource.sourceIdentity
            || lineage.rasterPolicy != decodedSource.interpretationPolicy
            || lineage.palettePolicy != palette.policy
            || lineage.palettePassIdentity != palette.passIdentity
            || lineage.regionPolicy != regions.policy
            || lineage.regionPassIdentity != regions.passIdentity
            || lineage.geometryPolicy != geometries.policy
            || lineage.geometryPassIdentity != geometries.passIdentity
            || lineage.annotationPolicy != annotations.policy
            || lineage.annotationPassIdentity != annotations.passIdentity
            || lineage.decoderImplementationIdentity != decodedSource.decoderImplementationIdentity
            || lineage.sourceColourInterpretation != decodedSource.sourceColourInterpretation
            || quality.runIdentity != regions.runIdentity
            || quality.configurationIdentity != regions.configurationIdentity
            || quality.passIdentity == GenerationEngine3PhysicalQualityPassIdentity("")
        {
            return GenerationEngine3ContractError.physicalPublicationFailure(
                .qualityLineageMismatch,
                detail: "Physical quality result lineage does not match the physical authorities being published."
            )
        }
        return nil
    }

    private static func dimensionMismatch(
        decodedSource: GenerationEngine3DecodedSourceAuthority,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        geometries: GenerationEngine3PhysicalGeometries,
        annotations: GenerationEngine3PhysicalAnnotations,
        quality: GenerationEngine3PhysicalQualityValidationResult
    ) -> GenerationEngine3ContractError? {
        let width = decodedSource.raster.width
        let height = decodedSource.raster.height
        let pixelCount = decodedSource.raster.pixelCount
        if palette.rasterBinding.width != width
            || palette.rasterBinding.height != height
            || palette.rasterBinding.pixelCount != pixelCount
            || regions.lineage.width != width
            || regions.lineage.height != height
            || regions.lineage.pixelCount != pixelCount
            || regions.labelMap.width != width
            || regions.labelMap.height != height
            || geometries.lineage.width != width
            || geometries.lineage.height != height
            || annotations.lineage.width != width
            || annotations.lineage.height != height
            || quality.lineage.width != width
            || quality.lineage.height != height
            || quality.lineage.pixelCount != pixelCount
            || quality.measurements.rasterPixelCount != pixelCount
        {
            return GenerationEngine3ContractError.physicalPublicationFailure(
                .dimensionMismatch,
                detail: "Physical publication dimensions are not consistent across raster, palette, regions, geometry, annotations, and quality."
            )
        }
        return nil
    }

    private static func cardinalityFailure(
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        geometries: GenerationEngine3PhysicalGeometries,
        annotations: GenerationEngine3PhysicalAnnotations
    ) -> GenerationEngine3ContractError? {
        if regions.regionCount == 0
            || geometries.geometryCount != regions.regionCount
            || annotations.annotationCount != regions.regionCount
        {
            return GenerationEngine3ContractError.physicalPublicationFailure(
                .cardinalityMismatch,
                detail: "Physical publication cardinality is not one geometry and one annotation per physical region."
            )
        }

        var seenGeometryIdentities: Set<GenerationEngine3PhysicalGeometryIdentity> = []
        var seenAnnotationIdentities: Set<GenerationEngine3PhysicalAnnotationIdentity> = []
        var seenGeometryRegions: Set<GenerationEngine3PhysicalRegionIdentity> = []
        var seenAnnotationRegions: Set<GenerationEngine3PhysicalRegionIdentity> = []

        for geometry in geometries.geometries {
            if !seenGeometryIdentities.insert(geometry.identity).inserted
                || !seenGeometryRegions.insert(geometry.regionIdentity).inserted
            {
                return GenerationEngine3ContractError.physicalPublicationFailure(
                    .cardinalityMismatch,
                    detail: "Physical geometry identities or region bindings are not unique."
                )
            }
            if regions.region(identity: geometry.regionIdentity) == nil {
                return GenerationEngine3ContractError.physicalPublicationFailure(
                    .regionGeometryMismatch,
                    detail: "A physical geometry is bound to a region that is not in the physical region authority."
                )
            }
        }

        for annotation in annotations.annotations {
            if !seenAnnotationIdentities.insert(annotation.identity).inserted
                || !seenAnnotationRegions.insert(annotation.regionIdentity).inserted
            {
                return GenerationEngine3ContractError.physicalPublicationFailure(
                    .cardinalityMismatch,
                    detail: "Physical annotation identities or region bindings are not unique."
                )
            }
            guard let region = regions.region(identity: annotation.regionIdentity) else {
                return GenerationEngine3ContractError.physicalPublicationFailure(
                    .regionAnnotationMismatch,
                    detail: "A physical annotation is bound to a region that is not in the physical region authority."
                )
            }
            if geometries.geometry(regionIdentity: annotation.regionIdentity)?.identity
                != annotation.geometryIdentity
            {
                return GenerationEngine3ContractError.physicalPublicationFailure(
                    .regionAnnotationMismatch,
                    detail: "A physical annotation geometry identity does not match the region's physical geometry."
                )
            }
            if annotation.paintNumber != region.paintNumber {
                return GenerationEngine3ContractError.physicalPublicationFailure(
                    .annotationPaintMismatch,
                    detail: "A physical annotation paint number does not match its physical region."
                )
            }
        }

        for region in regions.regions {
            if geometries.geometry(regionIdentity: region.identity) == nil {
                return GenerationEngine3ContractError.physicalPublicationFailure(
                    .regionGeometryMismatch,
                    detail: "A physical region has no corresponding physical geometry."
                )
            }
            if annotations.annotation(regionIdentity: region.identity) == nil {
                return GenerationEngine3ContractError.physicalPublicationFailure(
                    .regionAnnotationMismatch,
                    detail: "A physical region has no corresponding physical annotation."
                )
            }
            guard let colour = palette.colour(identity: region.colourIdentity) else {
                return GenerationEngine3ContractError.physicalPublicationFailure(
                    .incompletePhysicalPayload,
                    detail: "A physical region references a palette colour that is not in the physical palette."
                )
            }
            if colour.paintNumber != region.paintNumber {
                return GenerationEngine3ContractError.physicalPublicationFailure(
                    .annotationPaintMismatch,
                    detail: "A physical region paint number does not match its palette colour."
                )
            }
        }

        return nil
    }
}
