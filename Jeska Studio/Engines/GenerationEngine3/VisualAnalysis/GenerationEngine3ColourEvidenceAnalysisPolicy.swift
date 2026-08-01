//
//  GenerationEngine3ColourEvidenceAnalysisPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Colour Evidence Analysis policy.
//
//  Declares how colour Observation Framework records become Colour Visual
//  Evidence. Does not inspect pixels, generate palettes, reduce or merge
//  colours, analyse spatial domains, or create Artistic Findings.
//

import Foundation

/// Deterministic proposal for one colour evidence item before recording.
///
/// Proposal material only — not a palette decision or authorship instruction.
nonisolated struct GenerationEngine3ColourEvidenceProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3ColourEvidenceKind
    let identifier: GenerationEngine3VisualEvidenceIdentifier
    let confidence: GenerationEngine3VisualEvidenceConfidence
    let descriptor: String
    let sourceObservationIdentifier: GenerationEngine3ObservationIdentifier?

    init(
        kind: GenerationEngine3ColourEvidenceKind,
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

/// Deterministic Colour Evidence Analysis posture for Visual Analysis.
///
/// Same Observation Collection, run binding, configuration, and policy produce
/// the same colour evidence proposals. Reads colour Observation Framework
/// records only.
nonisolated struct GenerationEngine3ColourEvidenceAnalysisPolicy: Sendable, Hashable, Codable {
    /// Colour evidence kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3ColourEvidenceKind]

    /// When true, at least one colour observation must be present.
    let requiresNonEmptyColourObservations: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, emit derived consistency evidence when colour observations agree
    /// and no mapped consistency evidence was already produced.
    let deriveConsistencyEvidence: Bool

    /// Default policy producing the full colour evidence kind catalogue.
    static let `default` = GenerationEngine3ColourEvidenceAnalysisPolicy(
        kinds: GenerationEngine3ColourEvidenceKind.allCases,
        requiresNonEmptyColourObservations: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        deriveConsistencyEvidence: true
    )

    init(
        kinds: [GenerationEngine3ColourEvidenceKind],
        requiresNonEmptyColourObservations: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        deriveConsistencyEvidence: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyColourObservations = requiresNonEmptyColourObservations
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.deriveConsistencyEvidence = deriveConsistencyEvidence
    }

    /// Evaluates whether colour evidence analysis may proceed.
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
                detail: "Colour evidence analysis policy declares no colour evidence kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour evidence analysis policy declares duplicate colour evidence kinds."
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
                    detail: "Colour evidence analysis requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let observationContext = observations.context

        guard observationContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Colour evidence analysis observation context run identity does not match Generation Run identity."
            )
        }

        guard observationContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Colour evidence analysis observation context configuration identity does not match Generation Run configuration."
            )
        }

        guard observationContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Colour evidence analysis observation context artwork identity does not match Generation Run provenance."
            )
        }

        guard evidenceContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Colour evidence analysis evidence context run identity does not match Generation Run identity."
            )
        }

        guard evidenceContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Colour evidence analysis evidence context configuration identity does not match Generation Run configuration."
            )
        }

        guard evidenceContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Colour evidence analysis evidence context artwork identity does not match Generation Run provenance."
            )
        }

        guard evidenceContext.preservesObservationLineage(
            of: observationContext.observationPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Colour evidence analysis evidence context does not preserve observation-pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .missingRequiredFacet,
                    detail: "Colour evidence analysis requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard observationContext.sourceIdentity == runSource,
                  observationContext.sourceIdentity == modelSource,
                  evidenceContext.sourceIdentity == observationContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .ownershipViolation,
                    detail: "Colour evidence analysis Source Identity does not match run, Canonical Artwork Model, or evidence context."
                )
            }
        }

        let colourObservations = observations.observations(in: .colour)
        if requiresNonEmptyColourObservations, colourObservations.isEmpty {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour evidence analysis requires colour observations in the Observation Collection."
            )
        }

        return nil
    }

    /// Produces deterministic colour evidence proposals from `observations`.
    ///
    /// Uses colour Observation Framework records only. Does not invent palette
    /// decisions, merge colours, or analyse non-colour domains.
    func proposals(
        from observations: GenerationEngine3ObservationCollection
    ) throws -> [GenerationEngine3ColourEvidenceProposal] {
        let colourObservations = observations.observations(in: .colour)
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3ColourEvidenceProposal] = []

        for observation in colourObservations {
            guard let observationKind = Self.colourObservationKind(from: observation) else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Colour evidence analysis could not recover a colour observation kind from observation descriptor."
                )
            }

            let evidenceKind = Self.evidenceKind(for: observationKind)
            guard enabledKinds.contains(evidenceKind) else { continue }

            let proposal = GenerationEngine3ColourEvidenceProposal(
                kind: evidenceKind,
                identifier: GenerationEngine3VisualEvidenceIdentifier(
                    "colourEvidence.\(evidenceKind.rawValue).\(observation.ordinal).\(observation.descriptor)"
                ),
                confidence: Self.visualEvidenceConfidence(from: observation.confidence),
                descriptor: "colourEvidence.\(evidenceKind.rawValue):\(observation.descriptor)",
                sourceObservationIdentifier: observation.identifier
            )
            proposals.append(proposal)
        }

        let alreadyHasConsistency = proposals.contains { $0.kind == .consistency }
        if deriveConsistencyEvidence,
           enabledKinds.contains(.consistency),
           !alreadyHasConsistency,
           let consistency = Self.consistencyProposal(from: colourObservations)
        {
            proposals.append(consistency)
        }

        // Observation-order proposals first (collection order), then optional
        // derived consistency. Mapping is deterministic for the same inputs.
        return proposals
    }

    // MARK: - Mapping

    /// Maps a colour observation kind onto a colour evidence kind.
    static func evidenceKind(
        for observationKind: GenerationEngine3ColourObservationKind
    ) -> GenerationEngine3ColourEvidenceKind {
        switch observationKind {
        case .distribution, .variation:
            return .distribution
        case .continuity:
            return .continuity
        case .transition:
            return .transition
        case .neighbourhood:
            return .neighbourhood
        case .relationship:
            return .relationship
        case .consistency:
            return .consistency
        }
    }

    /// Recovers colour observation kind from Observation Framework material.
    ///
    /// Uses the Colour Observation descriptor convention
    /// `colour.<kind>:<token>`.
    static func colourObservationKind(
        from observation: GenerationEngine3Observation
    ) -> GenerationEngine3ColourObservationKind? {
        guard observation.category == .colour else { return nil }

        let prefix = "colour."
        guard observation.descriptor.hasPrefix(prefix) else { return nil }
        let remainder = observation.descriptor.dropFirst(prefix.count)
        guard let separator = remainder.firstIndex(of: ":") else { return nil }
        let kindRaw = String(remainder[..<separator])
        return GenerationEngine3ColourObservationKind(rawValue: kindRaw)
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

    /// Derives consistency evidence when two or more colour observations share confidence.
    private static func consistencyProposal(
        from colourObservations: [GenerationEngine3Observation]
    ) -> GenerationEngine3ColourEvidenceProposal? {
        guard colourObservations.count >= 2 else { return nil }

        let confidences = Set(colourObservations.map(\.confidence))
        guard confidences.count == 1, let shared = confidences.first else { return nil }

        let first = colourObservations[0]
        return GenerationEngine3ColourEvidenceProposal(
            kind: .consistency,
            identifier: GenerationEngine3VisualEvidenceIdentifier(
                "colourEvidence.consistency.\(first.ordinal).\(colourObservations.count).\(shared.rawValue)"
            ),
            confidence: visualEvidenceConfidence(from: shared),
            descriptor: "colourEvidence.consistency:count=\(colourObservations.count)",
            sourceObservationIdentifier: first.identifier
        )
    }
}
