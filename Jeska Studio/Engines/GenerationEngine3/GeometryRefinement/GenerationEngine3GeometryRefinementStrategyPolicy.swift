//
//  GenerationEngine3GeometryRefinementStrategyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Geometry Refinement Strategy policy.
//
//  Declares how a Region Model becomes Geometry Refinement Strategy Decisions.
//  Does not perform primary/secondary refinement, evaluate paintability,
//  assemble Refined Geometry, or perform generation.
//

import Foundation

/// Deterministic proposal for one Geometry Refinement Strategy Decision before recording.
///
/// Proposal material only — not primary geometry refinement and not Refined Geometry Assembly.
nonisolated struct GenerationEngine3GeometryRefinementStrategyDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3GeometryRefinementStrategyKind
    let identifier: GenerationEngine3GeometryRefinementDecisionIdentifier
    let category: GenerationEngine3GeometryRefinementDecisionCategory
    let confidence: GenerationEngine3GeometryRefinementConfidence
    let descriptor: String
    let sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier

    init(
        kind: GenerationEngine3GeometryRefinementStrategyKind,
        identifier: GenerationEngine3GeometryRefinementDecisionIdentifier,
        category: GenerationEngine3GeometryRefinementDecisionCategory,
        confidence: GenerationEngine3GeometryRefinementConfidence,
        descriptor: String,
        sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceRegionConstructionDecisionIdentifier = sourceRegionConstructionDecisionIdentifier
    }
}

/// Deterministic Geometry Refinement Strategy posture for Geometry Refinement.
///
/// Same Region Model, Region Construction Confidence, run binding, configuration,
/// and policy produce the same geometry refinement strategy decision proposals. Reads
/// Region Model only — not Artwork Representation, Artwork Plan, Artistic Intent,
/// Visual Evidence, or Paintability Findings.
nonisolated struct GenerationEngine3GeometryRefinementStrategyPolicy: Sendable, Hashable, Codable {
    /// Geometry Refinement Strategy kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3GeometryRefinementStrategyKind]

    /// When true, at least one Geometry Refinement Strategy Decision must be proposed.
    let requiresNonEmptyRefinementDecisions: Bool

    /// When true, Region Model must contain at least one Region Construction Decision.
    let requiresNonEmptyRegionModel: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Region Model Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, Region Construction Confidence must be strong or moderate.
    let requiresSufficientConstructionConfidence: Bool

    /// When true, Region Construction State must be `.refinementReady`.
    let requiresRefinementReadyRegionModel: Bool

    /// Default policy producing the full Geometry Refinement Strategy kind catalogue.
    static let `default` = GenerationEngine3GeometryRefinementStrategyPolicy(
        kinds: GenerationEngine3GeometryRefinementStrategyKind.allCases,
        requiresNonEmptyRefinementDecisions: true,
        requiresNonEmptyRegionModel: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresSufficientConstructionConfidence: true,
        requiresRefinementReadyRegionModel: true
    )

    init(
        kinds: [GenerationEngine3GeometryRefinementStrategyKind],
        requiresNonEmptyRefinementDecisions: Bool = true,
        requiresNonEmptyRegionModel: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresSufficientConstructionConfidence: Bool = true,
        requiresRefinementReadyRegionModel: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyRefinementDecisions = requiresNonEmptyRefinementDecisions
        self.requiresNonEmptyRegionModel = requiresNonEmptyRegionModel
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresSufficientConstructionConfidence = requiresSufficientConstructionConfidence
        self.requiresRefinementReadyRegionModel = requiresRefinementReadyRegionModel
    }

    /// Evaluates whether Geometry Refinement Strategy may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        regionModel: GenerationEngine3RegionModel,
        refinementContext: GenerationEngine3GeometryRefinementDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement Strategy policy declares no geometry refinement strategy kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement Strategy policy declares duplicate geometry refinement strategy kinds."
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
                    detail: "Geometry Refinement Strategy requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let regionContext = regionModel.context

        guard regionContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Geometry Refinement Strategy Region Model context run identity does not match Generation Run identity."
            )
        }

        guard regionContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Geometry Refinement Strategy Region Model context configuration identity does not match Generation Run configuration."
            )
        }

        guard regionContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Geometry Refinement Strategy Region Model context artwork identity does not match Generation Run provenance."
            )
        }

        guard refinementContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Geometry Refinement Strategy decision context run identity does not match Generation Run identity."
            )
        }

        guard refinementContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Geometry Refinement Strategy decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard refinementContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Geometry Refinement Strategy decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard refinementContext.preservesRegionModelLineage(
            of: regionContext.constructionPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Geometry Refinement Strategy decision context does not preserve Region Model pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .missingRequiredFacet,
                    detail: "Geometry Refinement Strategy requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard regionContext.sourceIdentity == runSource,
                  regionContext.sourceIdentity == modelSource,
                  refinementContext.sourceIdentity == regionContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .ownershipViolation,
                    detail: "Geometry Refinement Strategy Source Identity does not match run, Canonical Artwork Model, or decision context."
                )
            }
        }

        if requiresNonEmptyRegionModel, regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement Strategy requires non-empty Region Model."
            )
        }

        if requiresSufficientConstructionConfidence {
            switch regionModel.constructionConfidence {
            case .strong, .moderate:
                break
            case .weak, .ambiguous, .conflicting:
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Geometry Refinement Strategy requires sufficient Region Construction Confidence; found \(regionModel.constructionConfidence.rawValue)."
                )
            }
        }

        if requiresRefinementReadyRegionModel {
            guard regionModel.constructionState == .refinementReady else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Geometry Refinement Strategy requires refinement-ready Region Model; found \(regionModel.constructionState.rawValue)."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Geometry Refinement Strategy Decision proposals from `regionModel`.
    ///
    /// Uses Region Model decisions and groups only. Does not invent Region Model
    /// content, refine geometry, or assemble Refined Geometry.
    func proposals(
        from regionModel: GenerationEngine3RegionModel
    ) throws -> [GenerationEngine3GeometryRefinementStrategyDecisionProposal] {
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3GeometryRefinementStrategyDecisionProposal] = []

        // Emit kinds in policy kind order for deterministic proposal shape.
        for kind in kinds {
            guard enabledKinds.contains(kind) else { continue }

            switch kind {
            case .refinementSequencing:
                for unit in Self.sequencingUnits(from: regionModel) {
                    proposals.append(
                        proposal(
                            kind: .refinementSequencing,
                            token: unit.token,
                            constructionDecision: unit.anchor
                        )
                    )
                }

            case .refinementPriority:
                for decision in regionModel.orderedDecisions {
                    proposals.append(
                        proposal(
                            kind: .refinementPriority,
                            token: decision.category.rawValue,
                            constructionDecision: decision
                        )
                    )
                }

            case .refinementOrder:
                for unit in Self.sequencingUnits(from: regionModel) {
                    proposals.append(
                        proposal(
                            kind: .refinementOrder,
                            token: unit.token,
                            constructionDecision: unit.anchor
                        )
                    )
                }

            case .refinedGeometryReadiness:
                guard let anchor = regionModel.orderedDecisions.first else { break }
                proposals.append(
                    proposal(
                        kind: .refinedGeometryReadiness,
                        token: Self.readinessToken(
                            for: regionModel.constructionConfidence,
                            constructionState: regionModel.constructionState
                        ),
                        constructionDecision: anchor,
                        confidence: Self.refinementConfidence(from: regionModel.constructionConfidence)
                    )
                )

            case .refinementConfidence:
                guard let anchor = regionModel.orderedDecisions.first else { break }
                proposals.append(
                    proposal(
                        kind: .refinementConfidence,
                        token: regionModel.constructionConfidence.rawValue,
                        constructionDecision: anchor,
                        confidence: Self.refinementConfidence(from: regionModel.constructionConfidence)
                    )
                )
            }
        }

        if requiresNonEmptyRefinementDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement Strategy requires at least one Region Model–supported Geometry Refinement Strategy Decision."
            )
        }

        return proposals
    }

    // MARK: - Mapping

    /// Maps Region Construction Confidence onto Geometry Refinement Confidence without upgrade.
    static func refinementConfidence(
        from constructionConfidence: GenerationEngine3RegionConstructionConfidence
    ) -> GenerationEngine3GeometryRefinementConfidence {
        switch constructionConfidence {
        case .strong: return .strong
        case .moderate: return .moderate
        case .weak: return .weak
        case .ambiguous: return .ambiguous
        case .conflicting: return .conflicting
        }
    }

    /// Deterministic readiness token derived from Region Construction Confidence and State.
    static func readinessToken(
        for constructionConfidence: GenerationEngine3RegionConstructionConfidence,
        constructionState: GenerationEngine3RegionConstructionState
    ) -> String {
        switch constructionState {
        case .refinementReady:
            switch constructionConfidence {
            case .strong, .moderate:
                return "evaluationReady"
            case .weak:
                return "coherent"
            case .ambiguous, .conflicting:
                return "incomplete"
            }
        case .coherent:
            return "coherent"
        case .incomplete, .invalidated:
            return "incomplete"
        }
    }

    // MARK: - Private

    private struct SequencingUnit {
        let token: String
        let anchor: GenerationEngine3RegionConstructionDecision
    }

    /// Deterministic sequencing / order units from Region Model groups, or
    /// ordered decisions when groups are absent (flat Region Model).
    private static func sequencingUnits(
        from regionModel: GenerationEngine3RegionModel
    ) -> [SequencingUnit] {
        if !regionModel.groups.isEmpty {
            return regionModel.groups.compactMap { group in
                guard let anchor = group.decisions.first else { return nil }
                return SequencingUnit(token: group.kind.rawValue, anchor: anchor)
            }
        }

        return regionModel.orderedDecisions.map { decision in
            SequencingUnit(token: decision.category.rawValue, anchor: decision)
        }
    }

    private func proposal(
        kind: GenerationEngine3GeometryRefinementStrategyKind,
        token: String,
        constructionDecision: GenerationEngine3RegionConstructionDecision,
        confidence: GenerationEngine3GeometryRefinementConfidence? = nil
    ) -> GenerationEngine3GeometryRefinementStrategyDecisionProposal {
        let resolvedConfidence = confidence
            ?? Self.refinementConfidence(from: constructionDecision.confidence)

        return GenerationEngine3GeometryRefinementStrategyDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "geometryRefinementStrategy.\(kind.rawValue).\(token).\(constructionDecision.ordinal).\(constructionDecision.descriptor)"
            ),
            category: GenerationEngine3GeometryRefinementStrategyDecision.category(for: kind),
            confidence: resolvedConfidence,
            descriptor: "geometryRefinementStrategy.\(kind.rawValue):\(token):\(constructionDecision.descriptor)",
            sourceRegionConstructionDecisionIdentifier: constructionDecision.identifier
        )
    }
}
