//
//  GenerationEngine3RefinedGeometryAssemblyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Refined Geometry Assembly policy.
//
//  Declares how Geometry Refinement Decision Collection records are consolidated
//  into one coherent Refined Geometry. Does not create Geometry Refinement
//  Decisions, write non-owned facets, refine geometry, evaluate paintability,
//  or advance Canonical Artwork Model lifecycle.
//

import Foundation

/// Deterministic Refined Geometry Assembly posture for Geometry Refinement.
///
/// Same Geometry Refinement Decision Collection, run binding, configuration,
/// and policy produce the same organised Refined Geometry. Reads Geometry
/// Refinement Representation Framework records only.
nonisolated struct GenerationEngine3RefinedGeometryAssemblyPolicy: Sendable, Hashable, Codable {
    /// Assembly lineage kinds consolidated into groups, in deterministic assembly order.
    let includedLineages: [GenerationEngine3RefinedGeometryAssemblyLineageKind]

    /// Assembly lineage kinds that must contribute at least one decision.
    let requiredLineages: [GenerationEngine3RefinedGeometryAssemblyLineageKind]

    /// When true, the Geometry Refinement Decision Collection must contain decisions.
    let requiresNonEmptyCollection: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy consolidating Geometry Refinement Strategy, Primary, and Secondary Geometry Refinement.
    static let `default` = GenerationEngine3RefinedGeometryAssemblyPolicy(
        includedLineages: GenerationEngine3RefinedGeometryAssemblyLineageKind.geometryRefinementDomainLineages,
        requiredLineages: GenerationEngine3RefinedGeometryAssemblyLineageKind.geometryRefinementDomainLineages,
        requiresNonEmptyCollection: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        includedLineages: [GenerationEngine3RefinedGeometryAssemblyLineageKind],
        requiredLineages: [GenerationEngine3RefinedGeometryAssemblyLineageKind] = [],
        requiresNonEmptyCollection: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.includedLineages = includedLineages
        self.requiredLineages = requiredLineages
        self.requiresNonEmptyCollection = requiresNonEmptyCollection
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether Refined Geometry assembly may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collection, or Canonical Artwork Model.
    func evaluateEligibility(
        collection: GenerationEngine3GeometryRefinementDecisionCollection,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if includedLineages.isEmpty {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Refined Geometry assembly policy declares no lineages to consolidate."
            )
        }

        let uniqueIncluded = Set(includedLineages)
        if uniqueIncluded.count != includedLineages.count {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Refined Geometry assembly policy declares duplicate included lineages."
            )
        }

        for required in requiredLineages {
            guard uniqueIncluded.contains(required) else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Refined Geometry assembly required lineage \(required.rawValue) is not included for consolidation."
                )
            }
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
                    detail: "Refined Geometry assembly requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let context = collection.context

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Refined Geometry assembly context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Refined Geometry assembly context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Refined Geometry assembly context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .missingRequiredFacet,
                    detail: "Refined Geometry assembly requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard context.sourceIdentity == runSource,
                  context.sourceIdentity == modelSource
            else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .ownershipViolation,
                    detail: "Refined Geometry assembly Source Identity does not match run or Canonical Artwork Model."
                )
            }
        }

        if requiresNonEmptyCollection, collection.isEmpty {
            return GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Refined Geometry assembly requires a non-empty Geometry Refinement Decision Collection."
            )
        }

        for decision in collection.ordered {
            guard GenerationEngine3RefinedGeometryAssemblyLineageKind.classifying(decision) != nil else {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Refined Geometry assembly could not classify Geometry Refinement Decision descriptor lineage into an assembly lineage group."
                )
            }
        }

        for required in requiredLineages {
            let members = collection.ordered.filter {
                GenerationEngine3RefinedGeometryAssemblyLineageKind.classifying($0) == required
            }
            if members.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Refined Geometry assembly requires Geometry Refinement Decisions in lineage \(required.rawValue)."
                )
            }
        }

        return nil
    }

    /// Consolidates `collection` into deterministic assembly lineage groups and Refined Geometry.
    ///
    /// Uses Geometry Refinement Representation Framework records only. Does not
    /// create Geometry Refinement Decisions. Empty included lineages are omitted.
    /// Never overwrites Primary outputs or discards Secondary outputs.
    func organise(
        collection: GenerationEngine3GeometryRefinementDecisionCollection
    ) throws -> (
        refinedGeometry: GenerationEngine3RefinedGeometry,
        lineageGroups: [GenerationEngine3RefinedGeometryAssemblyLineageGroup]
    ) {
        let lineageGroups = try Self.organiseLineages(
            decisions: collection.ordered,
            includedLineages: includedLineages
        )

        let consolidatedDecisions = lineageGroups.flatMap(\.decisions)
        let confidence = try Self.refinementConfidence(from: consolidatedDecisions)
        let state = Self.refinementState(from: confidence)

        var consolidatedCollection = GenerationEngine3GeometryRefinementDecisionCollection(
            context: collection.context
        )
        for decision in consolidatedDecisions {
            try consolidatedCollection.append(decision)
        }

        let refinedGeometry = try GenerationEngine3RefinedGeometry(
            context: collection.context,
            decisions: consolidatedCollection,
            refinementConfidence: confidence,
            refinementState: state
        )

        return (refinedGeometry, lineageGroups)
    }

    /// Organises decisions into deterministic assembly lineage groups without creating decisions.
    ///
    /// Empty included lineages are omitted. Unclassifiable decisions fail closed.
    static func organiseLineages(
        decisions: [GenerationEngine3GeometryRefinementDecision],
        includedLineages: [GenerationEngine3RefinedGeometryAssemblyLineageKind]
    ) throws -> [GenerationEngine3RefinedGeometryAssemblyLineageGroup] {
        for decision in decisions {
            guard GenerationEngine3RefinedGeometryAssemblyLineageKind.classifying(decision) != nil else {
                throw GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Refined Geometry assembly organisation could not classify Geometry Refinement Decision descriptor lineage into an assembly lineage group."
                )
            }
        }

        var groups: [GenerationEngine3RefinedGeometryAssemblyLineageGroup] = []
        for kind in includedLineages {
            let members = decisions.filter {
                GenerationEngine3RefinedGeometryAssemblyLineageKind.classifying($0) == kind
            }
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3RefinedGeometryAssemblyLineageGroup(
                kind: kind,
                decisions: members
            )
            groups.append(group)
        }
        return groups
    }

    // MARK: - Confidence / State

    /// Derives aggregate Geometry Refinement Confidence as the weakest decision confidence.
    ///
    /// Fail-closed when decisions are empty. Does not modify Region Construction
    /// Confidence or predict Paintability Confidence.
    static func refinementConfidence(
        from decisions: [GenerationEngine3GeometryRefinementDecision]
    ) throws -> GenerationEngine3GeometryRefinementConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Refined Geometry assembly cannot derive Geometry Refinement Confidence from an empty decision set."
            )
        }

        return decisions.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    /// Derives Geometry Refinement State from aggregate Geometry Refinement Confidence.
    ///
    /// Strong / moderate confidence advances domain readiness to `evaluationReady`.
    /// Assembly owns this transition; earlier Geometry Refinement subsystems must not.
    static func refinementState(
        from confidence: GenerationEngine3GeometryRefinementConfidence
    ) -> GenerationEngine3GeometryRefinementState {
        switch confidence {
        case .strong, .moderate:
            return .evaluationReady
        case .weak:
            return .coherent
        case .ambiguous, .conflicting:
            return .incomplete
        }
    }

    /// Deterministic weakness order for Geometry Refinement Confidence aggregation.
    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3GeometryRefinementConfidence,
        _ rhs: GenerationEngine3GeometryRefinementConfidence
    ) -> Bool {
        confidenceRank(lhs) > confidenceRank(rhs)
    }

    private static func confidenceRank(
        _ confidence: GenerationEngine3GeometryRefinementConfidence
    ) -> Int {
        switch confidence {
        case .strong: return 0
        case .moderate: return 1
        case .weak: return 2
        case .ambiguous: return 3
        case .conflicting: return 4
        }
    }
}
