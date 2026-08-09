//
//  GenerationEngine3PublicationAssemblyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Publication Assembly policy.
//

import Foundation

/// Deterministic consolidation posture for Strategy, Primary, and Secondary publication.
nonisolated struct GenerationEngine3PublicationAssemblyPolicy: Sendable, Hashable, Codable {
    let includedLineages: [GenerationEngine3PublicationAssemblyLineageKind]
    let requiredLineages: [GenerationEngine3PublicationAssemblyLineageKind]
    let requiresNonEmptyCollection: Bool
    let requiresNonEmptySubsystemOutputs: Bool
    let requiresAdmittedLifecycle: Bool
    let requiresMatchingSourceIdentity: Bool
    let requiresPlanningReadyAnnotationAndLabelPlanning: Bool
    let requiresValidationReadyQualityValidation: Bool
    let requiresValidationReadyPaintabilityEvaluation: Bool
    let requiresEvaluationReadyRefinedGeometry: Bool
    let requiresRefinementReadyRegionModel: Bool
    let requiresConstructionReadyArtworkRepresentation: Bool

    static let `default` = GenerationEngine3PublicationAssemblyPolicy(
        includedLineages: GenerationEngine3PublicationAssemblyLineageKind.publicationDomainLineages,
        requiredLineages: GenerationEngine3PublicationAssemblyLineageKind.publicationDomainLineages,
        requiresNonEmptyCollection: true,
        requiresNonEmptySubsystemOutputs: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresPlanningReadyAnnotationAndLabelPlanning: true,
        requiresValidationReadyQualityValidation: true,
        requiresValidationReadyPaintabilityEvaluation: true,
        requiresEvaluationReadyRefinedGeometry: true,
        requiresRefinementReadyRegionModel: true,
        requiresConstructionReadyArtworkRepresentation: true
    )

    init(
        includedLineages: [GenerationEngine3PublicationAssemblyLineageKind],
        requiredLineages: [GenerationEngine3PublicationAssemblyLineageKind] = [],
        requiresNonEmptyCollection: Bool = true,
        requiresNonEmptySubsystemOutputs: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresPlanningReadyAnnotationAndLabelPlanning: Bool = true,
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
        self.requiresPlanningReadyAnnotationAndLabelPlanning = requiresPlanningReadyAnnotationAndLabelPlanning
        self.requiresValidationReadyQualityValidation = requiresValidationReadyQualityValidation
        self.requiresValidationReadyPaintabilityEvaluation = requiresValidationReadyPaintabilityEvaluation
        self.requiresEvaluationReadyRefinedGeometry = requiresEvaluationReadyRefinedGeometry
        self.requiresRefinementReadyRegionModel = requiresRefinementReadyRegionModel
        self.requiresConstructionReadyArtworkRepresentation = requiresConstructionReadyArtworkRepresentation
    }

    func evaluateEligibility(
        strategy: GenerationEngine3PublicationStrategy,
        primary: GenerationEngine3PrimaryPublication,
        secondary: GenerationEngine3SecondaryPublication,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        collection: GenerationEngine3PublicationDecisionCollection,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        guard !includedLineages.isEmpty else {
            return error("Publication assembly policy declares no lineages to consolidate.")
        }
        let included = Set(includedLineages)
        guard included.count == includedLineages.count else {
            return error("Publication assembly policy declares duplicate included lineages.")
        }
        guard Set(requiredLineages).count == requiredLineages.count else {
            return error("Publication assembly policy declares duplicate required lineages.")
        }
        for required in requiredLineages where !included.contains(required) {
            return error("Publication assembly required lineage \(required.rawValue) is not included for consolidation.")
        }

        if requiresAdmittedLifecycle {
            let ordered = GenerationEngine3LifecycleTransitionPolicy.orderedStages
            guard let admitted = ordered.firstIndex(of: .admitted),
                  let current = ordered.firstIndex(of: run.lifecycleStage),
                  current >= admitted
            else {
                return error(
                    "Publication assembly requires an admitted Generation Run; found lifecycle \(run.lifecycleStage.rawValue).",
                    kind: .missingRequiredFacet
                )
            }
        }

        let context = collection.context
        guard context.runIdentity == run.runIdentity,
              context.configurationIdentity == run.configuration.identity,
              context.artworkIdentity == run.provenance.artworkIdentity
        else {
            return error("Publication assembly context identity does not match Generation Run identity, configuration, or provenance.", kind: .ownershipViolation)
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return error("Publication assembly requires admitted Source Identity on the Generation Run and Canonical Artwork Model.", kind: .missingRequiredFacet)
            }
            guard context.sourceIdentity == runSource, context.sourceIdentity == modelSource else {
                return error("Publication assembly Source Identity does not match run or Canonical Artwork Model.", kind: .ownershipViolation)
            }
        }

        if annotationAndLabelPlanning.isEmpty {
            return error("Publication assembly requires non-empty authoritative Annotation & Label Planning.")
        }
        if qualityValidation.isEmpty {
            return error("Publication assembly requires non-empty authoritative Quality Validation.")
        }
        if paintabilityEvaluation.isEmpty {
            return error("Publication assembly requires non-empty authoritative Paintability Evaluation.")
        }
        if refinedGeometry.isEmpty {
            return error("Publication assembly requires non-empty authoritative Refined Geometry.")
        }
        if regionModel.isEmpty {
            return error("Publication assembly requires non-empty authoritative Region Model.")
        }
        if artworkRepresentation.isEmpty {
            return error("Publication assembly requires non-empty authoritative Artwork Representation.")
        }

        if requiresPlanningReadyAnnotationAndLabelPlanning,
           annotationAndLabelPlanning.planningState != .planningReady {
            return error("Publication assembly requires planningReady Annotation & Label Planning; found \(annotationAndLabelPlanning.planningState.rawValue).")
        }
        if requiresValidationReadyQualityValidation, qualityValidation.validationState != .validationReady {
            return error("Publication assembly requires validationReady Quality Validation; found \(qualityValidation.validationState.rawValue).")
        }
        if requiresValidationReadyPaintabilityEvaluation, paintabilityEvaluation.evaluationState != .validationReady {
            return error("Publication assembly requires validationReady Paintability Evaluation; found \(paintabilityEvaluation.evaluationState.rawValue).")
        }
        if requiresEvaluationReadyRefinedGeometry, refinedGeometry.refinementState != .evaluationReady {
            return error("Publication assembly requires evaluationReady Refined Geometry; found \(refinedGeometry.refinementState.rawValue).")
        }
        if requiresRefinementReadyRegionModel, regionModel.constructionState != .refinementReady {
            return error("Publication assembly requires refinementReady Region Model; found \(regionModel.constructionState.rawValue).")
        }
        if requiresConstructionReadyArtworkRepresentation, artworkRepresentation.authoringState != .constructionReady {
            return error("Publication assembly requires constructionReady Artwork Representation; found \(artworkRepresentation.authoringState.rawValue).")
        }

        if let authorityError = Self.validateAuthorityIdentity(
            annotationAndLabelPlanning: annotationAndLabelPlanning,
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
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            context: context,
            against: run
        ) {
            return subsystemError
        }

        if primary.publicationState == .publicationReady || secondary.publicationState == .publicationReady {
            return error("Publication assembly rejects Primary/Secondary that already claim publicationReady; Assembly alone owns domain readiness.")
        }

        if requiresNonEmptySubsystemOutputs {
            if strategy.isEmpty { return error("Publication assembly requires a complete non-empty Strategy.") }
            if primary.isEmpty { return error("Publication assembly requires complete non-empty Primary publication.") }
            if secondary.isEmpty { return error("Publication assembly requires complete non-empty Secondary publication.") }
        }
        if requiresNonEmptyCollection, collection.isEmpty {
            return error("Publication assembly requires a non-empty shared Decision Collection.")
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
                GenerationEngine3PublicationAssemblyLineageKind.classifying($0) != required
            }) {
                return error("Publication assembly requires Decisions in lineage \(required.rawValue).")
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
            annotationAndLabelPlanning: annotationAndLabelPlanning
        ) {
            return lineageError
        }
        return Self.validateConfidence(primary: primary, secondary: secondary)
    }

    func organise(
        strategy: GenerationEngine3PublicationStrategy,
        primary: GenerationEngine3PrimaryPublication,
        secondary: GenerationEngine3SecondaryPublication,
        collection: GenerationEngine3PublicationDecisionCollection
    ) throws -> (
        publication: GenerationEngine3Publication,
        lineageGroups: [GenerationEngine3PublicationAssemblyLineageGroup]
    ) {
        let consolidated = strategy.decisions + primary.decisions + secondary.decisions
        let groups = try Self.organiseLineages(
            decisions: consolidated,
            includedLineages: includedLineages
        )
        guard groups.flatMap(\.decisions).map(\.identifier) == consolidated.map(\.identifier) else {
            throw Self.error("Publication assembly consolidation order diverged from Strategy → Primary → Secondary ordering.")
        }
        for decision in consolidated {
            guard collection.decision(for: decision.identifier) == decision else {
                throw Self.error("Publication assembly could not reconcile consolidated decision with the shared collection.")
            }
        }
        let confidence = try Self.publicationConfidence(from: consolidated)
        let state = Self.publicationState(from: confidence)
        var consolidatedCollection = GenerationEngine3PublicationDecisionCollection(
            context: collection.context
        )
        for decision in consolidated {
            try consolidatedCollection.append(decision)
        }
        let publication = try GenerationEngine3Publication(
            context: collection.context,
            decisions: consolidatedCollection,
            publicationConfidence: confidence,
            publicationState: state
        )
        return (publication, groups)
    }

    static func organiseLineages(
        decisions: [GenerationEngine3PublicationDecision],
        includedLineages: [GenerationEngine3PublicationAssemblyLineageKind]
    ) throws -> [GenerationEngine3PublicationAssemblyLineageGroup] {
        guard decisions.allSatisfy({
            GenerationEngine3PublicationAssemblyLineageKind.classifying($0) != nil
        }) else {
            throw error("Publication assembly could not classify Decision descriptor lineage.")
        }
        return try includedLineages.compactMap { kind in
            let members = decisions.filter {
                GenerationEngine3PublicationAssemblyLineageKind.classifying($0) == kind
            }
            return members.isEmpty ? nil : try GenerationEngine3PublicationAssemblyLineageGroup(
                kind: kind,
                decisions: members
            )
        }
    }

    static func publicationConfidence(
        from decisions: [GenerationEngine3PublicationDecision]
    ) throws -> GenerationEngine3PublicationConfidence {
        guard !decisions.isEmpty else {
            throw error("Publication assembly cannot derive Confidence from an empty decision set.")
        }
        return decisions.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    static func publicationState(
        from confidence: GenerationEngine3PublicationConfidence
    ) -> GenerationEngine3PublicationState {
        switch confidence {
        case .strong, .moderate: return .publicationReady
        case .weak: return .coherent
        case .ambiguous, .conflicting: return .incomplete
        }
    }

    private static func validateAuthorityIdentity(
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        context: GenerationEngine3PublicationDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        let contexts: [(String, GenerationEngine3RunIdentity, GenerationEngine3ConfigurationIdentity, GenerationEngine3ArtworkIdentity, GenerationEngine3SourceIdentity)] = [
            ("Annotation & Label Planning", annotationAndLabelPlanning.context.runIdentity, annotationAndLabelPlanning.context.configurationIdentity, annotationAndLabelPlanning.context.artworkIdentity, annotationAndLabelPlanning.context.sourceIdentity),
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
                return error("Publication assembly \(item.0) identity or provenance does not match publication context.", kind: .ownershipViolation)
            }
        }
        guard context.authoringPassIdentity == artworkRepresentation.context.authoringPassIdentity,
              context.constructionPassIdentity == regionModel.context.constructionPassIdentity,
              context.refinementPassIdentity == refinedGeometry.context.refinementPassIdentity,
              context.evaluationPassIdentity == paintabilityEvaluation.context.evaluationPassIdentity,
              context.validationPassIdentity == qualityValidation.context.validationPassIdentity,
              context.planningPassIdentity == annotationAndLabelPlanning.context.planningPassIdentity,
              annotationAndLabelPlanning.preservesArtworkRepresentationLineage(of: artworkRepresentation.context.authoringPassIdentity),
              annotationAndLabelPlanning.preservesRegionModelLineage(of: regionModel.context.constructionPassIdentity),
              annotationAndLabelPlanning.preservesRefinedGeometryLineage(of: refinedGeometry.context.refinementPassIdentity),
              annotationAndLabelPlanning.preservesPaintabilityEvaluationLineage(of: paintabilityEvaluation.context.evaluationPassIdentity),
              annotationAndLabelPlanning.preservesQualityValidationLineage(of: qualityValidation.context.validationPassIdentity),
              qualityValidation.preservesArtworkRepresentationLineage(of: artworkRepresentation.context.authoringPassIdentity),
              qualityValidation.preservesRegionModelLineage(of: regionModel.context.constructionPassIdentity),
              qualityValidation.preservesRefinedGeometryLineage(of: refinedGeometry.context.refinementPassIdentity),
              qualityValidation.preservesPaintabilityEvaluationLineage(of: paintabilityEvaluation.context.evaluationPassIdentity),
              paintabilityEvaluation.preservesRegionModelLineage(of: regionModel.context.constructionPassIdentity),
              paintabilityEvaluation.preservesRefinedGeometryLineage(of: refinedGeometry.context.refinementPassIdentity),
              refinedGeometry.preservesRegionModelLineage(of: regionModel.context.constructionPassIdentity),
              regionModel.preservesArtworkRepresentationLineage(of: artworkRepresentation.context.authoringPassIdentity)
        else {
            return error("Publication assembly does not preserve the complete Authoring → Construction → Refinement → Evaluation → Quality Validation → Annotation & Label Planning lineage.", kind: .ownershipViolation)
        }
        return nil
    }

    private static func validateSubsystemIdentity(
        strategy: GenerationEngine3PublicationStrategy,
        primary: GenerationEngine3PrimaryPublication,
        secondary: GenerationEngine3SecondaryPublication,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        context: GenerationEngine3PublicationDecisionContext,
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
            return error("Publication assembly subsystem run, configuration, source, or provenance identity mismatch.", kind: .ownershipViolation)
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
              secondary.planningPassIdentity == context.planningPassIdentity,
              strategy.publicationPassIdentity == context.publicationPassIdentity,
              primary.publicationPassIdentity == context.publicationPassIdentity,
              secondary.publicationPassIdentity == context.publicationPassIdentity
        else {
            return error("Publication assembly subsystem pass lineage does not match the shared publication context.", kind: .ownershipViolation)
        }
        guard strategy.planningConfidence == annotationAndLabelPlanning.planningConfidence,
              primary.planningConfidence == annotationAndLabelPlanning.planningConfidence,
              secondary.planningConfidence == annotationAndLabelPlanning.planningConfidence,
              strategy.planningState == annotationAndLabelPlanning.planningState,
              primary.planningState == annotationAndLabelPlanning.planningState,
              secondary.planningState == annotationAndLabelPlanning.planningState
        else {
            return error("Publication assembly Annotation & Label Planning provenance mismatch across Strategy, Primary, Secondary, and authoritative planning.", kind: .ownershipViolation)
        }
        guard secondary.primaryPublicationConfidence == primary.publicationConfidence else {
            return error("Publication assembly Secondary primaryPublicationConfidence does not match Primary publicationConfidence.", kind: .ownershipViolation)
        }
        return nil
    }

    private static func validateDescriptors(
        strategy: GenerationEngine3PublicationStrategy,
        primary: GenerationEngine3PrimaryPublication,
        secondary: GenerationEngine3SecondaryPublication,
        collection: GenerationEngine3PublicationDecisionCollection
    ) -> GenerationEngine3ContractError? {
        let checks: [(String, [GenerationEngine3PublicationDecision], GenerationEngine3PublicationAssemblyLineageKind)] = [
            ("Strategy", strategy.decisions, .publicationStrategy),
            ("Primary", primary.decisions, .primaryPublication),
            ("Secondary", secondary.decisions, .secondaryPublication),
        ]
        for check in checks where !check.1.allSatisfy({
            GenerationEngine3PublicationAssemblyLineageKind.classifying($0) == check.2
        }) {
            return error("Publication assembly \(check.0) decision descriptor lineage is incomplete or mismatched.")
        }
        guard collection.ordered.allSatisfy({
            GenerationEngine3PublicationAssemblyLineageKind.classifying($0) != nil
        }) else {
            return error("Publication assembly could not classify a shared collection Decision descriptor lineage.")
        }
        return nil
    }

    private static func validateCollection(
        strategy: GenerationEngine3PublicationStrategy,
        primary: GenerationEngine3PrimaryPublication,
        secondary: GenerationEngine3SecondaryPublication,
        collection: GenerationEngine3PublicationDecisionCollection
    ) -> GenerationEngine3ContractError? {
        let expected = strategy.decisions + primary.decisions + secondary.decisions
        let expectedIDs = expected.map(\.identifier)
        let actualIDs = collection.ordered.map(\.identifier)
        guard Set(expectedIDs).count == expectedIDs.count else {
            return error("Publication assembly detected duplicate decision identifiers across subsystem outputs.")
        }
        guard expected.count == collection.count, Set(expectedIDs) == Set(actualIDs) else {
            return error("Publication assembly shared collection is not the exact Strategy, Primary, and Secondary decision set.")
        }
        for decision in expected where collection.decision(for: decision.identifier) != decision {
            return error("Publication assembly decision body mismatch between subsystem output and shared collection.")
        }
        guard actualIDs == expectedIDs else {
            return error("Publication assembly shared collection order does not match Strategy → Primary → Secondary.")
        }
        return nil
    }

    private static func validateDecisionLineage(
        strategy: GenerationEngine3PublicationStrategy,
        primary: GenerationEngine3PrimaryPublication,
        secondary: GenerationEngine3SecondaryPublication,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning
    ) -> GenerationEngine3ContractError? {
        let planningIDs = Set(annotationAndLabelPlanning.orderedDecisions.map(\.identifier))
        let strategyIDs = Set(strategy.decisions.map(\.identifier))
        let primaryIDs = Set(primary.decisions.map(\.identifier))
        let all = strategy.decisions + primary.decisions + secondary.decisions
        guard all.allSatisfy({
            guard let source = $0.sourceAnnotationAndLabelPlanningDecisionIdentifier else { return false }
            return planningIDs.contains(source)
        }) else {
            return error("Publication assembly Decision Annotation & Label Planning lineage is missing or mismatched.")
        }
        guard primary.primaryDecisions.allSatisfy({
            strategyIDs.contains($0.sourceStrategyDecisionIdentifier)
        }) else {
            return error("Publication assembly Primary Decision Strategy lineage is missing or mismatched.")
        }
        guard secondary.secondaryDecisions.allSatisfy({
            strategyIDs.contains($0.sourceStrategyDecisionIdentifier)
                && primaryIDs.contains($0.sourcePrimaryDecisionIdentifier)
        }) else {
            return error("Publication assembly Secondary Decision Strategy or Primary lineage is missing or mismatched.")
        }
        return nil
    }

    private static func validateConfidence(
        primary: GenerationEngine3PrimaryPublication,
        secondary: GenerationEngine3SecondaryPublication
    ) -> GenerationEngine3ContractError? {
        do {
            let expectedPrimary = try GenerationEngine3PrimaryPublicationPolicy.publicationConfidence(
                from: primary.primaryDecisions
            )
            guard primary.publicationConfidence == expectedPrimary,
                  primary.publicationState == GenerationEngine3PrimaryPublicationPolicy.intermediatePublicationState(from: expectedPrimary)
            else {
                return error("Publication assembly invalid Primary publication Confidence or intermediate State.")
            }
            let expectedSecondary = try GenerationEngine3SecondaryPublicationPolicy.publicationConfidence(
                from: secondary.secondaryDecisions
            )
            guard secondary.publicationConfidence == expectedSecondary,
                  secondary.publicationState == GenerationEngine3SecondaryPublicationPolicy.intermediatePublicationState(from: expectedSecondary)
            else {
                return error("Publication assembly invalid Secondary publication Confidence or intermediate State.")
            }
        } catch let contractError as GenerationEngine3ContractError {
            return contractError
        } catch {
            return self.error("Publication assembly confidence validation failed closed: \(error.localizedDescription)")
        }
        return nil
    }

    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3PublicationConfidence,
        _ rhs: GenerationEngine3PublicationConfidence
    ) -> Bool {
        rank(lhs) > rank(rhs)
    }

    private static func rank(_ confidence: GenerationEngine3PublicationConfidence) -> Int {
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
        GenerationEngine3ContractError(domain: .publication, kind: kind, detail: detail)
    }

    private func error(
        _ detail: String,
        kind: GenerationEngine3FailureKind = .contractUnmet
    ) -> GenerationEngine3ContractError {
        Self.error(detail, kind: kind)
    }
}
