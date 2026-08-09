//
//  GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Annotation & Label Planning Assembly policy.
//

import Foundation

/// Deterministic consolidation posture for Strategy, Primary, and Secondary planning.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy: Sendable, Hashable, Codable {
    let includedLineages: [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind]
    let requiredLineages: [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind]
    let requiresNonEmptyCollection: Bool
    let requiresNonEmptySubsystemOutputs: Bool
    let requiresAdmittedLifecycle: Bool
    let requiresMatchingSourceIdentity: Bool
    let requiresValidationReadyQualityValidation: Bool
    let requiresValidationReadyPaintabilityEvaluation: Bool
    let requiresEvaluationReadyRefinedGeometry: Bool
    let requiresRefinementReadyRegionModel: Bool
    let requiresConstructionReadyArtworkRepresentation: Bool

    static let `default` = GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy(
        includedLineages: GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.annotationAndLabelPlanningDomainLineages,
        requiredLineages: GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.annotationAndLabelPlanningDomainLineages,
        requiresNonEmptyCollection: true,
        requiresNonEmptySubsystemOutputs: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresValidationReadyQualityValidation: true,
        requiresValidationReadyPaintabilityEvaluation: true,
        requiresEvaluationReadyRefinedGeometry: true,
        requiresRefinementReadyRegionModel: true,
        requiresConstructionReadyArtworkRepresentation: true
    )

    init(
        includedLineages: [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind],
        requiredLineages: [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind] = [],
        requiresNonEmptyCollection: Bool = true,
        requiresNonEmptySubsystemOutputs: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresValidationReadyQualityValidation: Bool = true,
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
        self.requiresValidationReadyQualityValidation = requiresValidationReadyQualityValidation
        self.requiresValidationReadyPaintabilityEvaluation = requiresValidationReadyPaintabilityEvaluation
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
        self.requiresRefinementReadyRegionModel = requiresRefinementReadyRegionModel
        self.requiresConstructionReadyArtworkRepresentation = requiresConstructionReadyArtworkRepresentation
    }

    func evaluateEligibility(
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
        secondary: GenerationEngine3SecondaryAnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        collection: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        guard !includedLineages.isEmpty else {
            return error("Annotation & Label Planning assembly policy declares no lineages to consolidate.")
        }
        let included = Set(includedLineages)
        guard included.count == includedLineages.count else {
            return error("Annotation & Label Planning assembly policy declares duplicate included lineages.")
        }
        guard Set(requiredLineages).count == requiredLineages.count else {
            return error("Annotation & Label Planning assembly policy declares duplicate required lineages.")
        }
        for required in requiredLineages where !included.contains(required) {
            return error("Annotation & Label Planning assembly required lineage \(required.rawValue) is not included for consolidation.")
        }

        if requiresAdmittedLifecycle {
            let ordered = GenerationEngine3LifecycleTransitionPolicy.orderedStages
            guard let admitted = ordered.firstIndex(of: .admitted),
                  let current = ordered.firstIndex(of: run.lifecycleStage),
                  current >= admitted
            else {
                return error(
                    "Annotation & Label Planning assembly requires an admitted Generation Run; found lifecycle \(run.lifecycleStage.rawValue).",
                    kind: .missingRequiredFacet
                )
            }
        }

        let context = collection.context
        guard context.runIdentity == run.runIdentity,
              context.configurationIdentity == run.configuration.identity,
              context.artworkIdentity == run.provenance.artworkIdentity
        else {
            return error("Annotation & Label Planning assembly context identity does not match Generation Run identity, configuration, or provenance.", kind: .ownershipViolation)
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return error("Annotation & Label Planning assembly requires admitted Source Identity on the Generation Run and Canonical Artwork Model.", kind: .missingRequiredFacet)
            }
            guard context.sourceIdentity == runSource, context.sourceIdentity == modelSource else {
                return error("Annotation & Label Planning assembly Source Identity does not match run or Canonical Artwork Model.", kind: .ownershipViolation)
            }
        }

        if qualityValidation.isEmpty {
            return error("Annotation & Label Planning assembly requires non-empty authoritative Quality Validation.")
        }
        if paintabilityEvaluation.isEmpty {
            return error("Annotation & Label Planning assembly requires non-empty authoritative Paintability Evaluation.")
        }
        if refinedGeometry.isEmpty {
            return error("Annotation & Label Planning assembly requires non-empty authoritative Refined Geometry.")
        }
        if regionModel.isEmpty {
            return error("Annotation & Label Planning assembly requires non-empty authoritative Region Model.")
        }
        if artworkRepresentation.isEmpty {
            return error("Annotation & Label Planning assembly requires non-empty authoritative Artwork Representation.")
        }

        if requiresValidationReadyQualityValidation, qualityValidation.validationState != .validationReady {
            return error("Annotation & Label Planning assembly requires validationReady Quality Validation; found \(qualityValidation.validationState.rawValue).")
        }
        if requiresValidationReadyPaintabilityEvaluation, paintabilityEvaluation.evaluationState != .validationReady {
            return error("Annotation & Label Planning assembly requires validationReady Paintability Evaluation; found \(paintabilityEvaluation.evaluationState.rawValue).")
        }
        if requiresEvaluationReadyRefinedGeometry, refinedGeometry.refinementState != .evaluationReady {
            return error("Annotation & Label Planning assembly requires evaluationReady Refined Geometry; found \(refinedGeometry.refinementState.rawValue).")
        }
        if requiresRefinementReadyRegionModel, regionModel.constructionState != .refinementReady {
            return error("Annotation & Label Planning assembly requires refinementReady Region Model; found \(regionModel.constructionState.rawValue).")
        }
        if requiresConstructionReadyArtworkRepresentation, artworkRepresentation.authoringState != .constructionReady {
            return error("Annotation & Label Planning assembly requires constructionReady Artwork Representation; found \(artworkRepresentation.authoringState.rawValue).")
        }

        if let authorityError = Self.validateAuthorityIdentity(
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            context: context,
            against: run
        ) {
            return authorityError
        }
        if let subsystemError = Self.validateSubsystemIdentity(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            qualityValidation: qualityValidation,
            context: context,
            against: run
        ) {
            return subsystemError
        }

        if primary.planningState == .planningReady || secondary.planningState == .planningReady {
            return error("Annotation & Label Planning assembly rejects Primary/Secondary that already claim planningReady; Assembly alone owns domain readiness.")
        }

        if requiresNonEmptySubsystemOutputs {
            if strategy.isEmpty { return error("Annotation & Label Planning assembly requires a complete non-empty Strategy.") }
            if primary.isEmpty { return error("Annotation & Label Planning assembly requires complete non-empty Primary planning.") }
            if secondary.isEmpty { return error("Annotation & Label Planning assembly requires complete non-empty Secondary planning.") }
        }
        if requiresNonEmptyCollection, collection.isEmpty {
            return error("Annotation & Label Planning assembly requires a non-empty shared Decision Collection.")
        }

        if let descriptorError = Self.validateDescriptors(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            collection: collection
        ) {
            return descriptorError
        }
        for required in requiredLineages {
            if collection.ordered.allSatisfy({
                GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.classifying($0) != required
            }) {
                return error("Annotation & Label Planning assembly requires Decisions in lineage \(required.rawValue).")
            }
        }
        if let collectionError = Self.validateCollection(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            collection: collection
        ) {
            return collectionError
        }
        if let lineageError = Self.validateDecisionLineage(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            qualityValidation: qualityValidation
        ) {
            return lineageError
        }
        return Self.validateConfidence(primary: primary, secondary: secondary)
    }

    func organise(
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
        secondary: GenerationEngine3SecondaryAnnotationAndLabelPlanning,
        collection: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection
    ) throws -> (
        planning: GenerationEngine3AnnotationAndLabelPlanning,
        lineageGroups: [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageGroup]
    ) {
        let consolidated = strategy.decisions + primary.decisions + secondary.decisions
        let groups = try Self.organiseLineages(
            decisions: consolidated,
            includedLineages: includedLineages
        )
        guard groups.flatMap(\.decisions).map(\.identifier) == consolidated.map(\.identifier) else {
            throw Self.error("Annotation & Label Planning assembly consolidation order diverged from Strategy → Primary → Secondary ordering.")
        }
        for decision in consolidated {
            guard collection.decision(for: decision.identifier) == decision else {
                throw Self.error("Annotation & Label Planning assembly could not reconcile consolidated decision with the shared collection.")
            }
        }
        let confidence = try Self.planningConfidence(from: consolidated)
        let state = Self.planningState(from: confidence)
        var consolidatedCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: collection.context
        )
        for decision in consolidated {
            try consolidatedCollection.append(decision)
        }
        let planning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: collection.context,
            decisions: consolidatedCollection,
            planningConfidence: confidence,
            planningState: state
        )
        return (planning, groups)
    }

    static func organiseLineages(
        decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision],
        includedLineages: [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind]
    ) throws -> [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageGroup] {
        guard decisions.allSatisfy({
            GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.classifying($0) != nil
        }) else {
            throw error("Annotation & Label Planning assembly could not classify Decision descriptor lineage.")
        }
        return try includedLineages.compactMap { kind in
            let members = decisions.filter {
                GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.classifying($0) == kind
            }
            return members.isEmpty ? nil : try GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageGroup(
                kind: kind,
                decisions: members
            )
        }
    }

    static func planningConfidence(
        from decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision]
    ) throws -> GenerationEngine3AnnotationAndLabelPlanningConfidence {
        guard !decisions.isEmpty else {
            throw error("Annotation & Label Planning assembly cannot derive Confidence from an empty decision set.")
        }
        return decisions.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    static func planningState(
        from confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
    ) -> GenerationEngine3AnnotationAndLabelPlanningState {
        switch confidence {
        case .strong, .moderate: return .planningReady
        case .weak: return .coherent
        case .ambiguous, .conflicting: return .incomplete
        }
    }

    private static func validateAuthorityIdentity(
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        let contexts: [(String, GenerationEngine3RunIdentity, GenerationEngine3ConfigurationIdentity, GenerationEngine3ArtworkIdentity, GenerationEngine3SourceIdentity)] = [
            ("Quality Validation", qualityValidation.context.runIdentity, qualityValidation.context.configurationIdentity, qualityValidation.context.artworkIdentity, qualityValidation.context.sourceIdentity),
            ("Paintability Evaluation", paintabilityEvaluation.context.runIdentity, paintabilityEvaluation.context.configurationIdentity, paintabilityEvaluation.context.artworkIdentity, paintabilityEvaluation.context.sourceIdentity),
            ("Refined Geometry", refinedGeometry.context.runIdentity, refinedGeometry.context.configurationIdentity, refinedGeometry.context.artworkIdentity, refinedGeometry.context.sourceIdentity),
            ("Region Model", regionModel.context.runIdentity, regionModel.context.configurationIdentity, regionModel.context.artworkIdentity, regionModel.context.sourceIdentity),
            ("Artwork Representation", artworkRepresentation.context.runIdentity, artworkRepresentation.context.configurationIdentity, artworkRepresentation.context.artworkIdentity, artworkRepresentation.context.sourceIdentity),
        ]
        for item in contexts {
            guard item.1 == run.runIdentity,
                  item.2 == run.configuration.identity,
                  item.3 == run.provenance.artworkIdentity,
                  item.4 == context.sourceIdentity
            else {
                return error("Annotation & Label Planning assembly \(item.0) identity or provenance does not match planning context.", kind: .ownershipViolation)
            }
        }
        guard context.authoringPassIdentity == artworkRepresentation.context.authoringPassIdentity,
              context.constructionPassIdentity == regionModel.context.constructionPassIdentity,
              context.refinementPassIdentity == refinedGeometry.context.refinementPassIdentity,
              context.evaluationPassIdentity == paintabilityEvaluation.context.evaluationPassIdentity,
              context.validationPassIdentity == qualityValidation.context.validationPassIdentity,
              qualityValidation.preservesArtworkRepresentationLineage(of: artworkRepresentation.context.authoringPassIdentity),
              qualityValidation.preservesRegionModelLineage(of: regionModel.context.constructionPassIdentity),
              qualityValidation.preservesRefinedGeometryLineage(of: refinedGeometry.context.refinementPassIdentity),
              qualityValidation.preservesPaintabilityEvaluationLineage(of: paintabilityEvaluation.context.evaluationPassIdentity),
              paintabilityEvaluation.preservesRegionModelLineage(of: regionModel.context.constructionPassIdentity),
              paintabilityEvaluation.preservesRefinedGeometryLineage(of: refinedGeometry.context.refinementPassIdentity),
              refinedGeometry.preservesRegionModelLineage(of: regionModel.context.constructionPassIdentity),
              regionModel.preservesArtworkRepresentationLineage(of: artworkRepresentation.context.authoringPassIdentity)
        else {
            return error("Annotation & Label Planning assembly does not preserve the complete Authoring → Construction → Refinement → Evaluation → Quality Validation lineage.", kind: .ownershipViolation)
        }
        return nil
    }

    private static func validateSubsystemIdentity(
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
        secondary: GenerationEngine3SecondaryAnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        guard strategy.runIdentity == run.runIdentity,
              primary.runIdentity == run.runIdentity,
              secondary.runIdentity == run.runIdentity,
              strategy.configurationIdentity == run.configuration.identity,
              primary.configurationIdentity == run.configuration.identity,
              secondary.configurationIdentity == run.configuration.identity,
              strategy.sourceIdentity == context.sourceIdentity,
              primary.sourceIdentity == context.sourceIdentity,
              secondary.sourceIdentity == context.sourceIdentity
        else {
            return error("Annotation & Label Planning assembly subsystem run, configuration, source, or provenance identity mismatch.", kind: .ownershipViolation)
        }
        guard strategy.authoringPassIdentity == context.authoringPassIdentity,
              primary.authoringPassIdentity == context.authoringPassIdentity,
              secondary.authoringPassIdentity == context.authoringPassIdentity,
              strategy.constructionPassIdentity == context.constructionPassIdentity,
              primary.constructionPassIdentity == context.constructionPassIdentity,
              secondary.constructionPassIdentity == context.constructionPassIdentity,
              strategy.refinementPassIdentity == context.refinementPassIdentity,
              primary.refinementPassIdentity == context.refinementPassIdentity,
              secondary.refinementPassIdentity == context.refinementPassIdentity,
              strategy.evaluationPassIdentity == context.evaluationPassIdentity,
              primary.evaluationPassIdentity == context.evaluationPassIdentity,
              secondary.evaluationPassIdentity == context.evaluationPassIdentity,
              strategy.validationPassIdentity == context.validationPassIdentity,
              primary.validationPassIdentity == context.validationPassIdentity,
              secondary.validationPassIdentity == context.validationPassIdentity,
              strategy.planningPassIdentity == context.planningPassIdentity,
              primary.planningPassIdentity == context.planningPassIdentity,
              secondary.planningPassIdentity == context.planningPassIdentity
        else {
            return error("Annotation & Label Planning assembly subsystem pass lineage does not match the shared planning context.", kind: .ownershipViolation)
        }
        guard strategy.validationConfidence == qualityValidation.validationConfidence,
              primary.validationConfidence == qualityValidation.validationConfidence,
              secondary.validationConfidence == qualityValidation.validationConfidence,
              strategy.validationState == qualityValidation.validationState,
              primary.validationState == qualityValidation.validationState,
              secondary.validationState == qualityValidation.validationState
        else {
            return error("Annotation & Label Planning assembly Quality Validation provenance mismatch across Strategy, Primary, Secondary, and authoritative validation.", kind: .ownershipViolation)
        }
        guard secondary.primaryPlanningConfidence == primary.planningConfidence else {
            return error("Annotation & Label Planning assembly Secondary primaryPlanningConfidence does not match Primary planningConfidence.", kind: .ownershipViolation)
        }
        return nil
    }

    private static func validateDescriptors(
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
        secondary: GenerationEngine3SecondaryAnnotationAndLabelPlanning,
        collection: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection
    ) -> GenerationEngine3ContractError? {
        let checks: [(String, [GenerationEngine3AnnotationAndLabelPlanningDecision], GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind)] = [
            ("Strategy", strategy.decisions, .annotationAndLabelPlanningStrategy),
            ("Primary", primary.decisions, .primaryAnnotationAndLabelPlanning),
            ("Secondary", secondary.decisions, .secondaryAnnotationAndLabelPlanning),
        ]
        for check in checks where !check.1.allSatisfy({
            GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.classifying($0) == check.2
        }) {
            return error("Annotation & Label Planning assembly \(check.0) decision descriptor lineage is incomplete or mismatched.")
        }
        guard collection.ordered.allSatisfy({
            GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.classifying($0) != nil
        }) else {
            return error("Annotation & Label Planning assembly could not classify a shared collection Decision descriptor lineage.")
        }
        return nil
    }

    private static func validateCollection(
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
        secondary: GenerationEngine3SecondaryAnnotationAndLabelPlanning,
        collection: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection
    ) -> GenerationEngine3ContractError? {
        let expected = strategy.decisions + primary.decisions + secondary.decisions
        let expectedIDs = expected.map(\.identifier)
        let actualIDs = collection.ordered.map(\.identifier)
        guard Set(expectedIDs).count == expectedIDs.count else {
            return error("Annotation & Label Planning assembly detected duplicate decision identifiers across subsystem outputs.")
        }
        guard expected.count == collection.count, Set(expectedIDs) == Set(actualIDs) else {
            return error("Annotation & Label Planning assembly shared collection is not the exact Strategy, Primary, and Secondary decision set.")
        }
        for decision in expected where collection.decision(for: decision.identifier) != decision {
            return error("Annotation & Label Planning assembly decision body mismatch between subsystem output and shared collection.")
        }
        guard actualIDs == expectedIDs else {
            return error("Annotation & Label Planning assembly shared collection order does not match Strategy → Primary → Secondary.")
        }
        return nil
    }

    private static func validateDecisionLineage(
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
        secondary: GenerationEngine3SecondaryAnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation
    ) -> GenerationEngine3ContractError? {
        let validationIDs = Set(qualityValidation.orderedDecisions.map(\.identifier))
        let strategyIDs = Set(strategy.decisions.map(\.identifier))
        let primaryIDs = Set(primary.decisions.map(\.identifier))
        let all = strategy.decisions + primary.decisions + secondary.decisions
        guard all.allSatisfy({
            guard let source = $0.sourceQualityValidationDecisionIdentifier else { return false }
            return validationIDs.contains(source)
        }) else {
            return error("Annotation & Label Planning assembly Decision Quality Validation lineage is missing or mismatched.")
        }
        guard primary.primaryDecisions.allSatisfy({
            strategyIDs.contains($0.sourceStrategyDecisionIdentifier)
        }) else {
            return error("Annotation & Label Planning assembly Primary Decision Strategy lineage is missing or mismatched.")
        }
        guard secondary.secondaryDecisions.allSatisfy({
            strategyIDs.contains($0.sourceStrategyDecisionIdentifier)
                && primaryIDs.contains($0.sourcePrimaryDecisionIdentifier)
        }) else {
            return error("Annotation & Label Planning assembly Secondary Decision Strategy or Primary lineage is missing or mismatched.")
        }
        return nil
    }

    private static func validateConfidence(
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
        secondary: GenerationEngine3SecondaryAnnotationAndLabelPlanning
    ) -> GenerationEngine3ContractError? {
        do {
            let expectedPrimary = try GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy.planningConfidence(
                from: primary.primaryDecisions
            )
            guard primary.planningConfidence == expectedPrimary,
                  primary.planningState == GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy.intermediatePlanningState(from: expectedPrimary)
            else {
                return error("Annotation & Label Planning assembly invalid Primary planning Confidence or intermediate State.")
            }
            let expectedSecondary = try GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy.planningConfidence(
                from: secondary.secondaryDecisions
            )
            guard secondary.planningConfidence == expectedSecondary,
                  secondary.planningState == GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy.intermediatePlanningState(from: expectedSecondary)
            else {
                return error("Annotation & Label Planning assembly invalid Secondary planning Confidence or intermediate State.")
            }
        } catch let contractError as GenerationEngine3ContractError {
            return contractError
        } catch {
            return self.error("Annotation & Label Planning assembly confidence validation failed closed: \(error.localizedDescription)")
        }
        return nil
    }

    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        _ rhs: GenerationEngine3AnnotationAndLabelPlanningConfidence
    ) -> Bool {
        rank(lhs) > rank(rhs)
    }

    private static func rank(_ confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence) -> Int {
        switch confidence {
        case .strong: return 0
        case .moderate: return 1
        case .weak: return 2
        case .ambiguous: return 3
        case .conflicting: return 4
        }
    }

    private static func error(
        _ detail: String,
        kind: GenerationEngine3FailureKind = .contractUnmet
    ) -> GenerationEngine3ContractError {
        GenerationEngine3ContractError(domain: .labelPlanning, kind: kind, detail: detail)
    }

    private func error(
        _ detail: String,
        kind: GenerationEngine3FailureKind = .contractUnmet
    ) -> GenerationEngine3ContractError {
        Self.error(detail, kind: kind)
    }
}
