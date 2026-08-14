//
//  GenerationEngine3PublicationExportContractTests.swift
//  Jeska StudioTests
//
//  E3.59 R4 — Publication → Export contract admission, identity, lineage,
//  determinism, and non-mutation. Does not execute Export or write packages.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PublicationExportContractTests: XCTestCase {

    // MARK: - Fixtures

    private func makeContext(
        artworkID: String = "artwork-r4",
        runID: String = "run-r4",
        sourceID: String = "source-r4",
        configurationID: String = "config-r4",
        authoringPassID: String = "authoring-r4",
        constructionPassID: String = "construction-r4",
        refinementPassID: String = "refinement-r4",
        evaluationPassID: String = "evaluation-r4",
        validationPassID: String = "validation-r4",
        planningPassID: String = "planning-r4",
        publicationPassID: String = "publication-r4"
    ) -> GenerationEngine3PublicationDecisionContext {
        GenerationEngine3PublicationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            sourceIdentity: GenerationEngine3SourceIdentity(sourceID),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configurationID),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(validationPassID),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity(planningPassID),
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity(publicationPassID)
        )
    }

    private func makePublication(
        context: GenerationEngine3PublicationDecisionContext? = nil,
        state: GenerationEngine3PublicationState = .publicationReady,
        confidence: GenerationEngine3PublicationConfidence = .strong,
        includeDecision: Bool = true
    ) throws -> GenerationEngine3Publication {
        let context = context ?? makeContext()
        if includeDecision {
            var collection = GenerationEngine3PublicationDecisionCollection(context: context)
            try collection.append(
                GenerationEngine3PublicationDecision(
                    identifier: GenerationEngine3PublicationDecisionIdentifier("pub-decision-r4"),
                    category: .confidence,
                    confidence: confidence,
                    context: context,
                    ordinal: 0,
                    descriptor: "r4-publication-export-contract"
                )
            )
            return try GenerationEngine3Publication(
                context: context,
                decisions: collection,
                publicationConfidence: confidence,
                publicationState: state
            )
        }
        return GenerationEngine3Publication(
            context: context,
            publicationConfidence: confidence,
            publicationState: state
        )
    }

    private func admit(
        _ publication: GenerationEngine3Publication,
        expecting identities: GenerationEngine3PublicationExportIdentityExpectation? = nil
    ) -> GenerationEngine3PublicationExportAdmissionResult {
        GenerationEngine3PublicationExportAdmissionPolicy.admit(
            publication: publication,
            expecting: identities
        )
    }

    // MARK: - Admission

    func testPublicationReadyIsAccepted() throws {
        let publication = try makePublication(state: .publicationReady)
        let result = admit(publication)
        guard case let .admitted(contract) = result else {
            return XCTFail("Expected admission of publicationReady")
        }
        XCTAssertEqual(contract.publicationState, .publicationReady)
        XCTAssertTrue(contract.isExportEligible)
        XCTAssertEqual(contract.publication, publication)
    }

    func testIncompletePublicationIsRejected() throws {
        let publication = try makePublication(state: .incomplete)
        let result = admit(publication)
        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection of incomplete Publication")
        }
        XCTAssertEqual(error.kind, .notPublicationReady)
        XCTAssertEqual(error.domain, .publication)
    }

    func testCoherentPublicationIsRejected() throws {
        let publication = try makePublication(state: .coherent)
        let result = admit(publication)
        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection of coherent Publication")
        }
        XCTAssertEqual(error.kind, .notPublicationReady)
    }

    func testInvalidatedPublicationIsRejected() throws {
        let publication = try makePublication(state: .invalidated)
        let result = admit(publication)
        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection of invalidated Publication")
        }
        XCTAssertEqual(error.kind, .notPublicationReady)
    }

    func testEmptyPublicationReadyIsRejectedByDefault() throws {
        let publication = try makePublication(state: .publicationReady, includeDecision: false)
        XCTAssertTrue(publication.isEmpty)
        let result = admit(publication)
        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection of empty Publication")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
    }

    // MARK: - Identity

    func testIdentitiesArePreservedOnAdmission() throws {
        let publication = try makePublication()
        let contract = try XCTUnwrap(admit(publication).contract)

        XCTAssertEqual(contract.artworkIdentity, publication.context.artworkIdentity)
        XCTAssertEqual(contract.runIdentity, publication.context.runIdentity)
        XCTAssertEqual(contract.sourceIdentity, publication.context.sourceIdentity)
        XCTAssertEqual(contract.configurationIdentity, publication.context.configurationIdentity)
        XCTAssertEqual(contract.publicationPassIdentity, publication.context.publicationPassIdentity)
    }

    func testMismatchedArtworkIdentityIsRejected() throws {
        let publication = try makePublication()
        let result = admit(
            publication,
            expecting: GenerationEngine3PublicationExportIdentityExpectation(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-other")
            )
        )
        guard case let .rejected(error) = result else {
            return XCTFail("Expected artwork identity mismatch rejection")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(error.detail.contains("artworkIdentity"))
    }

    func testMismatchedRunConfigurationAndPassIdentitiesAreRejected() throws {
        let publication = try makePublication()
        let cases: [(GenerationEngine3PublicationExportIdentityExpectation, String)] = [
            (.init(runIdentity: GenerationEngine3RunIdentity("run-other")), "runIdentity"),
            (.init(configurationIdentity: GenerationEngine3ConfigurationIdentity("config-other")), "configurationIdentity"),
            (.init(publicationPassIdentity: GenerationEngine3PublicationPassIdentity("pass-other")), "publicationPassIdentity"),
            (.init(sourceIdentity: GenerationEngine3SourceIdentity("source-other")), "sourceIdentity"),
        ]
        for (expectation, field) in cases {
            let result = admit(publication, expecting: expectation)
            guard case let .rejected(error) = result else {
                return XCTFail("Expected mismatch rejection for \(field)")
            }
            XCTAssertEqual(error.kind, .contractUnmet)
            XCTAssertTrue(error.detail.contains(field), field)
        }
    }

    // MARK: - Provenance / lineage

    func testPublicationProvenanceAndUpstreamPassLineageArePreserved() throws {
        let publication = try makePublication()
        let contract = try XCTUnwrap(admit(publication).contract)

        XCTAssertEqual(contract.sourceIdentity, publication.context.sourceIdentity)
        XCTAssertEqual(contract.authoringPassIdentity, publication.context.authoringPassIdentity)
        XCTAssertEqual(contract.constructionPassIdentity, publication.context.constructionPassIdentity)
        XCTAssertEqual(contract.refinementPassIdentity, publication.context.refinementPassIdentity)
        XCTAssertEqual(contract.evaluationPassIdentity, publication.context.evaluationPassIdentity)
        XCTAssertEqual(contract.validationPassIdentity, publication.context.validationPassIdentity)
        XCTAssertEqual(contract.planningPassIdentity, publication.context.planningPassIdentity)
        XCTAssertEqual(contract.publicationPassIdentity, publication.context.publicationPassIdentity)
    }

    func testBrokenUpstreamLineageExpectationIsRejected() throws {
        let publication = try makePublication()
        let result = admit(
            publication,
            expecting: GenerationEngine3PublicationExportIdentityExpectation(
                authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-broken"),
                validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-broken")
            )
        )
        guard case let .rejected(error) = result else {
            return XCTFail("Expected broken lineage rejection")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(error.detail.contains("authoringPassIdentity"))
    }

    func testMatchingLineageExpectationIsAccepted() throws {
        let publication = try makePublication()
        let context = publication.context
        let result = admit(
            publication,
            expecting: GenerationEngine3PublicationExportIdentityExpectation(
                artworkIdentity: context.artworkIdentity,
                runIdentity: context.runIdentity,
                sourceIdentity: context.sourceIdentity,
                configurationIdentity: context.configurationIdentity,
                authoringPassIdentity: context.authoringPassIdentity,
                constructionPassIdentity: context.constructionPassIdentity,
                refinementPassIdentity: context.refinementPassIdentity,
                evaluationPassIdentity: context.evaluationPassIdentity,
                validationPassIdentity: context.validationPassIdentity,
                planningPassIdentity: context.planningPassIdentity,
                publicationPassIdentity: context.publicationPassIdentity
            )
        )
        XCTAssertTrue(result.isAdmitted)
    }

    // MARK: - Authority / non-mutation

    func testPublicationRemainsAuthoritativeAndContractDoesNotMutateIt() throws {
        let publication = try makePublication()
        let before = publication
        let contract = try XCTUnwrap(admit(publication).contract)

        XCTAssertEqual(contract.publication, before)
        XCTAssertEqual(contract.publication.publicationState, .publicationReady)
        XCTAssertEqual(contract.publication.publicationConfidence, before.publicationConfidence)
        XCTAssertEqual(contract.publication.context, before.context)
        XCTAssertEqual(contract.publication.decisions, before.decisions)
    }

    func testContractContainsNoPackageBytesOrRenderingState() throws {
        let publication = try makePublication()
        let contract = try XCTUnwrap(admit(publication).contract)
        let encoded = try JSONEncoder().encode(contract)
        let json = String(decoding: encoded, as: UTF8.self)

        XCTAssertFalse(json.contains("ExportPackage"))
        XCTAssertFalse(json.contains("JeskaExportPackage"))
        XCTAssertFalse(json.contains("geometry.bin"))
        XCTAssertFalse(json.contains("preview.webp"))
        XCTAssertFalse(json.contains("lineart.webp"))
        XCTAssertFalse(json.contains("packageBytes"))
        XCTAssertFalse(json.contains("PaletteAssignmentResult"))
    }

    func testLegacyPackageOutputIsNotContractAuthority() {
        XCTAssertEqual(
            GenerationEngine3PublicationExportContract.owningDomain,
            .publication
        )
        XCTAssertEqual(
            GenerationEngine3PublicationExportSource.owningDomain,
            .publication
        )
        XCTAssertFalse(
            GenerationEngine3DomainProgression.primary.contains { $0.rawValue == "export" }
        )
    }

    // MARK: - Determinism

    func testIdenticalPublicationAuthorityProducesIdenticalContract() throws {
        let publication = try makePublication()
        let first = try XCTUnwrap(admit(publication).contract)
        let second = try XCTUnwrap(admit(publication).contract)
        XCTAssertEqual(first, second)

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        XCTAssertEqual(try encoder.encode(first), try encoder.encode(second))
    }

    func testContractHasNoSemanticTimestampOrRandomFields() throws {
        let publication = try makePublication()
        let contract = try XCTUnwrap(admit(publication).contract)
        let mirror = Mirror(reflecting: contract)
        let labels = mirror.children.compactMap(\.label)
        XCTAssertFalse(labels.contains { $0.lowercased().contains("timestamp") })
        XCTAssertFalse(labels.contains { $0.lowercased().contains("uuid") })
        XCTAssertFalse(labels.contains { $0.lowercased().contains("date") })
        XCTAssertEqual(Set(labels), ["source", "requiredProjectionComponents", "physicalPayload"])
        XCTAssertNil(contract.physicalPayload)
        XCTAssertFalse(contract.isPhysicallyAdmitted)
    }

    // MARK: - Projection boundary

    func testContractDescribesRequiredExportProjectionComponents() throws {
        let publication = try makePublication()
        let contract = try XCTUnwrap(admit(publication).contract)
        XCTAssertEqual(
            contract.requiredProjectionComponents,
            GenerationEngine3PublicationExportProjectionComponent.allCases
        )
        XCTAssertEqual(
            Set(contract.requiredProjectionComponents.map(\.rawValue)),
            ["manifest", "metadata", "palette", "geometry", "preview", "lineart"]
        )
        let projectionSource: GenerationEngine3PublicationExportContract = contract
        XCTAssertEqual(projectionSource.publicationExportContract, contract)
        XCTAssertEqual(projectionSource.requiredProjectionComponents, contract.requiredProjectionComponents)
        XCTAssertEqual(projectionSource.publicationExportContract.artworkIdentity, contract.artworkIdentity)
    }

    // MARK: - CAM / lifecycle

    func testContractDoesNotMutateCAMOrAdvanceLifecycle() throws {
        let model = GenerationEngine3CanonicalArtworkModel(
            identity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-r4"),
                runIdentity: GenerationEngine3RunIdentity("run-r4"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-r4")
            )
        )
        let lifecycleBefore = model.lifecycleStage
        let facetsBefore = model.facets
        let publication = try makePublication()
        _ = try XCTUnwrap(admit(publication).contract)

        XCTAssertEqual(model.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(model.facets, facetsBefore)
        XCTAssertNotEqual(model.lifecycleStage, .published)
        XCTAssertEqual(model.facetPresence(for: .publicationReadiness), .absent)
    }

    func testPublicationReadyDoesNotImplyLifecyclePublished() throws {
        let publication = try makePublication(state: .publicationReady)
        let contract = try XCTUnwrap(admit(publication).contract)
        XCTAssertEqual(contract.publicationState, .publicationReady)
        XCTAssertNotEqual(
            contract.publicationState.rawValue,
            GenerationEngine3LifecycleStage.published.rawValue
        )
    }

    func testR2PublicationOwnershipRemainsIntact() {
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

    // MARK: - Source admission path

    func testAdmitFromExportSourceMatchesDirectPublicationAdmission() throws {
        let publication = try makePublication()
        let source = GenerationEngine3PublicationExportSource(publication: publication)
        let fromSource = GenerationEngine3PublicationExportAdmissionPolicy.admit(source: source)
        let fromPublication = admit(publication)
        XCTAssertEqual(fromSource.contract, fromPublication.contract)
    }
}
