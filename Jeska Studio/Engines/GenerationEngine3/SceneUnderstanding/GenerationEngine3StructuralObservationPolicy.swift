//
//  GenerationEngine3StructuralObservationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Structural Observation policy.
//
//  Declares which structural facts may be recorded from an admitted Source
//  Provider’s declared surfaces. Does not inspect pixels, analyse colour,
//  create Visual Evidence, or perform Visual Analysis.
//

import Foundation

/// Deterministic proposal for one structural observation before recording.
///
/// Proposal material only — not Visual Evidence and not an authorship decision.
nonisolated struct GenerationEngine3StructuralObservationProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3StructuralObservationKind
    let identifier: GenerationEngine3ObservationIdentifier
    let confidence: GenerationEngine3ObservationConfidence
    let descriptor: String

    init(
        kind: GenerationEngine3StructuralObservationKind,
        identifier: GenerationEngine3ObservationIdentifier,
        confidence: GenerationEngine3ObservationConfidence,
        descriptor: String
    ) {
        self.kind = kind
        self.identifier = identifier
        self.confidence = confidence
        self.descriptor = descriptor
    }
}

/// Deterministic Structural Observation posture for Scene Understanding.
///
/// Same admitted provider, run binding, configuration, and policy produce the
/// same structural proposals. Reads declared Source Provider surfaces only.
nonisolated struct GenerationEngine3StructuralObservationPolicy: Sendable, Hashable, Codable {
    /// Structural kinds recorded under this posture, in deterministic order.
    let kinds: [GenerationEngine3StructuralObservationKind]

    /// Confidence assigned to declared-surface structural observations.
    let defaultConfidence: GenerationEngine3ObservationConfidence

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, provider Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, declared characteristics must remain suitable.
    let requiresSuitableCharacteristics: Bool

    /// When true, the provider must declare a structural access capability.
    let requiresStructuralCapability: Bool

    /// Default policy recording the full structural kind catalogue.
    static let `default` = GenerationEngine3StructuralObservationPolicy(
        kinds: GenerationEngine3StructuralObservationKind.allCases,
        defaultConfidence: .moderate,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresSuitableCharacteristics: true,
        requiresStructuralCapability: true
    )

    init(
        kinds: [GenerationEngine3StructuralObservationKind],
        defaultConfidence: GenerationEngine3ObservationConfidence = .moderate,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresSuitableCharacteristics: Bool = true,
        requiresStructuralCapability: Bool = true
    ) {
        self.kinds = kinds
        self.defaultConfidence = defaultConfidence
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresSuitableCharacteristics = requiresSuitableCharacteristics
        self.requiresStructuralCapability = requiresStructuralCapability
    }

    /// Evaluates whether structural observation may proceed for `provider`.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collection, or Canonical Artwork Model.
    func evaluateEligibility(
        provider: some GenerationEngine3SourceProvider,
        against run: GenerationEngine3Run,
        context: GenerationEngine3ObservationContext
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Structural observation policy declares no structural kinds to record."
            )
        }

        if requiresAdmittedLifecycle {
            let stage = run.lifecycleStage
            let ordered = GenerationEngine3LifecycleTransitionPolicy.orderedStages
            guard
                let admittedIndex = ordered.firstIndex(of: .admitted),
                let stageIndex = ordered.firstIndex(of: stage),
                stageIndex >= admittedIndex
            else {
                return GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .missingRequiredFacet,
                    detail: "Structural observation requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .missingRequiredFacet,
                    detail: "Structural observation requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard provider.sourceIdentity == runSource,
                  provider.sourceIdentity == modelSource,
                  context.sourceIdentity == provider.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .ownershipViolation,
                    detail: "Structural observation Source Identity does not match run, Canonical Artwork Model, or observation context."
                )
            }
        }

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Structural observation context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Structural observation context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Structural observation context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresSuitableCharacteristics, !provider.characteristics.suitability.isSuitable {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Structural observation requires suitable declared source characteristics."
            )
        }

        if requiresStructuralCapability, !Self.declaresStructuralCapability(provider.capabilities) {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Structural observation requires a declared structural access capability on the Source Provider."
            )
        }

        let trimmedReference = provider.metadata.sourceReference
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedReference.isEmpty {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Structural observation requires non-empty source reference metadata."
            )
        }

        return nil
    }

    /// Produces deterministic structural observation proposals for `provider`.
    ///
    /// Uses declared provider identity material only. Does not inspect pixels.
    func proposals(
        for provider: some GenerationEngine3SourceProvider
    ) -> [GenerationEngine3StructuralObservationProposal] {
        let reference = provider.metadata.sourceReference
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let sourceType = provider.sourceType.rawValue
        let contentToken = provider.content.token

        return kinds.map { kind in
            let identifier = GenerationEngine3ObservationIdentifier(
                "structural.\(kind.rawValue).\(sourceType).\(reference)"
            )
            let descriptor = "structural.\(kind.rawValue):\(contentToken)"
            return GenerationEngine3StructuralObservationProposal(
                kind: kind,
                identifier: identifier,
                confidence: defaultConfidence,
                descriptor: descriptor
            )
        }
    }

    /// Whether capabilities declare a surface suitable for structural recording.
    static func declaresStructuralCapability(
        _ capabilities: GenerationEngine3SourceCapabilities
    ) -> Bool {
        capabilities.declaresRasterPlane
            || capabilities.declaresVectorPrimitives
            || capabilities.declaresLayers
    }
}
