//
//  GenerationEngine3RasterSourceProvider.swift
//  Jeska Studio
//
//  Generation Engine 3 — primary raster Source Provider.
//
//  Represents an admitted raster source under the common Source Provider
//  contract. Declared access only — no decoding, file loading, or analysis.
//

import Foundation

/// Admitted raster source provider for Generation Engine 3.
///
/// Concrete primary provider conforming to `GenerationEngine3SourceProvider`.
/// Future RAW, vector, layered, and multi-page providers conform to the same
/// protocol without changing downstream subsystem contracts.
nonisolated struct GenerationEngine3RasterSourceProvider: GenerationEngine3SourceProvider, Sendable, Hashable {
    let sourceIdentity: GenerationEngine3SourceIdentity
    let metadata: GenerationEngine3SourceMetadata
    let characteristics: GenerationEngine3SourceCharacteristics
    let capabilities: GenerationEngine3SourceCapabilities
    let content: GenerationEngine3SourceContent

    /// Always `.raster` for this provider family.
    var sourceType: GenerationEngine3SourceType { .raster }

    /// Creates a raster provider from declared admitted-source material.
    ///
    /// Does not open, decode, or inspect the referenced source.
    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        sourceReference: String,
        characteristics: GenerationEngine3SourceCharacteristics = .none,
        capabilities: GenerationEngine3SourceCapabilities = .raster
    ) {
        let sourceType = GenerationEngine3SourceType.raster
        self.sourceIdentity = sourceIdentity
        self.metadata = GenerationEngine3SourceMetadata(
            sourceIdentity: sourceIdentity,
            sourceReference: sourceReference,
            sourceType: sourceType
        )
        self.characteristics = characteristics
        self.capabilities = capabilities
        self.content = .declared(
            sourceReference: sourceReference,
            sourceType: sourceType
        )
    }

    /// Creates a raster provider from a successful admission record.
    ///
    /// Requires an admitted raster-image descriptor. Does not decode or load.
    init(admittedRecord: GenerationEngine3SourceAdmissionRecord) throws {
        guard admittedRecord.descriptor.sourceKind == .rasterImage else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Raster source provider requires admitted source kind rasterImage; found \(admittedRecord.descriptor.sourceKind.rawValue)."
            )
        }

        self.init(
            sourceIdentity: admittedRecord.sourceIdentity,
            sourceReference: admittedRecord.descriptor.sourceReference,
            characteristics: GenerationEngine3SourceCharacteristics(
                suitability: admittedRecord.descriptor.suitability
            ),
            capabilities: .raster
        )
    }
}
