//
//  GenerationEngine3StructuralInterpretationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Structural Interpretation policy.
//
//  Declares how Structural Visual Evidence becomes Structural Artistic
//  Findings. Does not create Artistic Intent, interpret colour/spatial
//  domains, author regions, or produce Artwork Plans.
//

import Foundation

/// Deterministic proposal for one structural Artistic Finding before recording.
///
/// Proposal material only — not Artistic Intent and not an Artwork Plan.
nonisolated struct GenerationEngine3StructuralFindingProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3StructuralFindingKind
    let identifier: GenerationEngine3ArtisticFindingIdentifier
    let category: GenerationEngine3ArtisticFindingCategory
    let confidence: GenerationEngine3ArtisticFindingConfidence
    let descriptor: String
    let sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier

    init(
        kind: GenerationEngine3StructuralFindingKind,
        identifier: GenerationEngine3ArtisticFindingIdentifier,
        category: GenerationEngine3ArtisticFindingCategory,
        confidence: GenerationEngine3ArtisticFindingConfidence,
        descriptor: String,
        sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceEvidenceIdentifier = sourceEvidenceIdentifier
    }
}

/// Deterministic Structural Interpretation posture for Artistic Interpretation.
///
/// Same Visual Evidence Collection, run binding, configuration, and policy
/// produce the same structural finding proposals. Reads structural Visual
/// Evidence Framework records only.
nonisolated struct GenerationEngine3StructuralInterpretationPolicy: Sendable, Hashable, Codable {
    /// Structural finding kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3StructuralFindingKind]

    /// When true, at least one structural Visual Evidence item must be present.
    let requiresNonEmptyStructuralEvidence: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full structural finding kind catalogue.
    static let `default` = GenerationEngine3StructuralInterpretationPolicy(
        kinds: GenerationEngine3StructuralFindingKind.allCases,
        requiresNonEmptyStructuralEvidence: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3StructuralFindingKind],
        requiresNonEmptyStructuralEvidence: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyStructuralEvidence = requiresNonEmptyStructuralEvidence
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether structural interpretation may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        evidence: GenerationEngine3VisualEvidenceCollection,
        findingContext: GenerationEngine3ArtisticFindingContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Structural interpretation policy declares no structural finding kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Structural interpretation policy declares duplicate structural finding kinds."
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
                    domain: .artisticInterpretation,
                    kind: .missingRequiredFacet,
                    detail: "Structural interpretation requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let evidenceContext = evidence.context

        guard evidenceContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Structural interpretation evidence context run identity does not match Generation Run identity."
            )
        }

        guard evidenceContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Structural interpretation evidence context configuration identity does not match Generation Run configuration."
            )
        }

        guard evidenceContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Structural interpretation evidence context artwork identity does not match Generation Run provenance."
            )
        }

        guard findingContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Structural interpretation finding context run identity does not match Generation Run identity."
            )
        }

        guard findingContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Structural interpretation finding context configuration identity does not match Generation Run configuration."
            )
        }

        guard findingContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Structural interpretation finding context artwork identity does not match Generation Run provenance."
            )
        }

        guard findingContext.preservesEvidenceLineage(
            of: evidenceContext.evidencePassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Structural interpretation finding context does not preserve Visual Evidence pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .missingRequiredFacet,
                    detail: "Structural interpretation requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard evidenceContext.sourceIdentity == runSource,
                  evidenceContext.sourceIdentity == modelSource,
                  findingContext.sourceIdentity == evidenceContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .ownershipViolation,
                    detail: "Structural interpretation Source Identity does not match run, Canonical Artwork Model, or finding context."
                )
            }
        }

        let structuralEvidence = evidence.evidence(in: .structural)
        if requiresNonEmptyStructuralEvidence, structuralEvidence.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Structural interpretation requires structural Visual Evidence in the Visual Evidence Collection."
            )
        }

        return nil
    }

    /// Produces deterministic structural finding proposals from `evidence`.
    ///
    /// Uses structural Visual Evidence Framework records only. Does not invent
    /// Artistic Intent or interpret non-structural domains.
    func proposals(
        from evidence: GenerationEngine3VisualEvidenceCollection
    ) throws -> [GenerationEngine3StructuralFindingProposal] {
        let structuralEvidence = evidence.evidence(in: .structural)
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3StructuralFindingProposal] = []

        for item in structuralEvidence {
            guard let evidenceKind = Self.structuralEvidenceKind(from: item) else {
                throw GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .contractUnmet,
                    detail: "Structural interpretation could not recover a structural evidence kind from evidence descriptor."
                )
            }

            let findingKind = Self.findingKind(for: evidenceKind)
            guard enabledKinds.contains(findingKind) else { continue }

            let category = GenerationEngine3StructuralFinding.artisticFindingCategory(for: findingKind)
            let proposal = GenerationEngine3StructuralFindingProposal(
                kind: findingKind,
                identifier: GenerationEngine3ArtisticFindingIdentifier(
                    "structuralFinding.\(findingKind.rawValue).\(item.ordinal).\(item.descriptor)"
                ),
                category: category,
                confidence: Self.artisticFindingConfidence(from: item.confidence),
                descriptor: "structuralFinding.\(findingKind.rawValue):\(item.descriptor)",
                sourceEvidenceIdentifier: item.identifier
            )
            proposals.append(proposal)
        }

        // Evidence-order proposals (collection order). Mapping is deterministic
        // for the same inputs.
        return proposals
    }

    // MARK: - Mapping

    /// Maps a structural evidence kind onto a structural finding kind.
    static func findingKind(
        for evidenceKind: GenerationEngine3StructuralEvidenceKind
    ) -> GenerationEngine3StructuralFindingKind {
        switch evidenceKind {
        case .continuity:
            return .structuralImportance
        case .boundary:
            return .preservationPriority
        case .organisation:
            return .dominantStructuralForm
        case .connectedRelationship:
            return .supportingStructuralForm
        case .consistency:
            return .structuralCoherence
        case .hierarchy:
            return .structuralHierarchy
        }
    }

    /// Recovers structural evidence kind from Visual Evidence Framework material.
    ///
    /// Uses the Structural Evidence descriptor convention
    /// `structuralEvidence.<kind>:<token>`.
    static func structuralEvidenceKind(
        from evidence: GenerationEngine3VisualEvidence
    ) -> GenerationEngine3StructuralEvidenceKind? {
        guard evidence.category == .structural else { return nil }

        let prefix = "structuralEvidence."
        guard evidence.descriptor.hasPrefix(prefix) else { return nil }
        let remainder = evidence.descriptor.dropFirst(prefix.count)
        guard let separator = remainder.firstIndex(of: ":") else { return nil }
        let kindRaw = String(remainder[..<separator])
        return GenerationEngine3StructuralEvidenceKind(rawValue: kindRaw)
    }

    /// Maps Visual Evidence confidence onto Artistic Finding confidence without upgrade.
    static func artisticFindingConfidence(
        from evidenceConfidence: GenerationEngine3VisualEvidenceConfidence
    ) -> GenerationEngine3ArtisticFindingConfidence {
        switch evidenceConfidence {
        case .strong: return .strong
        case .moderate: return .moderate
        case .weak: return .weak
        case .ambiguous: return .ambiguous
        case .conflicting: return .conflicting
        }
    }
}
