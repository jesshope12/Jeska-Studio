//
//  GenerationEngine3SecondaryRegionConstructionPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Secondary Region Construction policy.
//
//  Declares how Primary Region Construction becomes Secondary Region
//  Construction Decisions. Does not assemble the Region Model, refine
//  geometry, evaluate paintability, or perform generation behaviour.
//

import Foundation

/// Deterministic proposal for one Secondary Region Construction Decision before recording.
///
/// Proposal material only — not Region Model Assembly and not geometry authorship.
nonisolated struct GenerationEngine3SecondaryRegionConstructionDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3SecondaryRegionConstructionKind
    let identifier: GenerationEngine3RegionConstructionDecisionIdentifier
    let category: GenerationEngine3RegionConstructionDecisionCategory
    let confidence: GenerationEngine3RegionConstructionConfidence
    let descriptor: String
    let sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier
    let sourceStrategyDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier
    let sourcePrimaryDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier

    init(
        kind: GenerationEngine3SecondaryRegionConstructionKind,
        identifier: GenerationEngine3RegionConstructionDecisionIdentifier,
        category: GenerationEngine3RegionConstructionDecisionCategory,
        confidence: GenerationEngine3RegionConstructionConfidence,
        descriptor: String,
        sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier,
        sourceStrategyDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier,
        sourcePrimaryDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceAuthoringDecisionIdentifier = sourceAuthoringDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourcePrimaryDecisionIdentifier = sourcePrimaryDecisionIdentifier
    }
}

/// Deterministic Secondary Region Construction posture for Region Construction.
///
/// Same Primary Region Construction, Construction Strategy, Artwork Representation,
/// run binding, configuration, and policy produce the same secondary region
/// construction decision proposals. Reads Primary Region Construction,
/// Construction Strategy, and Artwork Representation only — not Artwork Plan,
/// Artistic Intent, Visual Evidence, or Geometry.
nonisolated struct GenerationEngine3SecondaryRegionConstructionPolicy: Sendable, Hashable, Codable {
    /// Secondary Region Construction kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3SecondaryRegionConstructionKind]

    /// When true, at least one Secondary Region Construction Decision must be proposed.
    let requiresNonEmptySecondaryDecisions: Bool

    /// When true, Primary Region Construction must contain at least one decision.
    let requiresNonEmptyPrimaryConstruction: Bool

    /// When true, Construction Strategy must contain at least one decision.
    let requiresNonEmptyStrategy: Bool

    /// When true, Artwork Representation must contain at least one Authoring Decision.
    let requiresNonEmptyRepresentation: Bool

    /// When true, Artwork Representation must include detail or region-density decisions.
    let requiresSecondaryRepresentationSupport: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Representation / Strategy / Primary Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full Secondary Region Construction kind catalogue.
    static let `default` = GenerationEngine3SecondaryRegionConstructionPolicy(
        kinds: GenerationEngine3SecondaryRegionConstructionKind.allCases,
        requiresNonEmptySecondaryDecisions: true,
        requiresNonEmptyPrimaryConstruction: true,
        requiresNonEmptyStrategy: true,
        requiresNonEmptyRepresentation: true,
        requiresSecondaryRepresentationSupport: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3SecondaryRegionConstructionKind],
        requiresNonEmptySecondaryDecisions: Bool = true,
        requiresNonEmptyPrimaryConstruction: Bool = true,
        requiresNonEmptyStrategy: Bool = true,
        requiresNonEmptyRepresentation: Bool = true,
        requiresSecondaryRepresentationSupport: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptySecondaryDecisions = requiresNonEmptySecondaryDecisions
        self.requiresNonEmptyPrimaryConstruction = requiresNonEmptyPrimaryConstruction
        self.requiresNonEmptyStrategy = requiresNonEmptyStrategy
        self.requiresNonEmptyRepresentation = requiresNonEmptyRepresentation
        self.requiresSecondaryRepresentationSupport = requiresSecondaryRepresentationSupport
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether Secondary Region Construction may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        primary: GenerationEngine3PrimaryRegionConstruction,
        strategy: GenerationEngine3ConstructionStrategy,
        representation: GenerationEngine3ArtworkRepresentation,
        constructionContext: GenerationEngine3RegionConstructionDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Secondary Region Construction policy declares no secondary region construction kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Secondary Region Construction policy declares duplicate secondary region construction kinds."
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
                    domain: .regionConstruction,
                    kind: .missingRequiredFacet,
                    detail: "Secondary Region Construction requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let representationContext = representation.context

        guard representationContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction Representation context run identity does not match Generation Run identity."
            )
        }

        guard representationContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction Representation context configuration identity does not match Generation Run configuration."
            )
        }

        guard representationContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction Representation context artwork identity does not match Generation Run provenance."
            )
        }

        guard strategy.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction Strategy run identity does not match Generation Run identity."
            )
        }

        guard strategy.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction Strategy configuration identity does not match Generation Run configuration."
            )
        }

        guard strategy.authoringPassIdentity == representationContext.authoringPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction Strategy does not preserve Artwork Representation pass lineage."
            )
        }

        guard primary.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction Primary Region Construction run identity does not match Generation Run identity."
            )
        }

        guard primary.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction Primary Region Construction configuration identity does not match Generation Run configuration."
            )
        }

        guard primary.authoringPassIdentity == representationContext.authoringPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction Primary Region Construction does not preserve Artwork Representation pass lineage."
            )
        }

        guard primary.constructionPassIdentity == strategy.constructionPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction Primary Region Construction construction pass does not match Construction Strategy construction pass."
            )
        }

        guard strategy.constructionPassIdentity == constructionContext.constructionPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction Strategy construction pass does not match decision collection construction pass."
            )
        }

        guard constructionContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction decision context run identity does not match Generation Run identity."
            )
        }

        guard constructionContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard constructionContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard constructionContext.preservesArtworkRepresentationLineage(
            of: representationContext.authoringPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Secondary Region Construction decision context does not preserve Artwork Representation pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .missingRequiredFacet,
                    detail: "Secondary Region Construction requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard representationContext.sourceIdentity == runSource,
                  representationContext.sourceIdentity == modelSource,
                  strategy.sourceIdentity == representationContext.sourceIdentity,
                  primary.sourceIdentity == representationContext.sourceIdentity,
                  constructionContext.sourceIdentity == representationContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .ownershipViolation,
                    detail: "Secondary Region Construction Source Identity does not match run, Canonical Artwork Model, Strategy, Primary Region Construction, or decision context."
                )
            }
        }

        if requiresNonEmptyPrimaryConstruction, primary.isEmpty {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Secondary Region Construction requires non-empty Primary Region Construction."
            )
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Secondary Region Construction requires non-empty Construction Strategy."
            )
        }

        if requiresNonEmptyRepresentation, representation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Secondary Region Construction requires non-empty Artwork Representation."
            )
        }

        if requiresSecondaryRepresentationSupport {
            let hasSecondarySupport = representation.orderedDecisions.contains {
                GenerationEngine3SecondaryRegionConstructionDecision.isSecondaryAuthoringCategory($0.category)
            }
            guard hasSecondarySupport else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .contractUnmet,
                    detail: "Secondary Region Construction requires Artwork Representation detail or regionDensity support."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Secondary Region Construction Decision proposals
    /// from Primary + Strategy + Representation.
    ///
    /// Uses Primary Region Construction, Construction Strategy Decisions, and
    /// Artwork Representation lineage only. Does not invent upstream content or
    /// assemble the Region Model.
    func proposals(
        from primary: GenerationEngine3PrimaryRegionConstruction,
        strategy: GenerationEngine3ConstructionStrategy,
        representation: GenerationEngine3ArtworkRepresentation
    ) throws -> [GenerationEngine3SecondaryRegionConstructionDecisionProposal] {
        let representationByIdentifier = Dictionary(
            uniqueKeysWithValues: representation.orderedDecisions.map { ($0.identifier, $0) }
        )
        var proposals: [GenerationEngine3SecondaryRegionConstructionDecisionProposal] = []

        for kind in kinds {
            switch kind {
            case .secondaryRegionCreation:
                for strategyDecision in strategy.strategyDecisions {
                    guard let authoring = authoringDecision(
                        for: strategyDecision,
                        in: representationByIdentifier
                    ),
                    GenerationEngine3SecondaryRegionConstructionDecision.isSecondaryAuthoringCategory(
                        authoring.category
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: nil,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .secondaryRegionCreation,
                            token: authoring.category.rawValue,
                            strategyDecision: strategyDecision,
                            authoringDecision: authoring,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryRegionOrdering:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .constructionSequencing
                        || strategyDecision.kind == .constructionOrder
                    else { continue }
                    guard let authoring = authoringDecision(
                        for: strategyDecision,
                        in: representationByIdentifier
                    ),
                    GenerationEngine3SecondaryRegionConstructionDecision.isSecondaryAuthoringCategory(
                        authoring.category
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryRegionOrdering,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .secondaryRegionOrdering,
                            token: authoring.category.rawValue,
                            strategyDecision: strategyDecision,
                            authoringDecision: authoring,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryRegionPriority:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .constructionPriority else { continue }
                    guard let authoring = authoringDecision(
                        for: strategyDecision,
                        in: representationByIdentifier
                    ),
                    GenerationEngine3SecondaryRegionConstructionDecision.isSecondaryAuthoringCategory(
                        authoring.category
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryRegionPriority,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .secondaryRegionPriority,
                            token: authoring.category.rawValue,
                            strategyDecision: strategyDecision,
                            authoringDecision: authoring,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryRegionReadiness:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .regionModelReadiness else { continue }
                    guard let authoring = authoringDecision(
                        for: strategyDecision,
                        in: representationByIdentifier
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryRegionReadiness,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .secondaryRegionReadiness,
                            token: "readiness",
                            strategyDecision: strategyDecision,
                            authoringDecision: authoring,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryConstructionConfidence:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .constructionConfidence else { continue }
                    guard let authoring = authoringDecision(
                        for: strategyDecision,
                        in: representationByIdentifier
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryConstructionConfidence,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .secondaryConstructionConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            authoringDecision: authoring,
                            primaryDecision: primaryAnchor
                        )
                    )
                }
            }
        }

        if requiresNonEmptySecondaryDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Secondary Region Construction requires at least one strategy-supported Secondary Region Construction Decision."
            )
        }

        return proposals
    }

    // MARK: - Private

    private func authoringDecision(
        for strategyDecision: GenerationEngine3ConstructionStrategyDecision,
        in representationByIdentifier: [GenerationEngine3AuthoringDecisionIdentifier: GenerationEngine3AuthoringDecision]
    ) -> GenerationEngine3AuthoringDecision? {
        guard let authoringID = strategyDecision.sourceAuthoringDecisionIdentifier else {
            return nil
        }
        return representationByIdentifier[authoringID]
    }

    /// Deterministic Primary Region Construction lineage anchor for a Strategy Decision.
    ///
    /// Prefers a primary decision sharing the same Strategy Decision identity,
    /// then a preferred primary kind, then primary readiness, then the first
    /// primary decision.
    private func primaryLineageAnchor(
        for strategyDecision: GenerationEngine3ConstructionStrategyDecision,
        preferredPrimaryKind: GenerationEngine3PrimaryRegionConstructionKind?,
        primary: GenerationEngine3PrimaryRegionConstruction
    ) -> GenerationEngine3PrimaryRegionConstructionDecision? {
        if let shared = primary.primaryDecisions.first(where: {
            $0.sourceStrategyDecisionIdentifier == strategyDecision.identifier
        }) {
            return shared
        }

        if let preferredPrimaryKind,
           let preferred = primary.primaryDecisions.first(where: {
               $0.kind == preferredPrimaryKind
           })
        {
            return preferred
        }

        if let readiness = primary.primaryDecisions.first(where: {
            $0.kind == .primaryRegionReadiness
        }) {
            return readiness
        }

        return primary.primaryDecisions.first
    }

    private func proposal(
        kind: GenerationEngine3SecondaryRegionConstructionKind,
        token: String,
        strategyDecision: GenerationEngine3ConstructionStrategyDecision,
        authoringDecision: GenerationEngine3AuthoringDecision,
        primaryDecision: GenerationEngine3PrimaryRegionConstructionDecision
    ) throws -> GenerationEngine3SecondaryRegionConstructionDecisionProposal {
        let category = try GenerationEngine3SecondaryRegionConstructionDecision.category(
            for: kind,
            authoringCategory: authoringDecision.category
        )

        return GenerationEngine3SecondaryRegionConstructionDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "secondaryRegionConstruction.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: strategyDecision.confidence,
            descriptor: "secondaryRegionConstruction.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourceAuthoringDecisionIdentifier: authoringDecision.identifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier,
            sourcePrimaryDecisionIdentifier: primaryDecision.identifier
        )
    }
}
