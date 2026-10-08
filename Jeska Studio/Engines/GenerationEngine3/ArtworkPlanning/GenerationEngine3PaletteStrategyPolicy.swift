//
//  GenerationEngine3PaletteStrategyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Palette Strategy policy.
//
//  Declares how colour Artistic Intent becomes Palette Strategy decisions.
//  Does not enumerate physical colours, assign paint numbers, build regions,
//  or rewrite a raster.
//

import Foundation

/// Deterministic proposal for one Palette Strategy decision before recording.
nonisolated struct GenerationEngine3PaletteStrategyDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3PaletteStrategyKind
    let identifier: GenerationEngine3PlanningDecisionIdentifier
    let category: GenerationEngine3PlanningDecisionCategory
    let confidence: GenerationEngine3PlanningConfidence
    let descriptor: String
    let sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier

    init(
        kind: GenerationEngine3PaletteStrategyKind,
        identifier: GenerationEngine3PlanningDecisionIdentifier,
        category: GenerationEngine3PlanningDecisionCategory,
        confidence: GenerationEngine3PlanningConfidence,
        descriptor: String,
        sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceFindingIdentifier = sourceFindingIdentifier
    }
}

/// Deterministic Palette Strategy posture for Artwork Planning.
///
/// Same colour Artistic Intent, run binding, configuration, and policy produce
/// the same palette strategy proposals. Reads colour Artistic Intent findings
/// only — not pixels, physical palettes, or Visual Evidence.
nonisolated struct GenerationEngine3PaletteStrategyPolicy: Sendable, Hashable, Codable {
    /// Palette Strategy kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3PaletteStrategyKind]

    /// When true, at least one colour Intent finding must map.
    let requiresNonEmptyPaletteStrategy: Bool

    /// When true, Artistic Intent must contain at least one finding.
    let requiresNonEmptyIntent: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Intent Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full Palette Strategy kind catalogue.
    static let `default` = GenerationEngine3PaletteStrategyPolicy(
        kinds: GenerationEngine3PaletteStrategyKind.allCases,
        requiresNonEmptyPaletteStrategy: true,
        requiresNonEmptyIntent: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3PaletteStrategyKind],
        requiresNonEmptyPaletteStrategy: Bool = true,
        requiresNonEmptyIntent: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyPaletteStrategy = requiresNonEmptyPaletteStrategy
        self.requiresNonEmptyIntent = requiresNonEmptyIntent
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether Palette Strategy may be recorded.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        intent: GenerationEngine3ArtisticIntent,
        planningContext: GenerationEngine3PlanningDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Palette Strategy policy declares no palette strategy kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Palette Strategy policy declares duplicate palette strategy kinds."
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
                    domain: .artworkPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Palette Strategy requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let intentContext = intent.context

        guard intentContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Palette Strategy Intent context run identity does not match Generation Run identity."
            )
        }

        guard intentContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Palette Strategy Intent context configuration identity does not match Generation Run configuration."
            )
        }

        guard intentContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Palette Strategy Intent context artwork identity does not match Generation Run provenance."
            )
        }

        guard planningContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Palette Strategy decision context run identity does not match Generation Run identity."
            )
        }

        guard planningContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Palette Strategy decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard planningContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Palette Strategy decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard planningContext.preservesArtisticIntentLineage(
            of: intentContext.interpretationPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Palette Strategy decision context does not preserve Artistic Intent pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Palette Strategy requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard intentContext.sourceIdentity == runSource,
                  intentContext.sourceIdentity == modelSource,
                  planningContext.sourceIdentity == intentContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .ownershipViolation,
                    detail: "Palette Strategy Source Identity does not match run, Canonical Artwork Model, or decision context."
                )
            }
        }

        if requiresNonEmptyIntent, intent.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Palette Strategy requires non-empty Artistic Intent."
            )
        }

        return nil
    }

    /// Produces deterministic Palette Strategy proposals from colour Intent.
    ///
    /// Uses colour Artistic Intent findings only. Does not invent a colour
    /// count, a physical palette, or region–colour assignments.
    func proposals(
        from intent: GenerationEngine3ArtisticIntent
    ) throws -> [GenerationEngine3PaletteStrategyDecisionProposal] {
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3PaletteStrategyDecisionProposal] = []

        for finding in intent.orderedFindings {
            guard let strategyKind = Self.strategyKind(for: finding) else {
                continue
            }
            guard enabledKinds.contains(strategyKind) else { continue }

            let proposal = GenerationEngine3PaletteStrategyDecisionProposal(
                kind: strategyKind,
                identifier: GenerationEngine3PlanningDecisionIdentifier(
                    "paletteStrategy.\(strategyKind.rawValue).\(finding.ordinal).\(finding.descriptor)"
                ),
                category: .palette,
                confidence: Self.planningConfidence(from: finding.confidence),
                descriptor: "paletteStrategy.\(strategyKind.rawValue):\(finding.descriptor)",
                sourceFindingIdentifier: finding.identifier
            )
            proposals.append(proposal)
        }

        if requiresNonEmptyPaletteStrategy, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Palette Strategy requires at least one colour Artistic Intent finding."
            )
        }

        return proposals
    }

    // MARK: - Mapping

    /// Maps a colour Artistic Finding onto Palette Strategy. Non-colour
    /// findings are not palette authority and return nil.
    static func strategyKind(
        for finding: GenerationEngine3ArtisticFinding
    ) -> GenerationEngine3PaletteStrategyKind? {
        guard let colourKind = colourFindingKind(from: finding) else {
            return nil
        }
        return strategyKind(forColourFinding: colourKind)
    }

    /// Maps a colour Artistic Finding kind onto colour-economy posture.
    ///
    /// Harmony, economy, and numbering are posture only. No finding selects
    /// a paint colour or a paint number.
    static func strategyKind(
        forColourFinding kind: GenerationEngine3ColourFindingKind
    ) -> GenerationEngine3PaletteStrategyKind {
        switch kind {
        case .colourHarmony, .colourRelationships, .colourContinuitySignificance:
            return .harmony
        case .colourHierarchy:
            return .numbering
        case .colourImportance, .colourContrastSignificance, .colourCoherence:
            return .colourEconomy
        }
    }

    /// Recovers colour finding kind from Artistic Finding descriptor lineage.
    static func colourFindingKind(
        from finding: GenerationEngine3ArtisticFinding
    ) -> GenerationEngine3ColourFindingKind? {
        guard finding.descriptor.hasPrefix("colourFinding.") else { return nil }
        let remainder = finding.descriptor.dropFirst("colourFinding.".count)
        guard let separator = remainder.firstIndex(of: ":") else { return nil }
        return GenerationEngine3ColourFindingKind(rawValue: String(remainder[..<separator]))
    }

    /// Maps Artistic Finding confidence onto Planning Confidence without upgrade.
    static func planningConfidence(
        from findingConfidence: GenerationEngine3ArtisticFindingConfidence
    ) -> GenerationEngine3PlanningConfidence {
        switch findingConfidence {
        case .strong: return .strong
        case .moderate: return .moderate
        case .weak: return .weak
        case .ambiguous: return .ambiguous
        case .conflicting: return .conflicting
        }
    }
}
