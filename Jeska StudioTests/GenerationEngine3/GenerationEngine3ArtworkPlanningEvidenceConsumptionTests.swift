//
//  GenerationEngine3ArtworkPlanningEvidenceConsumptionTests.swift
//  Jeska StudioTests
//
//  E3.74L.5C.1 — Artwork Planning evidence consumption contract.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ArtworkPlanningEvidenceConsumptionTests: XCTestCase {

    func testResolutionIsNotCodable() {
        XCTAssertEqual(
            GenerationEngine3ArtworkPlanningEvidenceConsumption.owningDomain,
            .artworkPlanning
        )
        XCTAssertFalse(
            GenerationEngine3ArtworkPlanningEvidenceResolution.self is any Codable.Type
        )
    }

    func testBothNilSkipsValidationAndMatchesOmittedPlannerArguments() throws {
        let prepared = try makePrepared(identifier: "consumption-both-nil")
        let duplicateIntent = try intent(
            context: prepared.intent.context,
            findings: [
                prepared.intent.orderedFindings[0],
                prepared.intent.orderedFindings[0],
            ]
        )
        let resolution = try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
            associations: nil,
            colourAddressedEvidence: nil,
            intent: duplicateIntent,
            planningContext: prepared.planningContext,
            run: prepared.run
        )
        XCTAssertNil(resolution)

        let omitted = try planAllOmittingIndexes(prepared)
        let explicitNil = try planAll(prepared, associations: nil, colourAddressedEvidence: nil)
        assertSameDecisions(omitted, explicitNil)
    }

    func testLawfulEmptyAssociationWithNilEvidenceMatchesNilInputs() throws {
        let prepared = try makePrepared(identifier: "consumption-empty-nil-evidence")
        let associations = try emptyAssociation(on: prepared, evidence: nil)
        XCTAssertNil(associations.evidenceContext)
        XCTAssertTrue(associations.associations.isEmpty)

        let resolution = try admit(prepared, associations: associations, evidence: nil)
        let resolved = try XCTUnwrap(resolution)
        XCTAssertEqual(resolved.records(for: prepared.intent.orderedFindings[0].identifier), [])

        let baseline = try planAll(prepared, associations: nil, colourAddressedEvidence: nil)
        let planned = try planAll(prepared, associations: associations, colourAddressedEvidence: nil)
        assertSameDecisions(baseline, planned)
    }

    func testLawfulEmptyAssociationWithEmptyEvidenceIndexMatchesNilInputs() throws {
        let prepared = try makePrepared(identifier: "consumption-empty-index")
        let bundle = try evidenceBundle(on: prepared.run, source: prepared.source)
        let associations = try emptyAssociation(on: prepared, evidence: bundle.empty)
        XCTAssertEqual(associations.evidenceContext, bundle.empty.context)

        let resolution = try admit(prepared, associations: associations, evidence: bundle.empty)
        XCTAssertNotNil(resolution)
        XCTAssertEqual(
            try XCTUnwrap(resolution).records(for: prepared.intent.orderedFindings[0].identifier),
            []
        )

        let baseline = try planAll(prepared, associations: nil, colourAddressedEvidence: nil)
        let planned = try planAll(
            prepared,
            associations: associations,
            colourAddressedEvidence: bundle.empty
        )
        assertSameDecisions(baseline, planned)
    }

    func testAssociationWithoutEvidenceIndexIsRejected() throws {
        let prepared = try makePrepared(identifier: "consumption-association-without-index")
        let bundle = try evidenceBundle(on: prepared.run, source: prepared.source)
        let cited = try association(
            on: prepared,
            findingID: "finding-a",
            records: [bundle.records[0]],
            evidence: bundle.populated
        )
        assertRejected(
            try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                associations: cited,
                colourAddressedEvidence: nil,
                intent: prepared.intent,
                planningContext: prepared.planningContext,
                run: prepared.run
            ),
            kind: .contractUnmet,
            detail: "Artwork Planning evidence consumption requires a colour-addressed evidence index to resolve association evidence keys."
        )
        try assertEachPlannerRejects(
            prepared,
            associations: cited,
            colourAddressedEvidence: nil,
            kind: .contractUnmet,
            detail: "Artwork Planning evidence consumption requires a colour-addressed evidence index to resolve association evidence keys."
        )

        let contextual = try emptyAssociation(on: prepared, evidence: bundle.empty)
        assertRejected(
            try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                associations: contextual,
                colourAddressedEvidence: nil,
                intent: prepared.intent,
                planningContext: prepared.planningContext,
                run: prepared.run
            ),
            kind: .contractUnmet,
            detail: "Artwork Planning evidence consumption requires a colour-addressed evidence index when the association evidence context is present."
        )
    }

    func testEvidenceIndexWithoutAssociationIsRejected() throws {
        let prepared = try makePrepared(identifier: "consumption-index-without-association")
        let bundle = try evidenceBundle(on: prepared.run, source: prepared.source)
        let detail = "Artwork Planning evidence consumption requires an association index when a colour-addressed evidence index is supplied."
        for evidence in [bundle.empty, bundle.populated] {
            assertRejected(
                try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                    associations: nil,
                    colourAddressedEvidence: evidence,
                    intent: prepared.intent,
                    planningContext: prepared.planningContext,
                    run: prepared.run
                ),
                kind: .contractUnmet,
                detail: detail
            )
            try assertEachPlannerRejects(
                prepared,
                associations: nil,
                colourAddressedEvidence: evidence,
                kind: .contractUnmet,
                detail: detail
            )
        }
    }

    func testFindingContextMismatchesAreRejectedBeforePlanningWrites() throws {
        let prepared = try makePrepared(identifier: "consumption-context")
        let cases: [(GenerationEngine3ArtisticFindingEvidenceAssociationIndex, String)] = [
            (
                try emptyAssociation(on: try foreignPrepared(
                    matching: prepared,
                    identifier: "consumption-context-run",
                    runIdentity: "other-run"
                ), evidence: nil),
                "Artwork Planning association finding context run identity does not match the planning decision context."
            ),
            (
                try emptyAssociation(on: try foreignPrepared(
                    matching: prepared,
                    identifier: "consumption-context-config",
                    configurationIdentity: "other-config"
                ), evidence: nil),
                "Artwork Planning association finding context configuration identity does not match the planning decision context."
            ),
            (
                try emptyAssociation(on: try foreignPrepared(
                    matching: prepared,
                    identifier: "consumption-context-artwork",
                    artworkIdentity: "other-artwork"
                ), evidence: nil),
                "Artwork Planning association finding context artwork identity does not match the planning decision context."
            ),
            (
                try emptyAssociation(on: try foreignPrepared(
                    matching: prepared,
                    identifier: "consumption-context-source",
                    sourceReference: "other-source"
                ), evidence: nil),
                "Artwork Planning association finding context source identity does not match the planning decision context."
            ),
        ]
        for mismatch in cases {
            assertRejected(
                try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                    associations: mismatch.0,
                    colourAddressedEvidence: nil,
                    intent: prepared.intent,
                    planningContext: prepared.planningContext,
                    run: prepared.run
                ),
                kind: .ownershipViolation,
                detail: mismatch.1
            )
            try assertEachPlannerRejects(
                prepared,
                associations: mismatch.0,
                colourAddressedEvidence: nil,
                kind: .ownershipViolation,
                detail: mismatch.1
            )
        }
    }

    func testInterpretationPassMismatchIsRejected() throws {
        let prepared = try makePrepared(identifier: "consumption-interpretation-pass")
        let associations = try emptyAssociation(
            on: prepared,
            evidence: nil,
            interpretationPass: GenerationEngine3ArtisticInterpretationPassIdentity(
                "other-interpretation"
            )
        )
        let detail = "Artwork Planning association finding context does not preserve the planning interpretation pass."
        assertRejected(
            try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                associations: associations,
                colourAddressedEvidence: nil,
                intent: prepared.intent,
                planningContext: prepared.planningContext,
                run: prepared.run
            ),
            kind: .ownershipViolation,
            detail: detail
        )
        try assertEachPlannerRejects(
            prepared,
            associations: associations,
            colourAddressedEvidence: nil,
            kind: .ownershipViolation,
            detail: detail
        )
    }

    func testEvidencePassMismatchFailsAgainstArtisticIntentContext() throws {
        let prepared = try makePrepared(identifier: "consumption-evidence-pass")
        let associations = try emptyAssociation(
            on: prepared,
            evidence: nil,
            evidencePass: GenerationEngine3VisualEvidencePassIdentity("other-evidence-pass")
        )
        let detail = "Artwork Planning association finding context does not match Artistic Intent context."
        assertRejected(
            try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                associations: associations,
                colourAddressedEvidence: nil,
                intent: prepared.intent,
                planningContext: prepared.planningContext,
                run: prepared.run
            ),
            kind: .ownershipViolation,
            detail: detail
        )
        try assertEachPlannerRejects(
            prepared,
            associations: associations,
            colourAddressedEvidence: nil,
            kind: .ownershipViolation,
            detail: detail
        )
    }

    func testEvidenceContextMismatchIsRejected() throws {
        let prepared = try makePrepared(identifier: "consumption-evidence-context")
        let bundle = try evidenceBundle(on: prepared.run, source: prepared.source)
        let associations = try emptyAssociation(on: prepared, evidence: bundle.empty)
        let shifted = try emptyIndex(
            passes: bundle.passes,
            context: GenerationEngine3ColourAddressedEvidenceContext(
                analysisPassIdentity: GenerationEngine3ColourAddressedAnalysisPassIdentity(
                    "other-analysis-pass"
                ),
                sourceIdentity: bundle.empty.context.sourceIdentity,
                runIdentity: bundle.empty.context.runIdentity,
                configurationIdentity: bundle.empty.context.configurationIdentity,
                palettePassIdentity: bundle.empty.context.palettePassIdentity,
                regionPassIdentity: bundle.empty.context.regionPassIdentity
            )
        )
        let detail = "Artwork Planning colour-addressed evidence context does not match the association evidence context."
        assertRejected(
            try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                associations: associations,
                colourAddressedEvidence: shifted,
                intent: prepared.intent,
                planningContext: prepared.planningContext,
                run: prepared.run
            ),
            kind: .ownershipViolation,
            detail: detail
        )
        try assertEachPlannerRejects(
            prepared,
            associations: associations,
            colourAddressedEvidence: shifted,
            kind: .ownershipViolation,
            detail: detail
        )
    }

    func testLineageMismatchReturnsTheExistingEvidenceError() throws {
        let prepared = try makePrepared(identifier: "consumption-lineage")
        let bundle = try evidenceBundle(on: prepared.run, source: prepared.source)
        let associations = try emptyAssociation(on: prepared, evidence: bundle.empty)
        let cases: [(GenerationEngine3Run, GenerationEngine3FailureKind, String)] = [
            (
                try foreignPrepared(
                    matching: prepared,
                    identifier: "consumption-lineage-run",
                    runIdentity: "other-lineage-run"
                ).run,
                .ownershipViolation,
                "Colour-addressed evidence run identity does not match Generation Run identity."
            ),
            (
                try foreignPrepared(
                    matching: prepared,
                    identifier: "consumption-lineage-config",
                    configurationIdentity: "other-lineage-config"
                ).run,
                .ownershipViolation,
                "Colour-addressed evidence configuration identity does not match Generation Run configuration."
            ),
            (
                try foreignPrepared(
                    matching: prepared,
                    identifier: "consumption-lineage-source",
                    sourceReference: "other-lineage-source"
                ).run,
                .ownershipViolation,
                "Colour-addressed evidence Source Identity does not match the Generation Run or Canonical Artwork Model."
            ),
        ]
        for mismatch in cases {
            assertRejected(
                try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                    associations: associations,
                    colourAddressedEvidence: bundle.empty,
                    intent: prepared.intent,
                    planningContext: prepared.planningContext,
                    run: mismatch.0
                ),
                kind: mismatch.1,
                domain: .artisticInterpretation,
                detail: mismatch.2
            )
        }
    }

    func testDuplicateIntentFindingAndMismatchedFindingContextAreRejected() throws {
        let prepared = try makePrepared(identifier: "consumption-intent-findings")
        let associations = try emptyAssociation(on: prepared, evidence: nil)
        let finding = prepared.intent.orderedFindings[0]
        let duplicated = try intent(
            context: prepared.intent.context,
            findings: [finding, finding]
        )
        assertRejected(
            try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                associations: associations,
                colourAddressedEvidence: nil,
                intent: duplicated,
                planningContext: prepared.planningContext,
                run: prepared.run
            ),
            kind: .contractUnmet,
            detail: "Artwork Planning Artistic Intent finding identifier is duplicated."
        )

        var shiftedContext = prepared.intent.context
        shiftedContext = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: shiftedContext.artworkIdentity,
            runIdentity: shiftedContext.runIdentity,
            sourceIdentity: shiftedContext.sourceIdentity,
            configurationIdentity: shiftedContext.configurationIdentity,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("shifted-evidence"),
            interpretationPassIdentity: shiftedContext.interpretationPassIdentity
        )
        let shiftedFinding = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding-shifted"),
            category: .significance,
            confidence: .moderate,
            context: shiftedContext,
            ordinal: 1,
            descriptor: "colourFinding.colourHierarchy:finding-shifted",
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("visual-shifted")
        )
        let mismatched = try intent(
            context: prepared.intent.context,
            findings: [finding, shiftedFinding]
        )
        assertRejected(
            try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                associations: associations,
                colourAddressedEvidence: nil,
                intent: mismatched,
                planningContext: prepared.planningContext,
                run: prepared.run
            ),
            kind: .ownershipViolation,
            detail: "Artwork Planning Artistic Intent finding context does not match Artistic Intent context."
        )
    }

    func testMissingIntentFindingIsRejectedWithoutPartialWrites() throws {
        let prepared = try makePrepared(
            identifier: "consumption-missing-finding",
            structuralFindingIDs: ["finding-outside-intent"],
            includedGroups: [.colour]
        )
        XCTAssertFalse(
            prepared.intent.orderedFindings.contains {
                $0.identifier == GenerationEngine3ArtisticFindingIdentifier("finding-outside-intent")
            }
        )
        let bundle = try evidenceBundle(on: prepared.run, source: prepared.source)
        let associations = try association(
            on: prepared,
            findingID: "finding-outside-intent",
            records: [bundle.records[0]],
            evidence: bundle.populated
        )
        let detail = "Artwork Planning association finding identifier is not in Artistic Intent."
        assertRejected(
            try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                associations: associations,
                colourAddressedEvidence: bundle.populated,
                intent: prepared.intent,
                planningContext: prepared.planningContext,
                run: prepared.run
            ),
            kind: .contractUnmet,
            detail: detail
        )
        try assertEachPlannerRejects(
            prepared,
            associations: associations,
            colourAddressedEvidence: bundle.populated,
            kind: .contractUnmet,
            detail: detail
        )
    }

    func testMissingEvidenceKeyIsRejectedWithoutPartialWrites() throws {
        let prepared = try makePrepared(identifier: "consumption-missing-key")
        let bundle = try evidenceBundle(on: prepared.run, source: prepared.source)
        let associations = try association(
            on: prepared,
            findingID: "finding-a",
            records: [bundle.records[0]],
            evidence: bundle.populated
        )
        let detail = "Artwork Planning association evidence key is not in the colour-addressed evidence index."
        assertRejected(
            try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                associations: associations,
                colourAddressedEvidence: bundle.empty,
                intent: prepared.intent,
                planningContext: prepared.planningContext,
                run: prepared.run
            ),
            kind: .contractUnmet,
            detail: detail
        )
        try assertEachPlannerRejects(
            prepared,
            associations: associations,
            colourAddressedEvidence: bundle.empty,
            kind: .contractUnmet,
            detail: detail
        )
    }

    func testPartialCitationAndUncitedRecordsDoNotChangeDecisions() throws {
        let prepared = try makePrepared(identifier: "consumption-partial")
        let bundle = try evidenceBundle(on: prepared.run, source: prepared.source)
        XCTAssertGreaterThanOrEqual(bundle.records.count, 2)
        let cited = bundle.records[0]
        let uncited = bundle.records[1]
        let associations = try association(
            on: prepared,
            findingID: "finding-a",
            records: [cited],
            evidence: bundle.populated
        )
        let resolution = try XCTUnwrap(
            try admit(prepared, associations: associations, evidence: bundle.populated)
        )
        let citedID = GenerationEngine3ArtisticFindingIdentifier("finding-a")
        let uncitedID = GenerationEngine3ArtisticFindingIdentifier("finding-b")
        XCTAssertEqual(resolution.records(for: citedID), [cited])
        XCTAssertEqual(resolution.records(for: uncitedID), [])
        XCTAssertFalse(resolution.records(for: citedID).contains(uncited))
        XCTAssertNotEqual(resolution.records(for: citedID), bundle.populated.records)

        let baseline = try planAll(prepared, associations: nil, colourAddressedEvidence: nil)
        let planned = try planAll(
            prepared,
            associations: associations,
            colourAddressedEvidence: bundle.populated
        )
        assertSameDecisions(baseline, planned)
        XCTAssertFalse(planned.decisions(in: .preservation).isEmpty)
        XCTAssertFalse(planned.decisions(in: .simplification).isEmpty)
        XCTAssertFalse(planned.decisions(in: .detail).isEmpty)
        XCTAssertFalse(planned.decisions(in: .regionDensity).isEmpty)
    }

    func testResolverPreservesAssociationKeyOrder() throws {
        let prepared = try makePrepared(identifier: "consumption-key-order")
        let bundle = try evidenceBundle(on: prepared.run, source: prepared.source)
        XCTAssertGreaterThanOrEqual(bundle.records.count, 2)
        let associations = try association(
            on: prepared,
            findingID: "finding-a",
            records: bundle.records,
            evidence: bundle.populated
        )
        let resolution = try XCTUnwrap(
            try admit(prepared, associations: associations, evidence: bundle.populated)
        )
        XCTAssertEqual(
            resolution.records(
                for: GenerationEngine3ArtisticFindingIdentifier("finding-a")
            ),
            bundle.records
        )
        XCTAssertEqual(
            resolution.records(
                for: GenerationEngine3ArtisticFindingIdentifier("finding-b")
            ),
            []
        )
        XCTAssertEqual(
            associations.associations[0].evidenceKeys,
            bundle.records.map(\.key)
        )
    }

    func testSemanticCompositionWithNilAndEmptyEvidenceProducesTheSamePlan() throws {
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: "consumption-semantic-fixture",
            sourceKind: .rasterImage,
            suitability: .suitable
        )
        let run = GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("consumption-semantic-run"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("consumption-semantic-config")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("consumption-semantic-artwork"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "consumption-semantic-posture"
                )
            )
        )
        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: descriptor.derivedSourceIdentity,
            sourceReference: descriptor.sourceReference
        )
        let passes = GenerationEngine3RuntimePassIdentities(
            observation: GenerationEngine3ObservationPassIdentity("consumption-observe"),
            visualEvidence: GenerationEngine3VisualEvidencePassIdentity("consumption-visual"),
            artisticInterpretation: GenerationEngine3ArtisticInterpretationPassIdentity(
                "consumption-interpret"
            ),
            artworkPlanning: GenerationEngine3ArtworkPlanningPassIdentity("consumption-plan"),
            artworkAuthoring: GenerationEngine3ArtworkAuthoringPassIdentity("consumption-author"),
            regionConstruction: GenerationEngine3RegionConstructionPassIdentity("consumption-construct"),
            geometryRefinement: GenerationEngine3GeometryRefinementPassIdentity("consumption-refine"),
            paintabilityEvaluation: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "consumption-evaluate"
            ),
            qualityValidation: GenerationEngine3QualityValidationPassIdentity("consumption-validate"),
            annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
                "consumption-annotate"
            ),
            publication: GenerationEngine3PublicationPassIdentity("consumption-publish")
        )
        let empty = try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
            runIdentity: run.runIdentity,
            configurationIdentity: run.configuration.identity,
            sourceIdentity: descriptor.derivedSourceIdentity
        )
        XCTAssertTrue(empty.isEmpty)

        let omitted = try GenerationEngine3RuntimeComposer.compose(
            descriptor: descriptor,
            provider: provider,
            run: run,
            passIdentities: passes
        )
        let explicitNil = try GenerationEngine3RuntimeComposer.compose(
            descriptor: descriptor,
            provider: provider,
            run: run,
            passIdentities: passes,
            colourAddressedEvidence: nil
        )
        let supplied = try GenerationEngine3RuntimeComposer.compose(
            descriptor: descriptor,
            provider: provider,
            run: run,
            passIdentities: passes,
            colourAddressedEvidence: empty
        )

        XCTAssertEqual(omitted.artworkPlan, explicitNil.artworkPlan)
        XCTAssertEqual(omitted.artworkPlan, supplied.artworkPlan)
        XCTAssertEqual(omitted.artworkPlan.plan.decisions, supplied.artworkPlan.plan.decisions)
        XCTAssertEqual(omitted.artisticIntent, supplied.artisticIntent)
        XCTAssertEqual(omitted.artworkRepresentation, supplied.artworkRepresentation)
        XCTAssertEqual(omitted.publicationExportContract, supplied.publicationExportContract)
        XCTAssertFalse(supplied.artworkPlan.plan.decisions.decisions(in: .preservation).isEmpty)
        let resultLabels = Mirror(reflecting: supplied).children.compactMap(\.label)
        let intentLabels = Mirror(reflecting: supplied.artisticIntent.intent).children.compactMap(\.label)
        XCTAssertFalse(resultLabels.contains { $0.localizedCaseInsensitiveContains("association") })
        XCTAssertFalse(intentLabels.contains { $0.localizedCaseInsensitiveContains("association") })
        XCTAssertFalse(resultLabels.contains { $0.localizedCaseInsensitiveContains("colourAddressed") })
    }

    // MARK: - Planning

    private struct Prepared {
        var run: GenerationEngine3Run
        let source: GenerationEngine3SourceIdentity
        let sourceReference: String
        let findings: GenerationEngine3ArtisticFindingCollection
        let intent: GenerationEngine3ArtisticIntent
        let planningContext: GenerationEngine3PlanningDecisionContext
    }

    private struct EvidenceBundle {
        let passes: GenerationEngine3PhysicalEvidenceInputFixtures.Passes
        let populated: GenerationEngine3ColourAddressedEvidenceIndex
        let empty: GenerationEngine3ColourAddressedEvidenceIndex
        let records: [GenerationEngine3ColourAddressedEvidence]
    }

    private let planningPass = GenerationEngine3ArtworkPlanningPassIdentity(
        "planning-pass-evidence-consumption"
    )

    private func makePrepared(
        identifier: String,
        colourFindingIDs: [String] = ["finding-a", "finding-b"],
        structuralFindingIDs: [String] = [],
        includedGroups: [GenerationEngine3ArtisticIntentGroupKind] = [.colour],
        runIdentity: String? = nil,
        artworkIdentity: String? = nil,
        configurationIdentity: String? = nil,
        sourceReference: String? = nil,
        interpretationPassID: String = "evidence-consumption-interpretation",
        evidencePassID: String = "evidence-consumption-evidence"
    ) throws -> Prepared {
        var run = GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runIdentity ?? identifier),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(
                    configurationIdentity ?? "\(identifier)-config"
                )
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(
                    artworkIdentity ?? "\(identifier)-artwork"
                ),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("\(identifier)-posture")
            )
        )
        let reference = sourceReference ?? "\(identifier)-source"
        var diagnostics = GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: reference,
            sourceKind: .rasterImage
        )
        let admission = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case .admitted = admission else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .admissionRejected,
                detail: "Evidence consumption test admission failed."
            )
        }
        let source = try XCTUnwrap(run.provenance.sourceIdentity)
        var findings = GenerationEngine3ArtisticFindingCollection(
            context: GenerationEngine3ArtisticFindingContext(
                artworkIdentity: run.provenance.artworkIdentity,
                runIdentity: run.runIdentity,
                sourceIdentity: source,
                configurationIdentity: run.configuration.identity,
                evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity(evidencePassID),
                interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(
                    interpretationPassID
                )
            )
        )
        for findingID in colourFindingIDs {
            try findings.record(
                identifier: GenerationEngine3ArtisticFindingIdentifier(findingID),
                category: .significance,
                confidence: .moderate,
                descriptor: "colourFinding.colourHierarchy:\(findingID)",
                sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("visual-\(findingID)")
            )
        }
        for findingID in structuralFindingIDs {
            try findings.record(
                identifier: GenerationEngine3ArtisticFindingIdentifier(findingID),
                category: .structuralImportance,
                confidence: .moderate,
                descriptor: "structuralFinding.structuralImportance:\(findingID)",
                sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("visual-\(findingID)")
            )
        }
        let assembly = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: findings,
            policy: GenerationEngine3ArtisticIntentAssemblyPolicy(
                includedGroups: includedGroups,
                requiredGroups: includedGroups
            ),
            interpretationPassIdentity: findings.context.interpretationPassIdentity,
            into: &run,
            diagnostics: &diagnostics
        )
        guard let intent = assembly.assembly?.intent else {
            throw assembly.error ?? GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Evidence consumption test intent assembly failed."
            )
        }
        let planningContext = GenerationEngine3PlanningDecisionContext(
            intentContext: intent.context,
            planningPassIdentity: planningPass
        )
        return Prepared(
            run: run,
            source: source,
            sourceReference: reference,
            findings: findings,
            intent: intent,
            planningContext: planningContext
        )
    }

    private func foreignPrepared(
        matching prepared: Prepared,
        identifier: String,
        runIdentity: String? = nil,
        artworkIdentity: String? = nil,
        configurationIdentity: String? = nil,
        sourceReference: String? = nil
    ) throws -> Prepared {
        try makePrepared(
            identifier: identifier,
            runIdentity: runIdentity ?? prepared.run.runIdentity.provenanceString,
            artworkIdentity: artworkIdentity ?? prepared.run.provenance.artworkIdentity.provenanceString,
            configurationIdentity: configurationIdentity
                ?? prepared.run.configuration.identity.provenanceString,
            sourceReference: sourceReference ?? prepared.sourceReference
        )
    }

    private func emptyAssociation(
        on prepared: Prepared,
        evidence: GenerationEngine3ColourAddressedEvidenceIndex?,
        interpretationPass: GenerationEngine3ArtisticInterpretationPassIdentity? = nil,
        evidencePass: GenerationEngine3VisualEvidencePassIdentity? = nil
    ) throws -> GenerationEngine3ArtisticFindingEvidenceAssociationIndex {
        let context = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: prepared.findings.context.artworkIdentity,
            runIdentity: prepared.findings.context.runIdentity,
            sourceIdentity: prepared.findings.context.sourceIdentity,
            configurationIdentity: prepared.findings.context.configurationIdentity,
            evidencePassIdentity: evidencePass ?? prepared.findings.context.evidencePassIdentity,
            interpretationPassIdentity: interpretationPass
                ?? prepared.findings.context.interpretationPassIdentity
        )
        let findings = context == prepared.findings.context
            ? prepared.findings
            : GenerationEngine3ArtisticFindingCollection(context: context)
        return try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
            collection: try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(),
            findings: findings,
            colourAddressedEvidence: evidence,
            run: prepared.run
        )
    }

    private func association(
        on prepared: Prepared,
        findingID: String,
        records: [GenerationEngine3ColourAddressedEvidence],
        evidence: GenerationEngine3ColourAddressedEvidenceIndex
    ) throws -> GenerationEngine3ArtisticFindingEvidenceAssociationIndex {
        let row = try GenerationEngine3ArtisticFindingEvidenceAssociationRecord(
            findingIdentifier: GenerationEngine3ArtisticFindingIdentifier(findingID),
            evidenceKeys: try records.map {
                try GenerationEngine3ColourAddressedEvidenceKeyRecord($0.key)
            }
        )
        return try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
            collection: try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(
                associations: [row]
            ),
            findings: prepared.findings,
            colourAddressedEvidence: evidence,
            run: prepared.run
        )
    }

    private func evidenceBundle(
        on run: GenerationEngine3Run,
        source: GenerationEngine3SourceIdentity
    ) throws -> EvidenceBundle {
        let passes = try GenerationEngine3PhysicalEvidenceInputFixtures.passes(
            runIdentity: run.runIdentity,
            configurationIdentity: run.configuration.identity,
            sourceIdentity: source
        )
        let context = GenerationEngine3ColourAddressedEvidenceContext(
            analysisPassIdentity: GenerationEngine3ColourAddressedAnalysisPassIdentity(
                "pass-physical-evidence-input"
            ),
            sourceIdentity: source,
            runIdentity: run.runIdentity,
            configurationIdentity: run.configuration.identity,
            palettePassIdentity: passes.palette.passIdentity,
            regionPassIdentity: passes.regions.passIdentity
        )
        var records: [GenerationEngine3ColourAddressedEvidence] = []
        for region in passes.regions.regions {
            records.append(
                try GenerationEngine3ColourAddressedEvidence(
                    analysisPassIdentity: context.analysisPassIdentity,
                    measurementPolicyIdentifier: "ge3.colour-addressed.region-pixel-count.v1",
                    featureIdentifier: "regionPixelCount",
                    scope: .region(region.identity),
                    sourceIdentity: context.sourceIdentity,
                    runIdentity: context.runIdentity,
                    configurationIdentity: context.configurationIdentity,
                    palettePassIdentity: context.palettePassIdentity,
                    regionPassIdentity: context.regionPassIdentity,
                    canonicalValue: String(spanCount(region)),
                    assessment: .verified
                )
            )
        }
        records.sort()
        let populated = try buildIndex(records: records, context: context, passes: passes)
        let empty = try buildIndex(records: [], context: context, passes: passes)
        return EvidenceBundle(
            passes: passes,
            populated: populated,
            empty: empty,
            records: records
        )
    }

    private func emptyIndex(
        passes: GenerationEngine3PhysicalEvidenceInputFixtures.Passes,
        context: GenerationEngine3ColourAddressedEvidenceContext
    ) throws -> GenerationEngine3ColourAddressedEvidenceIndex {
        try buildIndex(records: [], context: context, passes: passes)
    }

    private func buildIndex(
        records: [GenerationEngine3ColourAddressedEvidence],
        context: GenerationEngine3ColourAddressedEvidenceContext,
        passes: GenerationEngine3PhysicalEvidenceInputFixtures.Passes
    ) throws -> GenerationEngine3ColourAddressedEvidenceIndex {
        let citationIndex = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: passes.palette,
            regions: passes.regions
        )
        return try GenerationEngine3ColourAddressedEvidenceBuilder.build(
            records: records,
            context: context,
            raster: passes.raster,
            palette: passes.palette,
            regions: passes.regions,
            citationIndex: citationIndex
        )
    }

    private func spanCount(_ region: GenerationEngine3PhysicalRegion) -> UInt64 {
        region.spans.reduce(UInt64(0)) { partial, span in
            partial + UInt64(span.xEnd - span.xStart)
        }
    }

    private func intent(
        context: GenerationEngine3ArtisticFindingContext,
        findings: [GenerationEngine3ArtisticFinding]
    ) throws -> GenerationEngine3ArtisticIntent {
        GenerationEngine3ArtisticIntent(
            context: context,
            groups: [
                try GenerationEngine3ArtisticFindingGroup(kind: .colour, findings: findings),
            ],
            interpretationConfidence: .moderate
        )
    }

    private func admit(
        _ prepared: Prepared,
        associations: GenerationEngine3ArtisticFindingEvidenceAssociationIndex?,
        evidence: GenerationEngine3ColourAddressedEvidenceIndex?
    ) throws -> GenerationEngine3ArtworkPlanningEvidenceResolution? {
        try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
            associations: associations,
            colourAddressedEvidence: evidence,
            intent: prepared.intent,
            planningContext: prepared.planningContext,
            run: prepared.run
        )
    }

    private func planAllOmittingIndexes(
        _ prepared: Prepared
    ) throws -> GenerationEngine3PlanningDecisionCollection {
        try runPlanners(prepared, passIndexes: false, associations: nil, colourAddressedEvidence: nil)
    }

    private func planAll(
        _ prepared: Prepared,
        associations: GenerationEngine3ArtisticFindingEvidenceAssociationIndex?,
        colourAddressedEvidence: GenerationEngine3ColourAddressedEvidenceIndex?
    ) throws -> GenerationEngine3PlanningDecisionCollection {
        try runPlanners(
            prepared,
            passIndexes: true,
            associations: associations,
            colourAddressedEvidence: colourAddressedEvidence
        )
    }

    private func runPlanners(
        _ prepared: Prepared,
        passIndexes: Bool,
        associations: GenerationEngine3ArtisticFindingEvidenceAssociationIndex?,
        colourAddressedEvidence: GenerationEngine3ColourAddressedEvidenceIndex?
    ) throws -> GenerationEngine3PlanningDecisionCollection {
        var run = prepared.run
        var diagnostics = GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
        var decisions = GenerationEngine3PlanningDecisionCollection(context: prepared.planningContext)
        let preservation: GenerationEngine3PreservationPlanningResult
        if passIndexes {
            preservation = try GenerationEngine3PreservationPlanner.plan(
                intent: prepared.intent,
                associations: associations,
                colourAddressedEvidence: colourAddressedEvidence,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisions,
                diagnostics: &diagnostics
            )
        } else {
            preservation = try GenerationEngine3PreservationPlanner.plan(
                intent: prepared.intent,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisions,
                diagnostics: &diagnostics
            )
        }
        let preservationPlanning = try XCTUnwrap(preservation.planning)
        let simplification: GenerationEngine3SimplificationPlanningResult
        if passIndexes {
            simplification = try GenerationEngine3SimplificationPlanner.plan(
                intent: prepared.intent,
                preservationPlanning: preservationPlanning,
                associations: associations,
                colourAddressedEvidence: colourAddressedEvidence,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisions,
                diagnostics: &diagnostics
            )
        } else {
            simplification = try GenerationEngine3SimplificationPlanner.plan(
                intent: prepared.intent,
                preservationPlanning: preservationPlanning,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisions,
                diagnostics: &diagnostics
            )
        }
        let simplificationPlanning = try XCTUnwrap(simplification.planning)
        let detail: GenerationEngine3DetailPlanningResult
        if passIndexes {
            detail = try GenerationEngine3DetailPlanner.plan(
                intent: prepared.intent,
                preservationPlanning: preservationPlanning,
                simplificationPlanning: simplificationPlanning,
                associations: associations,
                colourAddressedEvidence: colourAddressedEvidence,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisions,
                diagnostics: &diagnostics
            )
        } else {
            detail = try GenerationEngine3DetailPlanner.plan(
                intent: prepared.intent,
                preservationPlanning: preservationPlanning,
                simplificationPlanning: simplificationPlanning,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisions,
                diagnostics: &diagnostics
            )
        }
        let detailPlanning = try XCTUnwrap(detail.planning)
        let density: GenerationEngine3RegionDensityPlanningResult
        if passIndexes {
            density = try GenerationEngine3RegionDensityPlanner.plan(
                intent: prepared.intent,
                preservationPlanning: preservationPlanning,
                simplificationPlanning: simplificationPlanning,
                detailPlanning: detailPlanning,
                associations: associations,
                colourAddressedEvidence: colourAddressedEvidence,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisions,
                diagnostics: &diagnostics
            )
        } else {
            density = try GenerationEngine3RegionDensityPlanner.plan(
                intent: prepared.intent,
                preservationPlanning: preservationPlanning,
                simplificationPlanning: simplificationPlanning,
                detailPlanning: detailPlanning,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisions,
                diagnostics: &diagnostics
            )
        }
        _ = try XCTUnwrap(density.planning)
        return decisions
    }

    private func assertEachPlannerRejects(
        _ prepared: Prepared,
        associations: GenerationEngine3ArtisticFindingEvidenceAssociationIndex?,
        colourAddressedEvidence: GenerationEngine3ColourAddressedEvidenceIndex?,
        kind: GenerationEngine3FailureKind,
        detail: String,
        domain: GenerationEngine3Domain = .artworkPlanning
    ) throws {
        var run = prepared.run
        let preservationBeforeRun = run
        var diagnostics = GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
        var decisions = GenerationEngine3PlanningDecisionCollection(context: prepared.planningContext)
        let preservationBefore = decisions
        let preservationResult = try GenerationEngine3PreservationPlanner.plan(
            intent: prepared.intent,
            associations: associations,
            colourAddressedEvidence: colourAddressedEvidence,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisions,
            diagnostics: &diagnostics
        )
        assertPlannerRejection(
            error: preservationResult.error,
            decisions: decisions,
            before: preservationBefore,
            run: run,
            beforeRun: preservationBeforeRun,
            diagnostics: diagnostics,
            kind: kind,
            domain: domain,
            detail: detail
        )

        let preserved = try successfulPreservation(prepared)
        var simplificationRun = preserved.run
        let simplificationBeforeRun = simplificationRun
        var simplificationDiagnostics = GenerationEngine3DiagnosticCollector(
            runIdentity: simplificationRun.runIdentity
        )
        var simplificationDecisions = preserved.decisions
        let simplificationBefore = simplificationDecisions
        let simplificationResult = try GenerationEngine3SimplificationPlanner.plan(
            intent: prepared.intent,
            preservationPlanning: preserved.preservation,
            associations: associations,
            colourAddressedEvidence: colourAddressedEvidence,
            planningPassIdentity: planningPass,
            into: &simplificationRun,
            decisionCollection: &simplificationDecisions,
            diagnostics: &simplificationDiagnostics
        )
        assertPlannerRejection(
            error: simplificationResult.error,
            decisions: simplificationDecisions,
            before: simplificationBefore,
            run: simplificationRun,
            beforeRun: simplificationBeforeRun,
            diagnostics: simplificationDiagnostics,
            kind: kind,
            domain: domain,
            detail: detail
        )

        let simplified = try successfulSimplification(prepared, after: preserved)
        var detailRun = simplified.run
        let detailBeforeRun = detailRun
        var detailDiagnostics = GenerationEngine3DiagnosticCollector(runIdentity: detailRun.runIdentity)
        var detailDecisions = simplified.decisions
        let detailBefore = detailDecisions
        let detailResult = try GenerationEngine3DetailPlanner.plan(
            intent: prepared.intent,
            preservationPlanning: preserved.preservation,
            simplificationPlanning: simplified.simplification,
            associations: associations,
            colourAddressedEvidence: colourAddressedEvidence,
            planningPassIdentity: planningPass,
            into: &detailRun,
            decisionCollection: &detailDecisions,
            diagnostics: &detailDiagnostics
        )
        assertPlannerRejection(
            error: detailResult.error,
            decisions: detailDecisions,
            before: detailBefore,
            run: detailRun,
            beforeRun: detailBeforeRun,
            diagnostics: detailDiagnostics,
            kind: kind,
            domain: domain,
            detail: detail
        )

        let detailed = try successfulDetail(
            prepared,
            preservation: preserved,
            after: simplified
        )
        var densityRun = detailed.run
        let densityBeforeRun = densityRun
        var densityDiagnostics = GenerationEngine3DiagnosticCollector(runIdentity: densityRun.runIdentity)
        var densityDecisions = detailed.decisions
        let densityBefore = densityDecisions
        let densityResult = try GenerationEngine3RegionDensityPlanner.plan(
            intent: prepared.intent,
            preservationPlanning: preserved.preservation,
            simplificationPlanning: simplified.simplification,
            detailPlanning: detailed.detail,
            associations: associations,
            colourAddressedEvidence: colourAddressedEvidence,
            planningPassIdentity: planningPass,
            into: &densityRun,
            decisionCollection: &densityDecisions,
            diagnostics: &densityDiagnostics
        )
        assertPlannerRejection(
            error: densityResult.error,
            decisions: densityDecisions,
            before: densityBefore,
            run: densityRun,
            beforeRun: densityBeforeRun,
            diagnostics: densityDiagnostics,
            kind: kind,
            domain: domain,
            detail: detail
        )
    }

    private struct PreservationStage {
        var run: GenerationEngine3Run
        var decisions: GenerationEngine3PlanningDecisionCollection
        var preservation: GenerationEngine3PreservationPlanning
    }

    private struct SimplificationStage {
        var run: GenerationEngine3Run
        var decisions: GenerationEngine3PlanningDecisionCollection
        var simplification: GenerationEngine3SimplificationPlanning
    }

    private struct DetailStage {
        var run: GenerationEngine3Run
        var decisions: GenerationEngine3PlanningDecisionCollection
        var detail: GenerationEngine3DetailPlanning
    }

    private func successfulPreservation(_ prepared: Prepared) throws -> PreservationStage {
        var run = prepared.run
        var diagnostics = GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
        var decisions = GenerationEngine3PlanningDecisionCollection(context: prepared.planningContext)
        let result = try GenerationEngine3PreservationPlanner.plan(
            intent: prepared.intent,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisions,
            diagnostics: &diagnostics
        )
        return PreservationStage(
            run: run,
            decisions: decisions,
            preservation: try XCTUnwrap(result.planning)
        )
    }

    private func successfulSimplification(
        _ prepared: Prepared,
        after stage: PreservationStage
    ) throws -> SimplificationStage {
        var run = stage.run
        var diagnostics = GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
        var decisions = stage.decisions
        let result = try GenerationEngine3SimplificationPlanner.plan(
            intent: prepared.intent,
            preservationPlanning: stage.preservation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisions,
            diagnostics: &diagnostics
        )
        return SimplificationStage(
            run: run,
            decisions: decisions,
            simplification: try XCTUnwrap(result.planning)
        )
    }

    private func successfulDetail(
        _ prepared: Prepared,
        preservation: PreservationStage,
        after stage: SimplificationStage
    ) throws -> DetailStage {
        var run = stage.run
        var diagnostics = GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
        var decisions = stage.decisions
        let result = try GenerationEngine3DetailPlanner.plan(
            intent: prepared.intent,
            preservationPlanning: preservation.preservation,
            simplificationPlanning: stage.simplification,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisions,
            diagnostics: &diagnostics
        )
        return DetailStage(
            run: run,
            decisions: decisions,
            detail: try XCTUnwrap(result.planning)
        )
    }

    private func assertPlannerRejection(
        error: GenerationEngine3ContractError?,
        decisions: GenerationEngine3PlanningDecisionCollection,
        before: GenerationEngine3PlanningDecisionCollection,
        run: GenerationEngine3Run,
        beforeRun: GenerationEngine3Run,
        diagnostics: GenerationEngine3DiagnosticCollector,
        kind: GenerationEngine3FailureKind,
        domain: GenerationEngine3Domain,
        detail: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(error?.domain, domain, file: file, line: line)
        XCTAssertEqual(error?.kind, kind, file: file, line: line)
        XCTAssertEqual(error?.detail, detail, file: file, line: line)
        XCTAssertEqual(decisions, before, file: file, line: line)
        XCTAssertEqual(run.canonicalArtwork.facets, beforeRun.canonicalArtwork.facets, file: file, line: line)
        XCTAssertEqual(run.canonicalArtwork.identity, beforeRun.canonicalArtwork.identity, file: file, line: line)
        XCTAssertEqual(run.lifecycleStage, beforeRun.lifecycleStage, file: file, line: line)
        XCTAssertEqual(run.provenance, beforeRun.provenance, file: file, line: line)
        XCTAssertEqual(diagnostics.count, 1, file: file, line: line)
        XCTAssertEqual(diagnostics.records.last?.detail, detail, file: file, line: line)
    }

    private func assertSameDecisions(
        _ lhs: GenerationEngine3PlanningDecisionCollection,
        _ rhs: GenerationEngine3PlanningDecisionCollection,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(lhs, rhs, file: file, line: line)
        XCTAssertEqual(lhs.decisions(in: .preservation), rhs.decisions(in: .preservation), file: file, line: line)
        XCTAssertEqual(lhs.decisions(in: .simplification), rhs.decisions(in: .simplification), file: file, line: line)
        XCTAssertEqual(lhs.decisions(in: .detail), rhs.decisions(in: .detail), file: file, line: line)
        XCTAssertEqual(lhs.decisions(in: .regionDensity), rhs.decisions(in: .regionDensity), file: file, line: line)
    }

    private func assertRejected<T>(
        _ expression: @autoclosure () throws -> T,
        kind: GenerationEngine3FailureKind,
        domain: GenerationEngine3Domain = .artworkPlanning,
        detail: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertThrowsError(try expression(), file: file, line: line) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, domain, file: file, line: line)
            XCTAssertEqual(contract?.kind, kind, file: file, line: line)
            XCTAssertEqual(contract?.detail, detail, file: file, line: line)
        }
    }
}
