//
//  GenerationEngine3QualityValidationAssemblyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Quality Validation Assembly policy.
//
//  Declares how Strategy, Primary, and Secondary Quality Validation records
//  are consolidated into one coherent Quality Validation. Does not create
//  Quality Validation Decisions, evaluate quality, reinterpret decisions,
//  repair upstream artefacts, plan annotation, decide publication, or advance
//  Canonical Artwork Model lifecycle.
//

import Foundation

/// Deterministic Quality Validation Assembly posture.
///
/// Same Strategy, Primary, Secondary, admitted authorities, decision collection,
/// run binding, configuration, and policy produce the same organised
/// Quality Validation. Reads Quality Validation Representation Framework
/// records and completed subsystem outputs only.
nonisolated struct GenerationEngine3QualityValidationAssemblyPolicy: Sendable, Hashable, Codable {
    /// Assembly lineage kinds consolidated into groups, in deterministic assembly order.
    let includedLineages: [GenerationEngine3QualityValidationAssemblyLineageKind]

    /// Assembly lineage kinds that must contribute at least one decision.
    let requiredLineages: [GenerationEngine3QualityValidationAssemblyLineageKind]

    /// When true, the Quality Validation Decision Collection must contain decisions.
    let requiresNonEmptyCollection: Bool

    /// When true, Strategy / Primary / Secondary durable records must be non-empty.
    let requiresNonEmptySubsystemOutputs: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, Paintability Evaluation must be `.validationReady`.
    let requiresValidationReadyPaintabilityEvaluation: Bool

    /// When true, Refined Geometry must be `.evaluationReady`.
    let requiresEvaluationReadyRefinedGeometry: Bool

    /// When true, Region Model must be `.refinementReady`.
    let requiresRefinementReadyRegionModel: Bool

    /// When true, Artwork Representation must be `.constructionReady`.
    let requiresConstructionReadyArtworkRepresentation: Bool

    /// Default policy consolidating Strategy, Primary, and Secondary Quality Validation.
    static let `default` = GenerationEngine3QualityValidationAssemblyPolicy(
        includedLineages: GenerationEngine3QualityValidationAssemblyLineageKind.qualityValidationDomainLineages,
        requiredLineages: GenerationEngine3QualityValidationAssemblyLineageKind.qualityValidationDomainLineages,
        requiresNonEmptyCollection: true,
        requiresNonEmptySubsystemOutputs: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresValidationReadyPaintabilityEvaluation: true,
        requiresEvaluationReadyRefinedGeometry: true,
        requiresRefinementReadyRegionModel: true,
        requiresConstructionReadyArtworkRepresentation: true
    )

    init(
        includedLineages: [GenerationEngine3QualityValidationAssemblyLineageKind],
        requiredLineages: [GenerationEngine3QualityValidationAssemblyLineageKind] = [],
        requiresNonEmptyCollection: Bool = true,
        requiresNonEmptySubsystemOutputs: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresValidationReadyPaintabilityEvaluation: Bool = true,
        requiresEvaluationReadyRefinedGeometry: Bool = true,
        requiresRefinementReadyRegionModel: Bool = true,
        requiresConstructionReadyArtworkRepresentation: Bool = true
    ) {
        self.includedLineages = includedLineages
        self.requiredLineages = requiredLineages
        self.requiresNonEmptyCollection = requiresNonEmptyCollection
        self.requiresNonEmptySubsystemOutputs = requiresNonEmptySubsystemOutputs
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresValidationReadyPaintabilityEvaluation = requiresValidationReadyPaintabilityEvaluation
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
        self.requiresRefinementReadyRegionModel = requiresRefinementReadyRegionModel
        self.requiresConstructionReadyArtworkRepresentation = requiresConstructionReadyArtworkRepresentation
    }

    /// Evaluates whether Quality Validation assembly may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collection, subsystem outputs, upstream authorities, or CAM.
    func evaluateEligibility(
        strategy: GenerationEngine3QualityValidationStrategy,
        primary: GenerationEngine3PrimaryQualityValidation,
        secondary: GenerationEngine3SecondaryQualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        collection: GenerationEngine3QualityValidationDecisionCollection,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if includedLineages.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly policy declares no lineages to consolidate."
            )
        }

        let uniqueIncluded = Set(includedLineages)
        if uniqueIncluded.count != includedLineages.count {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly policy declares duplicate included lineages."
            )
        }

        for required in requiredLineages {
            guard uniqueIncluded.contains(required) else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly required lineage \(required.rawValue) is not included for consolidation."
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
                    domain: .qualityValidation,
                    kind: .missingRequiredFacet,
                    detail: "Quality Validation assembly requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let context = collection.context

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .missingRequiredFacet,
                    detail: "Quality Validation assembly requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard context.sourceIdentity == runSource,
                  context.sourceIdentity == modelSource
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .ownershipViolation,
                    detail: "Quality Validation assembly Source Identity does not match run or Canonical Artwork Model."
                )
            }
        }

        if paintabilityEvaluation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly requires non-empty authoritative Paintability Evaluation."
            )
        }

        if refinedGeometry.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly requires non-empty authoritative Refined Geometry."
            )
        }

        if regionModel.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly requires non-empty authoritative Region Model."
            )
        }

        if artworkRepresentation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly requires non-empty authoritative Artwork Representation."
            )
        }

        if requiresValidationReadyPaintabilityEvaluation {
            guard paintabilityEvaluation.evaluationState == .validationReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly requires validationReady Paintability Evaluation; found \(paintabilityEvaluation.evaluationState.rawValue)."
                )
            }
        }

        if requiresEvaluationReadyRefinedGeometry {
            guard refinedGeometry.refinementState == .evaluationReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly requires evaluationReady Refined Geometry; found \(refinedGeometry.refinementState.rawValue)."
                )
            }
        }

        if requiresRefinementReadyRegionModel {
            guard regionModel.constructionState == .refinementReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly requires refinementReady Region Model; found \(regionModel.constructionState.rawValue)."
                )
            }
        }

        if requiresConstructionReadyArtworkRepresentation {
            guard artworkRepresentation.authoringState == .constructionReady else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly requires constructionReady Artwork Representation; found \(artworkRepresentation.authoringState.rawValue)."
                )
            }
        }

        if let error = Self.validateAuthorityIdentity(
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            context: context,
            against: run
        ) {
            return error
        }

        if let error = Self.validateSubsystemIdentity(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            context: context,
            against: run
        ) {
            return error
        }

        if primary.validationState == .validationReady || secondary.validationState == .validationReady {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly rejects Primary/Secondary that already claim validationReady; Assembly alone owns domain readiness."
            )
        }

        if requiresNonEmptySubsystemOutputs {
            if strategy.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly requires a complete non-empty Quality Validation Strategy."
                )
            }
            if primary.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly requires a complete non-empty Primary Quality Validation."
                )
            }
            if secondary.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly requires a complete non-empty Secondary Quality Validation."
                )
            }
        }

        if requiresNonEmptyCollection, collection.isEmpty {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly requires a non-empty Quality Validation Decision Collection."
            )
        }

        if let error = Self.validateDescriptorLineage(
            strategy: strategy,
            primary: primary,
            secondary: secondary
        ) {
            return error
        }

        if let error = Self.validateDecisionDescriptorLineage(collection: collection) {
            return error
        }

        for required in requiredLineages {
            let members = collection.ordered.filter {
                GenerationEngine3QualityValidationAssemblyLineageKind.classifying($0) == required
            }
            if members.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly requires Quality Validation Decisions in lineage \(required.rawValue)."
                )
            }
        }

        if let error = Self.validateCollectionMatchesSubsystemOutputs(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            collection: collection
        ) {
            return error
        }

        if let error = Self.validateConfidence(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            paintabilityEvaluation: paintabilityEvaluation
        ) {
            return error
        }

        return nil
    }

    /// Consolidates Strategy, Primary, and Secondary evidence into deterministic
    /// assembly lineage groups and authoritative Quality Validation.
    ///
    /// Uses existing decision records only. Does not create Quality Validation
    /// Decisions. Empty included lineages are omitted. Never overwrites Primary
    /// or Secondary decision bodies.
    func organise(
        strategy: GenerationEngine3QualityValidationStrategy,
        primary: GenerationEngine3PrimaryQualityValidation,
        secondary: GenerationEngine3SecondaryQualityValidation,
        collection: GenerationEngine3QualityValidationDecisionCollection
    ) throws -> (
        validation: GenerationEngine3QualityValidation,
        lineageGroups: [GenerationEngine3QualityValidationAssemblyLineageGroup]
    ) {
        // Deterministic consolidation order: Strategy → Primary → Secondary.
        let consolidatedDecisions =
            strategy.decisions + primary.decisions + secondary.decisions

        let lineageGroups = try Self.organiseLineages(
            decisions: consolidatedDecisions,
            includedLineages: includedLineages
        )

        let orderedFromGroups = lineageGroups.flatMap(\.decisions)
        guard orderedFromGroups.map(\.identifier) == consolidatedDecisions.map(\.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly consolidation order diverged from Strategy → Primary → Secondary ordering."
            )
        }

        for decision in consolidatedDecisions {
            guard let collected = collection.decision(for: decision.identifier),
                  collected == decision
            else {
                throw GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly could not reconcile consolidated decision with the shared decision collection."
                )
            }
        }

        let confidence = try Self.validationConfidence(from: consolidatedDecisions)
        let state = Self.validationState(from: confidence)

        var consolidatedCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: collection.context
        )
        for decision in consolidatedDecisions {
            try consolidatedCollection.append(decision)
        }

        let validation = try GenerationEngine3QualityValidation(
            context: collection.context,
            decisions: consolidatedCollection,
            validationConfidence: confidence,
            validationState: state
        )

        return (validation, lineageGroups)
    }

    /// Organises decisions into deterministic assembly lineage groups without creating decisions.
    static func organiseLineages(
        decisions: [GenerationEngine3QualityValidationDecision],
        includedLineages: [GenerationEngine3QualityValidationAssemblyLineageKind]
    ) throws -> [GenerationEngine3QualityValidationAssemblyLineageGroup] {
        for decision in decisions {
            guard GenerationEngine3QualityValidationAssemblyLineageKind.classifying(decision) != nil else {
                throw GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly organisation could not classify Quality Validation Decision descriptor lineage into an assembly lineage group."
                )
            }
        }

        var groups: [GenerationEngine3QualityValidationAssemblyLineageGroup] = []
        for kind in includedLineages {
            let members = decisions.filter {
                GenerationEngine3QualityValidationAssemblyLineageKind.classifying($0) == kind
            }
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3QualityValidationAssemblyLineageGroup(
                kind: kind,
                decisions: members
            )
            groups.append(group)
        }
        return groups
    }

    // MARK: - Confidence / State

    /// Derives aggregate Quality Validation Confidence as the weakest decision confidence.
    ///
    /// Fail-closed when decisions are empty. Does not modify Paintability Evaluation,
    /// Geometry Refinement, or Region Construction Confidence. Never upgrades confidence.
    static func validationConfidence(
        from decisions: [GenerationEngine3QualityValidationDecision]
    ) throws -> GenerationEngine3QualityValidationConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly cannot derive Quality Validation Confidence from an empty decision set."
            )
        }

        return decisions.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    /// Derives Quality Validation State from aggregate Quality Validation Confidence.
    ///
    /// Strong / moderate confidence advances domain readiness to `validationReady`.
    /// Assembly owns this transition; earlier Quality Validation subsystems must not.
    ///
    /// `validationReady` means Annotation & Label Planning eligibility — not publication.
    static func validationState(
        from confidence: GenerationEngine3QualityValidationConfidence
    ) -> GenerationEngine3QualityValidationState {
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

    private static func validateAuthorityIdentity(
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        context: GenerationEngine3QualityValidationDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        guard paintabilityEvaluation.context.runIdentity == run.runIdentity,
              paintabilityEvaluation.context.configurationIdentity == run.configuration.identity,
              paintabilityEvaluation.context.artworkIdentity == run.provenance.artworkIdentity,
              paintabilityEvaluation.context.evaluationPassIdentity == context.evaluationPassIdentity,
              paintabilityEvaluation.context.sourceIdentity == context.sourceIdentity,
              paintabilityEvaluation.preservesRefinedGeometryLineage(
                of: refinedGeometry.context.refinementPassIdentity
              )
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly Paintability Evaluation identity does not match validation context."
            )
        }

        guard refinedGeometry.context.runIdentity == run.runIdentity,
              refinedGeometry.context.configurationIdentity == run.configuration.identity,
              refinedGeometry.context.artworkIdentity == run.provenance.artworkIdentity,
              refinedGeometry.context.refinementPassIdentity == context.refinementPassIdentity,
              refinedGeometry.context.constructionPassIdentity == context.constructionPassIdentity,
              refinedGeometry.context.sourceIdentity == context.sourceIdentity,
              refinedGeometry.preservesRegionModelLineage(
                of: regionModel.context.constructionPassIdentity
              )
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly Refined Geometry identity does not match validation context."
            )
        }

        guard regionModel.context.runIdentity == run.runIdentity,
              regionModel.context.configurationIdentity == run.configuration.identity,
              regionModel.context.artworkIdentity == run.provenance.artworkIdentity,
              regionModel.context.constructionPassIdentity == context.constructionPassIdentity,
              regionModel.context.sourceIdentity == context.sourceIdentity,
              regionModel.preservesArtworkRepresentationLineage(
                of: artworkRepresentation.context.authoringPassIdentity
              )
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly Region Model identity does not match validation context."
            )
        }

        guard artworkRepresentation.context.runIdentity == run.runIdentity,
              artworkRepresentation.context.configurationIdentity == run.configuration.identity,
              artworkRepresentation.context.artworkIdentity == run.provenance.artworkIdentity,
              artworkRepresentation.context.authoringPassIdentity == context.authoringPassIdentity,
              artworkRepresentation.context.sourceIdentity == context.sourceIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly Artwork Representation identity does not match validation context."
            )
        }

        return nil
    }

    private static func validateSubsystemIdentity(
        strategy: GenerationEngine3QualityValidationStrategy,
        primary: GenerationEngine3PrimaryQualityValidation,
        secondary: GenerationEngine3SecondaryQualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        context: GenerationEngine3QualityValidationDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        guard strategy.runIdentity == run.runIdentity,
              primary.runIdentity == run.runIdentity,
              secondary.runIdentity == run.runIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly subsystem run identities do not match Generation Run identity."
            )
        }

        guard strategy.configurationIdentity == run.configuration.identity,
              primary.configurationIdentity == run.configuration.identity,
              secondary.configurationIdentity == run.configuration.identity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly subsystem configuration identities do not match Generation Run configuration."
            )
        }

        guard strategy.sourceIdentity == context.sourceIdentity,
              primary.sourceIdentity == context.sourceIdentity,
              secondary.sourceIdentity == context.sourceIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly Source Identity mismatch across Strategy, Primary, and Secondary."
            )
        }

        guard strategy.authoringPassIdentity == context.authoringPassIdentity,
              primary.authoringPassIdentity == context.authoringPassIdentity,
              secondary.authoringPassIdentity == context.authoringPassIdentity,
              strategy.authoringPassIdentity == artworkRepresentation.context.authoringPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly Artwork Authoring pass lineage mismatch."
            )
        }

        guard strategy.constructionPassIdentity == context.constructionPassIdentity,
              primary.constructionPassIdentity == context.constructionPassIdentity,
              secondary.constructionPassIdentity == context.constructionPassIdentity,
              strategy.constructionPassIdentity == regionModel.context.constructionPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly Region Construction pass lineage mismatch."
            )
        }

        guard strategy.refinementPassIdentity == context.refinementPassIdentity,
              primary.refinementPassIdentity == context.refinementPassIdentity,
              secondary.refinementPassIdentity == context.refinementPassIdentity,
              strategy.refinementPassIdentity == refinedGeometry.context.refinementPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly Geometry Refinement pass identity mismatch."
            )
        }

        guard strategy.evaluationPassIdentity == context.evaluationPassIdentity,
              primary.evaluationPassIdentity == context.evaluationPassIdentity,
              secondary.evaluationPassIdentity == context.evaluationPassIdentity,
              strategy.evaluationPassIdentity == paintabilityEvaluation.context.evaluationPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly Paintability Evaluation pass identity mismatch."
            )
        }

        guard strategy.validationPassIdentity == context.validationPassIdentity,
              primary.validationPassIdentity == context.validationPassIdentity,
              secondary.validationPassIdentity == context.validationPassIdentity,
              strategy.validationPassIdentity == primary.validationPassIdentity,
              primary.validationPassIdentity == secondary.validationPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly validation pass identity mismatch across Strategy, Primary, Secondary, and decision collection."
            )
        }

        guard strategy.evaluationConfidence == paintabilityEvaluation.evaluationConfidence,
              primary.evaluationConfidence == paintabilityEvaluation.evaluationConfidence,
              secondary.evaluationConfidence == paintabilityEvaluation.evaluationConfidence,
              strategy.evaluationState == paintabilityEvaluation.evaluationState,
              primary.evaluationState == paintabilityEvaluation.evaluationState,
              secondary.evaluationState == paintabilityEvaluation.evaluationState
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly Paintability Evaluation provenance mismatch across Strategy, Primary, Secondary, and Paintability Evaluation."
            )
        }

        guard secondary.primaryValidationConfidence == primary.validationConfidence else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation assembly Secondary primaryValidationConfidence does not match Primary validationConfidence."
            )
        }

        return nil
    }

    private static func validateDescriptorLineage(
        strategy: GenerationEngine3QualityValidationStrategy,
        primary: GenerationEngine3PrimaryQualityValidation,
        secondary: GenerationEngine3SecondaryQualityValidation
    ) -> GenerationEngine3ContractError? {
        for decision in strategy.decisions {
            guard GenerationEngine3QualityValidationAssemblyLineageKind.classifying(decision)
                    == .qualityValidationStrategy
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly Strategy decision descriptor lineage is incomplete or mismatched."
                )
            }
        }

        for decision in primary.decisions {
            guard GenerationEngine3QualityValidationAssemblyLineageKind.classifying(decision)
                    == .primaryQualityValidation
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly Primary decision descriptor lineage is incomplete or mismatched."
                )
            }
        }

        for decision in secondary.decisions {
            guard GenerationEngine3QualityValidationAssemblyLineageKind.classifying(decision)
                    == .secondaryQualityValidation
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly Secondary decision descriptor lineage is incomplete or mismatched."
                )
            }
        }

        return nil
    }

    private static func validateDecisionDescriptorLineage(
        collection: GenerationEngine3QualityValidationDecisionCollection
    ) -> GenerationEngine3ContractError? {
        for decision in collection.ordered {
            guard GenerationEngine3QualityValidationAssemblyLineageKind.classifying(decision) != nil else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly could not classify Quality Validation Decision descriptor lineage into an assembly lineage group."
                )
            }
        }
        return nil
    }

    private static func validateCollectionMatchesSubsystemOutputs(
        strategy: GenerationEngine3QualityValidationStrategy,
        primary: GenerationEngine3PrimaryQualityValidation,
        secondary: GenerationEngine3SecondaryQualityValidation,
        collection: GenerationEngine3QualityValidationDecisionCollection
    ) -> GenerationEngine3ContractError? {
        let expected = strategy.decisions + primary.decisions + secondary.decisions
        let expectedIDs = expected.map(\.identifier)
        let collectionIDs = collection.ordered.map(\.identifier)

        guard Set(expectedIDs).count == expectedIDs.count else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly detected duplicate decision identifiers across Strategy, Primary, and Secondary outputs."
            )
        }

        guard Set(expectedIDs) == Set(collectionIDs) else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly decision collection does not match Strategy, Primary, and Secondary decision sets."
            )
        }

        for decision in expected {
            guard let collected = collection.decision(for: decision.identifier),
                  collected == decision
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly decision body mismatch between subsystem output and shared collection."
                )
            }
        }

        guard collectionIDs == expectedIDs else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly decision collection order does not match Strategy → Primary → Secondary consolidation order."
            )
        }

        return nil
    }

    private static func validateConfidence(
        strategy: GenerationEngine3QualityValidationStrategy,
        primary: GenerationEngine3PrimaryQualityValidation,
        secondary: GenerationEngine3SecondaryQualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
    ) -> GenerationEngine3ContractError? {
        guard strategy.evaluationConfidence == paintabilityEvaluation.evaluationConfidence,
              primary.evaluationConfidence == paintabilityEvaluation.evaluationConfidence,
              secondary.evaluationConfidence == paintabilityEvaluation.evaluationConfidence
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly invalid Paintability Evaluation Confidence provenance."
            )
        }

        do {
            let primaryExpected = try GenerationEngine3PrimaryQualityValidationPolicy.validationConfidence(
                from: primary.primaryDecisions
            )
            guard primary.validationConfidence == primaryExpected else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly invalid Primary Quality Validation Confidence."
                )
            }

            let secondaryExpected = try GenerationEngine3SecondaryQualityValidationPolicy.validationConfidence(
                from: secondary.secondaryDecisions
            )
            guard secondary.validationConfidence == secondaryExpected else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation assembly invalid Secondary Quality Validation Confidence."
                )
            }
        } catch let error as GenerationEngine3ContractError {
            return error
        } catch {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly confidence validation failed closed: \(error.localizedDescription)"
            )
        }

        return nil
    }

    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3QualityValidationConfidence,
        _ rhs: GenerationEngine3QualityValidationConfidence
    ) -> Bool {
        confidenceRank(lhs) > confidenceRank(rhs)
    }

    private static func confidenceRank(
        _ confidence: GenerationEngine3QualityValidationConfidence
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
