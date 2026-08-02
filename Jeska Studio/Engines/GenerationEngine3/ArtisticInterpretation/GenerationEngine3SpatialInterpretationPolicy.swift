//
//  GenerationEngine3SpatialInterpretationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Spatial Interpretation policy.
//
//  Declares how Spatial Visual Evidence becomes Spatial Artistic Findings.
//  Does not create Artistic Intent, regions, geometry changes, simplification
//  algorithms, assign paint numbers, or produce Artwork Plans.
//

import Foundation

/// Deterministic proposal for one spatial Artistic Finding before recording.
///
/// Proposal material only — not Artistic Intent, region geometry, or an
/// Artwork Plan.
nonisolated struct GenerationEngine3SpatialFindingProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3SpatialFindingKind
    let identifier: GenerationEngine3ArtisticFindingIdentifier
    let category: GenerationEngine3ArtisticFindingCategory
    let confidence: GenerationEngine3ArtisticFindingConfidence
    let descriptor: String
    let sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier

    init(
        kind: GenerationEngine3SpatialFindingKind,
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

/// Deterministic Spatial Interpretation posture for Artistic Interpretation.
///
/// Same Visual Evidence Collection, run binding, configuration, and policy
/// produce the same spatial finding proposals. Reads spatial Visual Evidence
/// Framework records only.
nonisolated struct GenerationEngine3SpatialInterpretationPolicy: Sendable, Hashable, Codable {
    /// Spatial finding kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3SpatialFindingKind]

    /// When true, at least one spatial Visual Evidence item must be present.
    let requiresNonEmptySpatialEvidence: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full spatial finding kind catalogue.
    static let `default` = GenerationEngine3SpatialInterpretationPolicy(
        kinds: GenerationEngine3SpatialFindingKind.allCases,
        requiresNonEmptySpatialEvidence: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3SpatialFindingKind],
        requiresNonEmptySpatialEvidence: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptySpatialEvidence = requiresNonEmptySpatialEvidence
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether spatial interpretation may proceed.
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
                detail: "Spatial interpretation policy declares no spatial finding kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Spatial interpretation policy declares duplicate spatial finding kinds."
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
                    detail: "Spatial interpretation requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let evidenceContext = evidence.context

        guard evidenceContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Spatial interpretation evidence context run identity does not match Generation Run identity."
            )
        }

        guard evidenceContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Spatial interpretation evidence context configuration identity does not match Generation Run configuration."
            )
        }

        guard evidenceContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Spatial interpretation evidence context artwork identity does not match Generation Run provenance."
            )
        }

        guard findingContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Spatial interpretation finding context run identity does not match Generation Run identity."
            )
        }

        guard findingContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Spatial interpretation finding context configuration identity does not match Generation Run configuration."
            )
        }

        guard findingContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Spatial interpretation finding context artwork identity does not match Generation Run provenance."
            )
        }

        guard findingContext.preservesEvidenceLineage(
            of: evidenceContext.evidencePassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Spatial interpretation finding context does not preserve Visual Evidence pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .missingRequiredFacet,
                    detail: "Spatial interpretation requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard evidenceContext.sourceIdentity == runSource,
                  evidenceContext.sourceIdentity == modelSource,
                  findingContext.sourceIdentity == evidenceContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .ownershipViolation,
                    detail: "Spatial interpretation Source Identity does not match run, Canonical Artwork Model, or finding context."
                )
            }
        }

        let spatialEvidence = evidence.evidence(in: .spatial)
        if requiresNonEmptySpatialEvidence, spatialEvidence.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Spatial interpretation requires spatial Visual Evidence in the Visual Evidence Collection."
            )
        }

        return nil
    }

    /// Produces deterministic spatial finding proposals from `evidence`.
    ///
    /// Uses spatial Visual Evidence Framework records only. Does not invent
    /// Artistic Intent, regions, geometry, or interpret non-spatial domains.
    func proposals(
        from evidence: GenerationEngine3VisualEvidenceCollection
    ) throws -> [GenerationEngine3SpatialFindingProposal] {
        let spatialEvidence = evidence.evidence(in: .spatial)
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3SpatialFindingProposal] = []

        for item in spatialEvidence {
            guard let evidenceKind = Self.spatialEvidenceKind(from: item) else {
                throw GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .contractUnmet,
                    detail: "Spatial interpretation could not recover a spatial evidence kind from evidence descriptor."
                )
            }

            for findingKind in Self.findingKinds(for: evidenceKind) {
                guard enabledKinds.contains(findingKind) else { continue }

                let category = GenerationEngine3SpatialFinding.artisticFindingCategory(for: findingKind)
                let proposal = GenerationEngine3SpatialFindingProposal(
                    kind: findingKind,
                    identifier: GenerationEngine3ArtisticFindingIdentifier(
                        "spatialFinding.\(findingKind.rawValue).\(item.ordinal).\(item.descriptor)"
                    ),
                    category: category,
                    confidence: Self.artisticFindingConfidence(from: item.confidence),
                    descriptor: "spatialFinding.\(findingKind.rawValue):\(item.descriptor)",
                    sourceEvidenceIdentifier: item.identifier
                )
                proposals.append(proposal)
            }
        }

        // Evidence-order proposals (collection order). Mapping is deterministic
        // for the same inputs.
        return proposals
    }

    // MARK: - Mapping

    /// Maps a spatial evidence kind onto spatial finding kinds in deterministic order.
    static func findingKinds(
        for evidenceKind: GenerationEngine3SpatialEvidenceKind
    ) -> [GenerationEngine3SpatialFindingKind] {
        switch evidenceKind {
        case .relativePositioning:
            return [.spatialImportance]
        case .spatialRelationship:
            return [.spatialRelationships]
        case .orientation:
            return [.spatialEmphasis]
        case .alignment:
            return [.spatialBalance]
        case .distribution:
            return [.spatialHierarchy]
        case .density:
            return [.compositionalCoherence]
        case .neighbourhood:
            return [.spatialRelationships]
        case .continuity:
            return [.spatialContinuity]
        case .spatialOrganisation:
            return [.spatialOrganisation]
        }
    }

    /// Primary spatial finding kind for a spatial evidence kind.
    static func findingKind(
        for evidenceKind: GenerationEngine3SpatialEvidenceKind
    ) -> GenerationEngine3SpatialFindingKind {
        findingKinds(for: evidenceKind)[0]
    }

    /// Recovers spatial evidence kind from Visual Evidence Framework material.
    ///
    /// Uses the Spatial Evidence descriptor convention
    /// `spatialEvidence.<kind>:<token>`.
    static func spatialEvidenceKind(
        from evidence: GenerationEngine3VisualEvidence
    ) -> GenerationEngine3SpatialEvidenceKind? {
        guard evidence.category == .spatial else { return nil }

        let prefix = "spatialEvidence."
        guard evidence.descriptor.hasPrefix(prefix) else { return nil }
        let remainder = evidence.descriptor.dropFirst(prefix.count)
        guard let separator = remainder.firstIndex(of: ":") else { return nil }
        let kindRaw = String(remainder[..<separator])
        return GenerationEngine3SpatialEvidenceKind(rawValue: kindRaw)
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
