//
//  GenerationEngine3PrimaryGeometryRefinementPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Primary Geometry Refinement policy.
//
//  Declares how Geometry Refinement Strategy becomes Primary Geometry
//  Refinement Decisions. Does not perform secondary refinement, assemble
//  Refined Geometry, evaluate paintability, or perform generation behaviour.
//

import Foundation

/// Deterministic proposal for one Primary Geometry Refinement Decision before recording.
///
/// Proposal material only — not Secondary Geometry Refinement and not Refined Geometry Assembly.
nonisolated struct GenerationEngine3PrimaryGeometryRefinementDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3PrimaryGeometryRefinementKind
    let identifier: GenerationEngine3GeometryRefinementDecisionIdentifier
    let category: GenerationEngine3GeometryRefinementDecisionCategory
    let confidence: GenerationEngine3GeometryRefinementConfidence
    let descriptor: String
    let sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier
    let sourceStrategyDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier

    init(
        kind: GenerationEngine3PrimaryGeometryRefinementKind,
        identifier: GenerationEngine3GeometryRefinementDecisionIdentifier,
        category: GenerationEngine3GeometryRefinementDecisionCategory,
        confidence: GenerationEngine3GeometryRefinementConfidence,
        descriptor: String,
        sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier,
        sourceStrategyDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceRegionConstructionDecisionIdentifier = sourceRegionConstructionDecisionIdentifier
        self.sourceStrategyDecisionIdentifier = sourceStrategyDecisionIdentifier
    }
}

/// Deterministic Primary Geometry Refinement posture for Geometry Refinement.
///
/// Same Geometry Refinement Strategy, Region Model, run binding, configuration,
/// and policy produce the same primary geometry refinement decision proposals.
/// Reads Geometry Refinement Strategy and Region Model only — not Artwork
/// Representation, Artwork Plan, Artistic Intent, Visual Evidence, Secondary
/// Geometry Refinement, or Paintability Findings.
nonisolated struct GenerationEngine3PrimaryGeometryRefinementPolicy: Sendable, Hashable, Codable {
    /// Primary Geometry Refinement kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3PrimaryGeometryRefinementKind]

    /// When true, at least one Primary Geometry Refinement Decision must be proposed.
    let requiresNonEmptyPrimaryDecisions: Bool

    /// When true, Geometry Refinement Strategy must contain at least one decision.
    let requiresNonEmptyStrategy: Bool

    /// When true, Region Model must contain at least one Region Construction Decision.
    let requiresNonEmptyRegionModel: Bool

    /// When true, Region Model must include regionIdentity decisions.
    let requiresPrimaryRegionModelSupport: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Region Model / Strategy Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy producing the full Primary Geometry Refinement kind catalogue.
    static let `default` = GenerationEngine3PrimaryGeometryRefinementPolicy(
        kinds: GenerationEngine3PrimaryGeometryRefinementKind.allCases,
        requiresNonEmptyPrimaryDecisions: true,
        requiresNonEmptyStrategy: true,
        requiresNonEmptyRegionModel: true,
        requiresPrimaryRegionModelSupport: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3PrimaryGeometryRefinementKind],
        requiresNonEmptyPrimaryDecisions: Bool = true,
        requiresNonEmptyStrategy: Bool = true,
        requiresNonEmptyRegionModel: Bool = true,
        requiresPrimaryRegionModelSupport: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyPrimaryDecisions = requiresNonEmptyPrimaryDecisions
        self.requiresNonEmptyStrategy = requiresNonEmptyStrategy
        self.requiresNonEmptyRegionModel = requiresNonEmptyRegionModel
        self.requiresPrimaryRegionModelSupport = requiresPrimaryRegionModelSupport
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether Primary Geometry Refinement may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        strategy: GenerationEngine3GeometryRefinementStrategy,
        regionModel: GenerationEngine3RegionModel,
        refinementContext: GenerationEngine3GeometryRefinementDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Primary Geometry Refinement policy declares no primary geometry refinement kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Primary Geometry Refinement policy declares duplicate primary geometry refinement kinds."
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
                    detail: "Primary Geometry Refinement requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let regionContext = regionModel.context

        guard regionContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Primary Geometry Refinement Region Model context run identity does not match Generation Run identity."
            )
        }

        guard regionContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Primary Geometry Refinement Region Model context configuration identity does not match Generation Run configuration."
            )
        }

        guard regionContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Primary Geometry Refinement Region Model context artwork identity does not match Generation Run provenance."
            )
        }

        guard strategy.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Primary Geometry Refinement Strategy run identity does not match Generation Run identity."
            )
        }

        guard strategy.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Primary Geometry Refinement Strategy configuration identity does not match Generation Run configuration."
            )
        }

        guard strategy.constructionPassIdentity == regionContext.constructionPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Primary Geometry Refinement Strategy does not preserve Region Model pass lineage."
            )
        }

        guard strategy.refinementPassIdentity == refinementContext.refinementPassIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Primary Geometry Refinement Strategy refinement pass does not match decision collection refinement pass."
            )
        }

        guard refinementContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Primary Geometry Refinement decision context run identity does not match Generation Run identity."
            )
        }

        guard refinementContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Primary Geometry Refinement decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard refinementContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Primary Geometry Refinement decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard refinementContext.preservesRegionModelLineage(
            of: regionContext.constructionPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Primary Geometry Refinement decision context does not preserve Region Model pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .missingRequiredFacet,
                    detail: "Primary Geometry Refinement requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard regionContext.sourceIdentity == runSource,
                  regionContext.sourceIdentity == modelSource,
                  strategy.sourceIdentity == regionContext.sourceIdentity,
                  refinementContext.sourceIdentity == regionContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .ownershipViolation,
                    detail: "Primary Geometry Refinement Source Identity does not match run, Canonical Artwork Model, Strategy, or decision context."
                )
            }
        }

        if requiresNonEmptyStrategy, strategy.isEmpty {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Primary Geometry Refinement requires non-empty Geometry Refinement Strategy."
            )
        }

        if requiresNonEmptyRegionModel, regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Primary Geometry Refinement requires non-empty Region Model."
            )
        }

        if requiresPrimaryRegionModelSupport {
            let hasPrimarySupport = regionModel.orderedDecisions.contains {
                GenerationEngine3PrimaryGeometryRefinementDecision.isPrimaryConstructionCategory($0.category)
            }
            guard hasPrimarySupport else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Primary Geometry Refinement requires Region Model regionIdentity support."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Primary Geometry Refinement Decision proposals from Strategy + Region Model.
    ///
    /// Uses Geometry Refinement Strategy Decisions and Region Model lineage only.
    /// Does not invent strategy content, perform secondary refinement, or assemble
    /// Refined Geometry.
    func proposals(
        from strategy: GenerationEngine3GeometryRefinementStrategy,
        regionModel: GenerationEngine3RegionModel
    ) throws -> [GenerationEngine3PrimaryGeometryRefinementDecisionProposal] {
        let constructionByIdentifier = Dictionary(
            uniqueKeysWithValues: regionModel.orderedDecisions.map { ($0.identifier, $0) }
        )
        var proposals: [GenerationEngine3PrimaryGeometryRefinementDecisionProposal] = []

        for kind in kinds {
            switch kind {
            case .primaryGeometryForm:
                for strategyDecision in strategy.strategyDecisions {
                    guard let construction = constructionDecision(
                        for: strategyDecision,
                        in: constructionByIdentifier
                    ),
                    GenerationEngine3PrimaryGeometryRefinementDecision.isPrimaryConstructionCategory(
                        construction.category
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .primaryGeometryForm,
                            token: construction.category.rawValue,
                            strategyDecision: strategyDecision,
                            constructionDecision: construction
                        )
                    )
                }

            case .primaryGeometryOrdering:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .refinementSequencing
                        || strategyDecision.kind == .refinementOrder
                    else { continue }
                    guard let construction = constructionDecision(
                        for: strategyDecision,
                        in: constructionByIdentifier
                    ),
                    GenerationEngine3PrimaryGeometryRefinementDecision.isPrimaryConstructionCategory(
                        construction.category
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .primaryGeometryOrdering,
                            token: construction.category.rawValue,
                            strategyDecision: strategyDecision,
                            constructionDecision: construction
                        )
                    )
                }

            case .primaryGeometryPriority:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .refinementPriority else { continue }
                    guard let construction = constructionDecision(
                        for: strategyDecision,
                        in: constructionByIdentifier
                    ),
                    GenerationEngine3PrimaryGeometryRefinementDecision.isPrimaryConstructionCategory(
                        construction.category
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .primaryGeometryPriority,
                            token: construction.category.rawValue,
                            strategyDecision: strategyDecision,
                            constructionDecision: construction
                        )
                    )
                }

            case .primaryGeometryReadiness:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .refinedGeometryReadiness else { continue }
                    guard let construction = constructionDecision(
                        for: strategyDecision,
                        in: constructionByIdentifier
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .primaryGeometryReadiness,
                            token: "readiness",
                            strategyDecision: strategyDecision,
                            constructionDecision: construction
                        )
                    )
                }

            case .primaryRefinementConfidence:
                for strategyDecision in strategy.strategyDecisions {
                    guard strategyDecision.kind == .refinementConfidence else { continue }
                    guard let construction = constructionDecision(
                        for: strategyDecision,
                        in: constructionByIdentifier
                    )
                    else { continue }

                    proposals.append(
                        try proposal(
                            kind: .primaryRefinementConfidence,
                            token: strategyDecision.confidence.rawValue,
                            strategyDecision: strategyDecision,
                            constructionDecision: construction
                        )
                    )
                }
            }
        }

        if requiresNonEmptyPrimaryDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Primary Geometry Refinement requires at least one strategy-supported Primary Geometry Refinement Decision."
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

    private func proposal(
        kind: GenerationEngine3PrimaryGeometryRefinementKind,
        token: String,
        strategyDecision: GenerationEngine3GeometryRefinementStrategyDecision,
        constructionDecision: GenerationEngine3RegionConstructionDecision
    ) throws -> GenerationEngine3PrimaryGeometryRefinementDecisionProposal {
        let category = try GenerationEngine3PrimaryGeometryRefinementDecision.category(
            for: kind,
            constructionCategory: constructionDecision.category
        )

        return GenerationEngine3PrimaryGeometryRefinementDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "primaryGeometryRefinement.\(kind.rawValue).\(token).\(strategyDecision.ordinal).\(strategyDecision.descriptor)"
            ),
            category: category,
            confidence: strategyDecision.confidence,
            descriptor: "primaryGeometryRefinement.\(kind.rawValue):\(token):\(strategyDecision.descriptor)",
            sourceRegionConstructionDecisionIdentifier: constructionDecision.identifier,
            sourceStrategyDecisionIdentifier: strategyDecision.identifier
        )
    }
}
