//
//  GenerationEngine3PhysicalExportAdmission.swift
//  Jeska Studio
//
//  Export-side admission gate for Engine 3 physical packages (E3.71).
//
//  Verifies the Publication physical-admission prerequisite and serialisation
//  contract. Does not re-run E3.69 pixel validation, repair artwork, or fall
//  back to legacy Export.
//

import Foundation

nonisolated enum GenerationEngine3PhysicalExportAdmission {
    static func verify(
        contract: GenerationEngine3PublicationExportContract,
        payload: GenerationEngine3PhysicalPublicationPayload
    ) throws {
        guard contract.isExportEligible else {
            throw GenerationEngine3PhysicalExportError(
                reason: .publicationNotPhysicallyAdmitted,
                detail: "Engine 3 physical export requires publicationReady Publication."
            )
        }
        guard contract.isPhysicallyAdmitted else {
            throw GenerationEngine3PhysicalExportError(
                reason: .publicationNotPhysicallyAdmitted,
                detail: "Engine 3 physical export requires a physically admitted Publication contract."
            )
        }
        guard contract.publication.context.publicationPassIdentity
            == payload.publicationPassIdentity
        else {
            throw GenerationEngine3PhysicalExportError(
                reason: .publicationNotPhysicallyAdmitted,
                detail: "Physical export Publication pass identity does not match the bound physical payload."
            )
        }

        if payload.rasterPolicy != .physicalRasterV1
            || payload.palettePolicy != .physicalPaletteV1
            || payload.regionPolicy != .physicalRegionsV1
            || payload.geometryPolicy != .physicalGeometryV1
            || payload.annotationPolicy != .physicalAnnotationV1
            || payload.qualityPolicy != .physicalQualityV1
        {
            throw GenerationEngine3PhysicalExportError(
                reason: .unknownPhysicalPolicy,
                detail: "Physical export requires the known Engine 3 physical policy identities."
            )
        }

        let quality = payload.physicalQuality
        guard quality.outcome == .valid, quality.policy == .physicalQualityV1 else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidPhysicalQuality,
                detail: "Physical export requires a valid E3.69 result under ge3.physical-quality.v1."
            )
        }

        if let mismatch = qualityBindingFailure(payload: payload) {
            throw mismatch
        }
    }

    static func verifySerialisation(
        projection: GenerationEngine3PhysicalExportProjection,
        presentation: GenerationEngine3PhysicalExportPresentation
    ) throws {
        guard !projection.palette.colours.isEmpty else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidSerialisationContract,
                detail: "Physical export palette.json is empty."
            )
        }
        guard !projection.geometryData.isEmpty else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidSerialisationContract,
                detail: "Physical export geometry.bin is empty."
            )
        }
        guard !presentation.previewData.isEmpty, !presentation.lineArtData.isEmpty else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidSerialisationContract,
                detail: "Physical export requires existing non-authoritative preview and lineart package bytes."
            )
        }

        let decoded = try PhysicalGeometryBinaryCodec.decode(projection.geometryData)
        guard decoded.formatVersion == PhysicalGeometryBinaryCodec.formatVersion else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidSerialisationContract,
                detail: "Physical export geometry.bin did not round-trip as JSKG version 3."
            )
        }

        let files = Set(projection.manifest.files)
        let required = Set(JeskaPackageFile.allCases.map(\.fileName))
        guard files == required else {
            throw GenerationEngine3PhysicalExportError(
                reason: .invalidSerialisationContract,
                detail: "Physical export manifest does not list the required `.jeska` files."
            )
        }
    }

    private static func qualityBindingFailure(
        payload: GenerationEngine3PhysicalPublicationPayload
    ) -> GenerationEngine3PhysicalExportError? {
        let quality = payload.physicalQuality
        let lineage = quality.lineage
        if lineage.sourceIdentity != payload.decodedSource.sourceIdentity
            || lineage.rasterPolicy != payload.decodedSource.interpretationPolicy
            || lineage.palettePolicy != payload.physicalPalette.policy
            || lineage.palettePassIdentity != payload.physicalPalette.passIdentity
            || lineage.regionPolicy != payload.physicalRegions.policy
            || lineage.regionPassIdentity != payload.physicalRegions.passIdentity
            || lineage.geometryPolicy != payload.physicalGeometries.policy
            || lineage.geometryPassIdentity != payload.physicalGeometries.passIdentity
            || lineage.annotationPolicy != payload.physicalAnnotations.policy
            || lineage.annotationPassIdentity != payload.physicalAnnotations.passIdentity
            || lineage.decoderImplementationIdentity
                != payload.decodedSource.decoderImplementationIdentity
            || lineage.sourceColourInterpretation
                != payload.decodedSource.sourceColourInterpretation
            || quality.runIdentity != payload.physicalRegions.runIdentity
            || quality.configurationIdentity != payload.physicalRegions.configurationIdentity
            || quality.passIdentity == GenerationEngine3PhysicalQualityPassIdentity("")
        {
            return GenerationEngine3PhysicalExportError(
                reason: .qualityLineageMismatch,
                detail: "Physical export quality result is not bound to the exact physical authorities being serialised."
            )
        }
        return nil
    }
}
