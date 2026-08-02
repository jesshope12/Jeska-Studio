//
//  GenerationEngine3DetailPlanningPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Detail Planning policy.
//
//  Declares how Artistic Intent becomes Detail Planning Decisions while
//  respecting Preservation and Simplification Planning. Does not determine
//  region density, build regions, assemble a full Artwork Plan, or perform
//  Artwork Authoring.
//

import Foundation

/// Deterministic proposal for one Detail Planning Decision before recording.
///
/// Proposal material only — not region-density planning and not region authorship.
nonisolated struct GenerationEngine3DetailPlanningDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3DetailPlanningKind
    let identifier: GenerationEngine3PlanningDecisionIdentifier
    let category: GenerationEngine3PlanningDecisionCategory
    let confidence: GenerationEngine3PlanningConfidence
    let descriptor: String
    let sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier

    init(
        kind: GenerationEngine3DetailPlanningKind,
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

/// Deterministic Detail Planning posture for Artwork Planning.
///
/// Same Artistic Intent, Preservation Planning, Simplification Planning,
/// run binding, configuration, and policy produce the same detail planning
/// decision proposals. Reads Artistic Intent and upstream Planning Decisions
/// only — not Visual Evidence, Observations, Geometry, or Region Density.
nonisolated struct GenerationEngine3DetailPlanningPolicy: Sendable, Hashable, Codable {
    /// Detail Planning kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3DetailPlanningKind]

    /// When true, at least one lawful detail decision must be produced.
    let requiresNonEmptyDetailDecisions: Bool

    /// When true, Artistic Intent must contain at least one finding.
    let requiresNonEmptyIntent: Bool

    /// When true, Preservation Planning must supply at least one decision.
    let requiresPreservationDecisions: Bool

    /// When true, Simplification Planning must supply at least one decision.
    let requiresSimplificationDecisions: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Intent Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full Detail Planning kind catalogue.
    static let `default` = GenerationEngine3DetailPlanningPolicy(
        kinds: GenerationEngine3DetailPlanningKind.allCases,
        requiresNonEmptyDetailDecisions: true,
        requiresNonEmptyIntent: true,
        requiresPreservationDecisions: true,
        requiresSimplificationDecisions: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3DetailPlanningKind],
        requiresNonEmptyDetailDecisions: Bool = true,
        requiresNonEmptyIntent: Bool = true,
        requiresPreservationDecisions: Bool = true,
        requiresSimplificationDecisions: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyDetailDecisions = requiresNonEmptyDetailDecisions
        self.requiresNonEmptyIntent = requiresNonEmptyIntent
        self.requiresPreservationDecisions = requiresPreservationDecisions
        self.requiresSimplificationDecisions = requiresSimplificationDecisions
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether Detail Planning may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        intent: GenerationEngine3ArtisticIntent,
        preservationPlanning: GenerationEngine3PreservationPlanning,
        simplificationPlanning: GenerationEngine3SimplificationPlanning,
        planningContext: GenerationEngine3PlanningDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Detail Planning policy declares no detail planning kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Detail Planning policy declares duplicate detail planning kinds."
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
                    detail: "Detail Planning requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let intentContext = intent.context

        guard intentContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Detail Planning Intent context run identity does not match Generation Run identity."
            )
        }

        guard intentContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Detail Planning Intent context configuration identity does not match Generation Run configuration."
            )
        }

        guard intentContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Detail Planning Intent context artwork identity does not match Generation Run provenance."
            )
        }

        guard planningContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Detail Planning decision context run identity does not match Generation Run identity."
            )
        }

        guard planningContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Detail Planning decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard planningContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Detail Planning decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard planningContext.preservesArtisticIntentLineage(
            of: intentContext.interpretationPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Detail Planning decision context does not preserve Artistic Intent pass lineage."
            )
        }

        if let preservationError = validateUpstreamPlanning(
            label: "Preservation Planning",
            runIdentity: preservationPlanning.runIdentity,
            interpretationPassIdentity: preservationPlanning.interpretationPassIdentity,
            planningPassIdentity: preservationPlanning.planningPassIdentity,
            sourceIdentity: preservationPlanning.sourceIdentity,
            intentContext: intentContext,
            planningContext: planningContext,
            against: run
        ) {
            return preservationError
        }

        if let simplificationError = validateUpstreamPlanning(
            label: "Simplification Planning",
            runIdentity: simplificationPlanning.runIdentity,
            interpretationPassIdentity: simplificationPlanning.interpretationPassIdentity,
            planningPassIdentity: simplificationPlanning.planningPassIdentity,
            sourceIdentity: simplificationPlanning.sourceIdentity,
            intentContext: intentContext,
            planningContext: planningContext,
            against: run
        ) {
            return simplificationError
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Detail Planning requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard intentContext.sourceIdentity == runSource,
                  intentContext.sourceIdentity == modelSource,
                  planningContext.sourceIdentity == intentContext.sourceIdentity,
                  preservationPlanning.sourceIdentity == intentContext.sourceIdentity,
                  simplificationPlanning.sourceIdentity == intentContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .ownershipViolation,
                    detail: "Detail Planning Source Identity does not match run, Canonical Artwork Model, decision context, or upstream planning."
                )
            }
        }

        if requiresNonEmptyIntent, intent.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Detail Planning requires non-empty Artistic Intent."
            )
        }

        if requiresPreservationDecisions, preservationPlanning.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Detail Planning requires non-empty Preservation Planning Decisions."
            )
        }

        if requiresSimplificationDecisions, simplificationPlanning.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Detail Planning requires non-empty Simplification Planning Decisions."
            )
        }

        return nil
    }

    /// Produces deterministic Detail Planning Decision proposals from `intent`
    /// while respecting Preservation and Simplification Planning.
    ///
    /// Never concentrates detail-action kinds on findings under simplification
    /// action. Never violates hard Preservation Planning. Does not invent
    /// Intent or determine region-density posture.
    func proposals(
        from intent: GenerationEngine3ArtisticIntent,
        respectingPreservation preservationPlanning: GenerationEngine3PreservationPlanning,
        respectingSimplification simplificationPlanning: GenerationEngine3SimplificationPlanning
    ) throws -> [GenerationEngine3DetailPlanningDecisionProposal] {
        let enabledKinds = Set(kinds)
        let hardProtectedFindingIDs = GenerationEngine3SimplificationPlanningPolicy
            .hardProtectedFindingIdentifiers(from: preservationPlanning)
        let simplificationActionFindingIDs = Self.simplificationActionFindingIdentifiers(
            from: simplificationPlanning
        )

        // Preservation / Simplification consistency: hard protection and
        // simplification action must not target the same finding.
        let contradictory = hardProtectedFindingIDs.intersection(simplificationActionFindingIDs)
        if !contradictory.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Detail Planning cannot proceed: Preservation hard-protection and Simplification action contradict for \(contradictory.count) finding(s)."
            )
        }

        var proposals: [GenerationEngine3DetailPlanningDecisionProposal] = []

        for finding in intent.orderedFindings {
            guard let planningKind = Self.planningKind(for: finding) else {
                continue
            }
            guard enabledKinds.contains(planningKind) else { continue }

            // Simplification constraint: do not concentrate detail-action kinds
            // on findings Simplification Planning has authorised for simplification.
            // Hard-protected findings remain eligible for detail concentration.
            if Self.isDetailConcentrationKind(planningKind),
               simplificationActionFindingIDs.contains(finding.identifier) {
                continue
            }

            let proposal = GenerationEngine3DetailPlanningDecisionProposal(
                kind: planningKind,
                identifier: GenerationEngine3PlanningDecisionIdentifier(
                    "detailPlanning.\(planningKind.rawValue).\(finding.ordinal).\(finding.descriptor)"
                ),
                category: .detail,
                confidence: Self.planningConfidence(from: finding.confidence),
                descriptor: "detailPlanning.\(planningKind.rawValue):\(finding.descriptor)",
                sourceFindingIdentifier: finding.identifier
            )
            proposals.append(proposal)
        }

        // Fail closed if any produced concentration decision would target a
        // finding that also carries simplification action (should be filtered).
        for proposal in proposals where Self.isDetailConcentrationKind(proposal.kind) {
            if simplificationActionFindingIDs.contains(proposal.sourceFindingIdentifier) {
                throw GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .contractUnmet,
                    detail: "Detail Planning must not concentrate detail on findings under Simplification Planning action."
                )
            }
        }

        if requiresNonEmptyDetailDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Detail Planning requires at least one lawful detail decision that respects Preservation and Simplification Planning."
            )
        }

        return proposals
    }

    // MARK: - Constraints

    /// Whether a Detail Planning kind concentrates detail (action kind).
    ///
    /// Concentration kinds must not target findings under simplification action.
    /// Hierarchy / confidence may still describe those findings.
    static func isDetailConcentrationKind(
        _ kind: GenerationEngine3DetailPlanningKind
    ) -> Bool {
        switch kind {
        case .detailEmphasis, .detailAllocation, .detailPriority, .detailDistribution:
            return true
        case .detailHierarchy, .detailConfidence:
            return false
        }
    }

    /// Finding identifiers authorised for simplification action.
    static func simplificationActionFindingIdentifiers(
        from simplificationPlanning: GenerationEngine3SimplificationPlanning
    ) -> Set<GenerationEngine3ArtisticFindingIdentifier> {
        var identifiers = Set<GenerationEngine3ArtisticFindingIdentifier>()
        for decision in simplificationPlanning.simplificationDecisions {
            guard GenerationEngine3SimplificationPlanningPolicy.isSimplificationActionKind(decision.kind) else {
                continue
            }
            if let findingID = decision.sourceFindingIdentifier {
                identifiers.insert(findingID)
            }
        }
        return identifiers
    }

    // MARK: - Mapping

    /// Maps an Artistic Finding onto a Detail Planning kind when supported.
    static func planningKind(
        for finding: GenerationEngine3ArtisticFinding
    ) -> GenerationEngine3DetailPlanningKind? {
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

    /// Maps a structural Artistic Finding kind onto Detail Planning.
    static func planningKind(
        forStructuralFinding kind: GenerationEngine3StructuralFindingKind
    ) -> GenerationEngine3DetailPlanningKind {
        switch kind {
        case .dominantStructuralForm, .preservationPriority:
            return .detailEmphasis
        case .supportingStructuralForm:
            return .detailAllocation
        case .structuralImportance:
            return .detailPriority
        case .structuralHierarchy:
            return .detailHierarchy
        case .structuralCoherence:
            return .detailConfidence
        }
    }

    /// Maps a colour Artistic Finding kind onto Detail Planning.
    static func planningKind(
        forColourFinding kind: GenerationEngine3ColourFindingKind
    ) -> GenerationEngine3DetailPlanningKind {
        switch kind {
        case .colourContrastSignificance, .colourContinuitySignificance:
            return .detailEmphasis
        case .colourHarmony:
            return .detailAllocation
        case .colourImportance:
            return .detailPriority
        case .colourRelationships:
            return .detailDistribution
        case .colourHierarchy:
            return .detailHierarchy
        case .colourCoherence:
            return .detailConfidence
        }
    }

    /// Maps a spatial Artistic Finding kind onto Detail Planning.
    static func planningKind(
        forSpatialFinding kind: GenerationEngine3SpatialFindingKind
    ) -> GenerationEngine3DetailPlanningKind {
        switch kind {
        case .spatialEmphasis, .spatialContinuity:
            return .detailEmphasis
        case .spatialOrganisation:
            return .detailAllocation
        case .spatialImportance:
            return .detailPriority
        case .spatialRelationships, .spatialBalance:
            return .detailDistribution
        case .spatialHierarchy:
            return .detailHierarchy
        case .compositionalCoherence:
            return .detailConfidence
        }
    }

    /// Category fallback when descriptor kind lineage cannot be recovered.
    ///
    /// Simplification category is intentionally excluded — it belongs to
    /// Simplification Planning.
    static func planningKind(
        forCategory category: GenerationEngine3ArtisticFindingCategory
    ) -> GenerationEngine3DetailPlanningKind? {
        switch category {
        case .detail:
            return .detailAllocation
        case .emphasis:
            return .detailEmphasis
        case .significance, .structuralImportance:
            return .detailPriority
        case .preservation, .fidelity:
            return .detailEmphasis
        case .confidence:
            return .detailConfidence
        case .simplification:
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

    private func validateUpstreamPlanning(
        label: String,
        runIdentity: GenerationEngine3RunIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        intentContext: GenerationEngine3ArtisticFindingContext,
        planningContext: GenerationEngine3PlanningDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        guard runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Detail Planning \(label) run identity does not match Generation Run identity."
            )
        }

        guard interpretationPassIdentity == intentContext.interpretationPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Detail Planning \(label) does not preserve the same Artistic Intent pass lineage."
            )
        }

        guard planningPassIdentity == planningContext.planningPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Detail Planning \(label) pass identity does not match planning decision context pass identity."
            )
        }

        guard sourceIdentity == intentContext.sourceIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Detail Planning \(label) Source Identity does not match Artistic Intent provenance."
            )
        }

        return nil
    }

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
