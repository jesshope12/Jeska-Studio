//
//  GenerationEngine3RegionDensityPlanningPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Region Density Planning policy.
//
//  Declares how Artistic Intent becomes Region Density Planning Decisions
//  while respecting Preservation, Simplification, and Detail Planning.
//  Does not create regions, modify geometry, assemble a full Artwork Plan,
//  or perform Artwork Authoring.
//

import Foundation

/// Deterministic proposal for one Region Density Planning Decision before recording.
///
/// Proposal material only — not region construction and not geometry authorship.
nonisolated struct GenerationEngine3RegionDensityPlanningDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3RegionDensityPlanningKind
    let identifier: GenerationEngine3PlanningDecisionIdentifier
    let category: GenerationEngine3PlanningDecisionCategory
    let confidence: GenerationEngine3PlanningConfidence
    let descriptor: String
    let sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier

    init(
        kind: GenerationEngine3RegionDensityPlanningKind,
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

/// Deterministic Region Density Planning posture for Artwork Planning.
///
/// Same Artistic Intent, upstream Planning records, run binding,
/// configuration, and policy produce the same region-density planning
/// decision proposals. Reads Artistic Intent and upstream Planning Decisions
/// only — not Visual Evidence, Observations, Geometry, or Region Construction.
nonisolated struct GenerationEngine3RegionDensityPlanningPolicy: Sendable, Hashable, Codable {
    /// Region Density Planning kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3RegionDensityPlanningKind]

    /// When true, at least one lawful density decision must be produced.
    let requiresNonEmptyDensityDecisions: Bool

    /// When true, Artistic Intent must contain at least one finding.
    let requiresNonEmptyIntent: Bool

    /// When true, Preservation Planning must supply at least one decision.
    let requiresPreservationDecisions: Bool

    /// When true, Simplification Planning must supply at least one decision.
    let requiresSimplificationDecisions: Bool

    /// When true, Detail Planning must supply at least one decision.
    let requiresDetailDecisions: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Intent Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full Region Density Planning kind catalogue.
    static let `default` = GenerationEngine3RegionDensityPlanningPolicy(
        kinds: GenerationEngine3RegionDensityPlanningKind.allCases,
        requiresNonEmptyDensityDecisions: true,
        requiresNonEmptyIntent: true,
        requiresPreservationDecisions: true,
        requiresSimplificationDecisions: true,
        requiresDetailDecisions: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3RegionDensityPlanningKind],
        requiresNonEmptyDensityDecisions: Bool = true,
        requiresNonEmptyIntent: Bool = true,
        requiresPreservationDecisions: Bool = true,
        requiresSimplificationDecisions: Bool = true,
        requiresDetailDecisions: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyDensityDecisions = requiresNonEmptyDensityDecisions
        self.requiresNonEmptyIntent = requiresNonEmptyIntent
        self.requiresPreservationDecisions = requiresPreservationDecisions
        self.requiresSimplificationDecisions = requiresSimplificationDecisions
        self.requiresDetailDecisions = requiresDetailDecisions
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether Region Density Planning may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        intent: GenerationEngine3ArtisticIntent,
        preservationPlanning: GenerationEngine3PreservationPlanning,
        simplificationPlanning: GenerationEngine3SimplificationPlanning,
        detailPlanning: GenerationEngine3DetailPlanning,
        planningContext: GenerationEngine3PlanningDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning policy declares no region-density planning kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning policy declares duplicate region-density planning kinds."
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
                    detail: "Region Density Planning requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let intentContext = intent.context

        guard intentContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Region Density Planning Intent context run identity does not match Generation Run identity."
            )
        }

        guard intentContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Region Density Planning Intent context configuration identity does not match Generation Run configuration."
            )
        }

        guard intentContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Region Density Planning Intent context artwork identity does not match Generation Run provenance."
            )
        }

        guard planningContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Region Density Planning decision context run identity does not match Generation Run identity."
            )
        }

        guard planningContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Region Density Planning decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard planningContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Region Density Planning decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard planningContext.preservesArtisticIntentLineage(
            of: intentContext.interpretationPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Region Density Planning decision context does not preserve Artistic Intent pass lineage."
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

        if let detailError = validateUpstreamPlanning(
            label: "Detail Planning",
            runIdentity: detailPlanning.runIdentity,
            interpretationPassIdentity: detailPlanning.interpretationPassIdentity,
            planningPassIdentity: detailPlanning.planningPassIdentity,
            sourceIdentity: detailPlanning.sourceIdentity,
            intentContext: intentContext,
            planningContext: planningContext,
            against: run
        ) {
            return detailError
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Region Density Planning requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard intentContext.sourceIdentity == runSource,
                  intentContext.sourceIdentity == modelSource,
                  planningContext.sourceIdentity == intentContext.sourceIdentity,
                  preservationPlanning.sourceIdentity == intentContext.sourceIdentity,
                  simplificationPlanning.sourceIdentity == intentContext.sourceIdentity,
                  detailPlanning.sourceIdentity == intentContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .ownershipViolation,
                    detail: "Region Density Planning Source Identity does not match run, Canonical Artwork Model, decision context, or upstream planning."
                )
            }
        }

        if requiresNonEmptyIntent, intent.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning requires non-empty Artistic Intent."
            )
        }

        if requiresPreservationDecisions, preservationPlanning.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning requires non-empty Preservation Planning Decisions."
            )
        }

        if requiresSimplificationDecisions, simplificationPlanning.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning requires non-empty Simplification Planning Decisions."
            )
        }

        if requiresDetailDecisions, detailPlanning.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning requires non-empty Detail Planning Decisions."
            )
        }

        return nil
    }

    /// Produces deterministic Region Density Planning Decision proposals from
    /// `intent` while respecting Preservation, Simplification, and Detail Planning.
    ///
    /// Never applies density-action kinds to findings under simplification
    /// action. Density-action kinds require Detail concentration or hard
    /// preservation on the same finding. Does not invent Intent or create regions.
    func proposals(
        from intent: GenerationEngine3ArtisticIntent,
        respectingPreservation preservationPlanning: GenerationEngine3PreservationPlanning,
        respectingSimplification simplificationPlanning: GenerationEngine3SimplificationPlanning,
        respectingDetail detailPlanning: GenerationEngine3DetailPlanning
    ) throws -> [GenerationEngine3RegionDensityPlanningDecisionProposal] {
        let enabledKinds = Set(kinds)
        let hardProtectedFindingIDs = GenerationEngine3SimplificationPlanningPolicy
            .hardProtectedFindingIdentifiers(from: preservationPlanning)
        let simplificationActionFindingIDs = GenerationEngine3DetailPlanningPolicy
            .simplificationActionFindingIdentifiers(from: simplificationPlanning)
        let detailConcentrationFindingIDs = Self.detailConcentrationFindingIdentifiers(
            from: detailPlanning
        )

        // Preservation / Simplification consistency.
        let contradictory = hardProtectedFindingIDs.intersection(simplificationActionFindingIDs)
        if !contradictory.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning cannot proceed: Preservation hard-protection and Simplification action contradict for \(contradictory.count) finding(s)."
            )
        }

        // Detail / Simplification consistency: Detail concentration must not
        // target findings under Simplification action.
        let detailContradiction = detailConcentrationFindingIDs.intersection(simplificationActionFindingIDs)
        if !detailContradiction.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning cannot proceed: Detail concentration and Simplification action contradict for \(detailContradiction.count) finding(s)."
            )
        }

        var proposals: [GenerationEngine3RegionDensityPlanningDecisionProposal] = []

        for finding in intent.orderedFindings {
            guard let planningKind = Self.planningKind(for: finding) else {
                continue
            }
            guard enabledKinds.contains(planningKind) else { continue }

            // Simplification constraint: do not apply density-action kinds to
            // findings authorised for simplification.
            if Self.isDensityActionKind(planningKind),
               simplificationActionFindingIDs.contains(finding.identifier) {
                continue
            }

            // Detail constraint: density-action kinds require Detail concentration
            // or hard Preservation on the same finding.
            if Self.isDensityActionKind(planningKind) {
                let hasDetailConcentration = detailConcentrationFindingIDs.contains(finding.identifier)
                let hasHardPreservation = hardProtectedFindingIDs.contains(finding.identifier)
                if !hasDetailConcentration && !hasHardPreservation {
                    continue
                }
            }

            let proposal = GenerationEngine3RegionDensityPlanningDecisionProposal(
                kind: planningKind,
                identifier: GenerationEngine3PlanningDecisionIdentifier(
                    "regionDensityPlanning.\(planningKind.rawValue).\(finding.ordinal).\(finding.descriptor)"
                ),
                category: .regionDensity,
                confidence: Self.planningConfidence(from: finding.confidence),
                descriptor: "regionDensityPlanning.\(planningKind.rawValue):\(finding.descriptor)",
                sourceFindingIdentifier: finding.identifier
            )
            proposals.append(proposal)
        }

        for proposal in proposals where Self.isDensityActionKind(proposal.kind) {
            if simplificationActionFindingIDs.contains(proposal.sourceFindingIdentifier) {
                throw GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .contractUnmet,
                    detail: "Region Density Planning must not apply density action to findings under Simplification Planning action."
                )
            }
            let hasDetailConcentration = detailConcentrationFindingIDs.contains(proposal.sourceFindingIdentifier)
            let hasHardPreservation = hardProtectedFindingIDs.contains(proposal.sourceFindingIdentifier)
            if !hasDetailConcentration && !hasHardPreservation {
                throw GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .contractUnmet,
                    detail: "Region Density Planning density action requires Detail concentration or hard Preservation on the same finding."
                )
            }
        }

        if requiresNonEmptyDensityDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning requires at least one lawful density decision that respects Preservation, Simplification, and Detail Planning."
            )
        }

        return proposals
    }

    // MARK: - Constraints

    /// Whether a Region Density Planning kind varies density as an action.
    ///
    /// Action kinds must respect Simplification and Detail constraints.
    /// Hierarchy / confidence may still describe constrained findings.
    static func isDensityActionKind(
        _ kind: GenerationEngine3RegionDensityPlanningKind
    ) -> Bool {
        switch kind {
        case .densityAllocation, .densityPriority, .densityTransitions, .densityConcentration:
            return true
        case .densityHierarchy, .densityConfidence:
            return false
        }
    }

    /// Finding identifiers with Detail concentration decisions.
    static func detailConcentrationFindingIdentifiers(
        from detailPlanning: GenerationEngine3DetailPlanning
    ) -> Set<GenerationEngine3ArtisticFindingIdentifier> {
        var identifiers = Set<GenerationEngine3ArtisticFindingIdentifier>()
        for decision in detailPlanning.detailDecisions {
            guard GenerationEngine3DetailPlanningPolicy.isDetailConcentrationKind(decision.kind) else {
                continue
            }
            if let findingID = decision.sourceFindingIdentifier {
                identifiers.insert(findingID)
            }
        }
        return identifiers
    }

    // MARK: - Mapping

    /// Maps an Artistic Finding onto a Region Density Planning kind when supported.
    static func planningKind(
        for finding: GenerationEngine3ArtisticFinding
    ) -> GenerationEngine3RegionDensityPlanningKind? {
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

    /// Maps a structural Artistic Finding kind onto Region Density Planning.
    static func planningKind(
        forStructuralFinding kind: GenerationEngine3StructuralFindingKind
    ) -> GenerationEngine3RegionDensityPlanningKind {
        switch kind {
        case .dominantStructuralForm, .preservationPriority:
            return .densityConcentration
        case .supportingStructuralForm:
            return .densityAllocation
        case .structuralImportance:
            return .densityPriority
        case .structuralHierarchy:
            return .densityHierarchy
        case .structuralCoherence:
            return .densityConfidence
        }
    }

    /// Maps a colour Artistic Finding kind onto Region Density Planning.
    static func planningKind(
        forColourFinding kind: GenerationEngine3ColourFindingKind
    ) -> GenerationEngine3RegionDensityPlanningKind {
        switch kind {
        case .colourContrastSignificance, .colourContinuitySignificance:
            return .densityConcentration
        case .colourHarmony:
            return .densityAllocation
        case .colourImportance:
            return .densityPriority
        case .colourRelationships:
            return .densityTransitions
        case .colourHierarchy:
            return .densityHierarchy
        case .colourCoherence:
            return .densityConfidence
        }
    }

    /// Maps a spatial Artistic Finding kind onto Region Density Planning.
    static func planningKind(
        forSpatialFinding kind: GenerationEngine3SpatialFindingKind
    ) -> GenerationEngine3RegionDensityPlanningKind {
        switch kind {
        case .spatialEmphasis, .spatialContinuity:
            return .densityConcentration
        case .spatialOrganisation:
            return .densityAllocation
        case .spatialImportance:
            return .densityPriority
        case .spatialRelationships, .spatialBalance:
            return .densityTransitions
        case .spatialHierarchy:
            return .densityHierarchy
        case .compositionalCoherence:
            return .densityConfidence
        }
    }

    /// Category fallback when descriptor kind lineage cannot be recovered.
    static func planningKind(
        forCategory category: GenerationEngine3ArtisticFindingCategory
    ) -> GenerationEngine3RegionDensityPlanningKind? {
        switch category {
        case .detail, .emphasis:
            return .densityConcentration
        case .significance, .structuralImportance:
            return .densityPriority
        case .preservation, .fidelity:
            return .densityConcentration
        case .confidence:
            return .densityConfidence
        case .simplification:
            return .densityAllocation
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
                detail: "Region Density Planning \(label) run identity does not match Generation Run identity."
            )
        }

        guard interpretationPassIdentity == intentContext.interpretationPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Region Density Planning \(label) does not preserve the same Artistic Intent pass lineage."
            )
        }

        guard planningPassIdentity == planningContext.planningPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Region Density Planning \(label) pass identity does not match planning decision context pass identity."
            )
        }

        guard sourceIdentity == intentContext.sourceIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Region Density Planning \(label) Source Identity does not match Artistic Intent provenance."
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
