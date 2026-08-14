//
//  GenerationEngine3RuntimeComposerTests.swift
//  Jeska StudioTests
//
//  E3.59 R5 — verified runtime composition through Publication only.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3RuntimeComposerTests: XCTestCase {
    private let descriptor = GenerationEngine3SourceDescriptor(
        sourceReference: "runtime-composition-fixture",
        sourceKind: .rasterImage,
        suitability: .suitable
    )

    private var run: GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("runtime-run"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("runtime-config")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("runtime-artwork"),
                enginePostureIdentity:
                    GenerationEngine3EnginePostureIdentity("runtime-posture")
            )
        )
    }

    private var provider: GenerationEngine3RasterSourceProvider {
        GenerationEngine3RasterSourceProvider(
            sourceIdentity: descriptor.derivedSourceIdentity,
            sourceReference: descriptor.sourceReference
        )
    }

    private var passes: GenerationEngine3RuntimePassIdentities {
        GenerationEngine3RuntimePassIdentities(
            observation: GenerationEngine3ObservationPassIdentity("runtime-observe"),
            visualEvidence:
                GenerationEngine3VisualEvidencePassIdentity("runtime-visual"),
            artisticInterpretation:
                GenerationEngine3ArtisticInterpretationPassIdentity("runtime-interpret"),
            artworkPlanning:
                GenerationEngine3ArtworkPlanningPassIdentity("runtime-plan"),
            artworkAuthoring:
                GenerationEngine3ArtworkAuthoringPassIdentity("runtime-author"),
            regionConstruction:
                GenerationEngine3RegionConstructionPassIdentity("runtime-construct"),
            geometryRefinement:
                GenerationEngine3GeometryRefinementPassIdentity("runtime-refine"),
            paintabilityEvaluation:
                GenerationEngine3PaintabilityEvaluationPassIdentity("runtime-evaluate"),
            qualityValidation:
                GenerationEngine3QualityValidationPassIdentity("runtime-validate"),
            annotationAndLabelPlanning:
                GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
                    "runtime-annotate"
                ),
            publication:
                GenerationEngine3PublicationPassIdentity("runtime-publish")
        )
    }

    func testComposesDeterministicallyThroughPublicationExportAdmission() throws {
        let first = try GenerationEngine3RuntimeComposer.compose(
            descriptor: descriptor,
            provider: provider,
            run: run,
            passIdentities: passes
        )
        let second = try GenerationEngine3RuntimeComposer.compose(
            descriptor: descriptor,
            provider: provider,
            run: run,
            passIdentities: passes
        )

        XCTAssertEqual(first, second)
        XCTAssertEqual(first.publication.publication.publicationState, .publicationReady)
        XCTAssertTrue(first.publicationExportContract.isExportEligible)
        XCTAssertEqual(
            first.publicationExportContract.publication,
            first.publication.publication
        )
        XCTAssertNil(first.physicalPublicationPayload)
        XCTAssertNil(first.publicationExportContract.physicalPayload)

        XCTAssertEqual(first.lateStageCardinality.qualityStrategy, 5)
        XCTAssertEqual(first.lateStageCardinality.annotationStrategy, 5)
        XCTAssertEqual(first.lateStageCardinality.publicationStrategy, 5)
        XCTAssertLessThan(
            first.lateStageCardinality.qualityAssembly,
            first.lateStageCardinality.paintabilityAssembly
        )
        XCTAssertLessThan(
            first.lateStageCardinality.annotationAssembly,
            first.lateStageCardinality.paintabilityAssembly
        )

        // R5 admits the Publication contract but does not execute Export.
        XCTAssertNotEqual(first.run.lifecycleStage, .published)
        XCTAssertNotEqual(first.run.lifecycleStage, .consumed)
    }

    func testProviderIdentityMismatchFailsClosedWithoutReturningPartialRun() {
        let mismatchedProvider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity("wrong-source"),
            sourceReference: descriptor.sourceReference
        )

        XCTAssertThrowsError(
            try GenerationEngine3RuntimeComposer.compose(
                descriptor: descriptor,
                provider: mismatchedProvider,
                run: run,
                passIdentities: passes
            )
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.domain, .import)
            XCTAssertEqual(contractError?.kind, .contractUnmet)
        }
    }
}
