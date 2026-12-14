//
//  GenerationEngine3RuntimeComposer.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic runtime composition (E3.59 R5).
//  Composes verified domain entrypoints through Publication export admission.
//  Does not execute Export or advance lifecycle to `.published`.
//

import Foundation

/// Explicit identities for every intentional pass in one runtime composition.
///
/// The composer never invents pass identities. Supplying them at the boundary
/// keeps retries, provenance, and deterministic replay under caller control.
nonisolated struct GenerationEngine3RuntimePassIdentities: Sendable, Hashable, Codable {
    let observation: GenerationEngine3ObservationPassIdentity
    let visualEvidence: GenerationEngine3VisualEvidencePassIdentity
    let artisticInterpretation: GenerationEngine3ArtisticInterpretationPassIdentity
    let artworkPlanning: GenerationEngine3ArtworkPlanningPassIdentity
    let artworkAuthoring: GenerationEngine3ArtworkAuthoringPassIdentity
    let regionConstruction: GenerationEngine3RegionConstructionPassIdentity
    let geometryRefinement: GenerationEngine3GeometryRefinementPassIdentity
    let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluationPassIdentity
    let qualityValidation: GenerationEngine3QualityValidationPassIdentity
    let annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    let publication: GenerationEngine3PublicationPassIdentity

    init(
        observation: GenerationEngine3ObservationPassIdentity,
        visualEvidence: GenerationEngine3VisualEvidencePassIdentity,
        artisticInterpretation: GenerationEngine3ArtisticInterpretationPassIdentity,
        artworkPlanning: GenerationEngine3ArtworkPlanningPassIdentity,
        artworkAuthoring: GenerationEngine3ArtworkAuthoringPassIdentity,
        regionConstruction: GenerationEngine3RegionConstructionPassIdentity,
        geometryRefinement: GenerationEngine3GeometryRefinementPassIdentity,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluationPassIdentity,
        qualityValidation: GenerationEngine3QualityValidationPassIdentity,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        publication: GenerationEngine3PublicationPassIdentity
    ) {
        self.observation = observation
        self.visualEvidence = visualEvidence
        self.artisticInterpretation = artisticInterpretation
        self.artworkPlanning = artworkPlanning
        self.artworkAuthoring = artworkAuthoring
        self.regionConstruction = regionConstruction
        self.geometryRefinement = geometryRefinement
        self.paintabilityEvaluation = paintabilityEvaluation
        self.qualityValidation = qualityValidation
        self.annotationAndLabelPlanning = annotationAndLabelPlanning
        self.publication = publication
    }
}

/// Auditable decision cardinality at the compact late-stage hand-offs.
nonisolated struct GenerationEngine3RuntimeLateStageCardinality: Sendable, Hashable {
    let paintabilityAssembly: Int
    let qualityStrategy: Int
    let qualityAssembly: Int
    let annotationStrategy: Int
    let annotationAssembly: Int
    let publicationStrategy: Int
    let publicationAssembly: Int
}

/// Successful full Engine 3 runtime composition through Publication.
///
/// Retains each authoritative assembly and the three immutable compact
/// late-stage boundary projections so orchestration and cardinality can be
/// audited without reconstructing full upstream decision cascades.
nonisolated struct GenerationEngine3RuntimeCompositionResult: Sendable, Hashable {
    let run: GenerationEngine3Run

    let sceneEvidence: GenerationEngine3SceneEvidenceAssembly
    let visualEvidence: GenerationEngine3VisualEvidenceAssembly
    let artisticIntent: GenerationEngine3ArtisticIntentAssembly
    let artworkPlan: GenerationEngine3ArtworkPlanAssembly
    let artworkRepresentation: GenerationEngine3RepresentationAssembly
    let regionModel: GenerationEngine3RegionModelAssembly
    let refinedGeometry: GenerationEngine3RefinedGeometryAssembly
    let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluationAssembly

    let paintabilityToQualityAuthority:
        GenerationEngine3PaintabilityEvaluationBoundaryCompactAuthority
    let qualityValidation: GenerationEngine3QualityValidationAssembly
    let qualityToAnnotationAuthority:
        GenerationEngine3QualityValidationBoundaryCompactAuthority
    let annotationAndLabelPlanning:
        GenerationEngine3AnnotationAndLabelPlanningAssembly
    let annotationToPublicationAuthority:
        GenerationEngine3AnnotationAndLabelPlanningBoundaryCompactAuthority
    let publication: GenerationEngine3PublicationAssembly

    /// Publication has passed the existing Publication → Export admission
    /// boundary. This is eligibility only; no Export projection has run.
    let publicationExportContract: GenerationEngine3PublicationExportContract

    /// Physically admitted artwork binding, when a physical payload was supplied.
    /// Nil preserves existing semantic-only runtime composition.
    let physicalPublicationPayload: GenerationEngine3PhysicalPublicationPayload?

    /// Counts captured from the products actually composed in this run.
    let lateStageCardinality: GenerationEngine3RuntimeLateStageCardinality
}

/// Deterministic orchestration of the verified Engine 3 domain entrypoints.
///
/// The input `run` is copied before execution. A rejected stage throws and no
/// partially composed run is returned to the caller.
nonisolated enum GenerationEngine3RuntimeComposer {
    static func compose<Provider: GenerationEngine3SourceProvider>(
        descriptor: GenerationEngine3SourceDescriptor,
        provider: Provider,
        run: GenerationEngine3Run,
        passIdentities: GenerationEngine3RuntimePassIdentities,
        physicalPublication: GenerationEngine3PhysicalPublicationRequest? = nil,
        colourAddressedEvidence: GenerationEngine3ColourAddressedEvidenceIndex? = nil
    ) throws -> GenerationEngine3RuntimeCompositionResult {
        var run = run
        var diagnostics = GenerationEngine3DiagnosticCollector(
            runIdentity: run.runIdentity
        )

        // MARK: Import

        #if DEBUG
        let _semanticDomainStarted = CFAbsoluteTimeGetCurrent()
        fputs("[GenerationEngine3] BEGIN publication.semanticDomainComposition\n", stderr)
        fflush(stderr)
        #endif

        let admissionResult = try publicationStage("semantic.sourceAdmission") {
            try GenerationEngine3SourceAdmission.admit(
                descriptor: descriptor,
                into: &run,
                diagnostics: &diagnostics
            )
        }
        let admission = try require(
            admissionResult.record,
            error: admissionResult.error,
            domain: .import,
            operation: "Source Admission"
        )
        guard admission.sourceIdentity == provider.sourceIdentity else {
            throw contractError(
                domain: .import,
                operation: "Source Admission",
                detail: "Admitted Source Identity does not match runtime Source Provider."
            )
        }

        let sourceValidationResult = try publicationStage("semantic.sourceValidation") {
            try GenerationEngine3SourceValidation.validate(
                provider: provider,
                against: &run,
                diagnostics: &diagnostics
            )
        }
        let validation = try require(
            sourceValidationResult.record,
            error: sourceValidationResult.error,
            domain: .import,
            operation: "Source Validation"
        )

        let initialisationResult =
            try publicationStage("semantic.canonicalArtworkInitialisation") {
                try GenerationEngine3CanonicalArtworkInitialiser.initialise(
                    from: validation,
                    into: &run,
                    diagnostics: &diagnostics
                )
            }
        _ = try require(
            initialisationResult.record,
            error: initialisationResult.error,
            domain: .import,
            operation: "Canonical Artwork Initialisation"
        )

        // MARK: Scene Understanding

        let observationContext = try GenerationEngine3ObservationContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            observationPassIdentity: passIdentities.observation
        )
        var observations = GenerationEngine3ObservationCollection(
            context: observationContext
        )

        let structuralObservation = try publicationStage("semantic.structuralObservation") {
            try GenerationEngine3StructuralObserver.observe(
                provider: provider,
                observationPassIdentity: passIdentities.observation,
                into: &run,
                collection: &observations,
                diagnostics: &diagnostics
            )
        }
        _ = try require(
            structuralObservation.record,
            error: structuralObservation.error,
            domain: .sceneUnderstanding,
            operation: "Structural Observation"
        )

        let colourObservation = try publicationStage("semantic.colourObservation") {
            try GenerationEngine3ColourObserver.observe(
                provider: provider,
                observationPassIdentity: passIdentities.observation,
                into: &run,
                collection: &observations,
                diagnostics: &diagnostics
            )
        }
        _ = try require(
            colourObservation.record,
            error: colourObservation.error,
            domain: .sceneUnderstanding,
            operation: "Colour Observation"
        )

        let spatialObservation = try publicationStage("semantic.spatialObservation") {
            try GenerationEngine3SpatialObserver.observe(
                provider: provider,
                observationPassIdentity: passIdentities.observation,
                into: &run,
                collection: &observations,
                diagnostics: &diagnostics
            )
        }
        _ = try require(
            spatialObservation.record,
            error: spatialObservation.error,
            domain: .sceneUnderstanding,
            operation: "Spatial Observation"
        )

        let multiScaleObservation =
            try publicationStage("semantic.multiScaleObservation") {
                try GenerationEngine3MultiScaleObserver.observe(
                    provider: provider,
                    observationPassIdentity: passIdentities.observation,
                    into: &run,
                    collection: &observations,
                    diagnostics: &diagnostics
                )
            }
        _ = try require(
            multiScaleObservation.record,
            error: multiScaleObservation.error,
            domain: .sceneUnderstanding,
            operation: "Multi-Scale Observation"
        )

        let sceneResult = try publicationStage("semantic.sceneEvidenceAssembly") {
            try GenerationEngine3SceneEvidenceAssembler.assemble(
                collection: observations,
                observationPassIdentity: passIdentities.observation,
                into: &run,
                diagnostics: &diagnostics
            )
        }
        let sceneEvidence = try require(
            sceneResult.assembly,
            error: sceneResult.error,
            domain: .sceneUnderstanding,
            operation: "Scene Evidence Assembly"
        )

        // MARK: Visual Analysis

        let visualContext = GenerationEngine3VisualEvidenceContext(
            observationContext: observationContext,
            evidencePassIdentity: passIdentities.visualEvidence
        )
        var visualEvidenceCollection = GenerationEngine3VisualEvidenceCollection(
            context: visualContext
        )

        let structuralAnalysis =
            try publicationStage("semantic.structuralEvidenceAnalysis") {
                try GenerationEngine3StructuralEvidenceAnalyser.analyse(
                    observations: observations,
                    evidencePassIdentity: passIdentities.visualEvidence,
                    into: &run,
                    evidenceCollection: &visualEvidenceCollection,
                    diagnostics: &diagnostics
                )
            }
        _ = try require(
            structuralAnalysis.analysis,
            error: structuralAnalysis.error,
            domain: .visualAnalysis,
            operation: "Structural Evidence Analysis"
        )

        let colourAnalysis = try publicationStage("semantic.colourEvidenceAnalysis") {
            try GenerationEngine3ColourEvidenceAnalyser.analyse(
                observations: observations,
                evidencePassIdentity: passIdentities.visualEvidence,
                into: &run,
                evidenceCollection: &visualEvidenceCollection,
                diagnostics: &diagnostics
            )
        }
        _ = try require(
            colourAnalysis.analysis,
            error: colourAnalysis.error,
            domain: .visualAnalysis,
            operation: "Colour Evidence Analysis"
        )

        let spatialAnalysis = try publicationStage("semantic.spatialEvidenceAnalysis") {
            try GenerationEngine3SpatialEvidenceAnalyser.analyse(
                observations: observations,
                evidencePassIdentity: passIdentities.visualEvidence,
                into: &run,
                evidenceCollection: &visualEvidenceCollection,
                diagnostics: &diagnostics
            )
        }
        _ = try require(
            spatialAnalysis.analysis,
            error: spatialAnalysis.error,
            domain: .visualAnalysis,
            operation: "Spatial Evidence Analysis"
        )

        let crossDomainAnalysis =
            try publicationStage("semantic.crossDomainEvidenceAnalysis") {
                try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
                    evidencePassIdentity: passIdentities.visualEvidence,
                    into: &run,
                    evidenceCollection: &visualEvidenceCollection,
                    diagnostics: &diagnostics
                )
            }
        _ = try require(
            crossDomainAnalysis.analysis,
            error: crossDomainAnalysis.error,
            domain: .visualAnalysis,
            operation: "Cross-Domain Evidence Analysis"
        )

        let visualResult = try publicationStage("semantic.visualEvidenceAssembly") {
            try GenerationEngine3VisualEvidenceAssembler.assemble(
                collection: visualEvidenceCollection,
                evidencePassIdentity: passIdentities.visualEvidence,
                into: &run,
                diagnostics: &diagnostics
            )
        }
        let visualEvidence = try require(
            visualResult.assembly,
            error: visualResult.error,
            domain: .visualAnalysis,
            operation: "Visual Evidence Assembly"
        )

        // MARK: Artistic Interpretation

        let artisticContext = GenerationEngine3ArtisticFindingContext(
            evidenceContext: visualContext,
            interpretationPassIdentity: passIdentities.artisticInterpretation
        )
        var artisticFindings = GenerationEngine3ArtisticFindingCollection(
            context: artisticContext
        )

        let structuralInterpretation =
            try publicationStage("semantic.structuralInterpretation") {
                try GenerationEngine3StructuralInterpreter.interpret(
                    evidence: visualEvidenceCollection,
                    colourAddressedEvidence: colourAddressedEvidence,
                    interpretationPassIdentity: passIdentities.artisticInterpretation,
                    into: &run,
                    findingCollection: &artisticFindings,
                    diagnostics: &diagnostics
                )
            }
        _ = try require(
            structuralInterpretation.interpretation,
            error: structuralInterpretation.error,
            domain: .artisticInterpretation,
            operation: "Structural Interpretation"
        )

        let colourInterpretation = try publicationStage("semantic.colourInterpretation") {
            try GenerationEngine3ColourInterpreter.interpret(
                evidence: visualEvidenceCollection,
                colourAddressedEvidence: colourAddressedEvidence,
                interpretationPassIdentity: passIdentities.artisticInterpretation,
                into: &run,
                findingCollection: &artisticFindings,
                diagnostics: &diagnostics
            )
        }
        _ = try require(
            colourInterpretation.interpretation,
            error: colourInterpretation.error,
            domain: .artisticInterpretation,
            operation: "Colour Interpretation"
        )

        let spatialInterpretation = try publicationStage("semantic.spatialInterpretation") {
            try GenerationEngine3SpatialInterpreter.interpret(
                evidence: visualEvidenceCollection,
                colourAddressedEvidence: colourAddressedEvidence,
                interpretationPassIdentity: passIdentities.artisticInterpretation,
                into: &run,
                findingCollection: &artisticFindings,
                diagnostics: &diagnostics
            )
        }
        _ = try require(
            spatialInterpretation.interpretation,
            error: spatialInterpretation.error,
            domain: .artisticInterpretation,
            operation: "Spatial Interpretation"
        )

        // Validated association beside the evidence index. Planning receives
        // both read-only. Neither value is part of Artistic Intent or the
        // composition result.
        let findingEvidenceAssociations =
            try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
                collection: try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(),
                findings: artisticFindings,
                colourAddressedEvidence: colourAddressedEvidence,
                run: run
            )

        let intentResult = try publicationStage("semantic.artisticIntentAssembly") {
            try GenerationEngine3ArtisticIntentAssembler.assemble(
                collection: artisticFindings,
                interpretationPassIdentity: passIdentities.artisticInterpretation,
                into: &run,
                diagnostics: &diagnostics
            )
        }
        let artisticIntent = try require(
            intentResult.assembly,
            error: intentResult.error,
            domain: .artisticInterpretation,
            operation: "Artistic Intent Assembly"
        )

        // MARK: Artwork Planning

        let planningContext = GenerationEngine3PlanningDecisionContext(
            intentContext: artisticContext,
            planningPassIdentity: passIdentities.artworkPlanning
        )
        var planningDecisions = GenerationEngine3PlanningDecisionCollection(
            context: planningContext
        )

        let preservation = try publicationStage("semantic.preservationPlanning") {
            try GenerationEngine3PreservationPlanner.plan(
                intent: artisticIntent.intent,
                associations: findingEvidenceAssociations,
                colourAddressedEvidence: colourAddressedEvidence,
                planningPassIdentity: passIdentities.artworkPlanning,
                into: &run,
                decisionCollection: &planningDecisions,
                diagnostics: &diagnostics
            )
        }
        let preservationPlanning = try require(
            preservation.planning,
            error: preservation.error,
            domain: .artworkPlanning,
            operation: "Preservation Planning"
        )

        let simplification = try publicationStage("semantic.simplificationPlanning") {
            try GenerationEngine3SimplificationPlanner.plan(
                intent: artisticIntent.intent,
                preservationPlanning: preservationPlanning,
                associations: findingEvidenceAssociations,
                colourAddressedEvidence: colourAddressedEvidence,
                planningPassIdentity: passIdentities.artworkPlanning,
                into: &run,
                decisionCollection: &planningDecisions,
                diagnostics: &diagnostics
            )
        }
        let simplificationPlanning = try require(
            simplification.planning,
            error: simplification.error,
            domain: .artworkPlanning,
            operation: "Simplification Planning"
        )

        let detail = try publicationStage("semantic.detailPlanning") {
            try GenerationEngine3DetailPlanner.plan(
                intent: artisticIntent.intent,
                preservationPlanning: preservationPlanning,
                simplificationPlanning: simplificationPlanning,
                associations: findingEvidenceAssociations,
                colourAddressedEvidence: colourAddressedEvidence,
                planningPassIdentity: passIdentities.artworkPlanning,
                into: &run,
                decisionCollection: &planningDecisions,
                diagnostics: &diagnostics
            )
        }
        let detailPlanning = try require(
            detail.planning,
            error: detail.error,
            domain: .artworkPlanning,
            operation: "Detail Planning"
        )

        let density = try publicationStage("semantic.regionDensityPlanning") {
            try GenerationEngine3RegionDensityPlanner.plan(
                intent: artisticIntent.intent,
                preservationPlanning: preservationPlanning,
                simplificationPlanning: simplificationPlanning,
                detailPlanning: detailPlanning,
                associations: findingEvidenceAssociations,
                colourAddressedEvidence: colourAddressedEvidence,
                planningPassIdentity: passIdentities.artworkPlanning,
                into: &run,
                decisionCollection: &planningDecisions,
                diagnostics: &diagnostics
            )
        }
        _ = try require(
            density.planning,
            error: density.error,
            domain: .artworkPlanning,
            operation: "Region Density Planning"
        )

        let planResult = try publicationStage("semantic.artworkPlanAssembly") {
            try GenerationEngine3ArtworkPlanAssembler.assemble(
                collection: planningDecisions,
                planningPassIdentity: passIdentities.artworkPlanning,
                into: &run,
                diagnostics: &diagnostics
            )
        }
        let artworkPlan = try require(
            planResult.assembly,
            error: planResult.error,
            domain: .artworkPlanning,
            operation: "Artwork Plan Assembly"
        )

        // MARK: Artwork Authoring

        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            planningContext: planningContext,
            authoringPassIdentity: passIdentities.artworkAuthoring
        )
        var authoringDecisions = GenerationEngine3AuthoringDecisionCollection(
            context: authoringContext
        )

        let authoringStrategyResult =
            try publicationStage("semantic.authoringStrategy") {
                try GenerationEngine3AuthoringStrategist.strategise(
                    plan: artworkPlan.plan,
                    authoringPassIdentity: passIdentities.artworkAuthoring,
                    into: &run,
                    decisionCollection: &authoringDecisions,
                    diagnostics: &diagnostics
                )
            }
        let authoringStrategy = try require(
            authoringStrategyResult.strategy,
            error: authoringStrategyResult.error,
            domain: .artworkAuthoring,
            operation: "Authoring Strategy"
        )

        let structuralAuthoringResult =
            try publicationStage("semantic.structuralAuthoring") {
                try GenerationEngine3StructuralAuthor.author(
                    strategy: authoringStrategy,
                    plan: artworkPlan.plan,
                    authoringPassIdentity: passIdentities.artworkAuthoring,
                    into: &run,
                    decisionCollection: &authoringDecisions,
                    diagnostics: &diagnostics
                )
            }
        let structuralAuthoring = try require(
            structuralAuthoringResult.authoring,
            error: structuralAuthoringResult.error,
            domain: .artworkAuthoring,
            operation: "Structural Authoring"
        )

        let detailAuthoringResult = try publicationStage("semantic.detailAuthoring") {
            try GenerationEngine3DetailAuthor.author(
                structural: structuralAuthoring,
                strategy: authoringStrategy,
                plan: artworkPlan.plan,
                authoringPassIdentity: passIdentities.artworkAuthoring,
                into: &run,
                decisionCollection: &authoringDecisions,
                diagnostics: &diagnostics
            )
        }
        _ = try require(
            detailAuthoringResult.authoring,
            error: detailAuthoringResult.error,
            domain: .artworkAuthoring,
            operation: "Detail Authoring"
        )

        let representationResult =
            try publicationStage("semantic.artworkRepresentationAssembly") {
                try GenerationEngine3RepresentationAssembler.assemble(
                    collection: authoringDecisions,
                    authoringPassIdentity: passIdentities.artworkAuthoring,
                    into: &run,
                    diagnostics: &diagnostics
                )
            }
        let artworkRepresentation = try require(
            representationResult.assembly,
            error: representationResult.error,
            domain: .artworkAuthoring,
            operation: "Artwork Representation Assembly"
        )

        // MARK: Region Construction

        let constructionContext =
            GenerationEngine3RegionConstructionDecisionContext(
                authoringContext: authoringContext,
                constructionPassIdentity: passIdentities.regionConstruction
            )
        var constructionDecisions =
            GenerationEngine3RegionConstructionDecisionCollection(
                context: constructionContext
            )

        let constructionStrategyResult =
            try publicationStage("semantic.constructionStrategy") {
                try GenerationEngine3ConstructionStrategist.strategise(
                    representation: artworkRepresentation.representation,
                    constructionPassIdentity: passIdentities.regionConstruction,
                    into: &run,
                    decisionCollection: &constructionDecisions,
                    diagnostics: &diagnostics
                )
            }
        let constructionStrategy = try require(
            constructionStrategyResult.strategy,
            error: constructionStrategyResult.error,
            domain: .regionConstruction,
            operation: "Construction Strategy"
        )

        let primaryConstructionResult =
            try publicationStage("semantic.primaryRegionConstruction") {
                try GenerationEngine3PrimaryRegionConstructor.construct(
                    strategy: constructionStrategy,
                    representation: artworkRepresentation.representation,
                    constructionPassIdentity: passIdentities.regionConstruction,
                    into: &run,
                    decisionCollection: &constructionDecisions,
                    diagnostics: &diagnostics
                )
            }
        let primaryConstruction = try require(
            primaryConstructionResult.construction,
            error: primaryConstructionResult.error,
            domain: .regionConstruction,
            operation: "Primary Region Construction"
        )

        let secondaryConstructionResult =
            try publicationStage("semantic.secondaryRegionConstruction") {
                try GenerationEngine3SecondaryRegionConstructor.construct(
                    primary: primaryConstruction,
                    strategy: constructionStrategy,
                    representation: artworkRepresentation.representation,
                    constructionPassIdentity: passIdentities.regionConstruction,
                    into: &run,
                    decisionCollection: &constructionDecisions,
                    diagnostics: &diagnostics
                )
            }
        _ = try require(
            secondaryConstructionResult.construction,
            error: secondaryConstructionResult.error,
            domain: .regionConstruction,
            operation: "Secondary Region Construction"
        )

        let regionResult = try publicationStage("semantic.regionModelAssembly") {
            try GenerationEngine3RegionModelAssembler.assemble(
                collection: constructionDecisions,
                constructionPassIdentity: passIdentities.regionConstruction,
                into: &run,
                diagnostics: &diagnostics
            )
        }
        let regionModel = try require(
            regionResult.assembly,
            error: regionResult.error,
            domain: .regionConstruction,
            operation: "Region Model Assembly"
        )

        // MARK: Geometry Refinement

        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: constructionContext.artworkIdentity,
            runIdentity: constructionContext.runIdentity,
            sourceIdentity: constructionContext.sourceIdentity,
            configurationIdentity: constructionContext.configurationIdentity,
            constructionPassIdentity: constructionContext.constructionPassIdentity,
            refinementPassIdentity: passIdentities.geometryRefinement
        )
        var refinementDecisions =
            GenerationEngine3GeometryRefinementDecisionCollection(
                context: refinementContext
            )

        let refinementStrategyResult =
            try publicationStage("semantic.geometryRefinementStrategy") {
                try GenerationEngine3GeometryRefinementStrategist.strategise(
                    regionModel: regionModel.regionModel,
                    refinementPassIdentity: passIdentities.geometryRefinement,
                    into: &run,
                    decisionCollection: &refinementDecisions,
                    diagnostics: &diagnostics
                )
            }
        let refinementStrategy = try require(
            refinementStrategyResult.strategy,
            error: refinementStrategyResult.error,
            domain: .geometryRefinement,
            operation: "Geometry Refinement Strategy"
        )

        let primaryRefinementResult =
            try publicationStage("semantic.primaryGeometryRefinement") {
                try GenerationEngine3PrimaryGeometryRefiner.refine(
                    strategy: refinementStrategy,
                    regionModel: regionModel.regionModel,
                    refinementPassIdentity: passIdentities.geometryRefinement,
                    into: &run,
                    decisionCollection: &refinementDecisions,
                    diagnostics: &diagnostics
                )
            }
        let primaryRefinement = try require(
            primaryRefinementResult.refinement,
            error: primaryRefinementResult.error,
            domain: .geometryRefinement,
            operation: "Primary Geometry Refinement"
        )

        let secondaryRefinementResult =
            try publicationStage("semantic.secondaryGeometryRefinement") {
                try GenerationEngine3SecondaryGeometryRefiner.refine(
                    primary: primaryRefinement,
                    strategy: refinementStrategy,
                    regionModel: regionModel.regionModel,
                    policy: GenerationEngine3SecondaryGeometryRefinementPolicy(
                        kinds: GenerationEngine3SecondaryGeometryRefinementKind
                            .allCases
                            .filter { $0 != .secondaryBoundaryQuality },
                        requiresSecondaryRegionModelSupport: false
                    ),
                    refinementPassIdentity: passIdentities.geometryRefinement,
                    into: &run,
                    decisionCollection: &refinementDecisions,
                    diagnostics: &diagnostics
                )
            }
        _ = try require(
            secondaryRefinementResult.refinement,
            error: secondaryRefinementResult.error,
            domain: .geometryRefinement,
            operation: "Secondary Geometry Refinement"
        )

        let geometryResult =
            try publicationStage("semantic.refinedGeometryAssembly") {
                try GenerationEngine3RefinedGeometryAssembler.assemble(
                    collection: refinementDecisions,
                    refinementPassIdentity: passIdentities.geometryRefinement,
                    into: &run,
                    diagnostics: &diagnostics
                )
            }
        let refinedGeometry = try require(
            geometryResult.assembly,
            error: geometryResult.error,
            domain: .geometryRefinement,
            operation: "Refined Geometry Assembly"
        )

        // MARK: Paintability Evaluation

        let evaluationContext =
            GenerationEngine3PaintabilityEvaluationDecisionContext(
                artworkIdentity: refinementContext.artworkIdentity,
                runIdentity: refinementContext.runIdentity,
                sourceIdentity: refinementContext.sourceIdentity,
                configurationIdentity: refinementContext.configurationIdentity,
                constructionPassIdentity: refinementContext.constructionPassIdentity,
                refinementPassIdentity: refinementContext.refinementPassIdentity,
                evaluationPassIdentity: passIdentities.paintabilityEvaluation
            )
        var evaluationDecisions =
            GenerationEngine3PaintabilityEvaluationDecisionCollection(
                context: evaluationContext
            )

        let evaluationStrategyResult =
            try publicationStage("semantic.paintabilityEvaluationStrategy") {
                try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    evaluationPassIdentity: passIdentities.paintabilityEvaluation,
                    into: &run,
                    decisionCollection: &evaluationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let evaluationStrategy = try require(
            evaluationStrategyResult.strategy,
            error: evaluationStrategyResult.error,
            domain: .paintabilityEvaluation,
            operation: "Paintability Evaluation Strategy"
        )

        let primaryEvaluationResult =
            try publicationStage("semantic.primaryPaintabilityEvaluation") {
                try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
                    strategy: evaluationStrategy,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    policy: GenerationEngine3PrimaryPaintabilityEvaluationPolicy(
                        kinds: GenerationEngine3PrimaryPaintabilityEvaluationKind.allCases,
                        requiresPrimaryRefinedGeometrySupport: false
                    ),
                    evaluationPassIdentity: passIdentities.paintabilityEvaluation,
                    into: &run,
                    decisionCollection: &evaluationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let primaryEvaluation = try require(
            primaryEvaluationResult.evaluation,
            error: primaryEvaluationResult.error,
            domain: .paintabilityEvaluation,
            operation: "Primary Paintability Evaluation"
        )

        let secondaryEvaluationResult =
            try publicationStage("semantic.secondaryPaintabilityEvaluation") {
                try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
                    primary: primaryEvaluation,
                    strategy: evaluationStrategy,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    policy: GenerationEngine3SecondaryPaintabilityEvaluationPolicy(
                        kinds: GenerationEngine3SecondaryPaintabilityEvaluationKind.allCases,
                        requiresSecondaryRefinedGeometrySupport: false
                    ),
                    evaluationPassIdentity: passIdentities.paintabilityEvaluation,
                    into: &run,
                    decisionCollection: &evaluationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let secondaryEvaluation = try require(
            secondaryEvaluationResult.evaluation,
            error: secondaryEvaluationResult.error,
            domain: .paintabilityEvaluation,
            operation: "Secondary Paintability Evaluation"
        )

        let evaluationResult =
            try publicationStage("semantic.paintabilityEvaluationAssembly") {
                try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
                    strategy: evaluationStrategy,
                    primary: primaryEvaluation,
                    secondary: secondaryEvaluation,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    evaluationPassIdentity: passIdentities.paintabilityEvaluation,
                    into: &run,
                    decisionCollection: evaluationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let paintabilityEvaluation = try require(
            evaluationResult.assembly,
            error: evaluationResult.error,
            domain: .paintabilityEvaluation,
            operation: "Paintability Evaluation Assembly"
        )

        let identity = try publicationStage("identityLineageValidation.lateStageBinding") {
            GenerationEngine3LateStageCompactIdentityBinding(
                artworkIdentity: run.provenance.artworkIdentity,
                runIdentity: run.runIdentity,
                sourceIdentity: admission.sourceIdentity,
                configurationIdentity: run.configuration.identity
            )
        }

        // MARK: PE → QV compact boundary

        let paintabilityToQualityAuthority =
            try publicationStage("semantic.paintabilityToQualityProjection") {
                try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder
                    .project(
                        paintabilityEvaluation.evaluation,
                        refinedGeometry: refinedGeometry.refinedGeometry,
                        expecting: GenerationEngine3LateStageCompactProjectionExpectation(
                            sourceDomain: .paintabilityEvaluation,
                            identity: identity,
                            passLineage: GenerationEngine3LateStageCompactPassLineage(
                                authoringPassIdentity: passIdentities.artworkAuthoring,
                                constructionPassIdentity: passIdentities.regionConstruction,
                                refinementPassIdentity: passIdentities.geometryRefinement,
                                evaluationPassIdentity: passIdentities.paintabilityEvaluation
                            )
                        )
                    )
            }

        // MARK: Quality Validation

        let validationContext = GenerationEngine3QualityValidationDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: admission.sourceIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: passIdentities.artworkAuthoring,
            constructionPassIdentity: passIdentities.regionConstruction,
            refinementPassIdentity: passIdentities.geometryRefinement,
            evaluationPassIdentity: passIdentities.paintabilityEvaluation,
            validationPassIdentity: passIdentities.qualityValidation
        )
        var validationDecisions =
            GenerationEngine3QualityValidationDecisionCollection(
                context: validationContext
            )

        let validationStrategyResult =
            try publicationStage("semantic.qualityValidationStrategy") {
                try GenerationEngine3QualityValidationStrategist.strategise(
                    compactAuthority: paintabilityToQualityAuthority,
                    paintabilityEvaluation: paintabilityEvaluation.evaluation,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    regionModel: regionModel.regionModel,
                    artworkRepresentation: artworkRepresentation.representation,
                    validationPassIdentity: passIdentities.qualityValidation,
                    into: &run,
                    decisionCollection: &validationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let validationStrategy = try require(
            validationStrategyResult.strategy,
            error: validationStrategyResult.error,
            domain: .qualityValidation,
            operation: "Quality Validation Strategy"
        )

        let primaryValidationResult =
            try publicationStage("semantic.primaryQualityValidation") {
                try GenerationEngine3PrimaryQualityValidator.evaluate(
                    strategy: validationStrategy,
                    paintabilityEvaluation: paintabilityEvaluation.evaluation,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    regionModel: regionModel.regionModel,
                    artworkRepresentation: artworkRepresentation.representation,
                    policy: GenerationEngine3PrimaryQualityValidationPolicy(
                        kinds: [
                            .primaryOverallCoherence,
                            .primaryGenerationIntegrity,
                            .primaryValidationOrdering,
                            .primaryValidationPriority,
                            .primaryValidationReadiness,
                            .primaryValidationConfidence,
                        ],
                        requiresPaletteRealisationForColourPalette: false
                    ),
                    validationPassIdentity: passIdentities.qualityValidation,
                    into: &run,
                    decisionCollection: &validationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let primaryValidation = try require(
            primaryValidationResult.evaluation,
            error: primaryValidationResult.error,
            domain: .qualityValidation,
            operation: "Primary Quality Validation"
        )

        let secondaryValidationResult =
            try publicationStage("semantic.secondaryQualityValidation") {
                try GenerationEngine3SecondaryQualityValidator.evaluate(
                    primary: primaryValidation,
                    strategy: validationStrategy,
                    paintabilityEvaluation: paintabilityEvaluation.evaluation,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    regionModel: regionModel.regionModel,
                    artworkRepresentation: artworkRepresentation.representation,
                    policy: GenerationEngine3SecondaryQualityValidationPolicy(
                        kinds: [
                            .secondaryValidationOrdering,
                            .secondaryValidationPriority,
                            .secondaryValidationReadiness,
                            .secondaryValidationConfidence,
                        ],
                        requiresPaletteRealisationForColourPalette: false
                    ),
                    validationPassIdentity: passIdentities.qualityValidation,
                    into: &run,
                    decisionCollection: &validationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let secondaryValidation = try require(
            secondaryValidationResult.evaluation,
            error: secondaryValidationResult.error,
            domain: .qualityValidation,
            operation: "Secondary Quality Validation"
        )

        let validationResult =
            try publicationStage("semantic.qualityValidationAssembly") {
                try GenerationEngine3QualityValidationAssembler.assemble(
                    strategy: validationStrategy,
                    primary: primaryValidation,
                    secondary: secondaryValidation,
                    paintabilityEvaluation: paintabilityEvaluation.evaluation,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    regionModel: regionModel.regionModel,
                    artworkRepresentation: artworkRepresentation.representation,
                    validationPassIdentity: passIdentities.qualityValidation,
                    into: &run,
                    decisionCollection: validationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let qualityValidation = try require(
            validationResult.assembly,
            error: validationResult.error,
            domain: .qualityValidation,
            operation: "Quality Validation Assembly"
        )

        // MARK: QV → Annotation compact boundary

        let qualityToAnnotationAuthority =
            try publicationStage("semantic.qualityToAnnotationProjection") {
                try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
                    qualityValidation.validation,
                    paintabilityEvaluation: paintabilityEvaluation.evaluation,
                    expecting: GenerationEngine3LateStageCompactProjectionExpectation(
                        sourceDomain: .qualityValidation,
                        identity: identity,
                        passLineage: GenerationEngine3LateStageCompactPassLineage(
                            authoringPassIdentity: passIdentities.artworkAuthoring,
                            constructionPassIdentity: passIdentities.regionConstruction,
                            refinementPassIdentity: passIdentities.geometryRefinement,
                            evaluationPassIdentity: passIdentities.paintabilityEvaluation,
                            validationPassIdentity: passIdentities.qualityValidation
                        )
                    )
                )
            }

        // MARK: Annotation / Label Planning

        let annotationContext =
            GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                artworkIdentity: run.provenance.artworkIdentity,
                runIdentity: run.runIdentity,
                sourceIdentity: admission.sourceIdentity,
                configurationIdentity: run.configuration.identity,
                authoringPassIdentity: passIdentities.artworkAuthoring,
                constructionPassIdentity: passIdentities.regionConstruction,
                refinementPassIdentity: passIdentities.geometryRefinement,
                evaluationPassIdentity: passIdentities.paintabilityEvaluation,
                validationPassIdentity: passIdentities.qualityValidation,
                planningPassIdentity: passIdentities.annotationAndLabelPlanning
            )
        var annotationDecisions =
            GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
                context: annotationContext
            )

        let annotationStrategyResult =
            try publicationStage("semantic.annotationStrategy") {
                try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
                    compactAuthority: qualityToAnnotationAuthority,
                    qualityValidation: qualityValidation.validation,
                    paintabilityEvaluation: paintabilityEvaluation.evaluation,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    regionModel: regionModel.regionModel,
                    artworkRepresentation: artworkRepresentation.representation,
                    planningPassIdentity: passIdentities.annotationAndLabelPlanning,
                    into: &run,
                    decisionCollection: &annotationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let annotationStrategy = try require(
            annotationStrategyResult.strategy,
            error: annotationStrategyResult.error,
            domain: .labelPlanning,
            operation: "Annotation and Label Planning Strategy"
        )

        let primaryAnnotationResult =
            try publicationStage("semantic.primaryAnnotationPlanning") {
                try GenerationEngine3PrimaryAnnotationAndLabelPlanner.evaluate(
                    strategy: annotationStrategy,
                    qualityValidation: qualityValidation.validation,
                    paintabilityEvaluation: paintabilityEvaluation.evaluation,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    regionModel: regionModel.regionModel,
                    artworkRepresentation: artworkRepresentation.representation,
                    policy: GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy(
                        kinds: [
                            .primaryAnnotationEligibility,
                            .primaryLabelAssociation,
                            .primaryLabelPlacement,
                            .primaryPlanningOrdering,
                            .primaryPlanningPriority,
                            .primaryPlanningReadiness,
                            .primaryPlanningConfidence,
                        ]
                    ),
                    planningPassIdentity: passIdentities.annotationAndLabelPlanning,
                    into: &run,
                    decisionCollection: &annotationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let primaryAnnotation = try require(
            primaryAnnotationResult.evaluation,
            error: primaryAnnotationResult.error,
            domain: .labelPlanning,
            operation: "Primary Annotation and Label Planning"
        )

        let secondaryAnnotationResult =
            try publicationStage("semantic.secondaryAnnotationPlanning") {
                try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
                    primary: primaryAnnotation,
                    strategy: annotationStrategy,
                    qualityValidation: qualityValidation.validation,
                    paintabilityEvaluation: paintabilityEvaluation.evaluation,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    regionModel: regionModel.regionModel,
                    artworkRepresentation: artworkRepresentation.representation,
                    policy: GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy(
                        kinds: [
                            .secondaryPlanningOrdering,
                            .secondaryPlanningPriority,
                            .secondaryPlanningReadiness,
                            .secondaryPlanningConfidence,
                        ],
                        requiresRequiredPrimaryDecisions: false
                    ),
                    planningPassIdentity: passIdentities.annotationAndLabelPlanning,
                    into: &run,
                    decisionCollection: &annotationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let secondaryAnnotation = try require(
            secondaryAnnotationResult.evaluation,
            error: secondaryAnnotationResult.error,
            domain: .labelPlanning,
            operation: "Secondary Annotation and Label Planning"
        )

        let annotationResult =
            try publicationStage("semantic.annotationAssembly") {
                try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
                    strategy: annotationStrategy,
                    primary: primaryAnnotation,
                    secondary: secondaryAnnotation,
                    qualityValidation: qualityValidation.validation,
                    paintabilityEvaluation: paintabilityEvaluation.evaluation,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    regionModel: regionModel.regionModel,
                    artworkRepresentation: artworkRepresentation.representation,
                    planningPassIdentity: passIdentities.annotationAndLabelPlanning,
                    into: &run,
                    decisionCollection: annotationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let annotationAndLabelPlanning = try require(
            annotationResult.assembly,
            error: annotationResult.error,
            domain: .labelPlanning,
            operation: "Annotation and Label Planning Assembly"
        )

        // MARK: Annotation → Publication compact boundary

        let annotationToPublicationAuthority =
            try publicationStage("semantic.annotationToPublicationProjection") {
                try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder
                    .project(
                        annotationAndLabelPlanning.planning,
                        qualityValidation: qualityValidation.validation,
                        expecting: GenerationEngine3LateStageCompactProjectionExpectation(
                            sourceDomain: .labelPlanning,
                            identity: identity,
                            passLineage: GenerationEngine3LateStageCompactPassLineage(
                                authoringPassIdentity: passIdentities.artworkAuthoring,
                                constructionPassIdentity: passIdentities.regionConstruction,
                                refinementPassIdentity: passIdentities.geometryRefinement,
                                evaluationPassIdentity: passIdentities.paintabilityEvaluation,
                                validationPassIdentity: passIdentities.qualityValidation,
                                planningPassIdentity: passIdentities.annotationAndLabelPlanning
                            )
                        )
                    )
            }

        #if DEBUG
        fputs(
            "[GenerationEngine3] END publication.semanticDomainComposition | "
                + String(
                    format: "%.0fms",
                    (CFAbsoluteTimeGetCurrent() - _semanticDomainStarted) * 1000
                )
                + "\n",
            stderr
        )
        fflush(stderr)
        #endif

        // MARK: Publication

        let publicationContext = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: admission.sourceIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: passIdentities.artworkAuthoring,
            constructionPassIdentity: passIdentities.regionConstruction,
            refinementPassIdentity: passIdentities.geometryRefinement,
            evaluationPassIdentity: passIdentities.paintabilityEvaluation,
            validationPassIdentity: passIdentities.qualityValidation,
            planningPassIdentity: passIdentities.annotationAndLabelPlanning,
            publicationPassIdentity: passIdentities.publication
        )
        var publicationDecisions = GenerationEngine3PublicationDecisionCollection(
            context: publicationContext
        )

        let publicationStrategyResult =
            try publicationStage("strategy") {
                try GenerationEngine3PublicationStrategist.strategise(
                    compactAuthority: annotationToPublicationAuthority,
                    annotationAndLabelPlanning: annotationAndLabelPlanning.planning,
                    qualityValidation: qualityValidation.validation,
                    paintabilityEvaluation: paintabilityEvaluation.evaluation,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    regionModel: regionModel.regionModel,
                    artworkRepresentation: artworkRepresentation.representation,
                    publicationPassIdentity: passIdentities.publication,
                    into: &run,
                    decisionCollection: &publicationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let publicationStrategy = try require(
            publicationStrategyResult.strategy,
            error: publicationStrategyResult.error,
            domain: .publication,
            operation: "Publication Strategy"
        )

        let primaryPublicationResult =
            try publicationStage("primary") {
                try GenerationEngine3PrimaryPublisher.evaluate(
                    strategy: publicationStrategy,
                    annotationAndLabelPlanning: annotationAndLabelPlanning.planning,
                    qualityValidation: qualityValidation.validation,
                    paintabilityEvaluation: paintabilityEvaluation.evaluation,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    regionModel: regionModel.regionModel,
                    artworkRepresentation: artworkRepresentation.representation,
                    publicationPassIdentity: passIdentities.publication,
                    into: &run,
                    decisionCollection: &publicationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let primaryPublication = try require(
            primaryPublicationResult.evaluation,
            error: primaryPublicationResult.error,
            domain: .publication,
            operation: "Primary Publication"
        )

        let secondaryPublicationResult =
            try publicationStage("secondary") {
                try GenerationEngine3SecondaryPublisher.evaluate(
                    primary: primaryPublication,
                    strategy: publicationStrategy,
                    annotationAndLabelPlanning: annotationAndLabelPlanning.planning,
                    qualityValidation: qualityValidation.validation,
                    paintabilityEvaluation: paintabilityEvaluation.evaluation,
                    refinedGeometry: refinedGeometry.refinedGeometry,
                    regionModel: regionModel.regionModel,
                    artworkRepresentation: artworkRepresentation.representation,
                    publicationPassIdentity: passIdentities.publication,
                    into: &run,
                    decisionCollection: &publicationDecisions,
                    diagnostics: &diagnostics
                )
            }
        let secondaryPublication = try require(
            secondaryPublicationResult.evaluation,
            error: secondaryPublicationResult.error,
            domain: .publication,
            operation: "Secondary Publication"
        )

        let publicationResult = try publicationStage("assembly") {
            try GenerationEngine3PublicationAssembler.assemble(
                strategy: publicationStrategy,
                primary: primaryPublication,
                secondary: secondaryPublication,
                annotationAndLabelPlanning: annotationAndLabelPlanning.planning,
                qualityValidation: qualityValidation.validation,
                paintabilityEvaluation: paintabilityEvaluation.evaluation,
                refinedGeometry: refinedGeometry.refinedGeometry,
                regionModel: regionModel.regionModel,
                artworkRepresentation: artworkRepresentation.representation,
                publicationPassIdentity: passIdentities.publication,
                into: &run,
                decisionCollection: publicationDecisions,
                diagnostics: &diagnostics
            )
        }
        let publication = try require(
            publicationResult.assembly,
            error: publicationResult.error,
            domain: .publication,
            operation: "Publication Assembly"
        )

        // R5 stops at Export admission. No package projection or lifecycle
        // transition to `.published` occurs here. Physical artwork is optional:
        // existing semantic composition remains valid; a supplied physical
        // payload is admitted without generating or repairing physical data.
        let exportAdmission: GenerationEngine3PublicationExportAdmissionResult
        if let physicalPublication {
            exportAdmission = try publicationStage("exportAdmission") {
                GenerationEngine3PublicationExportAdmissionPolicy.admit(
                    assembly: publication,
                    physical: physicalPublication
                )
            }
        } else {
            exportAdmission = try publicationStage("semanticReadinessAdmission") {
                GenerationEngine3PublicationExportAdmissionPolicy.admit(
                    assembly: publication
                )
            }
        }
        let publicationExportContract = try require(
            exportAdmission.contract,
            error: exportAdmission.error,
            domain: .publication,
            operation: "Publication to Export Admission"
        )

        return try publicationStage("resultMaterialisation") {
            GenerationEngine3RuntimeCompositionResult(
                run: run,
                sceneEvidence: sceneEvidence,
                visualEvidence: visualEvidence,
                artisticIntent: artisticIntent,
                artworkPlan: artworkPlan,
                artworkRepresentation: artworkRepresentation,
                regionModel: regionModel,
                refinedGeometry: refinedGeometry,
                paintabilityEvaluation: paintabilityEvaluation,
                paintabilityToQualityAuthority: paintabilityToQualityAuthority,
                qualityValidation: qualityValidation,
                qualityToAnnotationAuthority: qualityToAnnotationAuthority,
                annotationAndLabelPlanning: annotationAndLabelPlanning,
                annotationToPublicationAuthority: annotationToPublicationAuthority,
                publication: publication,
                publicationExportContract: publicationExportContract,
                physicalPublicationPayload: publicationExportContract.physicalPayload,
                lateStageCardinality: GenerationEngine3RuntimeLateStageCardinality(
                    paintabilityAssembly: paintabilityEvaluation.decisionCount,
                    qualityStrategy: validationStrategy.decisions.count,
                    qualityAssembly: qualityValidation.decisionCount,
                    annotationStrategy: annotationStrategy.decisions.count,
                    annotationAssembly: annotationAndLabelPlanning.decisionCount,
                    publicationStrategy: publicationStrategy.decisions.count,
                    publicationAssembly: publication.decisionCount
                )
            )
        }
    }

    private static func publicationStage<T>(
        _ name: String,
        _ work: () throws -> T
    ) rethrows -> T {
        try GenerationEngine3StudioStageLog.publicationSubstage(name, work)
    }

    private static func require<Value>(
        _ value: Value?,
        error: GenerationEngine3ContractError?,
        domain: GenerationEngine3Domain,
        operation: String
    ) throws -> Value {
        if let value {
            return value
        }
        throw error ?? contractError(
            domain: domain,
            operation: operation,
            detail: "Stage returned neither an authoritative product nor a rejection error."
        )
    }

    private static func contractError(
        domain: GenerationEngine3Domain,
        operation: String,
        detail: String
    ) -> GenerationEngine3ContractError {
        GenerationEngine3ContractError(
            domain: domain,
            kind: .contractUnmet,
            detail: "Runtime composition \(operation) failed closed: \(detail)"
        )
    }
}
