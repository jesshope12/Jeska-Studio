//
//  GenerationEngine3PaintabilityEvaluationAssemblyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Paintability Evaluation Assembly policy.
//
//  Declares how Strategy, Primary, and Secondary Paintability Evaluation records
//  are consolidated into one coherent Paintability Evaluation. Does not create
//  Paintability Evaluation Decisions, evaluate paintability, reinterpret decisions,
//  repair geometry, validate quality, annotate, publish, or advance Canonical
//  Artwork Model lifecycle.
//

import Foundation

/// Deterministic Paintability Evaluation Assembly posture.
///
/// Same Strategy, Primary, Secondary, Refined Geometry, decision collection,
/// run binding, configuration, and policy produce the same organised
/// Paintability Evaluation. Reads Paintability Evaluation Representation
/// Framework records and completed subsystem outputs only.
nonisolated struct GenerationEngine3PaintabilityEvaluationAssemblyPolicy: Sendable, Hashable, Codable {
    /// Assembly lineage kinds consolidated into groups, in deterministic assembly order.
    let includedLineages: [GenerationEngine3PaintabilityEvaluationAssemblyLineageKind]

    /// Assembly lineage kinds that must contribute at least one decision.
    let requiredLineages: [GenerationEngine3PaintabilityEvaluationAssemblyLineageKind]

    /// When true, the Paintability Evaluation Decision Collection must contain decisions.
    let requiresNonEmptyCollection: Bool

    /// When true, Strategy / Primary / Secondary durable records must be non-empty.
    let requiresNonEmptySubsystemOutputs: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, Refined Geometry must be `.evaluationReady`.
    let requiresEvaluationReadyRefinedGeometry: Bool

    /// Default policy consolidating Strategy, Primary, and Secondary Paintability Evaluation.
    static let `default` = GenerationEngine3PaintabilityEvaluationAssemblyPolicy(
        includedLineages: GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.paintabilityEvaluationDomainLineages,
        requiredLineages: GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.paintabilityEvaluationDomainLineages,
        requiresNonEmptyCollection: true,
        requiresNonEmptySubsystemOutputs: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresEvaluationReadyRefinedGeometry: true
    )

    init(
        includedLineages: [GenerationEngine3PaintabilityEvaluationAssemblyLineageKind],
        requiredLineages: [GenerationEngine3PaintabilityEvaluationAssemblyLineageKind] = [],
        requiresNonEmptyCollection: Bool = true,
        requiresNonEmptySubsystemOutputs: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresEvaluationReadyRefinedGeometry: Bool = true
    ) {
        self.includedLineages = includedLineages
        self.requiredLineages = requiredLineages
        self.requiresNonEmptyCollection = requiresNonEmptyCollection
        self.requiresNonEmptySubsystemOutputs = requiresNonEmptySubsystemOutputs
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
    }

    /// Evaluates whether Paintability Evaluation assembly may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collection, subsystem outputs, Refined Geometry, or CAM.
    func evaluateEligibility(
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        secondary: GenerationEngine3SecondaryPaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        collection: GenerationEngine3PaintabilityEvaluationDecisionCollection,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if includedLineages.isEmpty {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation assembly policy declares no lineages to consolidate."
            )
        }

        let uniqueIncluded = Set(includedLineages)
        if uniqueIncluded.count != includedLineages.count {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation assembly policy declares duplicate included lineages."
            )
        }

        for required in requiredLineages {
            guard uniqueIncluded.contains(required) else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly required lineage \(required.rawValue) is not included for consolidation."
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
                    domain: .paintabilityEvaluation,
                    kind: .missingRequiredFacet,
                    detail: "Paintability Evaluation assembly requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let context = collection.context
        let geometryContext = refinedGeometry.context

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation assembly context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation assembly context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation assembly context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .missingRequiredFacet,
                    detail: "Paintability Evaluation assembly requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard context.sourceIdentity == runSource,
                  context.sourceIdentity == modelSource
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .ownershipViolation,
                    detail: "Paintability Evaluation assembly Source Identity does not match run or Canonical Artwork Model."
                )
            }
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly requires evaluationReady Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }
        }

        if refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation assembly requires non-empty authoritative Refined Geometry."
            )
        }

        guard geometryContext.runIdentity == run.runIdentity,
              geometryContext.configurationIdentity == run.configuration.identity,
              geometryContext.artworkIdentity == run.provenance.artworkIdentity,
              geometryContext.constructionPassIdentity == context.constructionPassIdentity,
              geometryContext.refinementPassIdentity == context.refinementPassIdentity,
              geometryContext.sourceIdentity == context.sourceIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation assembly Refined Geometry identity does not match evaluation context."
            )
        }

        if let error = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationAssembly.eligibility.identity",
            {
                Self.validateSubsystemIdentity(
                    strategy: strategy,
                    primary: primary,
                    secondary: secondary,
                    refinedGeometry: refinedGeometry,
                    context: context,
                    against: run
                )
            }
        ) {
            return error
        }

        if requiresNonEmptySubsystemOutputs {
            if strategy.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly requires a complete non-empty Paintability Evaluation Strategy."
                )
            }
            if primary.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly requires a complete non-empty Primary Paintability Evaluation."
                )
            }
            if secondary.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly requires a complete non-empty Secondary Paintability Evaluation."
                )
            }
        }

        if requiresNonEmptyCollection, collection.isEmpty {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation assembly requires a non-empty Paintability Evaluation Decision Collection."
            )
        }

        if let error = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationAssembly.eligibility.descriptorLineage",
            {
                Self.validateDescriptorLineage(
                    strategy: strategy,
                    primary: primary,
                    secondary: secondary
                )
            }
        ) {
            return error
        }

        if let error = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationAssembly.eligibility.collectionDescriptorLineage",
            {
                Self.validateDecisionDescriptorLineage(collection: collection)
            }
        ) {
            return error
        }

        for required in requiredLineages {
            let members = collection.ordered.filter {
                GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying($0) == required
            }
            if members.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly requires Paintability Evaluation Decisions in lineage \(required.rawValue)."
                )
            }
        }

        if let error = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationAssembly.eligibility.collectionMatch",
            {
                Self.validateCollectionMatchesSubsystemOutputs(
                    strategy: strategy,
                    primary: primary,
                    secondary: secondary,
                    collection: collection
                )
            }
        ) {
            return error
        }

        if let error = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationAssembly.eligibility.confidence",
            {
                Self.validateConfidence(
                    strategy: strategy,
                    primary: primary,
                    secondary: secondary,
                    refinedGeometry: refinedGeometry
                )
            }
        ) {
            return error
        }

        return nil
    }

    /// Consolidates Strategy, Primary, and Secondary evidence into deterministic
    /// assembly lineage groups and authoritative Paintability Evaluation.
    ///
    /// Uses existing decision records only. Does not create Paintability Evaluation
    /// Decisions. Empty included lineages are omitted. Never overwrites Primary
    /// or Secondary decision bodies.
    func organise(
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        secondary: GenerationEngine3SecondaryPaintabilityEvaluation,
        collection: GenerationEngine3PaintabilityEvaluationDecisionCollection
    ) throws -> (
        evaluation: GenerationEngine3PaintabilityEvaluation,
        lineageGroups: [GenerationEngine3PaintabilityEvaluationAssemblyLineageGroup]
    ) {
        // Deterministic consolidation order: Strategy → Primary → Secondary.
        // Decisions are taken from durable subsystem outputs and validated against
        // the shared collection — assembly does not invent or rewrite decisions.
        let consolidatedDecisions =
            strategy.decisions + primary.decisions + secondary.decisions

        let lineageGroups = try GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationAssembly.organise.lineageGroups"
        ) {
            try Self.organiseLineages(
                decisions: consolidatedDecisions,
                includedLineages: includedLineages
            )
        }

        let orderedFromGroups = lineageGroups.flatMap(\.decisions)
        guard orderedFromGroups.map(\.identifier) == consolidatedDecisions.map(\.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation assembly consolidation order diverged from Strategy → Primary → Secondary ordering."
            )
        }

        // Body-equality by identifier is the same check as collectionMatch
        // (`validateCollectionMatchesSubsystemOutputs`). collectionMatch also
        // proves uniqueness, set equality, and Strategy → Primary → Secondary
        // order. The two operations are not identical, so organise keeps this
        // independent fail-closed reconciliation when called without eligibility.
        // Identifier lookup uses the collection index; this is not a second
        // linear scan.
        try GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationAssembly.organise.collectionReconcile"
        ) {
            for decision in consolidatedDecisions {
                guard let collected = collection.decision(for: decision.identifier),
                      collected == decision
                else {
                    throw GenerationEngine3ContractError(
                        domain: .paintabilityEvaluation,
                        kind: .contractUnmet,
                        detail: "Paintability Evaluation assembly could not reconcile consolidated decision with the shared decision collection."
                    )
                }
            }
        }

        let confidence = try Self.evaluationConfidence(from: consolidatedDecisions)
        let state = Self.evaluationState(from: confidence)

        var consolidatedCollection = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: collection.context
        )
        try GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationAssembly.organise.appendCollection"
        ) {
            for decision in consolidatedDecisions {
                try consolidatedCollection.append(decision)
            }
        }

        let evaluation = try GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationAssembly.organise.evaluationInit"
        ) {
            try GenerationEngine3PaintabilityEvaluation(
                context: collection.context,
                decisions: consolidatedCollection,
                evaluationConfidence: confidence,
                evaluationState: state
            )
        }

        return (evaluation, lineageGroups)
    }

    /// Organises decisions into deterministic assembly lineage groups without creating decisions.
    ///
    /// Empty included lineages are omitted. Unclassifiable decisions fail closed.
    static func organiseLineages(
        decisions: [GenerationEngine3PaintabilityEvaluationDecision],
        includedLineages: [GenerationEngine3PaintabilityEvaluationAssemblyLineageKind]
    ) throws -> [GenerationEngine3PaintabilityEvaluationAssemblyLineageGroup] {
        for decision in decisions {
            guard GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying(decision) != nil else {
                throw GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly organisation could not classify Paintability Evaluation Decision descriptor lineage into an assembly lineage group."
                )
            }
        }

        var groups: [GenerationEngine3PaintabilityEvaluationAssemblyLineageGroup] = []
        for kind in includedLineages {
            let members = decisions.filter {
                GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying($0) == kind
            }
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3PaintabilityEvaluationAssemblyLineageGroup(
                kind: kind,
                decisions: members
            )
            groups.append(group)
        }
        return groups
    }

    // MARK: - Confidence / State

    /// Derives aggregate Paintability Evaluation Confidence as the weakest decision confidence.
    ///
    /// Fail-closed when decisions are empty. Does not modify Geometry Refinement
    /// Confidence or Region Construction Confidence. Never upgrades confidence.
    static func evaluationConfidence(
        from decisions: [GenerationEngine3PaintabilityEvaluationDecision]
    ) throws -> GenerationEngine3PaintabilityEvaluationConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation assembly cannot derive Paintability Evaluation Confidence from an empty decision set."
            )
        }

        return decisions.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    /// Derives Paintability Evaluation State from aggregate Paintability Evaluation Confidence.
    ///
    /// Strong / moderate confidence advances domain readiness to `validationReady`.
    /// Assembly owns this transition; earlier Paintability Evaluation subsystems must not.
    static func evaluationState(
        from confidence: GenerationEngine3PaintabilityEvaluationConfidence
    ) -> GenerationEngine3PaintabilityEvaluationState {
        switch confidence {
        case .strong, .moderate:
            return .validationReady
        case .weak:
            return .coherent
        case .ambiguous, .conflicting:
            return .incomplete
        }
    }

    // MARK: - Private validation

    private static func validateSubsystemIdentity(
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        secondary: GenerationEngine3SecondaryPaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        context: GenerationEngine3PaintabilityEvaluationDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        let geometryContext = refinedGeometry.context

        guard strategy.runIdentity == run.runIdentity,
              primary.runIdentity == run.runIdentity,
              secondary.runIdentity == run.runIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation assembly subsystem run identities do not match Generation Run identity."
            )
        }

        guard strategy.configurationIdentity == run.configuration.identity,
              primary.configurationIdentity == run.configuration.identity,
              secondary.configurationIdentity == run.configuration.identity
        else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation assembly subsystem configuration identities do not match Generation Run configuration."
            )
        }

        guard strategy.sourceIdentity == context.sourceIdentity,
              primary.sourceIdentity == context.sourceIdentity,
              secondary.sourceIdentity == context.sourceIdentity,
              strategy.sourceIdentity == geometryContext.sourceIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation assembly Source Identity mismatch across Strategy, Primary, Secondary, and Refined Geometry."
            )
        }

        guard strategy.constructionPassIdentity == context.constructionPassIdentity,
              primary.constructionPassIdentity == context.constructionPassIdentity,
              secondary.constructionPassIdentity == context.constructionPassIdentity,
              strategy.constructionPassIdentity == geometryContext.constructionPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation assembly Region Construction pass lineage mismatch."
            )
        }

        guard strategy.refinementPassIdentity == context.refinementPassIdentity,
              primary.refinementPassIdentity == context.refinementPassIdentity,
              secondary.refinementPassIdentity == context.refinementPassIdentity,
              strategy.refinementPassIdentity == geometryContext.refinementPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation assembly Refined Geometry pass identity mismatch across Strategy, Primary, Secondary, and Refined Geometry."
            )
        }

        guard strategy.evaluationPassIdentity == context.evaluationPassIdentity,
              primary.evaluationPassIdentity == context.evaluationPassIdentity,
              secondary.evaluationPassIdentity == context.evaluationPassIdentity,
              strategy.evaluationPassIdentity == primary.evaluationPassIdentity,
              primary.evaluationPassIdentity == secondary.evaluationPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation assembly evaluation pass identity mismatch across Strategy, Primary, Secondary, and decision collection."
            )
        }

        guard strategy.refinementConfidence == refinedGeometry.refinementConfidence,
              primary.refinementConfidence == refinedGeometry.refinementConfidence,
              secondary.refinementConfidence == refinedGeometry.refinementConfidence,
              strategy.refinementState == refinedGeometry.refinementState,
              primary.refinementState == refinedGeometry.refinementState,
              secondary.refinementState == refinedGeometry.refinementState
        else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation assembly Geometry Refinement provenance mismatch across Strategy, Primary, Secondary, and Refined Geometry."
            )
        }

        guard secondary.primaryEvaluationConfidence == primary.evaluationConfidence else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation assembly Secondary primaryEvaluationConfidence does not match Primary evaluationConfidence."
            )
        }

        return nil
    }

    private static func validateDescriptorLineage(
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        secondary: GenerationEngine3SecondaryPaintabilityEvaluation
    ) -> GenerationEngine3ContractError? {
        for decision in strategy.decisions {
            guard GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying(decision)
                    == .paintabilityEvaluationStrategy
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly Strategy decision descriptor lineage is incomplete or mismatched."
                )
            }
        }

        for decision in primary.decisions {
            guard GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying(decision)
                    == .primaryPaintabilityEvaluation
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly Primary decision descriptor lineage is incomplete or mismatched."
                )
            }
        }

        for decision in secondary.decisions {
            guard GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying(decision)
                    == .secondaryPaintabilityEvaluation
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly Secondary decision descriptor lineage is incomplete or mismatched."
                )
            }
        }

        return nil
    }

    private static func validateDecisionDescriptorLineage(
        collection: GenerationEngine3PaintabilityEvaluationDecisionCollection
    ) -> GenerationEngine3ContractError? {
        for decision in collection.ordered {
            guard GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying(decision) != nil else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly could not classify Paintability Evaluation Decision descriptor lineage into an assembly lineage group."
                )
            }
        }
        return nil
    }

    private static func validateCollectionMatchesSubsystemOutputs(
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        secondary: GenerationEngine3SecondaryPaintabilityEvaluation,
        collection: GenerationEngine3PaintabilityEvaluationDecisionCollection
    ) -> GenerationEngine3ContractError? {
        let expected = strategy.decisions + primary.decisions + secondary.decisions
        let expectedIDs = expected.map(\.identifier)
        let collectionIDs = collection.ordered.map(\.identifier)

        guard Set(expectedIDs).count == expectedIDs.count else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation assembly detected duplicate decision identifiers across Strategy, Primary, and Secondary outputs."
            )
        }

        guard Set(expectedIDs) == Set(collectionIDs) else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation assembly decision collection does not match Strategy, Primary, and Secondary decision sets."
            )
        }

        for decision in expected {
            guard let collected = collection.decision(for: decision.identifier),
                  collected == decision
            else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly decision body mismatch between subsystem output and shared collection."
                )
            }
        }

        // Collection order must already be Strategy → Primary → Secondary.
        guard collectionIDs == expectedIDs else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation assembly decision collection order does not match Strategy → Primary → Secondary consolidation order."
            )
        }

        return nil
    }

    private static func validateConfidence(
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        secondary: GenerationEngine3SecondaryPaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry
    ) -> GenerationEngine3ContractError? {
        // Geometry Refinement Confidence must remain unchanged across assembly inputs.
        guard strategy.refinementConfidence == refinedGeometry.refinementConfidence,
              primary.refinementConfidence == refinedGeometry.refinementConfidence,
              secondary.refinementConfidence == refinedGeometry.refinementConfidence
        else {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation assembly invalid Geometry Refinement Confidence provenance."
            )
        }

        do {
            let primaryExpected = try GenerationEngine3PrimaryPaintabilityEvaluationPolicy.evaluationConfidence(
                from: primary.primaryDecisions
            )
            guard primary.evaluationConfidence == primaryExpected else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly invalid Primary Paintability Evaluation Confidence."
                )
            }

            let secondaryExpected = try GenerationEngine3SecondaryPaintabilityEvaluationPolicy.evaluationConfidence(
                from: secondary.secondaryDecisions
            )
            guard secondary.evaluationConfidence == secondaryExpected else {
                return GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .contractUnmet,
                    detail: "Paintability Evaluation assembly invalid Secondary Paintability Evaluation Confidence."
                )
            }
        } catch let error as GenerationEngine3ContractError {
            return error
        } catch {
            return GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation assembly confidence validation failed closed: \(error.localizedDescription)"
            )
        }

        return nil
    }

    /// Deterministic weakness order for Paintability Evaluation Confidence aggregation.
    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3PaintabilityEvaluationConfidence,
        _ rhs: GenerationEngine3PaintabilityEvaluationConfidence
    ) -> Bool {
        confidenceRank(lhs) > confidenceRank(rhs)
    }

    private static func confidenceRank(
        _ confidence: GenerationEngine3PaintabilityEvaluationConfidence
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
