//
//  GenerationEngine3PhysicalExport.swift
//  Jeska Studio
//
//  Generation Engine 3 — physical Export Integration (E3.71).
//
//  Serialises an admitted physical Publication payload into the existing
//  `.jeska` package writer. Does not reconstruct physical authority from
//  Engine 1, legacy palette, PaintableRegion, RegionLabelMap, preview,
//  lineart, or ExportEngine JSON.
//

import Foundation

/// Result of assembling or writing an Engine 3 physical `.jeska` package.
nonisolated struct GenerationEngine3PhysicalExportResult: Sendable {
    let projection: GenerationEngine3PhysicalExportProjection
    let contents: JeskaPackageContents
    let writeResult: JeskaPackageWriteResult?
}

/// Physical Export serialisation path.
///
/// Export owns serialisation only. Palette, regions, geometry, annotations,
/// and physical quality remain owned by E3.64–E3.69. Publication admission
/// remains owned by E3.70.
nonisolated enum GenerationEngine3PhysicalExport {
    /// Assembles package contents from a physically admitted Publication contract.
    ///
    /// Does not write files and does not invoke `ExportEngine`.
    static func assemble(
        contract: GenerationEngine3PublicationExportContract,
        presentation: GenerationEngine3PhysicalExportPresentation
    ) throws -> GenerationEngine3PhysicalExportResult {
        let payload = try requirePhysicalPayload(in: contract)
        try GenerationEngine3PhysicalExportAdmission.verify(
            contract: contract,
            payload: payload
        )
        let projection = try GenerationEngine3PhysicalExportProjector.project(
            payload: payload,
            publication: contract.publication,
            presentation: presentation
        )
        try GenerationEngine3PhysicalExportAdmission.verifySerialisation(
            projection: projection,
            presentation: presentation
        )
        return GenerationEngine3PhysicalExportResult(
            projection: projection,
            contents: projection.contents,
            writeResult: nil
        )
    }

    /// Assembles and writes a `.jeska` package through `JeskaPackageWriter`.
    static func export(
        contract: GenerationEngine3PublicationExportContract,
        presentation: GenerationEngine3PhysicalExportPresentation,
        to packageURL: URL,
        writer: JeskaPackageWriter = JeskaPackageWriter()
    ) throws -> GenerationEngine3PhysicalExportResult {
        let assembled = try assemble(contract: contract, presentation: presentation)
        let writeResult = try writer.write(assembled.contents, to: packageURL)
        return GenerationEngine3PhysicalExportResult(
            projection: assembled.projection,
            contents: assembled.contents,
            writeResult: writeResult
        )
    }

    private static func requirePhysicalPayload(
        in contract: GenerationEngine3PublicationExportContract
    ) throws -> GenerationEngine3PhysicalPublicationPayload {
        guard let payload = contract.physicalPayload else {
            throw GenerationEngine3PhysicalExportError(
                reason: .missingPhysicalPayload,
                detail: "Engine 3 physical export requires an admitted physical Publication payload. Legacy ExportEngine, Engine 1 palette, PaintableRegion, RegionLabelMap, preview, lineart, and old export JSON are not substitutes."
            )
        }
        return payload
    }
}
