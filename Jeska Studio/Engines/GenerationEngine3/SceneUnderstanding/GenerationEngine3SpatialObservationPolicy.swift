//
//  GenerationEngine3SpatialObservationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Spatial Observation policy.
//
//  Declares which spatial facts may be recorded from an admitted Source
//  Provider’s declared surfaces. Does not inspect pixels, infer importance,
//  create Visual Evidence, or perform Visual Analysis.
//

import Foundation

/// Deterministic proposal for one spatial observation before recording.
///
/// Proposal material only — not Visual Evidence and not an authorship decision.
nonisolated struct GenerationEngine3SpatialObservationProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3SpatialObservationKind
    let identifier: GenerationEngine3ObservationIdentifier
    let confidence: GenerationEngine3ObservationConfidence
    let descriptor: String

    init(
        kind: GenerationEngine3SpatialObservationKind,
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

/// Deterministic Spatial Observation posture for Scene Understanding.
///
/// Same admitted provider, run binding, configuration, and policy produce the
/// same spatial proposals. Reads declared Source Provider surfaces only.
nonisolated struct GenerationEngine3SpatialObservationPolicy: Sendable, Hashable, Codable {
    /// Spatial kinds recorded under this posture, in deterministic order.
    let kinds: [GenerationEngine3SpatialObservationKind]

    /// Confidence assigned to declared-surface spatial observations.
    let defaultConfidence: GenerationEngine3ObservationConfidence

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, provider Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, declared characteristics must remain suitable.
    let requiresSuitableCharacteristics: Bool

    /// When true, the provider must declare a spatial-capable access surface.
    let requiresSpatialCapability: Bool

    /// Default policy recording the full spatial kind catalogue.
    static let `default` = GenerationEngine3SpatialObservationPolicy(
        kinds: GenerationEngine3SpatialObservationKind.allCases,
        defaultConfidence: .moderate,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresSuitableCharacteristics: true,
        requiresSpatialCapability: true
    )

    init(
        kinds: [GenerationEngine3SpatialObservationKind],
        defaultConfidence: GenerationEngine3ObservationConfidence = .moderate,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresSuitableCharacteristics: Bool = true,
        requiresSpatialCapability: Bool = true
    ) {
        self.kinds = kinds
        self.defaultConfidence = defaultConfidence
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresSuitableCharacteristics = requiresSuitableCharacteristics
        self.requiresSpatialCapability = requiresSpatialCapability
    }

    /// Evaluates whether spatial observation may proceed for `provider`.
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
                detail: "Spatial observation policy declares no spatial kinds to record."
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
                    detail: "Spatial observation requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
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
                    detail: "Spatial observation requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard provider.sourceIdentity == runSource,
                  provider.sourceIdentity == modelSource,
                  context.sourceIdentity == provider.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .ownershipViolation,
                    detail: "Spatial observation Source Identity does not match run, Canonical Artwork Model, or observation context."
                )
            }
        }

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Spatial observation context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Spatial observation context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Spatial observation context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresSuitableCharacteristics, !provider.characteristics.suitability.isSuitable {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Spatial observation requires suitable declared source characteristics."
            )
        }

        if requiresSpatialCapability, !Self.declaresSpatialCapability(provider.capabilities) {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Spatial observation requires a declared spatial-capable access surface on the Source Provider."
            )
        }

        let trimmedReference = provider.metadata.sourceReference
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedReference.isEmpty {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Spatial observation requires non-empty source reference metadata."
            )
        }

        return nil
    }

    /// Produces deterministic spatial observation proposals for `provider`.
    ///
    /// Uses declared provider identity material only. Does not inspect pixels
    /// or infer artistic importance.
    func proposals(
        for provider: some GenerationEngine3SourceProvider
    ) -> [GenerationEngine3SpatialObservationProposal] {
        let reference = provider.metadata.sourceReference
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let sourceType = provider.sourceType.rawValue
        let contentToken = provider.content.token

        return kinds.map { kind in
            let identifier = GenerationEngine3ObservationIdentifier(
                "spatial.\(kind.rawValue).\(sourceType).\(reference)"
            )
            let descriptor = "spatial.\(kind.rawValue):\(contentToken)"
            return GenerationEngine3SpatialObservationProposal(
                kind: kind,
                identifier: identifier,
                confidence: defaultConfidence,
                descriptor: descriptor
            )
        }
    }

    /// Whether capabilities declare a surface suitable for spatial recording.
    static func declaresSpatialCapability(
        _ capabilities: GenerationEngine3SourceCapabilities
    ) -> Bool {
        capabilities.declaresRasterPlane
            || capabilities.declaresVectorPrimitives
            || capabilities.declaresLayers
            || capabilities.declaresMultiplePages
    }
}
