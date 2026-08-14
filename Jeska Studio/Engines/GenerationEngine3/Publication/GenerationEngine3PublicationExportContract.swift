//
//  GenerationEngine3PublicationExportContract.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication → Export admission contract (E3.59 R4).
//
//  Fail-closed admission of publicationReady Publication into the Export
//  boundary. Does not write packages, render, mutate Publication, write CAM,
//  or advance lifecycle to `.published`.
//

import Foundation

/// Optional identity / lineage expectations reconciled against Publication context.
///
/// Absent fields are not checked. Present fields must match exactly.
/// Does not invent identities.
nonisolated struct GenerationEngine3PublicationExportIdentityExpectation: Sendable, Hashable, Codable {
    var artworkIdentity: GenerationEngine3ArtworkIdentity?
    var runIdentity: GenerationEngine3RunIdentity?
    var sourceIdentity: GenerationEngine3SourceIdentity?
    var configurationIdentity: GenerationEngine3ConfigurationIdentity?
    var authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity?
    var constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity?
    var refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity?
    var evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity?
    var validationPassIdentity: GenerationEngine3QualityValidationPassIdentity?
    var planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity?
    var publicationPassIdentity: GenerationEngine3PublicationPassIdentity?

    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity? = nil,
        runIdentity: GenerationEngine3RunIdentity? = nil,
        sourceIdentity: GenerationEngine3SourceIdentity? = nil,
        configurationIdentity: GenerationEngine3ConfigurationIdentity? = nil,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity? = nil,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity? = nil,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity? = nil,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity? = nil,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity? = nil,
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity? = nil,
        publicationPassIdentity: GenerationEngine3PublicationPassIdentity? = nil
    ) {
        self.artworkIdentity = artworkIdentity
        self.runIdentity = runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.evaluationPassIdentity = evaluationPassIdentity
        self.validationPassIdentity = validationPassIdentity
        self.planningPassIdentity = planningPassIdentity
        self.publicationPassIdentity = publicationPassIdentity
    }
}

/// Outcome of attempting to admit a Publication into the Export boundary.
nonisolated enum GenerationEngine3PublicationExportAdmissionResult: Sendable, Hashable {
    /// Publication is Export-eligible under the Publication → Export contract.
    case admitted(GenerationEngine3PublicationExportContract)

    /// Publication is not lawful Export authority.
    case rejected(GenerationEngine3ContractError)

    var isAdmitted: Bool {
        if case .admitted = self { return true }
        return false
    }

    var contract: GenerationEngine3PublicationExportContract? {
        if case let .admitted(contract) = self { return contract }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}

/// Deterministic, fail-closed admission of Publication into Export eligibility.
///
/// Same Publication and identity expectations produce the same decision.
/// Does not execute Export, write packages, mutate Publication, write CAM,
/// or advance lifecycle.
nonisolated enum GenerationEngine3PublicationExportAdmissionPolicy {
    /// Admits a Publication Export source when Publication is `publicationReady`
    /// and identity / lineage expectations reconcile.
    static func admit(
        source: GenerationEngine3PublicationExportSource,
        expecting identities: GenerationEngine3PublicationExportIdentityExpectation? = nil,
        requiringNonEmptyPublication: Bool = true
    ) -> GenerationEngine3PublicationExportAdmissionResult {
        admit(
            publication: source.publication,
            expecting: identities,
            requiringNonEmptyPublication: requiringNonEmptyPublication
        )
    }

    /// Admits a Publication product for Export eligibility.
    static func admit(
        publication: GenerationEngine3Publication,
        expecting identities: GenerationEngine3PublicationExportIdentityExpectation? = nil,
        requiringNonEmptyPublication: Bool = true
    ) -> GenerationEngine3PublicationExportAdmissionResult {
        guard publication.publicationState == .publicationReady else {
            return .rejected(
                GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .notPublicationReady,
                    detail: "Publication → Export contract requires publicationReady; found \(publication.publicationState.rawValue)."
                )
            )
        }

        if requiringNonEmptyPublication, publication.isEmpty {
            return .rejected(
                GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication → Export contract requires a non-empty authoritative Publication representation."
                )
            )
        }

        if let identities, let mismatch = identityMismatch(in: publication.context, expecting: identities) {
            return .rejected(mismatch)
        }

        let source = GenerationEngine3PublicationExportSource(publication: publication)
        let contract = GenerationEngine3PublicationExportContract(source: source)
        return .admitted(contract)
    }

    /// Admits a Publication Assembly when its nested Publication is ready and
    /// assembly identities match the Publication context (lineage reconciliation).
    static func admit(
        assembly: GenerationEngine3PublicationAssembly,
        requiringNonEmptyPublication: Bool = true
    ) -> GenerationEngine3PublicationExportAdmissionResult {
        let context = assembly.publication.context
        guard
            assembly.sourceIdentity == context.sourceIdentity,
            assembly.runIdentity == context.runIdentity,
            assembly.configurationIdentity == context.configurationIdentity,
            assembly.authoringPassIdentity == context.authoringPassIdentity,
            assembly.constructionPassIdentity == context.constructionPassIdentity,
            assembly.refinementPassIdentity == context.refinementPassIdentity,
            assembly.evaluationPassIdentity == context.evaluationPassIdentity,
            assembly.validationPassIdentity == context.validationPassIdentity,
            assembly.planningPassIdentity == context.planningPassIdentity,
            assembly.publicationPassIdentity == context.publicationPassIdentity,
            assembly.context == context,
            assembly.publication.context == context
        else {
            return .rejected(
                GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication Assembly identities do not reconcile with Publication context for Export admission."
                )
            )
        }

        return admit(
            publication: assembly.publication,
            expecting: GenerationEngine3PublicationExportIdentityExpectation(
                artworkIdentity: context.artworkIdentity,
                runIdentity: context.runIdentity,
                sourceIdentity: context.sourceIdentity,
                configurationIdentity: context.configurationIdentity,
                authoringPassIdentity: context.authoringPassIdentity,
                constructionPassIdentity: context.constructionPassIdentity,
                refinementPassIdentity: context.refinementPassIdentity,
                evaluationPassIdentity: context.evaluationPassIdentity,
                validationPassIdentity: context.validationPassIdentity,
                planningPassIdentity: context.planningPassIdentity,
                publicationPassIdentity: context.publicationPassIdentity
            ),
            requiringNonEmptyPublication: requiringNonEmptyPublication
        )
    }

    private static func identityMismatch(
        in context: GenerationEngine3PublicationDecisionContext,
        expecting identities: GenerationEngine3PublicationExportIdentityExpectation
    ) -> GenerationEngine3ContractError? {
        if let expected = identities.artworkIdentity, expected != context.artworkIdentity {
            return mismatch("artworkIdentity")
        }
        if let expected = identities.runIdentity, expected != context.runIdentity {
            return mismatch("runIdentity")
        }
        if let expected = identities.sourceIdentity, expected != context.sourceIdentity {
            return mismatch("sourceIdentity")
        }
        if let expected = identities.configurationIdentity, expected != context.configurationIdentity {
            return mismatch("configurationIdentity")
        }
        if let expected = identities.authoringPassIdentity, expected != context.authoringPassIdentity {
            return mismatch("authoringPassIdentity")
        }
        if let expected = identities.constructionPassIdentity, expected != context.constructionPassIdentity {
            return mismatch("constructionPassIdentity")
        }
        if let expected = identities.refinementPassIdentity, expected != context.refinementPassIdentity {
            return mismatch("refinementPassIdentity")
        }
        if let expected = identities.evaluationPassIdentity, expected != context.evaluationPassIdentity {
            return mismatch("evaluationPassIdentity")
        }
        if let expected = identities.validationPassIdentity, expected != context.validationPassIdentity {
            return mismatch("validationPassIdentity")
        }
        if let expected = identities.planningPassIdentity, expected != context.planningPassIdentity {
            return mismatch("planningPassIdentity")
        }
        if let expected = identities.publicationPassIdentity, expected != context.publicationPassIdentity {
            return mismatch("publicationPassIdentity")
        }
        return nil
    }

    private static func mismatch(_ field: String) -> GenerationEngine3ContractError {
        GenerationEngine3ContractError(
            domain: .publication,
            kind: .contractUnmet,
            detail: "Publication → Export contract identity mismatch for \(field)."
        )
    }
}

/// Immutable admitted Publication → Export contract.
///
/// Meaning: this Publication result is eligible to enter Export projection.
/// Does not create package bytes, mutate Publication, write CAM, or mark
/// lifecycle `.published`. Publication remains authoritative; Export is
/// downstream projection only.
///
/// `physicalPayload` is an in-memory binding of already-authoritative physical
/// layers admitted by E3.70. Physical Export Integration (E3.71) serialises
/// that payload into `.jeska`. Codable JSON for the contract remains the
/// existing semantic surface.
nonisolated struct GenerationEngine3PublicationExportContract: Sendable, Hashable, Codable, GenerationEngine3PublicationExportProjectionSource {
    /// Domain that owns the Publication → Export boundary.
    static let owningDomain: GenerationEngine3Domain = .publication

    /// Admitted immutable Publication Export source.
    let source: GenerationEngine3PublicationExportSource

    /// Package projection components Export must eventually produce.
    let requiredProjectionComponents: [GenerationEngine3PublicationExportProjectionComponent]

    /// Bound physical artwork admitted with this Publication, if physically gated.
    ///
    /// Nil preserves existing semantic-only Export admission. A physically
    /// admitted contract always carries a complete payload. Physical Export
    /// fails closed when this is missing. Publication does not own the
    /// underlying physical layers.
    let physicalPayload: GenerationEngine3PhysicalPublicationPayload?

    /// Designated initializer used only after successful admission.
    init(
        source: GenerationEngine3PublicationExportSource,
        requiredProjectionComponents: [GenerationEngine3PublicationExportProjectionComponent] = GenerationEngine3PublicationExportProjectionComponent.allCases,
        physicalPayload: GenerationEngine3PhysicalPublicationPayload? = nil
    ) {
        self.source = source
        self.requiredProjectionComponents = requiredProjectionComponents
        self.physicalPayload = physicalPayload
    }

    /// Projection-source identity: the admitted contract is the projection surface.
    var publicationExportContract: GenerationEngine3PublicationExportContract { self }

    var publication: GenerationEngine3Publication { source.publication }
    var context: GenerationEngine3PublicationDecisionContext { source.context }
    var publicationState: GenerationEngine3PublicationState { source.publicationState }
    var publicationConfidence: GenerationEngine3PublicationConfidence { source.publicationConfidence }

    var artworkIdentity: GenerationEngine3ArtworkIdentity { source.artworkIdentity }
    var runIdentity: GenerationEngine3RunIdentity { source.runIdentity }
    var sourceIdentity: GenerationEngine3SourceIdentity { source.sourceIdentity }
    var configurationIdentity: GenerationEngine3ConfigurationIdentity { source.configurationIdentity }
    var authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity { source.authoringPassIdentity }
    var constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity { source.constructionPassIdentity }
    var refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity { source.refinementPassIdentity }
    var evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity { source.evaluationPassIdentity }
    var validationPassIdentity: GenerationEngine3QualityValidationPassIdentity { source.validationPassIdentity }
    var planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity { source.planningPassIdentity }
    var publicationPassIdentity: GenerationEngine3PublicationPassIdentity { source.publicationPassIdentity }

    /// Whether this contract still reflects `publicationReady` authority.
    var isExportEligible: Bool {
        publicationState == .publicationReady
    }

    /// Whether this contract carries an admitted physical artwork binding.
    var isPhysicallyAdmitted: Bool {
        physicalPayload != nil
    }

    private enum CodingKeys: String, CodingKey {
        case source
        case requiredProjectionComponents
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        source = try container.decode(
            GenerationEngine3PublicationExportSource.self,
            forKey: .source
        )
        requiredProjectionComponents = try container.decode(
            [GenerationEngine3PublicationExportProjectionComponent].self,
            forKey: .requiredProjectionComponents
        )
        physicalPayload = nil
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(source, forKey: .source)
        try container.encode(
            requiredProjectionComponents,
            forKey: .requiredProjectionComponents
        )
    }
}
