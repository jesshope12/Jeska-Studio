//
//  GenerationEngine3ColourObservationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Colour Observation policy.
//
//  Declares which colour facts may be recorded from an admitted Source
//  Provider’s declared surfaces. Does not inspect pixels, reduce colours,
//  generate palettes, create Visual Evidence, or perform Visual Analysis.
//

import Foundation

/// Deterministic proposal for one colour observation before recording.
///
/// Proposal material only — not Visual Evidence and not a palette decision.
nonisolated struct GenerationEngine3ColourObservationProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3ColourObservationKind
    let identifier: GenerationEngine3ObservationIdentifier
    let confidence: GenerationEngine3ObservationConfidence
    let descriptor: String

    init(
        kind: GenerationEngine3ColourObservationKind,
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

/// Deterministic Colour Observation posture for Scene Understanding.
///
/// Same admitted provider, run binding, configuration, and policy produce the
/// same colour proposals. Reads declared Source Provider surfaces only.
nonisolated struct GenerationEngine3ColourObservationPolicy: Sendable, Hashable, Codable {
    /// Colour kinds recorded under this posture, in deterministic order.
    let kinds: [GenerationEngine3ColourObservationKind]

    /// Confidence assigned to declared-surface colour observations.
    let defaultConfidence: GenerationEngine3ObservationConfidence

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, provider Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, declared characteristics must remain suitable.
    let requiresSuitableCharacteristics: Bool

    /// When true, the provider must declare a colour-capable access surface.
    let requiresColourCapability: Bool

    /// Default policy recording the full colour kind catalogue.
    static let `default` = GenerationEngine3ColourObservationPolicy(
        kinds: GenerationEngine3ColourObservationKind.allCases,
        defaultConfidence: .moderate,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresSuitableCharacteristics: true,
        requiresColourCapability: true
    )

    init(
        kinds: [GenerationEngine3ColourObservationKind],
        defaultConfidence: GenerationEngine3ObservationConfidence = .moderate,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresSuitableCharacteristics: Bool = true,
        requiresColourCapability: Bool = true
    ) {
        self.kinds = kinds
        self.defaultConfidence = defaultConfidence
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresSuitableCharacteristics = requiresSuitableCharacteristics
        self.requiresColourCapability = requiresColourCapability
    }

    /// Evaluates whether colour observation may proceed for `provider`.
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
                detail: "Colour observation policy declares no colour kinds to record."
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
                    detail: "Colour observation requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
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
                    detail: "Colour observation requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard provider.sourceIdentity == runSource,
                  provider.sourceIdentity == modelSource,
                  context.sourceIdentity == provider.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .ownershipViolation,
                    detail: "Colour observation Source Identity does not match run, Canonical Artwork Model, or observation context."
                )
            }
        }

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Colour observation context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Colour observation context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Colour observation context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresSuitableCharacteristics, !provider.characteristics.suitability.isSuitable {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Colour observation requires suitable declared source characteristics."
            )
        }

        if requiresColourCapability, !Self.declaresColourCapability(provider.capabilities) {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Colour observation requires a declared colour-capable access surface on the Source Provider."
            )
        }

        let trimmedReference = provider.metadata.sourceReference
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedReference.isEmpty {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Colour observation requires non-empty source reference metadata."
            )
        }

        return nil
    }

    /// Produces deterministic colour observation proposals for `provider`.
    ///
    /// Uses declared provider identity material only. Does not inspect pixels,
    /// reduce colours, or generate palettes.
    func proposals(
        for provider: some GenerationEngine3SourceProvider
    ) -> [GenerationEngine3ColourObservationProposal] {
        let reference = provider.metadata.sourceReference
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let sourceType = provider.sourceType.rawValue
        let contentToken = provider.content.token

        return kinds.map { kind in
            let identifier = GenerationEngine3ObservationIdentifier(
                "colour.\(kind.rawValue).\(sourceType).\(reference)"
            )
            let descriptor = "colour.\(kind.rawValue):\(contentToken)"
            return GenerationEngine3ColourObservationProposal(
                kind: kind,
                identifier: identifier,
                confidence: defaultConfidence,
                descriptor: descriptor
            )
        }
    }

    /// Whether capabilities declare a surface suitable for colour recording.
    static func declaresColourCapability(
        _ capabilities: GenerationEngine3SourceCapabilities
    ) -> Bool {
        capabilities.declaresRasterPlane
            || capabilities.declaresVectorPrimitives
            || capabilities.declaresLayers
    }
}
