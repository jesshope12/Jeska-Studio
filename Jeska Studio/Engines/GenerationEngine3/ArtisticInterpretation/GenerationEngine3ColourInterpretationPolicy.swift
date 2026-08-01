//
//  GenerationEngine3ColourInterpretationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Colour Interpretation policy.
//
//  Declares how Colour Visual Evidence becomes Colour Artistic Findings.
//  Does not create Artistic Intent, generate palettes, merge or reduce
//  colours, assign paint numbers, interpret spatial domains, or produce
//  Artwork Plans.
//

import Foundation

/// Deterministic proposal for one colour Artistic Finding before recording.
///
/// Proposal material only — not Artistic Intent, palette commitment, or an
/// Artwork Plan.
nonisolated struct GenerationEngine3ColourFindingProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3ColourFindingKind
    let identifier: GenerationEngine3ArtisticFindingIdentifier
    let category: GenerationEngine3ArtisticFindingCategory
    let confidence: GenerationEngine3ArtisticFindingConfidence
    let descriptor: String
    let sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier

    init(
        kind: GenerationEngine3ColourFindingKind,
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

/// Deterministic Colour Interpretation posture for Artistic Interpretation.
///
/// Same Visual Evidence Collection, run binding, configuration, and policy
/// produce the same colour finding proposals. Reads colour Visual Evidence
/// Framework records only.
nonisolated struct GenerationEngine3ColourInterpretationPolicy: Sendable, Hashable, Codable {
    /// Colour finding kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3ColourFindingKind]

    /// When true, at least one colour Visual Evidence item must be present.
    let requiresNonEmptyColourEvidence: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full colour finding kind catalogue.
    static let `default` = GenerationEngine3ColourInterpretationPolicy(
        kinds: GenerationEngine3ColourFindingKind.allCases,
        requiresNonEmptyColourEvidence: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3ColourFindingKind],
        requiresNonEmptyColourEvidence: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyColourEvidence = requiresNonEmptyColourEvidence
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether colour interpretation may proceed.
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
                detail: "Colour interpretation policy declares no colour finding kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Colour interpretation policy declares duplicate colour finding kinds."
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
                    detail: "Colour interpretation requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let evidenceContext = evidence.context

        guard evidenceContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Colour interpretation evidence context run identity does not match Generation Run identity."
            )
        }

        guard evidenceContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Colour interpretation evidence context configuration identity does not match Generation Run configuration."
            )
        }

        guard evidenceContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Colour interpretation evidence context artwork identity does not match Generation Run provenance."
            )
        }

        guard findingContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Colour interpretation finding context run identity does not match Generation Run identity."
            )
        }

        guard findingContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Colour interpretation finding context configuration identity does not match Generation Run configuration."
            )
        }

        guard findingContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Colour interpretation finding context artwork identity does not match Generation Run provenance."
            )
        }

        guard findingContext.preservesEvidenceLineage(
            of: evidenceContext.evidencePassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Colour interpretation finding context does not preserve Visual Evidence pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .missingRequiredFacet,
                    detail: "Colour interpretation requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard evidenceContext.sourceIdentity == runSource,
                  evidenceContext.sourceIdentity == modelSource,
                  findingContext.sourceIdentity == evidenceContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .ownershipViolation,
                    detail: "Colour interpretation Source Identity does not match run, Canonical Artwork Model, or finding context."
                )
            }
        }

        let colourEvidence = evidence.evidence(in: .colour)
        if requiresNonEmptyColourEvidence, colourEvidence.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Colour interpretation requires colour Visual Evidence in the Visual Evidence Collection."
            )
        }

        return nil
    }

    /// Produces deterministic colour finding proposals from `evidence`.
    ///
    /// Uses colour Visual Evidence Framework records only. Does not invent
    /// Artistic Intent, palettes, merges, or interpret non-colour domains.
    func proposals(
        from evidence: GenerationEngine3VisualEvidenceCollection
    ) throws -> [GenerationEngine3ColourFindingProposal] {
        let colourEvidence = evidence.evidence(in: .colour)
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3ColourFindingProposal] = []

        for item in colourEvidence {
            guard let evidenceKind = Self.colourEvidenceKind(from: item) else {
                throw GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .contractUnmet,
                    detail: "Colour interpretation could not recover a colour evidence kind from evidence descriptor."
                )
            }

            for findingKind in Self.findingKinds(for: evidenceKind) {
                guard enabledKinds.contains(findingKind) else { continue }

                let category = GenerationEngine3ColourFinding.artisticFindingCategory(for: findingKind)
                let proposal = GenerationEngine3ColourFindingProposal(
                    kind: findingKind,
                    identifier: GenerationEngine3ArtisticFindingIdentifier(
                        "colourFinding.\(findingKind.rawValue).\(item.ordinal).\(item.descriptor)"
                    ),
                    category: category,
                    confidence: Self.artisticFindingConfidence(from: item.confidence),
                    descriptor: "colourFinding.\(findingKind.rawValue):\(item.descriptor)",
                    sourceEvidenceIdentifier: item.identifier
                )
                proposals.append(proposal)
            }
        }

        // Evidence-order proposals (collection order), with deterministic
        // multi-finding expansion per evidence kind. Mapping is deterministic
        // for the same inputs.
        return proposals
    }

    // MARK: - Mapping

    /// Maps a colour evidence kind onto colour finding kinds in deterministic order.
    ///
    /// Distribution evidence supports both colour importance and colour hierarchy.
    /// Other evidence kinds map one-to-one.
    static func findingKinds(
        for evidenceKind: GenerationEngine3ColourEvidenceKind
    ) -> [GenerationEngine3ColourFindingKind] {
        switch evidenceKind {
        case .distribution:
            return [.colourImportance, .colourHierarchy]
        case .continuity:
            return [.colourContinuitySignificance]
        case .transition:
            return [.colourContrastSignificance]
        case .neighbourhood:
            return [.colourHarmony]
        case .relationship:
            return [.colourRelationships]
        case .consistency:
            return [.colourCoherence]
        }
    }

    /// Primary colour finding kind for a colour evidence kind.
    static func findingKind(
        for evidenceKind: GenerationEngine3ColourEvidenceKind
    ) -> GenerationEngine3ColourFindingKind {
        findingKinds(for: evidenceKind)[0]
    }

    /// Recovers colour evidence kind from Visual Evidence Framework material.
    ///
    /// Uses the Colour Evidence descriptor convention
    /// `colourEvidence.<kind>:<token>`.
    static func colourEvidenceKind(
        from evidence: GenerationEngine3VisualEvidence
    ) -> GenerationEngine3ColourEvidenceKind? {
        guard evidence.category == .colour else { return nil }

        let prefix = "colourEvidence."
        guard evidence.descriptor.hasPrefix(prefix) else { return nil }
        let remainder = evidence.descriptor.dropFirst(prefix.count)
        guard let separator = remainder.firstIndex(of: ":") else { return nil }
        let kindRaw = String(remainder[..<separator])
        return GenerationEngine3ColourEvidenceKind(rawValue: kindRaw)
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
