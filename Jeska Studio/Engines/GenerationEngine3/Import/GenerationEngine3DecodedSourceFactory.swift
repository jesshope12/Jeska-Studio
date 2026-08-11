//
//  GenerationEngine3DecodedSourceFactory.swift
//  Jeska Studio
//
//  Generation Engine 3 — Import-owned decoded physical source construction.
//

import Foundation

/// Sole production construction boundary for immutable Engine 3 decoded source authority.
nonisolated enum GenerationEngine3DecodedSourceFactory {
    static let domain: GenerationEngine3Domain = .import

    static func makeAuthority(
        admittedRecord: GenerationEngine3SourceAdmissionRecord,
        provider: GenerationEngine3RasterSourceProvider,
        sourceReference: GenerationEngine3SourceReference,
        resourceEnvelope: GenerationEngine3RasterResourceEnvelope
    ) throws -> GenerationEngine3DecodedSourceAuthority {
        guard admittedRecord.descriptor.sourceKind == .rasterImage,
              provider.sourceType == .raster,
              provider.sourceIdentity == admittedRecord.sourceIdentity,
              provider.metadata.sourceIdentity == admittedRecord.sourceIdentity
        else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .ownershipViolation,
                detail: "Decoded-source construction requires one identity-consistent admitted raster provider.",
                importReason: .sourceSnapshotFailure
            )
        }

        guard admittedRecord.descriptor.sourceReference == sourceReference.canonicalString,
              provider.metadata.sourceReference == sourceReference.canonicalString
        else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .ownershipViolation,
                detail: "Typed source reference does not match admission/provider identity material.",
                importReason: .unsupportedSourceReference
            )
        }

        let snapshot = try GenerationEngine3SourceSnapshotAcquirer.acquire(
            sourceIdentity: admittedRecord.sourceIdentity,
            reference: sourceReference,
            resourceEnvelope: resourceEnvelope
        )
        return try GenerationEngine3RasterInterpreter.interpret(
            snapshot: snapshot,
            resourceEnvelope: resourceEnvelope
        )
    }
}
