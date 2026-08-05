//
//  GenerationEngine3PrimaryRegionConstructionPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Primary Region Construction policy.
//
//  Declares how Construction Strategy becomes Primary Region Construction
//  Decisions. Does not construct secondary regions, assemble the Region Model,
//  refine geometry, evaluate paintability, or perform generation behaviour.
//

import Foundation

/// Deterministic proposal for one Primary Region Construction Decision before recording.
///
/// Proposal material only — not Secondary Region Construction and not Region Model Assembly.
nonisolated struct GenerationEngine3PrimaryRegionConstructionDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3PrimaryRegionConstructionKind
    let identifier: GenerationEngine3RegionConstructionDecisionIdentifier
    let category: GenerationEngine3RegionConstructionDecisionCategory
    let confidence: GenerationEngine3RegionConstructionConfidence
    let descriptor: String
    let sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier
    let sourceStrategyDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier

    init(
        kind: GenerationEngine3PrimaryRegionConstructionKind,
        identifier: GenerationEngine3RegionConstructionDecisionIdentifier,
        category: GenerationEngine3RegionConstructionDecisionCategory,
        confidence: GenerationEngine3RegionConstructionConfidence,
        descriptor: String,
        sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier,
        sourceStrategyDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceAuthoringDecisionIdentifier = sourceAuthoringDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }
}

/// Deterministic Primary Region Construction posture for Region Construction.
///
/// Same Construction Strategy, Artwork Representation, run binding, configuration,
/// and policy produce the same primary region construction decision proposals.
/// Reads Construction Strategy and Artwork Representation only — not Artwork Plan,
/// Artistic Intent, Visual Evidence, Secondary Region Construction, or Geometry.
nonisolated struct GenerationEngine3PrimaryRegionConstructionPolicy: Sendable, Hashable, Codable {
    /// Primary Region Construction kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3PrimaryRegionConstructionKind]

    /// When true, at least one Primary Region Construction Decision must be proposed.
    let requiresNonEmptyPrimaryDecisions: Bool

    /// When true, Construction Strategy must contain at least one decision.
    let requiresNonEmptyStrategy: Bool

    /// When true, Artwork Representation must contain at least one Authoring Decision.
    let requiresNonEmptyRepresentation: Bool

    /// When true, Artwork Representation must include preservation or simplification decisions.
    let requiresPrimaryRepresentationSupport: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Representation / Strategy Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full Primary Region Construction kind catalogue.
    static let `default` = GenerationEngine3PrimaryRegionConstructionPolicy(
        kinds: GenerationEngine3PrimaryRegionConstructionKind.allCases,
        requiresNonEmptyPrimaryDecisions: true,
        requiresNonEmptyStrategy: true,
        requiresNonEmptyRepresentation: true,
        requiresPrimaryRepresentationSupport: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3PrimaryRegionConstructionKind],
        requiresNonEmptyPrimaryDecisions: Bool = true,
        requiresNonEmptyStrategy: Bool = true,
        requiresNonEmptyRepresentation: Bool = true,
        requiresPrimaryRepresentationSupport: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyPrimaryDecisions = requiresNonEmptyPrimaryDecisions
        self.requiresNonEmptyStrategy = requiresNonEmptyStrategy
        self.requiresNonEmptyRepresentation = requiresNonEmptyRepresentation
        self.requiresPrimaryRepresentationSupport = requiresPrimaryRepresentationSupport
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether Primary Region Construction may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        strategy: GenerationEngine3ConstructionStrategy,
        representation: GenerationEngine3ArtworkRepresentation,
        constructionContext: GenerationEngine3RegionConstructionDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Primary Region Construction policy declares no primary region construction kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Primary Region Construction policy declares duplicate primary region construction kinds."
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
                    detail: "Primary Region Construction requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let representationContext = representation.context

        guard representationContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Primary Region Construction Representation context run identity does not match Generation Run identity."
            )
        }

        guard representationContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Primary Region Construction Representation context configuration identity does not match Generation Run configuration."
            )
        }

        guard representationContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Primary Region Construction Representation context artwork identity does not match Generation Run provenance."
            )
        }

        guard strategy.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Primary Region Construction Strategy run identity does not match Generation Run identity."
            )
        }

        guard strategy.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Primary Region Construction Strategy configuration identity does not match Generation Run configuration."
            )
        }

        guard strategy.authoringPassIdentity == representationContext.authoringPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Primary Region Construction Strategy does not preserve Artwork Representation pass lineage."
            )
        }

        guard strategy.constructionPassIdentity == constructionContext.constructionPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Primary Region Construction Strategy construction pass does not match decision collection construction pass."
            )
        }

        guard constructionContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Primary Region Construction decision context run identity does not match Generation Run identity."
            )
        }

        guard constructionContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Primary Region Construction decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard constructionContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Primary Region Construction decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard constructionContext.preservesArtworkRepresentationLineage(
            of: representationContext.authoringPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Primary Region Construction decision context does not preserve Artwork Representation pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .missingRequiredFacet,
                    detail: "Primary Region Construction requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard representationContext.sourceIdentity == runSource,
                  representationContext.sourceIdentity == modelSource,
                  strategy.sourceIdentity == representationContext.sourceIdentity,
                  constructionContext.sourceIdentity == representationContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .ownershipViolation,
                    detail: "Primary Region Construction Source Identity does not match run, Canonical Artwork Model, Strategy, or decision context."
                )
            }
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Primary Region Construction requires non-empty Construction Strategy."
            )
        }

        if requiresNonEmptyRepresentation, representation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Primary Region Construction requires non-empty Artwork Representation."
            )
        }

        if requiresPrimaryRepresentationSupport {
            let hasPrimarySupport = representation.orderedDecisions.contains {
                GenerationEngine3PrimaryRegionConstructionDecision.isPrimaryAuthoringCategory($0.category)
            }
            guard hasPrimarySupport else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .contractUnmet,
                    detail: "Primary Region Construction requires Artwork Representation preservation or simplification support."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Primary Region Construction Decision proposals from Strategy + Representation.
    ///
    /// Uses Construction Strategy Decisions and Artwork Representation lineage only.
    /// Does not invent strategy content, construct secondary regions, or assemble
    /// the Region Model.
    func proposals(
        from strategy: GenerationEngine3ConstructionStrategy,
        representation: GenerationEngine3ArtworkRepresentation
    ) throws -> [GenerationEngine3PrimaryRegionConstructionDecisionProposal] {
        let representationByIdentifier = Dictionary(
            uniqueKeysWithValues: representation.orderedDecisions.map { ($0.identifier, $0) }
        )
        var proposals: [GenerationEngine3PrimaryRegionConstructionDecisionProposal] = []

        for kind in kinds {
            switch kind {
            case .primaryRegionCreation:
                for strategyDecision in strategy.strategyDecisions {
                    guard let authoring = authoringDecision(
                        for: strategyDecision,
                        in: representationByIdentifier
                    ),
                    GenerationEngine3PrimaryRegionConstructionDecision.isPrimaryAuthoringCategory(
                        authoring.category
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .primaryRegionCreation,
                            token: authoring.category.rawValue,
                            strategyDecision: strategyDecision,
                            authoringDecision: authoring
                        )
                    )
                }

            case .primaryRegionOrdering:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .constructionSequencing
                        || strategyDecision.kind == .constructionOrder
                    else { continue }
                    guard let authoring = authoringDecision(
                        for: strategyDecision,
                        in: representationByIdentifier
                    ),
                    GenerationEngine3PrimaryRegionConstructionDecision.isPrimaryAuthoringCategory(
                        authoring.category
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .primaryRegionOrdering,
                            token: authoring.category.rawValue,
                            strategyDecision: strategyDecision,
                            authoringDecision: authoring
                        )
                    )
                }

            case .primaryRegionPriority:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .constructionPriority else { continue }
                    guard let authoring = authoringDecision(
                        for: strategyDecision,
                        in: representationByIdentifier
                    ),
                    GenerationEngine3PrimaryRegionConstructionDecision.isPrimaryAuthoringCategory(
                        authoring.category
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .primaryRegionPriority,
                            token: authoring.category.rawValue,
                            strategyDecision: strategyDecision,
                            authoringDecision: authoring
                        )
                    )
                }

            case .primaryRegionReadiness:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .regionModelReadiness else { continue }
                    guard let authoring = authoringDecision(
                        for: strategyDecision,
                        in: representationByIdentifier
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .primaryRegionReadiness,
                            token: "readiness",
                            strategyDecision: strategyDecision,
                            authoringDecision: authoring
                        )
                    )
                }

            case .primaryConstructionConfidence:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .constructionConfidence else { continue }
                    guard let authoring = authoringDecision(
                        for: strategyDecision,
                        in: representationByIdentifier
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .primaryConstructionConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            authoringDecision: authoring
                        )
                    )
                }
            }
        }

        if requiresNonEmptyPrimaryDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Primary Region Construction requires at least one strategy-supported Primary Region Construction Decision."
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

    private func proposal(
        kind: GenerationEngine3PrimaryRegionConstructionKind,
        token: String,
        strategyDecision: GenerationEngine3ConstructionStrategyDecision,
        authoringDecision: GenerationEngine3AuthoringDecision
    ) throws -> GenerationEngine3PrimaryRegionConstructionDecisionProposal {
        let category = try GenerationEngine3PrimaryRegionConstructionDecision.category(
            for: kind,
            authoringCategory: authoringDecision.category
        )

        return GenerationEngine3PrimaryRegionConstructionDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "primaryRegionConstruction.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: strategyDecision.confidence,
            descriptor: "primaryRegionConstruction.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourceAuthoringDecisionIdentifier: authoringDecision.identifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier
        )
    }
}
