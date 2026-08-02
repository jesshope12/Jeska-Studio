//
//  GenerationEngine3PreservationPlanningPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Preservation Planning policy.
//
//  Declares how Artistic Intent becomes Preservation Planning Decisions.
//  Does not simplify artwork, determine detail density, build regions,
//  assemble a full Artwork Plan, or perform Artwork Authoring.
//

import Foundation

/// Deterministic proposal for one Preservation Planning Decision before recording.
///
/// Proposal material only — not simplification planning and not region authorship.
nonisolated struct GenerationEngine3PreservationPlanningDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3PreservationPlanningKind
    let identifier: GenerationEngine3PlanningDecisionIdentifier
    let category: GenerationEngine3PlanningDecisionCategory
    let confidence: GenerationEngine3PlanningConfidence
    let descriptor: String
    let sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier

    init(
        kind: GenerationEngine3PreservationPlanningKind,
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

/// Deterministic Preservation Planning posture for Artwork Planning.
///
/// Same Artistic Intent, run binding, configuration, and policy produce the
/// same preservation planning decision proposals. Reads Artistic Intent
/// findings only — not Visual Evidence, Observations, or Geometry.
nonisolated struct GenerationEngine3PreservationPlanningPolicy: Sendable, Hashable, Codable {
    /// Preservation Planning kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3PreservationPlanningKind]

    /// When true, at least one preservation-supporting Intent finding must map.
    let requiresNonEmptyPreservationDecisions: Bool

    /// When true, Artistic Intent must contain at least one finding.
    let requiresNonEmptyIntent: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Intent Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full Preservation Planning kind catalogue.
    static let `default` = GenerationEngine3PreservationPlanningPolicy(
        kinds: GenerationEngine3PreservationPlanningKind.allCases,
        requiresNonEmptyPreservationDecisions: true,
        requiresNonEmptyIntent: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3PreservationPlanningKind],
        requiresNonEmptyPreservationDecisions: Bool = true,
        requiresNonEmptyIntent: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyPreservationDecisions = requiresNonEmptyPreservationDecisions
        self.requiresNonEmptyIntent = requiresNonEmptyIntent
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether Preservation Planning may proceed.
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
                detail: "Preservation Planning policy declares no preservation planning kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Preservation Planning policy declares duplicate preservation planning kinds."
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
                    detail: "Preservation Planning requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let intentContext = intent.context

        guard intentContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Preservation Planning Intent context run identity does not match Generation Run identity."
            )
        }

        guard intentContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Preservation Planning Intent context configuration identity does not match Generation Run configuration."
            )
        }

        guard intentContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Preservation Planning Intent context artwork identity does not match Generation Run provenance."
            )
        }

        guard planningContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Preservation Planning decision context run identity does not match Generation Run identity."
            )
        }

        guard planningContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Preservation Planning decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard planningContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Preservation Planning decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard planningContext.preservesArtisticIntentLineage(
            of: intentContext.interpretationPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Preservation Planning decision context does not preserve Artistic Intent pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Preservation Planning requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard intentContext.sourceIdentity == runSource,
                  intentContext.sourceIdentity == modelSource,
                  planningContext.sourceIdentity == intentContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .ownershipViolation,
                    detail: "Preservation Planning Source Identity does not match run, Canonical Artwork Model, or decision context."
                )
            }
        }

        if requiresNonEmptyIntent, intent.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Preservation Planning requires non-empty Artistic Intent."
            )
        }

        return nil
    }

    /// Produces deterministic Preservation Planning Decision proposals from `intent`.
    ///
    /// Uses Artistic Intent findings only. Does not invent Intent, simplify
    /// artwork, or determine detail / region-density posture.
    func proposals(
        from intent: GenerationEngine3ArtisticIntent
    ) throws -> [GenerationEngine3PreservationPlanningDecisionProposal] {
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3PreservationPlanningDecisionProposal] = []

        for finding in intent.orderedFindings {
            guard let planningKind = Self.planningKind(for: finding) else {
                continue
            }
            guard enabledKinds.contains(planningKind) else { continue }

            let proposal = GenerationEngine3PreservationPlanningDecisionProposal(
                kind: planningKind,
                identifier: GenerationEngine3PlanningDecisionIdentifier(
                    "preservationPlanning.\(planningKind.rawValue).\(finding.ordinal).\(finding.descriptor)"
                ),
                category: .preservation,
                confidence: Self.planningConfidence(from: finding.confidence),
                descriptor: "preservationPlanning.\(planningKind.rawValue):\(finding.descriptor)",
                sourceFindingIdentifier: finding.identifier
            )
            proposals.append(proposal)
        }

        if requiresNonEmptyPreservationDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Preservation Planning requires at least one preservation-supporting Artistic Intent finding."
            )
        }

        // Intent-order proposals (orderedFindings order). Mapping is deterministic
        // for the same inputs.
        return proposals
    }

    // MARK: - Mapping

    /// Maps an Artistic Finding onto a Preservation Planning kind when supported.
    static func planningKind(
        for finding: GenerationEngine3ArtisticFinding
    ) -> GenerationEngine3PreservationPlanningKind? {
        if let structuralKind = structuralFindingKind(from: finding) {
            return planningKind(forStructuralFinding: structuralKind)
        }
        if let colourKind = colourFindingKind(from: finding) {
            return planningKind(forColourFinding: colourKind)
        }
        if let spatialKind = spatialFindingKind(from: finding) {
            return planningKind(forSpatialFinding: spatialKind)
        }
        return planningKind(forCategory: finding.category)
    }

    /// Maps a structural Artistic Finding kind onto Preservation Planning.
    static func planningKind(
        forStructuralFinding kind: GenerationEngine3StructuralFindingKind
    ) -> GenerationEngine3PreservationPlanningKind {
        switch kind {
        case .structuralImportance:
            return .criticalStructure
        case .dominantStructuralForm, .supportingStructuralForm:
            return .essentialForm
        case .preservationPriority:
            return .mandatoryPreservation
        case .structuralHierarchy:
            return .preservationHierarchy
        case .structuralCoherence:
            return .preservationConfidence
        }
    }

    /// Maps a colour Artistic Finding kind onto Preservation Planning.
    static func planningKind(
        forColourFinding kind: GenerationEngine3ColourFindingKind
    ) -> GenerationEngine3PreservationPlanningKind {
        switch kind {
        case .colourContinuitySignificance:
            return .mandatoryPreservation
        case .colourImportance, .colourHarmony, .colourRelationships, .colourContrastSignificance:
            return .highPriorityFeature
        case .colourHierarchy:
            return .preservationHierarchy
        case .colourCoherence:
            return .preservationConfidence
        }
    }

    /// Maps a spatial Artistic Finding kind onto Preservation Planning.
    static func planningKind(
        forSpatialFinding kind: GenerationEngine3SpatialFindingKind
    ) -> GenerationEngine3PreservationPlanningKind {
        switch kind {
        case .spatialImportance:
            return .criticalStructure
        case .spatialOrganisation:
            return .essentialForm
        case .spatialEmphasis, .spatialBalance, .spatialRelationships:
            return .highPriorityFeature
        case .spatialContinuity:
            return .mandatoryPreservation
        case .spatialHierarchy:
            return .preservationHierarchy
        case .compositionalCoherence:
            return .preservationConfidence
        }
    }

    /// Category fallback when descriptor kind lineage cannot be recovered.
    ///
    /// Detail and simplification categories are intentionally excluded — they
    /// belong to other planning subsystems.
    static func planningKind(
        forCategory category: GenerationEngine3ArtisticFindingCategory
    ) -> GenerationEngine3PreservationPlanningKind? {
        switch category {
        case .preservation, .fidelity:
            return .mandatoryPreservation
        case .structuralImportance:
            return .criticalStructure
        case .significance, .emphasis:
            return .highPriorityFeature
        case .confidence:
            return .preservationConfidence
        case .detail, .simplification:
            return nil
        }
    }

    /// Recovers structural finding kind from Artistic Finding descriptor lineage.
    static func structuralFindingKind(
        from finding: GenerationEngine3ArtisticFinding
    ) -> GenerationEngine3StructuralFindingKind? {
        kindRawValue(
            from: finding.descriptor,
            prefix: "structuralFinding."
        ).flatMap(GenerationEngine3StructuralFindingKind.init(rawValue:))
    }

    /// Recovers colour finding kind from Artistic Finding descriptor lineage.
    static func colourFindingKind(
        from finding: GenerationEngine3ArtisticFinding
    ) -> GenerationEngine3ColourFindingKind? {
        kindRawValue(
            from: finding.descriptor,
            prefix: "colourFinding."
        ).flatMap(GenerationEngine3ColourFindingKind.init(rawValue:))
    }

    /// Recovers spatial finding kind from Artistic Finding descriptor lineage.
    static func spatialFindingKind(
        from finding: GenerationEngine3ArtisticFinding
    ) -> GenerationEngine3SpatialFindingKind? {
        kindRawValue(
            from: finding.descriptor,
            prefix: "spatialFinding."
        ).flatMap(GenerationEngine3SpatialFindingKind.init(rawValue:))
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

    // MARK: - Private

    private static func kindRawValue(
        from descriptor: String,
        prefix: String
    ) -> String? {
        guard descriptor.hasPrefix(prefix) else { return nil }
        let remainder = descriptor.dropFirst(prefix.count)
        guard let separator = remainder.firstIndex(of: ":") else { return nil }
        return String(remainder[..<separator])
    }
}
