//
//  GenerationEngine3DomainProgressionOrderingTests.swift
//  Jeska StudioTests
//
//  E3.59 R1 — focused tests for central domain progression ordering.
//  No generation behaviour, readiness ownership, CAM writers, or Export behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3DomainProgressionOrderingTests: XCTestCase {

    // MARK: - Late-stage ordering

    func testQualityValidationPrecedesLabelPlanning() throws {
        let progression = GenerationEngine3DomainProgression.primary
        let qualityIndex = try XCTUnwrap(progression.firstIndex(of: .qualityValidation))
        let labelIndex = try XCTUnwrap(progression.firstIndex(of: .labelPlanning))
        XCTAssertLessThan(qualityIndex, labelIndex)
    }

    func testLabelPlanningPrecedesPublication() throws {
        let progression = GenerationEngine3DomainProgression.primary
        let labelIndex = try XCTUnwrap(progression.firstIndex(of: .labelPlanning))
        let publicationIndex = try XCTUnwrap(progression.firstIndex(of: .publication))
        XCTAssertLessThan(labelIndex, publicationIndex)
    }

    func testGeometryRefinementPrecedesPaintabilityEvaluation() throws {
        let progression = GenerationEngine3DomainProgression.primary
        let refinementIndex = try XCTUnwrap(progression.firstIndex(of: .geometryRefinement))
        let paintabilityIndex = try XCTUnwrap(progression.firstIndex(of: .paintabilityEvaluation))
        XCTAssertLessThan(refinementIndex, paintabilityIndex)
    }

    func testPaintabilityEvaluationPrecedesQualityValidation() throws {
        let progression = GenerationEngine3DomainProgression.primary
        let paintabilityIndex = try XCTUnwrap(progression.firstIndex(of: .paintabilityEvaluation))
        let qualityIndex = try XCTUnwrap(progression.firstIndex(of: .qualityValidation))
        XCTAssertLessThan(paintabilityIndex, qualityIndex)
    }

    func testLateStageOrderingIsDeterministic() {
        XCTAssertEqual(
            lateStageSlice(of: GenerationEngine3DomainProgression.primary),
            [
                .geometryRefinement,
                .paintabilityEvaluation,
                .qualityValidation,
                .labelPlanning,
                .publication,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3DomainProgression.primary,
            GenerationEngine3DomainProgression.primary
        )
    }

    func testExportIsNotRepresentedInDomainProgression() {
        XCTAssertFalse(
            GenerationEngine3Domain.allCases.map(\.rawValue).contains("export")
        )
        XCTAssertEqual(GenerationEngine3DomainProgression.primary.last, .publication)
    }

    // MARK: - Completeness & uniqueness

    func testPrimaryProgressionHasNoDuplicateDomains() {
        let progression = GenerationEngine3DomainProgression.primary
        XCTAssertEqual(Set(progression).count, progression.count)
    }

    func testPrimaryProgressionContainsEveryDomainCaseExactlyOnce() {
        let progression = GenerationEngine3DomainProgression.primary
        XCTAssertEqual(Set(progression), Set(GenerationEngine3Domain.allCases))
        XCTAssertEqual(progression.count, GenerationEngine3Domain.allCases.count)
    }

    func testExistingDomainCasesRemainPresent() {
        let cases = Set(GenerationEngine3Domain.allCases)
        XCTAssertTrue(cases.contains(.import))
        XCTAssertTrue(cases.contains(.sceneUnderstanding))
        XCTAssertTrue(cases.contains(.visualAnalysis))
        XCTAssertTrue(cases.contains(.artisticInterpretation))
        XCTAssertTrue(cases.contains(.artworkPlanning))
        XCTAssertTrue(cases.contains(.artworkAuthoring))
        XCTAssertTrue(cases.contains(.regionConstruction))
        XCTAssertTrue(cases.contains(.geometryRefinement))
        XCTAssertTrue(cases.contains(.paintabilityEvaluation))
        XCTAssertTrue(cases.contains(.qualityValidation))
        XCTAssertTrue(cases.contains(.labelPlanning))
        XCTAssertTrue(cases.contains(.publication))
        XCTAssertEqual(cases.count, 12)
    }

    func testEarlierDomainOrderingUnchangedThroughRegionConstruction() {
        XCTAssertEqual(
            Array(GenerationEngine3DomainProgression.primary.prefix(7)),
            [
                .import,
                .sceneUnderstanding,
                .visualAnalysis,
                .artisticInterpretation,
                .artworkPlanning,
                .artworkAuthoring,
                .regionConstruction,
            ]
        )
    }

    func testDomainCaseIterableMatchesPrimaryProgression() {
        XCTAssertEqual(
            GenerationEngine3Domain.allCases,
            GenerationEngine3DomainProgression.primary
        )
    }

    // MARK: - Lifecycle ordering (central infrastructure)

    func testLifecycleValidatedPrecedesLabelled() throws {
        let stages = GenerationEngine3LifecycleTransitionPolicy.orderedStages
        let validatedIndex = try XCTUnwrap(stages.firstIndex(of: .validated))
        let labelledIndex = try XCTUnwrap(stages.firstIndex(of: .labelled))
        XCTAssertLessThan(validatedIndex, labelledIndex)
    }

    func testLifecycleRefinedPrecedesEvaluated() throws {
        let stages = GenerationEngine3LifecycleTransitionPolicy.orderedStages
        let refinedIndex = try XCTUnwrap(stages.firstIndex(of: .refined))
        let evaluatedIndex = try XCTUnwrap(stages.firstIndex(of: .evaluated))
        XCTAssertLessThan(refinedIndex, evaluatedIndex)
    }

    func testLifecycleLateStageOrderingIsDeterministic() throws {
        let stages = GenerationEngine3LifecycleTransitionPolicy.orderedStages
        let constructedIndex = try XCTUnwrap(stages.firstIndex(of: .constructed))
        XCTAssertEqual(
            Array(stages[(constructedIndex + 1)...]),
            [.refined, .evaluated, .validated, .labelled, .published, .consumed]
        )
    }

    // MARK: - CAM readiness facet ownership (E3.59 R2)

    func testCAMReadinessFacetOwnershipIsDomainAligned() {
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .qualityRecord),
            [.qualityValidation]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .labelPlan),
            [.labelPlanning]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .publicationReadiness),
            [.publication]
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .publicationReadiness,
                by: .qualityValidation
            )
        )
    }

    // MARK: - Helpers

    private func lateStageSlice(
        of progression: [GenerationEngine3Domain]
    ) -> [GenerationEngine3Domain] {
        guard let start = progression.firstIndex(of: .geometryRefinement) else {
            return []
        }
        return Array(progression[start...])
    }
}
