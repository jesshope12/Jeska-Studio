//
//  GenerationEngine3SimplificationPlanningPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Simplification Planning policy.
//
//  Declares how Artistic Intent becomes Simplification Planning Decisions
//  while respecting Preservation Planning. Does not allocate detail,
//  determine region density, build regions, assemble a full Artwork Plan,
//  or perform Artwork Authoring.
//

import Foundation

/// Deterministic proposal for one Simplification Planning Decision before recording.
///
/// Proposal material only — not detail planning and not region authorship.
nonisolated struct GenerationEngine3SimplificationPlanningDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3SimplificationPlanningKind
    let identifier: GenerationEngine3PlanningDecisionIdentifier
    let category: GenerationEngine3PlanningDecisionCategory
    let confidence: GenerationEngine3PlanningConfidence
    let descriptor: String
    let sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier

    init(
        kind: GenerationEngine3SimplificationPlanningKind,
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

/// Deterministic Simplification Planning posture for Artwork Planning.
///
/// Same Artistic Intent, Preservation Planning, run binding, configuration,
/// and policy produce the same simplification planning decision proposals.
/// Reads Artistic Intent and Preservation Planning Decisions only — not
/// Visual Evidence, Observations, Geometry, or Detail Planning.
nonisolated struct GenerationEngine3SimplificationPlanningPolicy: Sendable, Hashable, Codable {
    /// Simplification Planning kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3SimplificationPlanningKind]

    /// When true, at least one lawful simplification decision must be produced.
    let requiresNonEmptySimplificationDecisions: Bool

    /// When true, Artistic Intent must contain at least one finding.
    let requiresNonEmptyIntent: Bool

    /// When true, Preservation Planning must supply at least one decision.
    let requiresPreservationDecisions: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Intent Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full Simplification Planning kind catalogue.
    static let `default` = GenerationEngine3SimplificationPlanningPolicy(
        kinds: GenerationEngine3SimplificationPlanningKind.allCases,
        requiresNonEmptySimplificationDecisions: true,
        requiresNonEmptyIntent: true,
        requiresPreservationDecisions: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3SimplificationPlanningKind],
        requiresNonEmptySimplificationDecisions: Bool = true,
        requiresNonEmptyIntent: Bool = true,
        requiresPreservationDecisions: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptySimplificationDecisions = requiresNonEmptySimplificationDecisions
        self.requiresNonEmptyIntent = requiresNonEmptyIntent
        self.requiresPreservationDecisions = requiresPreservationDecisions
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether Simplification Planning may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        intent: GenerationEngine3ArtisticIntent,
        preservationPlanning: GenerationEngine3PreservationPlanning,
        planningContext: GenerationEngine3PlanningDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Simplification Planning policy declares no simplification planning kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Simplification Planning policy declares duplicate simplification planning kinds."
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
                    detail: "Simplification Planning requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let intentContext = intent.context

        guard intentContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Simplification Planning Intent context run identity does not match Generation Run identity."
            )
        }

        guard intentContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Simplification Planning Intent context configuration identity does not match Generation Run configuration."
            )
        }

        guard intentContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Simplification Planning Intent context artwork identity does not match Generation Run provenance."
            )
        }

        guard planningContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Simplification Planning decision context run identity does not match Generation Run identity."
            )
        }

        guard planningContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Simplification Planning decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard planningContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Simplification Planning decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard planningContext.preservesArtisticIntentLineage(
            of: intentContext.interpretationPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Simplification Planning decision context does not preserve Artistic Intent pass lineage."
            )
        }

        guard preservationPlanning.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Simplification Planning Preservation Planning run identity does not match Generation Run identity."
            )
        }

        guard preservationPlanning.interpretationPassIdentity == intentContext.interpretationPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Simplification Planning Preservation Planning does not preserve the same Artistic Intent pass lineage."
            )
        }

        guard preservationPlanning.planningPassIdentity == planningContext.planningPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Simplification Planning Preservation Planning pass identity does not match planning decision context pass identity."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Simplification Planning requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard intentContext.sourceIdentity == runSource,
                  intentContext.sourceIdentity == modelSource,
                  planningContext.sourceIdentity == intentContext.sourceIdentity,
                  preservationPlanning.sourceIdentity == intentContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .ownershipViolation,
                    detail: "Simplification Planning Source Identity does not match run, Canonical Artwork Model, decision context, or Preservation Planning."
                )
            }
        }

        if requiresNonEmptyIntent, intent.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Simplification Planning requires non-empty Artistic Intent."
            )
        }

        if requiresPreservationDecisions, preservationPlanning.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Simplification Planning requires non-empty Preservation Planning Decisions."
            )
        }

        return nil
    }

    /// Produces deterministic Simplification Planning Decision proposals from `intent`
    /// while respecting `preservationPlanning`.
    ///
    /// Uses Artistic Intent findings and Preservation Planning Decisions only.
    /// Never proposes simplification-action kinds for findings under hard
    /// preservation. Does not invent Intent, allocate detail, or determine
    /// region-density posture.
    func proposals(
        from intent: GenerationEngine3ArtisticIntent,
        respecting preservationPlanning: GenerationEngine3PreservationPlanning
    ) throws -> [GenerationEngine3SimplificationPlanningDecisionProposal] {
        let enabledKinds = Set(kinds)
        let hardProtectedFindingIDs = Self.hardProtectedFindingIdentifiers(
            from: preservationPlanning
        )
        var proposals: [GenerationEngine3SimplificationPlanningDecisionProposal] = []

        for finding in intent.orderedFindings {
            guard let planningKind = Self.planningKind(for: finding) else {
                continue
            }
            guard enabledKinds.contains(planningKind) else { continue }

            // Preservation constraint: never authorize simplification of a
            // finding that Preservation Planning hard-protects.
            if Self.isSimplificationActionKind(planningKind),
               hardProtectedFindingIDs.contains(finding.identifier) {
                continue
            }

            let proposal = GenerationEngine3SimplificationPlanningDecisionProposal(
                kind: planningKind,
                identifier: GenerationEngine3PlanningDecisionIdentifier(
                    "simplificationPlanning.\(planningKind.rawValue).\(finding.ordinal).\(finding.descriptor)"
                ),
                category: .simplification,
                confidence: Self.planningConfidence(from: finding.confidence),
                descriptor: "simplificationPlanning.\(planningKind.rawValue):\(finding.descriptor)",
                sourceFindingIdentifier: finding.identifier
            )
            proposals.append(proposal)
        }

        if requiresNonEmptySimplificationDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Simplification Planning requires at least one lawful simplification decision that does not contradict Preservation Planning."
            )
        }

        // Intent-order proposals (orderedFindings order), after preservation filtering.
        return proposals
    }

    // MARK: - Preservation constraints

    /// Whether a Preservation Planning kind hard-protects its source finding.
    static func isHardPreservationKind(
        _ kind: GenerationEngine3PreservationPlanningKind
    ) -> Bool {
        switch kind {
        case .mandatoryPreservation, .criticalStructure, .essentialForm, .highPriorityFeature:
            return true
        case .preservationHierarchy, .preservationConfidence:
            return false
        }
    }

    /// Whether a Simplification Planning kind authorizes simplification action.
    ///
    /// Action kinds must not target findings under hard preservation.
    /// Limit / hierarchy / confidence kinds may still describe protected findings.
    static func isSimplificationActionKind(
        _ kind: GenerationEngine3SimplificationPlanningKind
    ) -> Bool {
        switch kind {
        case .simplificationEligibility, .simplificationPriority, .reductionTolerance:
            return true
        case .structuralSimplificationLimit, .simplificationHierarchy, .simplificationConfidence:
            return false
        }
    }

    /// Finding identifiers hard-protected by Preservation Planning Decisions.
    static func hardProtectedFindingIdentifiers(
        from preservationPlanning: GenerationEngine3PreservationPlanning
    ) -> Set<GenerationEngine3ArtisticFindingIdentifier> {
        var identifiers = Set<GenerationEngine3ArtisticFindingIdentifier>()
        for decision in preservationPlanning.preservationDecisions {
            guard isHardPreservationKind(decision.kind) else { continue }
            if let findingID = decision.sourceFindingIdentifier {
                identifiers.insert(findingID)
            }
        }
        return identifiers
    }

    // MARK: - Mapping

    /// Maps an Artistic Finding onto a Simplification Planning kind when supported.
    static func planningKind(
        for finding: GenerationEngine3ArtisticFinding
    ) -> GenerationEngine3SimplificationPlanningKind? {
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

    /// Maps a structural Artistic Finding kind onto Simplification Planning.
    static func planningKind(
        forStructuralFinding kind: GenerationEngine3StructuralFindingKind
    ) -> GenerationEngine3SimplificationPlanningKind {
        switch kind {
        case .supportingStructuralForm:
            return .simplificationEligibility
        case .structuralImportance:
            return .simplificationPriority
        case .dominantStructuralForm, .preservationPriority:
            return .structuralSimplificationLimit
        case .structuralHierarchy:
            return .simplificationHierarchy
        case .structuralCoherence:
            return .simplificationConfidence
        }
    }

    /// Maps a colour Artistic Finding kind onto Simplification Planning.
    static func planningKind(
        forColourFinding kind: GenerationEngine3ColourFindingKind
    ) -> GenerationEngine3SimplificationPlanningKind {
        switch kind {
        case .colourRelationships:
            return .simplificationEligibility
        case .colourImportance, .colourContrastSignificance:
            return .simplificationPriority
        case .colourHarmony:
            return .reductionTolerance
        case .colourContinuitySignificance:
            return .structuralSimplificationLimit
        case .colourHierarchy:
            return .simplificationHierarchy
        case .colourCoherence:
            return .simplificationConfidence
        }
    }

    /// Maps a spatial Artistic Finding kind onto Simplification Planning.
    static func planningKind(
        forSpatialFinding kind: GenerationEngine3SpatialFindingKind
    ) -> GenerationEngine3SimplificationPlanningKind {
        switch kind {
        case .spatialRelationships:
            return .simplificationEligibility
        case .spatialImportance, .spatialEmphasis:
            return .simplificationPriority
        case .spatialBalance:
            return .reductionTolerance
        case .spatialOrganisation, .spatialContinuity:
            return .structuralSimplificationLimit
        case .spatialHierarchy:
            return .simplificationHierarchy
        case .compositionalCoherence:
            return .simplificationConfidence
        }
    }

    /// Category fallback when descriptor kind lineage cannot be recovered.
    ///
    /// Detail category is intentionally excluded — it belongs to Detail Planning.
    static func planningKind(
        forCategory category: GenerationEngine3ArtisticFindingCategory
    ) -> GenerationEngine3SimplificationPlanningKind? {
        switch category {
        case .simplification:
            return .simplificationEligibility
        case .significance, .emphasis:
            return .simplificationPriority
        case .confidence:
            return .simplificationConfidence
        case .preservation, .fidelity, .structuralImportance:
            return .structuralSimplificationLimit
        case .detail:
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
