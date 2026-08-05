//
//  GenerationEngine3SecondaryGeometryRefinementPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Secondary Geometry Refinement policy.
//
//  Declares how Primary Geometry Refinement becomes Secondary Geometry
//  Refinement Decisions. Does not assemble Refined Geometry, evaluate
//  paintability, or perform generation behaviour.
//

import Foundation

/// Deterministic proposal for one Secondary Geometry Refinement Decision before recording.
///
/// Proposal material only — not Refined Geometry Assembly and not paintability authorship.
nonisolated struct GenerationEngine3SecondaryGeometryRefinementDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3SecondaryGeometryRefinementKind
    let identifier: GenerationEngine3GeometryRefinementDecisionIdentifier
    let category: GenerationEngine3GeometryRefinementDecisionCategory
    let confidence: GenerationEngine3GeometryRefinementConfidence
    let descriptor: String
    let sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier
    let sourceStrategyDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier
    let sourcePrimaryDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier

    init(
        kind: GenerationEngine3SecondaryGeometryRefinementKind,
        identifier: GenerationEngine3GeometryRefinementDecisionIdentifier,
        category: GenerationEngine3GeometryRefinementDecisionCategory,
        confidence: GenerationEngine3GeometryRefinementConfidence,
        descriptor: String,
        sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier,
        sourceStrategyDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier,
        sourcePrimaryDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceRegionConstructionDecisionIdentifier = sourceRegionConstructionDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
        self.sourcePrimaryDecisionIdentifier = sourcePrimaryDecisionIdentifier
    }
}

/// Deterministic Secondary Geometry Refinement posture for Geometry Refinement.
///
/// Same Primary Geometry Refinement, Geometry Refinement Strategy, Region Model,
/// run binding, configuration, and policy produce the same secondary geometry
/// refinement decision proposals. Reads Primary Geometry Refinement,
/// Geometry Refinement Strategy, and Region Model only — not Artwork
/// Representation, Artwork Plan, Artistic Intent, Visual Evidence, or Paintability.
nonisolated struct GenerationEngine3SecondaryGeometryRefinementPolicy: Sendable, Hashable, Codable {
    /// Secondary Geometry Refinement kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3SecondaryGeometryRefinementKind]

    /// When true, at least one Secondary Geometry Refinement Decision must be proposed.
    let requiresNonEmptySecondaryDecisions: Bool

    /// When true, Primary Geometry Refinement must contain at least one decision.
    let requiresNonEmptyPrimaryRefinement: Bool

    /// When true, Geometry Refinement Strategy must contain at least one decision.
    let requiresNonEmptyStrategy: Bool

    /// When true, Region Model must contain at least one Region Construction Decision.
    let requiresNonEmptyRegionModel: Bool

    /// When true, Region Model must include structuralRelationship or boundaryParticipation decisions.
    let requiresSecondaryRegionModelSupport: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Region Model / Strategy / Primary Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full Secondary Geometry Refinement kind catalogue.
    static let `default` = GenerationEngine3SecondaryGeometryRefinementPolicy(
        kinds: GenerationEngine3SecondaryGeometryRefinementKind.allCases,
        requiresNonEmptySecondaryDecisions: true,
        requiresNonEmptyPrimaryRefinement: true,
        requiresNonEmptyStrategy: true,
        requiresNonEmptyRegionModel: true,
        requiresSecondaryRegionModelSupport: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3SecondaryGeometryRefinementKind],
        requiresNonEmptySecondaryDecisions: Bool = true,
        requiresNonEmptyPrimaryRefinement: Bool = true,
        requiresNonEmptyStrategy: Bool = true,
        requiresNonEmptyRegionModel: Bool = true,
        requiresSecondaryRegionModelSupport: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptySecondaryDecisions = requiresNonEmptySecondaryDecisions
        self.requiresNonEmptyPrimaryRefinement = requiresNonEmptyPrimaryRefinement
        self.requiresNonEmptyStrategy = requiresNonEmptyStrategy
        self.requiresNonEmptyRegionModel = requiresNonEmptyRegionModel
        self.requiresSecondaryRegionModelSupport = requiresSecondaryRegionModelSupport
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether Secondary Geometry Refinement may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        primary: GenerationEngine3PrimaryGeometryRefinement,
        strategy: GenerationEngine3GeometryRefinementStrategy,
        regionModel: GenerationEngine3RegionModel,
        refinementContext: GenerationEngine3GeometryRefinementDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Secondary Geometry Refinement policy declares no secondary geometry refinement kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Secondary Geometry Refinement policy declares duplicate secondary geometry refinement kinds."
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
                    domain: .geometryRefinement,
                    kind: .missingRequiredFacet,
                    detail: "Secondary Geometry Refinement requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let regionContext = regionModel.context

        guard regionContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement Region Model context run identity does not match Generation Run identity."
            )
        }

        guard regionContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement Region Model context configuration identity does not match Generation Run configuration."
            )
        }

        guard regionContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement Region Model context artwork identity does not match Generation Run provenance."
            )
        }

        guard strategy.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement Strategy run identity does not match Generation Run identity."
            )
        }

        guard strategy.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement Strategy configuration identity does not match Generation Run configuration."
            )
        }

        guard strategy.constructionPassIdentity == regionContext.constructionPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement Strategy does not preserve Region Model pass lineage."
            )
        }

        guard primary.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement Primary Geometry Refinement run identity does not match Generation Run identity."
            )
        }

        guard primary.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement Primary Geometry Refinement configuration identity does not match Generation Run configuration."
            )
        }

        guard primary.constructionPassIdentity == regionContext.constructionPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement Primary Geometry Refinement does not preserve Region Model pass lineage."
            )
        }

        guard primary.refinementPassIdentity == strategy.refinementPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement Primary Geometry Refinement refinement pass does not match Geometry Refinement Strategy refinement pass."
            )
        }

        guard strategy.refinementPassIdentity == refinementContext.refinementPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement Strategy refinement pass does not match decision collection refinement pass."
            )
        }

        guard refinementContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement decision context run identity does not match Generation Run identity."
            )
        }

        guard refinementContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard refinementContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard refinementContext.preservesRegionModelLineage(
            of: regionContext.constructionPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Secondary Geometry Refinement decision context does not preserve Region Model pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .missingRequiredFacet,
                    detail: "Secondary Geometry Refinement requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard regionContext.sourceIdentity == runSource,
                  regionContext.sourceIdentity == modelSource,
                  strategy.sourceIdentity == regionContext.sourceIdentity,
                  primary.sourceIdentity == regionContext.sourceIdentity,
                  refinementContext.sourceIdentity == regionContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .ownershipViolation,
                    detail: "Secondary Geometry Refinement Source Identity does not match run, Canonical Artwork Model, Strategy, Primary Geometry Refinement, or decision context."
                )
            }
        }

        if requiresNonEmptyPrimaryRefinement, primary.isEmpty {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Secondary Geometry Refinement requires non-empty Primary Geometry Refinement."
            )
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Secondary Geometry Refinement requires non-empty Geometry Refinement Strategy."
            )
        }

        if requiresNonEmptyRegionModel, regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Secondary Geometry Refinement requires non-empty Region Model."
            )
        }

        if requiresSecondaryRegionModelSupport {
            let hasSecondarySupport = regionModel.orderedDecisions.contains {
                GenerationEngine3SecondaryGeometryRefinementDecision.isSecondaryConstructionCategory($0.category)
            }
            guard hasSecondarySupport else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Secondary Geometry Refinement requires Region Model structuralRelationship or boundaryParticipation support."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Secondary Geometry Refinement Decision proposals
    /// from Primary + Strategy + Region Model.
    ///
    /// Uses Primary Geometry Refinement, Geometry Refinement Strategy Decisions, and
    /// Region Model lineage only. Does not invent upstream content or assemble
    /// Refined Geometry.
    func proposals(
        from primary: GenerationEngine3PrimaryGeometryRefinement,
        strategy: GenerationEngine3GeometryRefinementStrategy,
        regionModel: GenerationEngine3RegionModel
    ) throws -> [GenerationEngine3SecondaryGeometryRefinementDecisionProposal] {
        let constructionByIdentifier = Dictionary(
            uniqueKeysWithValues: regionModel.orderedDecisions.map { ($0.identifier, $0) }
        )
        var proposals: [GenerationEngine3SecondaryGeometryRefinementDecisionProposal] = []

        for kind in kinds {
            switch kind {
            case .secondaryBoundaryQuality:
                for strategyDecision in strategy.strategyDecisions {
                    guard let construction = constructionDecision(
                        for: strategyDecision,
                        in: constructionByIdentifier
                    ),
                    GenerationEngine3SecondaryGeometryRefinementDecision.isSecondaryConstructionCategory(
                        construction.category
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
                            kind: .secondaryBoundaryQuality,
                            token: construction.category.rawValue,
                            strategyDecision: strategyDecision,
                            constructionDecision: construction,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryGeometryOrdering:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .refinementSequencing
                        || strategyDecision.kind == .refinementOrder
                    else { continue }
                    guard let construction = constructionDecision(
                        for: strategyDecision,
                        in: constructionByIdentifier
                    ),
                    GenerationEngine3SecondaryGeometryRefinementDecision.isSecondaryConstructionCategory(
                        construction.category
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryGeometryOrdering,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .secondaryGeometryOrdering,
                            token: construction.category.rawValue,
                            strategyDecision: strategyDecision,
                            constructionDecision: construction,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryGeometryPriority:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .refinementPriority else { continue }
                    guard let construction = constructionDecision(
                        for: strategyDecision,
                        in: constructionByIdentifier
                    ),
                    GenerationEngine3SecondaryGeometryRefinementDecision.isSecondaryConstructionCategory(
                        construction.category
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryGeometryPriority,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .secondaryGeometryPriority,
                            token: construction.category.rawValue,
                            strategyDecision: strategyDecision,
                            constructionDecision: construction,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryGeometryReadiness:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .refinedGeometryReadiness else { continue }
                    guard let construction = constructionDecision(
                        for: strategyDecision,
                        in: constructionByIdentifier
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryGeometryReadiness,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .secondaryGeometryReadiness,
                            token: "readiness",
                            strategyDecision: strategyDecision,
                            constructionDecision: construction,
                            primaryDecision: primaryAnchor
                        )
                    )
                }

            case .secondaryRefinementConfidence:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .refinementConfidence else { continue }
                    guard let construction = constructionDecision(
                        for: strategyDecision,
                        in: constructionByIdentifier
                    )
                    else { continue }
                    guard let primaryAnchor = primaryLineageAnchor(
                        for: strategyDecision,
                        preferredPrimaryKind: .primaryRefinementConfidence,
                        primary: primary
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .secondaryRefinementConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            constructionDecision: construction,
                            primaryDecision: primaryAnchor
                        )
                    )
                }
            }
        }

        if requiresNonEmptySecondaryDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Secondary Geometry Refinement requires at least one strategy-supported Secondary Geometry Refinement Decision."
            )
        }

        return proposals
    }

    // MARK: - Private

    private func constructionDecision(
        for strategyDecision: GenerationEngine3GeometryRefinementStrategyDecision,
        in constructionByIdentifier: [GenerationEngine3RegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecision]
    ) -> GenerationEngine3RegionConstructionDecision? {
        guard let constructionID = strategyDecision.sourceRegionConstructionDecisionIdentifier else {
            return nil
        }
        return constructionByIdentifier[constructionID]
    }

    /// Deterministic Primary Geometry Refinement lineage anchor for a Strategy Decision.
    ///
    /// Prefers a primary decision sharing the same Strategy Decision identity,
    /// then a preferred primary kind, then primary readiness, then the first
    /// primary decision.
    private func primaryLineageAnchor(
        for strategyDecision: GenerationEngine3GeometryRefinementStrategyDecision,
        preferredPrimaryKind: GenerationEngine3PrimaryGeometryRefinementKind?,
        primary: GenerationEngine3PrimaryGeometryRefinement
    ) -> GenerationEngine3PrimaryGeometryRefinementDecision? {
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
            $0.kind == .primaryGeometryReadiness
        }) {
            return readiness
        }

        return primary.primaryDecisions.first
    }

    private func proposal(
        kind: GenerationEngine3SecondaryGeometryRefinementKind,
        token: String,
        strategyDecision: GenerationEngine3GeometryRefinementStrategyDecision,
        constructionDecision: GenerationEngine3RegionConstructionDecision,
        primaryDecision: GenerationEngine3PrimaryGeometryRefinementDecision
    ) throws -> GenerationEngine3SecondaryGeometryRefinementDecisionProposal {
        let category = try GenerationEngine3SecondaryGeometryRefinementDecision.category(
            for: kind,
            constructionCategory: constructionDecision.category
        )

        return GenerationEngine3SecondaryGeometryRefinementDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "secondaryGeometryRefinement.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: strategyDecision.confidence,
            descriptor: "secondaryGeometryRefinement.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourceRegionConstructionDecisionIdentifier: constructionDecision.identifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier,
            sourcePrimaryDecisionIdentifier: primaryDecision.identifier
        )
    }
}
