//
//  GenerationEngine3SceneUnderstandingDomainValidationTests.swift
//  Jeska StudioTests
//
//  I3.4.7 — Scene Understanding domain validation.
//
//  Proves the implemented Scene Understanding pipeline (I3.4.1–I3.4.6)
//  satisfies SCENE_UNDERSTANDING_ARCHITECTURE.md. No Visual Analysis,
//  Artistic Interpretation, or generation behaviour is exercised. No new
//  Scene Understanding functionality is introduced.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SceneUnderstandingDomainValidationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-su-domain",
        artworkID: String = "artwork-su-domain",
        configID: String = "config-su-domain"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-su-domain")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "su-domain-source"
    ) throws -> GenerationEngine3RasterSourceProvider {
        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: GenerationEngine3SourceDescriptor(
                sourceReference: reference,
                sourceKind: .rasterImage
            ),
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = result else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Scene Understanding domain validation expected admission success."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeCollection(
        for run: GenerationEngine3Run,
        passID: String = "pass-su-domain"
    ) throws -> GenerationEngine3ObservationCollection {
        let context = try GenerationEngine3ObservationContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity(passID)
        )
        return GenerationEngine3ObservationCollection(context: context)
    }

    /// Full Scene Understanding observation pipeline through assembly.
    private func runSuccessfulSceneUnderstanding(
        reference: String = "su-domain-source",
        passID: String = "pass-su-domain",
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> (
        provider: GenerationEngine3RasterSourceProvider,
        collection: GenerationEngine3ObservationCollection,
        structural: GenerationEngine3StructuralObservationRecord,
        colour: GenerationEngine3ColourObservationRecord,
        spatial: GenerationEngine3SpatialObservationRecord,
        multiScale: GenerationEngine3MultiScaleObservationRecord,
        assembly: GenerationEngine3SceneEvidenceAssembly
    ) {
        let provider = try admit(&run, diagnostics: &diagnostics, reference: reference)
        var collection = try makeCollection(for: run, passID: passID)
        let pass = GenerationEngine3ObservationPassIdentity(passID)

        let structuralResult = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .observed(structural) = structuralResult else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Scene Understanding domain validation expected structural observation success."
            )
        }

        let colourResult = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .observed(colour) = colourResult else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Scene Understanding domain validation expected colour observation success."
            )
        }

        let spatialResult = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .observed(spatial) = spatialResult else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Scene Understanding domain validation expected spatial observation success."
            )
        }

        let multiScaleResult = try GenerationEngine3MultiScaleObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .observed(multiScale) = multiScaleResult else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Scene Understanding domain validation expected multi-scale observation success."
            )
        }

        let assemblyResult = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            observationPassIdentity: pass,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Scene Understanding domain validation expected scene evidence assembly success."
            )
        }

        return (provider, collection, structural, colour, spatial, multiScale, assembly)
    }

    private func assertAuthorshipFacetsAbsent(
        on run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let authorshipSlots: [GenerationEngine3FacetSlot] = [
            .sceneUnderstanding,
            .artisticIntent,
            .artworkPlan,
            .paletteDesign,
            .regionDesign,
            .geometry,
            .paintabilityFindings,
            .labelPlan,
            .qualityRecord,
            .publicationReadiness,
        ]
        for slot in authorshipSlots {
            XCTAssertEqual(
                run.canonicalArtwork.facetPresence(for: slot),
                .absent,
                "Facet \(slot.rawValue) must remain absent after Scene Understanding observation.",
                file: file,
                line: line
            )
        }
    }

    private func assertLifecycleRemainsAdmitted(
        _ run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(run.lifecycleStage, .admitted, file: file, line: line)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .admitted, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .understood, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .interpreted, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .planned, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .constructed, file: file, line: line)
    }

    // MARK: - Full Scene Understanding pipeline

    func testSuccessfulSceneUnderstandingPipelineCompletesWithoutAdvancingLifecycle() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let pipeline = try runSuccessfulSceneUnderstanding(into: &run, diagnostics: &diagnostics)

        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertAuthorshipFacetsAbsent(on: run)

        XCTAssertEqual(pipeline.structural.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.colour.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.spatial.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.multiScale.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.assembly.sourceIdentity, pipeline.provider.sourceIdentity)

        XCTAssertEqual(
            pipeline.collection.count,
            pipeline.structural.structuralObservations.count
                + pipeline.colour.colourObservations.count
                + pipeline.spatial.spatialObservations.count
                + pipeline.multiScale.multiScaleObservations.count
        )
        XCTAssertEqual(pipeline.assembly.observationCount, pipeline.collection.count)
        XCTAssertEqual(pipeline.assembly.groupCount, 4)
    }

    // MARK: - Observation Framework integrity (I3.4.1)

    func testObservationFrameworkInvariants() throws {
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-fw"),
            runIdentity: GenerationEngine3RunIdentity("run-fw"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-fw"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-fw"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-fw")
        )

        XCTAssertEqual(GenerationEngine3Observation.owningDomain, .sceneUnderstanding)
        XCTAssertEqual(GenerationEngine3ObservationCollection.owningDomain, .sceneUnderstanding)
        XCTAssertEqual(GenerationEngine3ObservationContext.owningDomain, .sceneUnderstanding)

        XCTAssertEqual(
            GenerationEngine3ObservationCategory.allCases,
            [
                .structural, .colour, .spatial, .boundary, .continuity, .texture,
                .gradient, .saliency, .similarity, .hierarchical, .scale,
                .confidence, .integrity,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3ObservationConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )

        var collection = GenerationEngine3ObservationCollection(context: context)
        let first = try collection.record(
            identifier: GenerationEngine3ObservationIdentifier("obs.b"),
            category: .colour,
            confidence: .weak,
            descriptor: "colour-b"
        )
        let second = try collection.record(
            identifier: GenerationEngine3ObservationIdentifier("obs.a"),
            category: .structural,
            confidence: .strong,
            descriptor: "structural-a"
        )

        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(collection.ordered.map(\.ordinal), [0, 1])
        XCTAssertEqual(
            collection.observations(in: .structural).map(\.identifier),
            [GenerationEngine3ObservationIdentifier("obs.a")]
        )
        XCTAssertTrue(context.isLinked(to: GenerationEngine3SourceIdentity("source-fw")))
        XCTAssertTrue(context.isOwnedBy(runIdentity: GenerationEngine3RunIdentity("run-fw")))
        XCTAssertTrue(context.belongs(to: GenerationEngine3ObservationPassIdentity("pass-fw")))

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3ObservationIdentifier("obs.a"),
                category: .spatial,
                confidence: .moderate,
                descriptor: "dup"
            )
        )
    }

    func testObservationIdentityAndOrderingInvariants() throws {
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-id"),
            runIdentity: GenerationEngine3RunIdentity("run-id"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-id"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-id"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-id")
        )

        let earlier = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("z-id"),
            category: .structural,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "earlier"
        )
        let later = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("a-id"),
            category: .colour,
            confidence: .strong,
            context: context,
            ordinal: 1,
            descriptor: "later"
        )
        let sameOrdinalLowerID = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("a-id"),
            category: .spatial,
            confidence: .weak,
            context: context,
            ordinal: 2,
            descriptor: "tie-a"
        )
        let sameOrdinalHigherID = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("b-id"),
            category: .scale,
            confidence: .ambiguous,
            context: context,
            ordinal: 2,
            descriptor: "tie-b"
        )

        XCTAssertTrue(earlier < later)
        XCTAssertTrue(sameOrdinalLowerID < sameOrdinalHigherID)
        XCTAssertEqual(
            GenerationEngine3ObservationIdentifier("same"),
            GenerationEngine3ObservationIdentifier("same")
        )
        XCTAssertNotEqual(
            GenerationEngine3ObservationIdentifier("same"),
            GenerationEngine3ObservationIdentifier("other")
        )
    }

    // MARK: - Ownership boundaries

    func testSceneUnderstandingOwnershipBoundaries() {
        XCTAssertEqual(GenerationEngine3StructuralObserver.domain, .sceneUnderstanding)
        XCTAssertEqual(GenerationEngine3ColourObserver.domain, .sceneUnderstanding)
        XCTAssertEqual(GenerationEngine3SpatialObserver.domain, .sceneUnderstanding)
        XCTAssertEqual(GenerationEngine3MultiScaleObserver.domain, .sceneUnderstanding)
        XCTAssertEqual(GenerationEngine3SceneEvidenceAssembler.domain, .sceneUnderstanding)

        XCTAssertEqual(GenerationEngine3StructuralObservation.owningDomain, .sceneUnderstanding)
        XCTAssertEqual(GenerationEngine3ColourObservation.owningDomain, .sceneUnderstanding)
        XCTAssertEqual(GenerationEngine3SpatialObservation.owningDomain, .sceneUnderstanding)
        XCTAssertEqual(GenerationEngine3MultiScaleObservation.owningDomain, .sceneUnderstanding)
        XCTAssertEqual(GenerationEngine3SceneEvidenceAssembly.owningDomain, .sceneUnderstanding)

        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .sceneUnderstanding),
            [.sceneUnderstanding]
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .artisticIntent,
                by: .sceneUnderstanding
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .artworkPlan,
                by: .sceneUnderstanding
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .regionDesign,
                by: .sceneUnderstanding
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .paletteDesign,
                by: .sceneUnderstanding
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .sourceIdentity,
                by: .sceneUnderstanding
            )
        )
    }

    // MARK: - Non-production of later-domain artefacts

    func testPipelineDoesNotProduceVisualEvidenceArtisticFindingsOrPlans() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        let facetsAfterAdmission = run.canonicalArtwork.facets
        let identityAfterAdmission = run.canonicalArtwork.identity
        let provenanceAfterAdmission = run.provenance

        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-su-domain")
        try populateAfterAdmission(
            provider: provider,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics,
            pass: pass
        )
        let assemblyResult = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            observationPassIdentity: pass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(assemblyResult.assembly)

        // Scene Evidence Assembly organises observations only — not Visual Evidence.
        XCTAssertFalse(assembly.groups.isEmpty)
        XCTAssertTrue(
            assembly.orderedObservations.allSatisfy { observation in
                GenerationEngine3ObservationCategory.allCases.contains(observation.category)
            }
        )

        // Observation / assembly must not mutate CAM facets, identity, or provenance.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.identity, identityAfterAdmission)
        XCTAssertEqual(run.provenance, provenanceAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertAuthorshipFacetsAbsent(on: run)
        assertLifecycleRemainsAdmitted(run)

        // Artwork Plan / Artistic Intent slots remain absent (no findings / plans).
        XCTAssertEqual(run.canonicalArtwork.artworkPlan.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.artisticIntent.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.sceneUnderstanding.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
    }

    private func populateAfterAdmission(
        provider: some GenerationEngine3SourceProvider,
        into run: inout GenerationEngine3Run,
        collection: inout GenerationEngine3ObservationCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        pass: GenerationEngine3ObservationPassIdentity
    ) throws {
        XCTAssertTrue(
            try GenerationEngine3StructuralObserver.observe(
                provider: provider,
                observationPassIdentity: pass,
                into: &run,
                collection: &collection,
                diagnostics: &diagnostics
            ).isObserved
        )
        XCTAssertTrue(
            try GenerationEngine3ColourObserver.observe(
                provider: provider,
                observationPassIdentity: pass,
                into: &run,
                collection: &collection,
                diagnostics: &diagnostics
            ).isObserved
        )
        XCTAssertTrue(
            try GenerationEngine3SpatialObserver.observe(
                provider: provider,
                observationPassIdentity: pass,
                into: &run,
                collection: &collection,
                diagnostics: &diagnostics
            ).isObserved
        )
        XCTAssertTrue(
            try GenerationEngine3MultiScaleObserver.observe(
                provider: provider,
                observationPassIdentity: pass,
                into: &run,
                collection: &collection,
                diagnostics: &diagnostics
            ).isObserved
        )
    }

    // MARK: - Provenance preservation

    func testSceneUnderstandingPreservesProvenanceAcrossPipeline() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)

        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity
        let configBefore = run.configuration.identity

        let pipeline = try runSuccessfulSceneUnderstanding(
            reference: "prov-source",
            passID: "pass-prov",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.runIdentity, runIdentityBefore)
        XCTAssertEqual(run.provenance.artworkIdentity, artworkBefore)
        XCTAssertEqual(run.provenance.enginePostureIdentity, postureBefore)
        XCTAssertEqual(run.configuration.identity, configBefore)
        XCTAssertEqual(run.provenance.sourceIdentity, pipeline.provider.sourceIdentity)

        let expectedContext = pipeline.collection.context
        XCTAssertEqual(pipeline.assembly.context, expectedContext)
        for observation in pipeline.assembly.orderedObservations {
            XCTAssertEqual(observation.context, expectedContext)
            XCTAssertTrue(observation.context.isLinked(to: pipeline.provider.sourceIdentity))
            XCTAssertTrue(observation.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(
                observation.context.belongs(to: GenerationEngine3ObservationPassIdentity("pass-prov"))
            )
        }
    }

    // MARK: - Observation grouping & assembly

    func testSceneEvidenceAssemblyGroupsAndOrdersObservationDomains() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulSceneUnderstanding(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(
            pipeline.assembly.categories,
            [.structural, .colour, .spatial, .scale]
        )

        for group in pipeline.assembly.groups {
            XCTAssertFalse(group.isEmpty)
            XCTAssertEqual(
                Set(group.observations.map(\.category)),
                [group.category]
            )
            XCTAssertEqual(
                group.observations,
                pipeline.collection.observations(in: group.category)
            )
        }

        var expectedFlat: [GenerationEngine3Observation] = []
        for category in GenerationEngine3SceneEvidenceAssemblyPolicy.observationDomainCategories {
            expectedFlat.append(contentsOf: pipeline.collection.observations(in: category))
        }
        XCTAssertEqual(
            pipeline.assembly.orderedObservations.map(\.identifier),
            expectedFlat.map(\.identifier)
        )
    }

    // MARK: - Diagnostics consistency

    func testSceneUnderstandingPipelineRecordsConsistentDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulSceneUnderstanding(
            reference: "diag-pipeline",
            into: &run,
            diagnostics: &diagnostics
        )

        let suDiagnostics = run.diagnostics.filter { $0.domain == .sceneUnderstanding }
        XCTAssertGreaterThanOrEqual(suDiagnostics.count, 5)

        XCTAssertTrue(suDiagnostics.contains { $0.detail.contains("Structural observations recorded") })
        XCTAssertTrue(suDiagnostics.contains { $0.detail.contains("Colour observations recorded") })
        XCTAssertTrue(suDiagnostics.contains { $0.detail.contains("Spatial observations recorded") })
        XCTAssertTrue(suDiagnostics.contains { $0.detail.contains("Multi-scale observations recorded") })
        XCTAssertTrue(suDiagnostics.contains { $0.detail.contains("Scene evidence assembled") })
        XCTAssertTrue(suDiagnostics.allSatisfy { $0.severity == .info })
        XCTAssertTrue(suDiagnostics.allSatisfy { $0.category == .contract })
        XCTAssertTrue(suDiagnostics.allSatisfy { $0.runIdentity == run.runIdentity })
    }

    // MARK: - Deterministic Scene Understanding

    func testDeterministicSceneUnderstandingPipeline() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det-su", configID: "config-det-su")
            var diagnostics = self.makeCollector(for: run)
            let pipeline = try self.runSuccessfulSceneUnderstanding(
                reference: "deterministic-su",
                passID: "pass-det-su",
                into: &run,
                diagnostics: &diagnostics
            )
            self.assertLifecycleRemainsAdmitted(run)
            return SceneUnderstandingDeterminismSnapshot(
                structuralIdentifiers: pipeline.structural.observations.map(\.identifier),
                colourIdentifiers: pipeline.colour.observations.map(\.identifier),
                spatialIdentifiers: pipeline.spatial.observations.map(\.identifier),
                multiScaleIdentifiers: pipeline.multiScale.observations.map(\.identifier),
                assemblyCategories: pipeline.assembly.categories,
                assemblyIdentifiers: pipeline.assembly.orderedObservations.map(\.identifier),
                assemblyDescriptors: pipeline.assembly.orderedObservations.map(\.descriptor),
                assemblyOrdinals: pipeline.assembly.orderedObservations.map(\.ordinal),
                collectionCount: pipeline.collection.count,
                lifecycleStage: run.lifecycleStage,
                sceneUnderstandingPresence: run.canonicalArtwork.facetPresence(for: .sceneUnderstanding)
            )
        }

        XCTAssertTrue(results.isDeterministic)
    }

    /// Equatable aggregate used only for Scene Understanding determinism checks.
    nonisolated private struct SceneUnderstandingDeterminismSnapshot: Equatable, Sendable {
        let structuralIdentifiers: [GenerationEngine3ObservationIdentifier]
        let colourIdentifiers: [GenerationEngine3ObservationIdentifier]
        let spatialIdentifiers: [GenerationEngine3ObservationIdentifier]
        let multiScaleIdentifiers: [GenerationEngine3ObservationIdentifier]
        let assemblyCategories: [GenerationEngine3ObservationCategory]
        let assemblyIdentifiers: [GenerationEngine3ObservationIdentifier]
        let assemblyDescriptors: [String]
        let assemblyOrdinals: [UInt64]
        let collectionCount: Int
        let lifecycleStage: GenerationEngine3LifecycleStage
        let sceneUnderstandingPresence: GenerationEngine3FacetPresence
    }

    // MARK: - Fail-closed ownership / eligibility

    func testSceneUnderstandingFailsClosedOnMismatchedPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run, passID: "pass-a")

        let result = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-b"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for mismatched pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(collection.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        assertAuthorshipFacetsAbsent(on: run)
    }

    func testSceneEvidenceAssemblyFailsClosedWhenObservationDomainsIncomplete() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-su-domain")

        let structural = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(structural.isObserved)

        let assembly = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            observationPassIdentity: pass,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(assembly.isAssembled)
        XCTAssertEqual(assembly.error?.kind, .contractUnmet)
        assertLifecycleRemainsAdmitted(run)
        assertAuthorshipFacetsAbsent(on: run)
    }

    // MARK: - Regression coverage I3.4.1 – I3.4.6

    func testRegressionI341ObservationFramework() throws {
        let context = try GenerationEngine3ObservationContext(
            coreIdentity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-i341"),
                runIdentity: GenerationEngine3RunIdentity("run-i341"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-i341"),
                sourceIdentity: GenerationEngine3SourceIdentity("source-i341")
            ),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-i341"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-i341")
        )
        var collection = GenerationEngine3ObservationCollection(context: context)
        let observation = try collection.record(
            identifier: GenerationEngine3ObservationIdentifier("framework.structural"),
            category: .structural,
            confidence: .moderate,
            descriptor: "framework-structural"
        )

        XCTAssertEqual(observation.category, .structural)
        XCTAssertEqual(observation.confidence, .moderate)
        XCTAssertEqual(observation.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered.first?.identifier, observation.identifier)
    }

    func testRegressionI342StructuralObservation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics, reference: "i342")
        var collection = try makeCollection(for: run, passID: "pass-i342")

        let result = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-i342"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        let record = try XCTUnwrap(result.record)
        XCTAssertEqual(
            record.structuralObservations.map(\.kind),
            GenerationEngine3StructuralObservationKind.allCases
        )
        XCTAssertEqual(collection.observations(in: .structural).count, record.structuralObservations.count)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
    }

    func testRegressionI343ColourObservation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics, reference: "i343")
        var collection = try makeCollection(for: run, passID: "pass-i343")

        let result = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-i343"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        let record = try XCTUnwrap(result.record)
        XCTAssertEqual(
            record.colourObservations.map(\.kind),
            GenerationEngine3ColourObservationKind.allCases
        )
        XCTAssertEqual(collection.observations(in: .colour).count, record.colourObservations.count)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
        assertLifecycleRemainsAdmitted(run)
    }

    func testRegressionI344SpatialObservation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics, reference: "i344")
        var collection = try makeCollection(for: run, passID: "pass-i344")

        let result = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-i344"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        let record = try XCTUnwrap(result.record)
        XCTAssertEqual(
            record.spatialObservations.map(\.kind),
            GenerationEngine3SpatialObservationKind.allCases
        )
        XCTAssertEqual(collection.observations(in: .spatial).count, record.spatialObservations.count)
        assertLifecycleRemainsAdmitted(run)
    }

    func testRegressionI345MultiScaleObservation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics, reference: "i345")
        var collection = try makeCollection(for: run, passID: "pass-i345")

        let result = try GenerationEngine3MultiScaleObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-i345"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        let record = try XCTUnwrap(result.record)
        XCTAssertEqual(
            record.multiScaleObservations.map(\.kind),
            GenerationEngine3MultiScaleObservationKind.allCases
        )
        XCTAssertEqual(collection.observations(in: .scale).count, record.multiScaleObservations.count)
        assertLifecycleRemainsAdmitted(run)
    }

    func testRegressionI346SceneEvidenceAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulSceneUnderstanding(
            reference: "i346",
            passID: "pass-i346",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(
            GenerationEngine3SceneEvidenceAssemblyResult.assembled(pipeline.assembly).isAssembled
        )
        XCTAssertEqual(pipeline.assembly.groupCount, 4)
        XCTAssertEqual(
            pipeline.assembly.categories,
            GenerationEngine3SceneEvidenceAssemblyPolicy.observationDomainCategories
        )
        assertLifecycleRemainsAdmitted(run)
        assertAuthorshipFacetsAbsent(on: run)
    }

    // MARK: - Domain observer category bindings

    func testObservationDomainCategoryBindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulSceneUnderstanding(into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(
            pipeline.structural.observations.allSatisfy { $0.category == .structural }
        )
        XCTAssertTrue(
            pipeline.colour.observations.allSatisfy { $0.category == .colour }
        )
        XCTAssertTrue(
            pipeline.spatial.observations.allSatisfy { $0.category == .spatial }
        )
        XCTAssertTrue(
            pipeline.multiScale.observations.allSatisfy { $0.category == .scale }
        )
    }
}
