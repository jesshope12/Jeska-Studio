//
//  GenerationEngine3Error.swift
//  Jeska Studio
//
//  Generation Engine 3 — fail-closed error contract.
//

import Foundation

/// Structured Import detail carried by the existing GE3 contract-error authority.
///
/// This is diagnostic detail, not a parallel `Error` hierarchy.
nonisolated enum GenerationEngine3ImportFailureReason: String, Sendable, Hashable, Codable, CaseIterable {
    case unsupportedSourceReference
    case sourceSnapshotFailure
    case unsupportedFormat
    case malformedSource
    case invalidDimensions
    case unsupportedProfile
    case malformedProfile
    case unsupportedColourModel
    case colourConversionFailure
    case invalidAlpha
    case invalidColourData
    case resourceLimitExceeded
}

/// Structured Physical Palette Materialization detail carried by the existing
/// GE3 contract-error authority.
///
/// This is diagnostic detail, not a parallel `Error` hierarchy and not an
/// Import ownership claim over the physical palette.
nonisolated enum GenerationEngine3PhysicalPaletteFailureReason: String, Sendable, Hashable, Codable, CaseIterable {
    case missingPhysicalRaster
    case invalidRasterValues
    case missingLineage
    case missingConfiguration
    case missingPolicyIdentity
    case unsatisfiableConstraints
}

/// Architectural categories for Generation Engine 3 fail-closed outcomes.
nonisolated enum GenerationEngine3FailureKind: String, Sendable, Hashable, CaseIterable {
    /// Source material was not admitted.
    case admissionRejected

    /// Required upstream facet or meaning is absent.
    case missingRequiredFacet

    /// A write or claim violated domain ownership.
    case ownershipViolation

    /// A subsystem could not meet its contract.
    case contractUnmet

    /// Publication readiness was not established.
    case notPublicationReady

    /// A Canonical Artwork Model lifecycle or facet mutation violated policy.
    case illegalMutation
}

/// Fail-closed error surface for Generation Engine 3.
///
/// Errors explain why authorship cannot lawfully progress or publish.
/// They are not a channel for inventing missing authored meaning.
nonisolated protocol GenerationEngine3Error: Error, Sendable {
    /// Domain that detected or owns the failure.
    var domain: GenerationEngine3Domain { get }

    /// Architectural failure category.
    var kind: GenerationEngine3FailureKind { get }

    /// Engineering/diagnostic detail — not Canonical Artwork Model truth.
    var detail: String { get }
}

/// Concrete contract-level failure usable by infrastructure before domain engines exist.
nonisolated struct GenerationEngine3ContractError: GenerationEngine3Error, Hashable {
    let domain: GenerationEngine3Domain
    let kind: GenerationEngine3FailureKind
    let detail: String
    let importReason: GenerationEngine3ImportFailureReason?
    let physicalPaletteReason: GenerationEngine3PhysicalPaletteFailureReason?

    init(
        domain: GenerationEngine3Domain,
        kind: GenerationEngine3FailureKind,
        detail: String,
        importReason: GenerationEngine3ImportFailureReason? = nil,
        physicalPaletteReason: GenerationEngine3PhysicalPaletteFailureReason? = nil
    ) {
        self.domain = domain
        self.kind = kind
        self.detail = detail
        self.importReason = importReason
        self.physicalPaletteReason = physicalPaletteReason
    }

    static func importFailure(
        _ reason: GenerationEngine3ImportFailureReason,
        detail: String
    ) -> GenerationEngine3ContractError {
        GenerationEngine3ContractError(
            domain: .import,
            kind: .contractUnmet,
            detail: detail,
            importReason: reason
        )
    }

    /// Fail-closed Physical Palette Materialization diagnostic.
    ///
    /// Uses the existing physical-authority contract-error surface. This does
    /// not make Import the owner of the physical palette.
    static func physicalPaletteFailure(
        _ reason: GenerationEngine3PhysicalPaletteFailureReason,
        detail: String,
        importReason: GenerationEngine3ImportFailureReason? = nil
    ) -> GenerationEngine3ContractError {
        let kind: GenerationEngine3FailureKind
        switch reason {
        case .missingPhysicalRaster, .missingLineage, .missingConfiguration, .missingPolicyIdentity:
            kind = .missingRequiredFacet
        case .invalidRasterValues, .unsatisfiableConstraints:
            kind = .contractUnmet
        }
        return GenerationEngine3ContractError(
            domain: .import,
            kind: kind,
            detail: detail,
            importReason: importReason,
            physicalPaletteReason: reason
        )
    }
}
