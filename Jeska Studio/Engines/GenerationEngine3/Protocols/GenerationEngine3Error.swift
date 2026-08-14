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

/// Structured Physical Region Materialization detail carried by the existing
/// GE3 contract-error authority.
///
/// This is diagnostic detail, not a parallel `Error` hierarchy and not a
/// claim that Import or legacy segmentation owns physical regions.
nonisolated enum GenerationEngine3PhysicalRegionFailureReason: String, Sendable, Hashable, Codable, CaseIterable {
    case missingPhysicalRaster
    case missingPhysicalPalette
    case invalidRasterValues
    case missingLineage
    case missingConfiguration
    case missingPolicyIdentity
    case missingSemanticRegionAuthority
    case lineageMismatch
    case unassignedPixel
    case duplicateOwnership
    case unsatisfiableConstraints
}

/// Structured Physical Geometry Materialization detail carried by the existing
/// GE3 contract-error authority.
///
/// This is diagnostic detail, not a parallel `Error` hierarchy and not a claim
/// that semantic Geometry Refinement or legacy contours own physical geometry.
nonisolated enum GenerationEngine3PhysicalGeometryFailureReason: String, Sendable, Hashable, Codable, CaseIterable {
    case missingPhysicalRegions
    case invalidMembership
    case invalidRasterValues
    case missingLineage
    case missingConfiguration
    case missingPolicyIdentity
    case lineageMismatch
    case missingBoundary
    case contradictoryTopology
    case selfIntersection
    case unsatisfiableConstraints
}

/// Structured Physical Annotation Materialization detail carried by the existing
/// GE3 contract-error authority.
///
/// This is diagnostic detail, not a parallel `Error` hierarchy and not a claim
/// that semantic Annotation & Label Planning or legacy label maps own physical
/// numeric annotations.
nonisolated enum GenerationEngine3PhysicalAnnotationFailureReason: String, Sendable, Hashable, Codable, CaseIterable {
    case missingPhysicalRegions
    case missingPhysicalGeometry
    case invalidMembership
    case invalidGeometry
    case missingPaintNumber
    case invalidRasterValues
    case missingLineage
    case missingConfiguration
    case missingPolicyIdentity
    case lineageMismatch
    case geometryMembershipDisagreement
    case invalidPosition
    case unsatisfiableConstraints
}

/// Structured Physical Quality Validation detail carried by the existing
/// GE3 contract-error authority.
///
/// This is diagnostic detail, not a parallel `Error` hierarchy and not a
/// claim that semantic Quality Validation decisions own physical authority.
/// Physical Quality Validation's authoritative outcome is the structured
/// validation result; this reason exists so a future Publication admission
/// step can fail closed without inventing a second failure vocabulary.
nonisolated enum GenerationEngine3PhysicalQualityContractFailureReason: String, Sendable, Hashable, Codable, CaseIterable {
    case invalidPhysicalArtwork
    case missingPhysicalAuthority
    case lineageMismatch
    case missingPolicyIdentity
}

/// Structured Physical Publication admission detail carried by the existing
/// GE3 contract-error authority.
///
/// This is diagnostic detail, not a parallel `Error` hierarchy and not an
/// Export, `.jeska`, or physical-layer ownership claim. Publication assembles
/// physical authority; it does not generate it.
nonisolated enum GenerationEngine3PhysicalPublicationFailureReason: String, Sendable, Hashable, Codable, CaseIterable {
    case missingPhysicalRaster
    case missingPhysicalPalette
    case missingPhysicalRegions
    case missingPhysicalGeometry
    case missingPhysicalAnnotations
    case missingPhysicalQualityResult
    case invalidPhysicalQualityResult
    case unknownPhysicalPolicy
    case qualityLineageMismatch
    case sourceIdentityMismatch
    case runIdentityMismatch
    case configurationIdentityMismatch
    case dimensionMismatch
    case cardinalityMismatch
    case regionGeometryMismatch
    case regionAnnotationMismatch
    case annotationPaintMismatch
    case invalidPublicationIdentity
    case incompletePhysicalPayload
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
    let physicalRegionReason: GenerationEngine3PhysicalRegionFailureReason?
    let physicalGeometryReason: GenerationEngine3PhysicalGeometryFailureReason?
    let physicalAnnotationReason: GenerationEngine3PhysicalAnnotationFailureReason?
    let physicalQualityReason: GenerationEngine3PhysicalQualityContractFailureReason?
    let physicalPublicationReason: GenerationEngine3PhysicalPublicationFailureReason?

    init(
        domain: GenerationEngine3Domain,
        kind: GenerationEngine3FailureKind,
        detail: String,
        importReason: GenerationEngine3ImportFailureReason? = nil,
        physicalPaletteReason: GenerationEngine3PhysicalPaletteFailureReason? = nil,
        physicalRegionReason: GenerationEngine3PhysicalRegionFailureReason? = nil,
        physicalGeometryReason: GenerationEngine3PhysicalGeometryFailureReason? = nil,
        physicalAnnotationReason: GenerationEngine3PhysicalAnnotationFailureReason? = nil,
        physicalQualityReason: GenerationEngine3PhysicalQualityContractFailureReason? = nil,
        physicalPublicationReason: GenerationEngine3PhysicalPublicationFailureReason? = nil
    ) {
        self.domain = domain
        self.kind = kind
        self.detail = detail
        self.importReason = importReason
        self.physicalPaletteReason = physicalPaletteReason
        self.physicalRegionReason = physicalRegionReason
        self.physicalGeometryReason = physicalGeometryReason
        self.physicalAnnotationReason = physicalAnnotationReason
        self.physicalQualityReason = physicalQualityReason
        self.physicalPublicationReason = physicalPublicationReason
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

    /// Fail-closed Physical Region Materialization diagnostic.
    ///
    /// Uses the existing contract-error surface. This does not make Import
    /// or Engine 1 segmentation the owner of physical regions.
    static func physicalRegionFailure(
        _ reason: GenerationEngine3PhysicalRegionFailureReason,
        detail: String
    ) -> GenerationEngine3ContractError {
        let kind: GenerationEngine3FailureKind
        switch reason {
        case .missingPhysicalRaster,
             .missingPhysicalPalette,
             .missingLineage,
             .missingConfiguration,
             .missingPolicyIdentity,
             .missingSemanticRegionAuthority:
            kind = .missingRequiredFacet
        case .invalidRasterValues,
             .lineageMismatch,
             .unassignedPixel,
             .duplicateOwnership,
             .unsatisfiableConstraints:
            kind = .contractUnmet
        }
        return GenerationEngine3ContractError(
            domain: .regionConstruction,
            kind: kind,
            detail: detail,
            physicalRegionReason: reason
        )
    }

    /// Fail-closed Physical Geometry Materialization diagnostic.
    ///
    /// Uses the existing contract-error surface. This does not make semantic
    /// Geometry Refinement or Engine 1 contours the owner of physical geometry.
    static func physicalGeometryFailure(
        _ reason: GenerationEngine3PhysicalGeometryFailureReason,
        detail: String
    ) -> GenerationEngine3ContractError {
        let kind: GenerationEngine3FailureKind
        switch reason {
        case .missingPhysicalRegions,
             .missingLineage,
             .missingConfiguration,
             .missingPolicyIdentity:
            kind = .missingRequiredFacet
        case .invalidMembership,
             .invalidRasterValues,
             .lineageMismatch,
             .missingBoundary,
             .contradictoryTopology,
             .selfIntersection,
             .unsatisfiableConstraints:
            kind = .contractUnmet
        }
        return GenerationEngine3ContractError(
            domain: .geometryRefinement,
            kind: kind,
            detail: detail,
            physicalGeometryReason: reason
        )
    }

    /// Fail-closed Physical Annotation Materialization diagnostic.
    ///
    /// Uses the existing contract-error surface. This does not make semantic
    /// Annotation & Label Planning or Engine 1 label maps the owner of
    /// physical numeric annotations.
    static func physicalAnnotationFailure(
        _ reason: GenerationEngine3PhysicalAnnotationFailureReason,
        detail: String
    ) -> GenerationEngine3ContractError {
        let kind: GenerationEngine3FailureKind
        switch reason {
        case .missingPhysicalRegions,
             .missingPhysicalGeometry,
             .missingPaintNumber,
             .missingLineage,
             .missingConfiguration,
             .missingPolicyIdentity:
            kind = .missingRequiredFacet
        case .invalidMembership,
             .invalidGeometry,
             .invalidRasterValues,
             .lineageMismatch,
             .geometryMembershipDisagreement,
             .invalidPosition,
             .unsatisfiableConstraints:
            kind = .contractUnmet
        }
        return GenerationEngine3ContractError(
            domain: .labelPlanning,
            kind: kind,
            detail: detail,
            physicalAnnotationReason: reason
        )
    }

    /// Fail-closed Physical Quality Validation diagnostic.
    ///
    /// Uses the existing Quality Validation domain as the architectural owner
    /// of validation admission. This does not emit semantic Quality Validation
    /// Decisions and does not decide Publication readiness.
    static func physicalQualityFailure(
        _ reason: GenerationEngine3PhysicalQualityContractFailureReason,
        detail: String
    ) -> GenerationEngine3ContractError {
        let kind: GenerationEngine3FailureKind
        switch reason {
        case .missingPhysicalAuthority, .missingPolicyIdentity:
            kind = .missingRequiredFacet
        case .invalidPhysicalArtwork, .lineageMismatch:
            kind = .contractUnmet
        }
        return GenerationEngine3ContractError(
            domain: .qualityValidation,
            kind: kind,
            detail: detail,
            physicalQualityReason: reason
        )
    }

    /// Fail-closed Physical Publication admission diagnostic.
    ///
    /// Uses the existing Publication domain. Does not generate physical data,
    /// write `.jeska`, or advance lifecycle to `.published`.
    static func physicalPublicationFailure(
        _ reason: GenerationEngine3PhysicalPublicationFailureReason,
        detail: String
    ) -> GenerationEngine3ContractError {
        let kind: GenerationEngine3FailureKind
        switch reason {
        case .missingPhysicalRaster,
             .missingPhysicalPalette,
             .missingPhysicalRegions,
             .missingPhysicalGeometry,
             .missingPhysicalAnnotations,
             .missingPhysicalQualityResult,
             .incompletePhysicalPayload:
            kind = .missingRequiredFacet
        case .invalidPublicationIdentity:
            kind = .contractUnmet
        case .invalidPhysicalQualityResult,
             .unknownPhysicalPolicy,
             .qualityLineageMismatch,
             .sourceIdentityMismatch,
             .runIdentityMismatch,
             .configurationIdentityMismatch,
             .dimensionMismatch,
             .cardinalityMismatch,
             .regionGeometryMismatch,
             .regionAnnotationMismatch,
             .annotationPaintMismatch:
            kind = .contractUnmet
        }
        return GenerationEngine3ContractError(
            domain: .publication,
            kind: kind,
            detail: detail,
            physicalQualityReason: reason == .invalidPhysicalQualityResult
                ? .invalidPhysicalArtwork
                : reason == .qualityLineageMismatch ? .lineageMismatch : nil,
            physicalPublicationReason: reason
        )
    }
}
