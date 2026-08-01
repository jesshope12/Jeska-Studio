//
//  GenerationEngine3StructuralEvidenceAnalysisPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Structural Evidence Analysis policy.
//
//  Declares how structural Observation Framework records become Structural
//  Visual Evidence. Does not inspect pixels, analyse colour/spatial domains,
//  create Artistic Findings, or author regions.
//

import Foundation

/// Deterministic proposal for one structural evidence item before recording.
///
/// Proposal material only — not an authorship decision.
nonisolated struct GenerationEngine3StructuralEvidenceProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3StructuralEvidenceKind
    let identifier: GenerationEngine3VisualEvidenceIdentifier
    let confidence: GenerationEngine3VisualEvidenceConfidence
    let descriptor: String
    let sourceObservationIdentifier: GenerationEngine3ObservationIdentifier?

    init(
        kind: GenerationEngine3StructuralEvidenceKind,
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

/// Deterministic Structural Evidence Analysis posture for Visual Analysis.
///
/// Same Observation Collection, run binding, configuration, and policy produce
/// the same structural evidence proposals. Reads structural Observation
/// Framework records only.
nonisolated struct GenerationEngine3StructuralEvidenceAnalysisPolicy: Sendable, Hashable, Codable {
    /// Structural evidence kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3StructuralEvidenceKind]

    /// When true, at least one structural observation must be present.
    let requiresNonEmptyStructuralObservations: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, emit derived consistency evidence when structural observations agree.
    let deriveConsistencyEvidence: Bool

    /// Default policy producing the full structural evidence kind catalogue.
    static let `default` = GenerationEngine3StructuralEvidenceAnalysisPolicy(
        kinds: GenerationEngine3StructuralEvidenceKind.allCases,
        requiresNonEmptyStructuralObservations: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        deriveConsistencyEvidence: true
    )

    init(
        kinds: [GenerationEngine3StructuralEvidenceKind],
        requiresNonEmptyStructuralObservations: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        deriveConsistencyEvidence: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyStructuralObservations = requiresNonEmptyStructuralObservations
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.deriveConsistencyEvidence = deriveConsistencyEvidence
    }

    /// Evaluates whether structural evidence analysis may proceed.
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
                detail: "Structural evidence analysis policy declares no structural evidence kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Structural evidence analysis policy declares duplicate structural evidence kinds."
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
                    detail: "Structural evidence analysis requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let observationContext = observations.context

        guard observationContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Structural evidence analysis observation context run identity does not match Generation Run identity."
            )
        }

        guard observationContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Structural evidence analysis observation context configuration identity does not match Generation Run configuration."
            )
        }

        guard observationContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Structural evidence analysis observation context artwork identity does not match Generation Run provenance."
            )
        }

        guard evidenceContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Structural evidence analysis evidence context run identity does not match Generation Run identity."
            )
        }

        guard evidenceContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Structural evidence analysis evidence context configuration identity does not match Generation Run configuration."
            )
        }

        guard evidenceContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Structural evidence analysis evidence context artwork identity does not match Generation Run provenance."
            )
        }

        guard evidenceContext.preservesObservationLineage(
            of: observationContext.observationPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Structural evidence analysis evidence context does not preserve observation-pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .missingRequiredFacet,
                    detail: "Structural evidence analysis requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard observationContext.sourceIdentity == runSource,
                  observationContext.sourceIdentity == modelSource,
                  evidenceContext.sourceIdentity == observationContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .ownershipViolation,
                    detail: "Structural evidence analysis Source Identity does not match run, Canonical Artwork Model, or evidence context."
                )
            }
        }

        let structuralObservations = observations.observations(in: .structural)
        if requiresNonEmptyStructuralObservations, structuralObservations.isEmpty {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Structural evidence analysis requires structural observations in the Observation Collection."
            )
        }

        return nil
    }

    /// Produces deterministic structural evidence proposals from `observations`.
    ///
    /// Uses structural Observation Framework records only. Does not invent
    /// artistic conclusions or analyse non-structural domains.
    func proposals(
        from observations: GenerationEngine3ObservationCollection
    ) throws -> [GenerationEngine3StructuralEvidenceProposal] {
        let structuralObservations = observations.observations(in: .structural)
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3StructuralEvidenceProposal] = []

        for observation in structuralObservations {
            guard let observationKind = Self.structuralObservationKind(from: observation) else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Structural evidence analysis could not recover a structural observation kind from observation descriptor."
                )
            }

            let evidenceKind = Self.evidenceKind(for: observationKind)
            guard enabledKinds.contains(evidenceKind) else { continue }

            let proposal = GenerationEngine3StructuralEvidenceProposal(
                kind: evidenceKind,
                identifier: GenerationEngine3VisualEvidenceIdentifier(
                    "structuralEvidence.\(evidenceKind.rawValue).\(observation.ordinal).\(observation.descriptor)"
                ),
                confidence: Self.visualEvidenceConfidence(from: observation.confidence),
                descriptor: "structuralEvidence.\(evidenceKind.rawValue):\(observation.descriptor)",
                sourceObservationIdentifier: observation.identifier
            )
            proposals.append(proposal)
        }

        if deriveConsistencyEvidence,
           enabledKinds.contains(.consistency),
           let consistency = Self.consistencyProposal(from: structuralObservations)
        {
            proposals.append(consistency)
        }

        // Observation-order proposals first (collection order), then optional
        // derived consistency. Mapping is deterministic for the same inputs.
        return proposals
    }

    // MARK: - Mapping

    /// Maps a structural observation kind onto a structural evidence kind.
    static func evidenceKind(
        for observationKind: GenerationEngine3StructuralObservationKind
    ) -> GenerationEngine3StructuralEvidenceKind {
        switch observationKind {
        case .boundary:
            return .boundary
        case .contour:
            return .organisation
        case .connectedStructure:
            return .connectedRelationship
        case .shapeContinuity, .structuralDiscontinuity:
            return .continuity
        case .topologicalRelationship:
            return .hierarchy
        }
    }

    /// Recovers structural observation kind from Observation Framework material.
    ///
    /// Uses the Structural Observation descriptor convention
    /// `structural.<kind>:<token>`.
    static func structuralObservationKind(
        from observation: GenerationEngine3Observation
    ) -> GenerationEngine3StructuralObservationKind? {
        guard observation.category == .structural else { return nil }

        let prefix = "structural."
        guard observation.descriptor.hasPrefix(prefix) else { return nil }
        let remainder = observation.descriptor.dropFirst(prefix.count)
        guard let separator = remainder.firstIndex(of: ":") else { return nil }
        let kindRaw = String(remainder[..<separator])
        return GenerationEngine3StructuralObservationKind(rawValue: kindRaw)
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

    /// Derives consistency evidence when two or more structural observations share confidence.
    private static func consistencyProposal(
        from structuralObservations: [GenerationEngine3Observation]
    ) -> GenerationEngine3StructuralEvidenceProposal? {
        guard structuralObservations.count >= 2 else { return nil }

        let confidences = Set(structuralObservations.map(\.confidence))
        guard confidences.count == 1, let shared = confidences.first else { return nil }

        let first = structuralObservations[0]
        return GenerationEngine3StructuralEvidenceProposal(
            kind: .consistency,
            identifier: GenerationEngine3VisualEvidenceIdentifier(
                "structuralEvidence.consistency.\(first.ordinal).\(structuralObservations.count).\(shared.rawValue)"
            ),
            confidence: visualEvidenceConfidence(from: shared),
            descriptor: "structuralEvidence.consistency:count=\(structuralObservations.count)",
            sourceObservationIdentifier: first.identifier
        )
    }
}
