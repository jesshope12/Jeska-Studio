//
//  GenerationEngine3SpatialEvidenceAnalysisPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Spatial Evidence Analysis policy.
//
//  Declares how spatial Observation Framework records become Spatial Visual
//  Evidence. Does not inspect pixels, identify focal points, infer importance,
//  analyse colour/structural domains, or create Artistic Findings.
//

import Foundation

/// Deterministic proposal for one spatial evidence item before recording.
///
/// Proposal material only — not an authorship or composition decision.
nonisolated struct GenerationEngine3SpatialEvidenceProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3SpatialEvidenceKind
    let identifier: GenerationEngine3VisualEvidenceIdentifier
    let confidence: GenerationEngine3VisualEvidenceConfidence
    let descriptor: String
    let sourceObservationIdentifier: GenerationEngine3ObservationIdentifier?

    init(
        kind: GenerationEngine3SpatialEvidenceKind,
        identifier: GenerationEngine3VisualEvidenceIdentifier,
        confidence: GenerationEngine3VisualEvidenceConfidence,
        descriptor: String,
        sourceObservationIdentifier: GenerationEngine3ObservationIdentifier? = nil
    ) {
        self.kind = kind
        self.identifier = identifier
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceObservationIdentifier = sourceObservationIdentifier
    }
}

/// Deterministic Spatial Evidence Analysis posture for Visual Analysis.
///
/// Same Observation Collection, run binding, configuration, and policy produce
/// the same spatial evidence proposals. Reads spatial Observation Framework
/// records only.
nonisolated struct GenerationEngine3SpatialEvidenceAnalysisPolicy: Sendable, Hashable, Codable {
    /// Spatial evidence kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3SpatialEvidenceKind]

    /// When true, at least one spatial observation must be present.
    let requiresNonEmptySpatialObservations: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, emit derived organisation evidence when spatial observations agree
    /// and no mapped organisation evidence was already produced.
    let deriveOrganisationEvidence: Bool

    /// Default policy producing the full spatial evidence kind catalogue.
    static let `default` = GenerationEngine3SpatialEvidenceAnalysisPolicy(
        kinds: GenerationEngine3SpatialEvidenceKind.allCases,
        requiresNonEmptySpatialObservations: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        deriveOrganisationEvidence: true
    )

    init(
        kinds: [GenerationEngine3SpatialEvidenceKind],
        requiresNonEmptySpatialObservations: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        deriveOrganisationEvidence: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptySpatialObservations = requiresNonEmptySpatialObservations
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.deriveOrganisationEvidence = deriveOrganisationEvidence
    }

    /// Evaluates whether spatial evidence analysis may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        observations: GenerationEngine3ObservationCollection,
        evidenceContext: GenerationEngine3VisualEvidenceContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Spatial evidence analysis policy declares no spatial evidence kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Spatial evidence analysis policy declares duplicate spatial evidence kinds."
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
                    domain: .visualAnalysis,
                    kind: .missingRequiredFacet,
                    detail: "Spatial evidence analysis requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let observationContext = observations.context

        guard observationContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Spatial evidence analysis observation context run identity does not match Generation Run identity."
            )
        }

        guard observationContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Spatial evidence analysis observation context configuration identity does not match Generation Run configuration."
            )
        }

        guard observationContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Spatial evidence analysis observation context artwork identity does not match Generation Run provenance."
            )
        }

        guard evidenceContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Spatial evidence analysis evidence context run identity does not match Generation Run identity."
            )
        }

        guard evidenceContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Spatial evidence analysis evidence context configuration identity does not match Generation Run configuration."
            )
        }

        guard evidenceContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Spatial evidence analysis evidence context artwork identity does not match Generation Run provenance."
            )
        }

        guard evidenceContext.preservesObservationLineage(
            of: observationContext.observationPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Spatial evidence analysis evidence context does not preserve observation-pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .missingRequiredFacet,
                    detail: "Spatial evidence analysis requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard observationContext.sourceIdentity == runSource,
                  observationContext.sourceIdentity == modelSource,
                  evidenceContext.sourceIdentity == observationContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .ownershipViolation,
                    detail: "Spatial evidence analysis Source Identity does not match run, Canonical Artwork Model, or evidence context."
                )
            }
        }

        let spatialObservations = observations.observations(in: .spatial)
        if requiresNonEmptySpatialObservations, spatialObservations.isEmpty {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Spatial evidence analysis requires spatial observations in the Observation Collection."
            )
        }

        return nil
    }

    /// Produces deterministic spatial evidence proposals from `observations`.
    ///
    /// Uses spatial Observation Framework records only. Does not invent focal
    /// points, compositional importance, or analyse non-spatial domains.
    func proposals(
        from observations: GenerationEngine3ObservationCollection
    ) throws -> [GenerationEngine3SpatialEvidenceProposal] {
        let spatialObservations = observations.observations(in: .spatial)
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3SpatialEvidenceProposal] = []

        for observation in spatialObservations {
            guard let observationKind = Self.spatialObservationKind(from: observation) else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Spatial evidence analysis could not recover a spatial observation kind from observation descriptor."
                )
            }

            let evidenceKind = Self.evidenceKind(for: observationKind)
            guard enabledKinds.contains(evidenceKind) else { continue }

            let proposal = GenerationEngine3SpatialEvidenceProposal(
                kind: evidenceKind,
                identifier: GenerationEngine3VisualEvidenceIdentifier(
                    "spatialEvidence.\(evidenceKind.rawValue).\(observation.ordinal).\(observation.descriptor)"
                ),
                confidence: Self.visualEvidenceConfidence(from: observation.confidence),
                descriptor: "spatialEvidence.\(evidenceKind.rawValue):\(observation.descriptor)",
                sourceObservationIdentifier: observation.identifier
            )
            proposals.append(proposal)
        }

        let alreadyHasOrganisation = proposals.contains { $0.kind == .spatialOrganisation }
        if deriveOrganisationEvidence,
           enabledKinds.contains(.spatialOrganisation),
           !alreadyHasOrganisation,
           let organisation = Self.organisationProposal(from: spatialObservations)
        {
            proposals.append(organisation)
        }

        // Observation-order proposals first (collection order), then optional
        // derived organisation. Mapping is deterministic for the same inputs.
        return proposals
    }

    // MARK: - Mapping

    /// Maps a spatial observation kind onto a spatial evidence kind.
    static func evidenceKind(
        for observationKind: GenerationEngine3SpatialObservationKind
    ) -> GenerationEngine3SpatialEvidenceKind {
        switch observationKind {
        case .relativePosition:
            return .relativePositioning
        case .distance:
            return .spatialRelationship
        case .orientation:
            return .orientation
        case .alignment:
            return .alignment
        case .distribution:
            return .distribution
        case .density:
            return .density
        case .neighbourhood:
            return .neighbourhood
        case .continuity:
            return .continuity
        case .separation:
            return .spatialOrganisation
        }
    }

    /// Recovers spatial observation kind from Observation Framework material.
    ///
    /// Uses the Spatial Observation descriptor convention
    /// `spatial.<kind>:<token>`.
    static func spatialObservationKind(
        from observation: GenerationEngine3Observation
    ) -> GenerationEngine3SpatialObservationKind? {
        guard observation.category == .spatial else { return nil }

        let prefix = "spatial."
        guard observation.descriptor.hasPrefix(prefix) else { return nil }
        let remainder = observation.descriptor.dropFirst(prefix.count)
        guard let separator = remainder.firstIndex(of: ":") else { return nil }
        let kindRaw = String(remainder[..<separator])
        return GenerationEngine3SpatialObservationKind(rawValue: kindRaw)
    }

    /// Maps observation confidence onto Visual Evidence confidence without upgrade.
    static func visualEvidenceConfidence(
        from observationConfidence: GenerationEngine3ObservationConfidence
    ) -> GenerationEngine3VisualEvidenceConfidence {
        switch observationConfidence {
        case .strong: return .strong
        case .moderate: return .moderate
        case .weak: return .weak
        case .ambiguous: return .ambiguous
        case .conflicting: return .conflicting
        }
    }

    /// Derives organisation evidence when two or more spatial observations share confidence.
    private static func organisationProposal(
        from spatialObservations: [GenerationEngine3Observation]
    ) -> GenerationEngine3SpatialEvidenceProposal? {
        guard spatialObservations.count >= 2 else { return nil }

        let confidences = Set(spatialObservations.map(\.confidence))
        guard confidences.count == 1, let shared = confidences.first else { return nil }

        let first = spatialObservations[0]
        return GenerationEngine3SpatialEvidenceProposal(
            kind: .spatialOrganisation,
            identifier: GenerationEngine3VisualEvidenceIdentifier(
                "spatialEvidence.spatialOrganisation.\(first.ordinal).\(spatialObservations.count).\(shared.rawValue)"
            ),
            confidence: visualEvidenceConfidence(from: shared),
            descriptor: "spatialEvidence.spatialOrganisation:count=\(spatialObservations.count)",
            sourceObservationIdentifier: first.identifier
        )
    }
}
