//
//  GenerationEngine3ArtisticFindingEvidenceAssociationTests.swift
//  Jeska StudioTests
//
//  E3.74L.5B — finding-to-evidence association contract.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ArtisticFindingEvidenceAssociationTests: XCTestCase {
    func testEmptyCollectionAdmitsWithNilOrMatchingIndex() throws {
        let admitted = try admitRun(identifier: "association-empty")
        let findings = try makeFindings(on: admitted.run, source: admitted.source, identifiers: [])
        let matching = try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
            runIdentity: admitted.run.runIdentity,
            configurationIdentity: admitted.run.configuration.identity,
            sourceIdentity: admitted.source
        )
        let facets = admitted.run.canonicalArtwork.facets

        let withoutIndex = try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
            collection: try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(),
            findings: findings,
            colourAddressedEvidence: nil,
            run: admitted.run
        )
        let withIndex = try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
            collection: try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(),
            findings: findings,
            colourAddressedEvidence: matching,
            run: admitted.run
        )

        XCTAssertTrue(withoutIndex.associations.isEmpty)
        XCTAssertNil(withoutIndex.evidenceContext)
        XCTAssertEqual(withoutIndex.findingContext, findings.context)
        XCTAssertTrue(withIndex.associations.isEmpty)
        XCTAssertEqual(withIndex.evidenceContext, matching.context)
        XCTAssertEqual(admitted.run.canonicalArtwork.facets, facets)
    }

    func testMismatchedEmptyIndexFailsBeforeAdmission() throws {
        let admitted = try admitRun(identifier: "association-lineage")
        let findings = try makeFindings(on: admitted.run, source: admitted.source, identifiers: [])
        let empty = try GenerationEngine3ArtisticFindingEvidenceAssociationCollection()
        let cases: [(GenerationEngine3ColourAddressedEvidenceIndex, GenerationEngine3FailureKind, String)] = [
            (
                try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
                    runIdentity: GenerationEngine3RunIdentity("other-run"),
                    configurationIdentity: admitted.run.configuration.identity,
                    sourceIdentity: admitted.source
                ),
                .ownershipViolation,
                "Colour-addressed evidence run identity does not match Generation Run identity."
            ),
            (
                try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
                    runIdentity: admitted.run.runIdentity,
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("other-config"),
                    sourceIdentity: admitted.source
                ),
                .ownershipViolation,
                "Colour-addressed evidence configuration identity does not match Generation Run configuration."
            ),
            (
                try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
                    runIdentity: admitted.run.runIdentity,
                    configurationIdentity: admitted.run.configuration.identity,
                    sourceIdentity: GenerationEngine3SourceIdentity("other-source")
                ),
                .ownershipViolation,
                "Colour-addressed evidence Source Identity does not match the Generation Run or Canonical Artwork Model."
            ),
        ]

        for mismatch in cases {
            let facets = admitted.run.canonicalArtwork.facets
            assertContract(
                try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
                    collection: empty,
                    findings: findings,
                    colourAddressedEvidence: mismatch.0,
                    run: admitted.run
                ),
                kind: mismatch.1,
                detail: mismatch.2
            )
            XCTAssertEqual(admitted.run.canonicalArtwork.facets, facets)
            XCTAssertEqual(findings.findings.map(\.identifier), [])
        }
    }

    func testNonEmptyCollectionWithoutAnIndexIsRejected() throws {
        let admitted = try admitRun(identifier: "association-missing-index")
        let findings = try makeFindings(
            on: admitted.run,
            source: admitted.source,
            identifiers: ["finding-present"]
        )
        let facets = admitted.run.canonicalArtwork.facets
        let descriptors = findings.findings.map(\.descriptor)
        let row = try associationRow(
            identifier: "finding-present",
            keys: [try keyRecord(scope: .colour(sampleColour(redBits: 1)))]
        )

        assertContract(
            try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
                collection: try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(
                    associations: [row]
                ),
                findings: findings,
                colourAddressedEvidence: nil,
                run: admitted.run
            ),
            kind: .missingRequiredFacet,
            detail: "Artistic finding evidence association requires a colour-addressed evidence index."
        )
        XCTAssertEqual(admitted.run.canonicalArtwork.facets, facets)
        XCTAssertEqual(findings.findings.map(\.descriptor), descriptors)
    }

    func testMissingEvidenceKeyIsRejected() throws {
        let admitted = try admitRun(identifier: "association-missing-key")
        let findings = try makeFindings(
            on: admitted.run,
            source: admitted.source,
            identifiers: ["finding-present"]
        )
        let index = try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
            runIdentity: admitted.run.runIdentity,
            configurationIdentity: admitted.run.configuration.identity,
            sourceIdentity: admitted.source
        )
        let facets = admitted.run.canonicalArtwork.facets
        let row = try associationRow(
            identifier: "finding-present",
            keys: [try keyRecord(scope: .region(sampleRegion(seed: 0)))]
        )

        assertContract(
            try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
                collection: try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(
                    associations: [row]
                ),
                findings: findings,
                colourAddressedEvidence: index,
                run: admitted.run
            ),
            kind: .contractUnmet,
            detail: "Artistic finding evidence association evidence key is not in the colour-addressed evidence index."
        )
        XCTAssertEqual(admitted.run.canonicalArtwork.facets, facets)
        XCTAssertEqual(
            findings.findings.map(\.descriptor),
            ["colourFinding.colourImportance:finding-present"]
        )
    }

    func testUnknownFindingIdentifierIsRejectedWithoutMutatingFacets() throws {
        let admitted = try admitRun(identifier: "association-unknown-finding")
        let findings = try makeFindings(
            on: admitted.run,
            source: admitted.source,
            identifiers: ["finding-known"]
        )
        let index = try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
            runIdentity: admitted.run.runIdentity,
            configurationIdentity: admitted.run.configuration.identity,
            sourceIdentity: admitted.source
        )
        let facets = admitted.run.canonicalArtwork.facets
        let identifiers = findings.findings.map(\.identifier)
        let descriptors = findings.findings.map(\.descriptor)
        let row = try associationRow(
            identifier: "finding-unknown",
            keys: [try keyRecord(scope: .colour(sampleColour(redBits: 4)))]
        )

        assertContract(
            try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
                collection: try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(
                    associations: [row]
                ),
                findings: findings,
                colourAddressedEvidence: index,
                run: admitted.run
            ),
            kind: .contractUnmet,
            detail: "Artistic finding evidence association finding identifier is not in the Artistic Finding collection."
        )
        XCTAssertEqual(admitted.run.canonicalArtwork.facets, facets)
        XCTAssertEqual(findings.findings.map(\.identifier), identifiers)
        XCTAssertEqual(findings.findings.map(\.descriptor), descriptors)
    }

    func testStructuralInputIsNotRepaired() throws {
        let lower = try keyRecord(scope: .region(sampleRegion(seed: 0)))
        let higher = try keyRecord(scope: .region(sampleRegion(seed: 3)))
        XCTAssertLessThan(lower.key, higher.key)

        assertContract(
            try GenerationEngine3ArtisticFindingEvidenceAssociationRecord(
                findingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-one"),
                evidenceKeys: []
            ),
            kind: .contractUnmet,
            detail: "Artistic finding evidence association requires at least one evidence key."
        )
        assertContract(
            try GenerationEngine3ColourAddressedEvidenceKeyRecord(
                GenerationEngine3ColourAddressedEvidence.Key(
                    analysisPassIdentity: analysisPass,
                    measurementPolicyIdentifier: "",
                    featureIdentifier: "regionPixelCount",
                    scope: .region(sampleRegion(seed: 0))
                )
            ),
            kind: .contractUnmet,
            detail: "Artistic finding evidence association evidence key requires a measurement policy and feature identifier."
        )
        assertContract(
            try GenerationEngine3ArtisticFindingEvidenceAssociationRecord(
                findingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-one"),
                evidenceKeys: [lower, lower]
            ),
            kind: .contractUnmet,
            detail: "Artistic finding evidence association evidence key is duplicated."
        )
        assertContract(
            try GenerationEngine3ArtisticFindingEvidenceAssociationRecord(
                findingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-one"),
                evidenceKeys: [higher, lower]
            ),
            kind: .contractUnmet,
            detail: "Artistic finding evidence association evidence keys are not in identity order."
        )

        let first = try associationRow(identifier: "finding-a", keys: [lower])
        let second = try associationRow(identifier: "finding-b", keys: [lower])
        assertContract(
            try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(
                associations: [second, second]
            ),
            kind: .contractUnmet,
            detail: "Artistic finding evidence association finding identifier is duplicated."
        )
        assertContract(
            try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(
                associations: [second, first]
            ),
            kind: .contractUnmet,
            detail: "Artistic finding evidence association rows are not in finding-identifier order."
        )
    }

    func testSameKeyMaySupportDifferentFindings() throws {
        let admitted = try admitRun(identifier: "association-shared-key")
        let findings = try makeFindings(
            on: admitted.run,
            source: admitted.source,
            identifiers: ["finding-a", "finding-b"]
        )
        let physical = try physicalIndex(on: admitted.run, source: admitted.source)
        let shared = try GenerationEngine3ColourAddressedEvidenceKeyRecord(physical.records[0].key)
        let collection = try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(
            associations: [
                try associationRow(identifier: "finding-a", keys: [shared]),
                try associationRow(identifier: "finding-b", keys: [shared]),
            ]
        )
        let descriptors = findings.findings.map(\.descriptor)

        let admittedAssociation = try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
            collection: collection,
            findings: findings,
            colourAddressedEvidence: physical.index,
            run: admitted.run
        )

        XCTAssertEqual(admittedAssociation.associations.map(\.findingIdentifier), [
            GenerationEngine3ArtisticFindingIdentifier("finding-a"),
            GenerationEngine3ArtisticFindingIdentifier("finding-b"),
        ])
        XCTAssertEqual(admittedAssociation.associations[0].evidenceKeys, [physical.records[0].key])
        XCTAssertEqual(admittedAssociation.associations[1].evidenceKeys, [physical.records[0].key])
        XCTAssertEqual(findings.findings.map(\.descriptor), descriptors)
    }

    func testMixedRegionColoursAreAcceptedWhenBothKeysAreAdmitted() throws {
        let admitted = try admitRun(identifier: "association-mixed-colour")
        let findings = try makeFindings(
            on: admitted.run,
            source: admitted.source,
            identifiers: ["finding-mixed"]
        )
        let physical = try physicalIndex(on: admitted.run, source: admitted.source)
        XCTAssertGreaterThanOrEqual(physical.records.count, 2)
        XCTAssertNotEqual(physical.records[0].scope, physical.records[1].scope)
        let keys = try physical.records.map {
            try GenerationEngine3ColourAddressedEvidenceKeyRecord($0.key)
        }
        let admittedAssociation = try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
            collection: try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(
                associations: [
                    try associationRow(identifier: "finding-mixed", keys: keys),
                ]
            ),
            findings: findings,
            colourAddressedEvidence: physical.index,
            run: admitted.run
        )

        XCTAssertEqual(
            admittedAssociation.associations[0].evidenceKeys,
            physical.records.map(\.key)
        )
        XCTAssertEqual(findings.findings.map(\.identifier), [
            GenerationEngine3ArtisticFindingIdentifier("finding-mixed"),
        ])
    }

    func testKeyRecordRoundTripPreservesAllScopeForms() throws {
        let colour = GenerationEngine3ColourAddressedEvidenceScope.colour(sampleColour(redBits: 7))
        let region = GenerationEngine3ColourAddressedEvidenceScope.region(sampleRegion(seed: 4))
        let colourRelationship = try GenerationEngine3ColourAddressedEvidenceScope.resolvingColourRelationship(
            sampleColour(redBits: 9),
            sampleColour(redBits: 2)
        )
        let regionRelationship = try GenerationEngine3ColourAddressedEvidenceScope.resolvingRegionRelationship(
            sampleRegion(seed: 8),
            sampleRegion(seed: 1)
        )

        for scope in [colour, region, colourRelationship, regionRelationship] {
            let record = try keyRecord(scope: scope)
            let decoded = try JSONDecoder().decode(
                GenerationEngine3ColourAddressedEvidenceKeyRecord.self,
                from: JSONEncoder().encode(record)
            )
            XCTAssertEqual(decoded, record)
            XCTAssertEqual(decoded.key, record.key)
            XCTAssertEqual(decoded.key.analysisPassIdentity, analysisPass)
            XCTAssertEqual(decoded.key.scope, scope)
            let object = try XCTUnwrap(
                JSONSerialization.jsonObject(
                    with: JSONEncoder().encode(record)
                ) as? [String: Any]
            )
            XCTAssertEqual(
                Set(object.keys),
                [
                    "analysisPassIdentity",
                    "featureIdentifier",
                    "measurementPolicyIdentifier",
                    "scope",
                ]
            )
        }
    }

    func testKeyRecordRejectsMeasurementPayloads() throws {
        let record = try keyRecord(scope: .colour(sampleColour(redBits: 3)))
        let encoded = try JSONEncoder().encode(record)
        let forbidden: [(String, Any)] = [
            ("canonicalValue", "12"),
            ("assessment", ["kind": "verified"]),
            ("confidence", "strong"),
        ]
        for field in forbidden {
            var object = try XCTUnwrap(
                JSONSerialization.jsonObject(with: encoded) as? [String: Any]
            )
            object[field.0] = field.1
            let payload = try JSONSerialization.data(withJSONObject: object)
            XCTAssertThrowsError(
                try JSONDecoder().decode(
                    GenerationEngine3ColourAddressedEvidenceKeyRecord.self,
                    from: payload
                )
            ) { error in
                XCTAssertTrue(error is DecodingError)
            }
        }
    }

    func testDecodedCollectionRemainsStructural() throws {
        let row = try associationRow(
            identifier: "finding-a",
            keys: [try keyRecord(scope: .colour(sampleColour(redBits: 1)))]
        )
        let collection = try GenerationEngine3ArtisticFindingEvidenceAssociationCollection(
            associations: [row]
        )
        let decoded = try JSONDecoder().decode(
            GenerationEngine3ArtisticFindingEvidenceAssociationCollection.self,
            from: JSONEncoder().encode(collection)
        )
        XCTAssertEqual(decoded, collection)
        XCTAssertFalse(
            GenerationEngine3ArtisticFindingEvidenceAssociationIndex.self is any Codable.Type
        )
        XCTAssertFalse(
            GenerationEngine3ArtisticFindingEvidenceAssociation.self is any Codable.Type
        )
    }

    func testFindingContextMismatchesAreRejected() throws {
        let admitted = try admitRun(identifier: "association-context")
        let empty = try GenerationEngine3ArtisticFindingEvidenceAssociationCollection()
        let mismatches: [(GenerationEngine3ArtisticFindingCollection, GenerationEngine3FailureKind, String)] = [
            (
                findingCollection(
                    runIdentity: GenerationEngine3RunIdentity("other-run"),
                    configuration: admitted.run.configuration.identity,
                    artwork: admitted.run.provenance.artworkIdentity,
                    source: admitted.source
                ),
                .ownershipViolation,
                "Artistic finding evidence association context run identity does not match Generation Run identity."
            ),
            (
                findingCollection(
                    runIdentity: admitted.run.runIdentity,
                    configuration: GenerationEngine3ConfigurationIdentity("other-config"),
                    artwork: admitted.run.provenance.artworkIdentity,
                    source: admitted.source
                ),
                .ownershipViolation,
                "Artistic finding evidence association context configuration identity does not match Generation Run configuration."
            ),
            (
                findingCollection(
                    runIdentity: admitted.run.runIdentity,
                    configuration: admitted.run.configuration.identity,
                    artwork: GenerationEngine3ArtworkIdentity("other-artwork"),
                    source: admitted.source
                ),
                .ownershipViolation,
                "Artistic finding evidence association context artwork identity does not match Generation Run provenance."
            ),
            (
                findingCollection(
                    runIdentity: admitted.run.runIdentity,
                    configuration: admitted.run.configuration.identity,
                    artwork: admitted.run.provenance.artworkIdentity,
                    source: GenerationEngine3SourceIdentity("other-source")
                ),
                .ownershipViolation,
                "Artistic finding evidence association Source Identity does not match the Generation Run or Canonical Artwork Model."
            ),
        ]

        for mismatch in mismatches {
            let facets = admitted.run.canonicalArtwork.facets
            assertContract(
                try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
                    collection: empty,
                    findings: mismatch.0,
                    colourAddressedEvidence: nil,
                    run: admitted.run
                ),
                kind: mismatch.1,
                detail: mismatch.2
            )
            XCTAssertEqual(admitted.run.canonicalArtwork.facets, facets)
        }

        let unadmitted = makeRun(identifier: "association-no-source")
        let unadmittedFindings = findingCollection(
            runIdentity: unadmitted.runIdentity,
            configuration: unadmitted.configuration.identity,
            artwork: unadmitted.provenance.artworkIdentity,
            source: GenerationEngine3SourceIdentity("context-source")
        )
        let facets = unadmitted.canonicalArtwork.facets
        assertContract(
            try GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build(
                collection: empty,
                findings: unadmittedFindings,
                colourAddressedEvidence: nil,
                run: unadmitted
            ),
            kind: .missingRequiredFacet,
            detail: "Artistic finding evidence association requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
        )
        XCTAssertEqual(unadmitted.canonicalArtwork.facets, facets)
    }

    func testSemanticCompositionDoesNotExposeTheAssociation() throws {
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: "association-semantic-fixture",
            sourceKind: .rasterImage,
            suitability: .suitable
        )
        let run = GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("association-semantic-run"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("association-semantic-config")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("association-semantic-artwork"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("association-semantic-posture")
            )
        )
        let result = try GenerationEngine3RuntimeComposer.compose(
            descriptor: descriptor,
            provider: GenerationEngine3RasterSourceProvider(
                sourceIdentity: descriptor.derivedSourceIdentity,
                sourceReference: descriptor.sourceReference
            ),
            run: run,
            passIdentities: GenerationEngine3RuntimePassIdentities(
                observation: GenerationEngine3ObservationPassIdentity("association-observe"),
                visualEvidence: GenerationEngine3VisualEvidencePassIdentity("association-visual"),
                artisticInterpretation: GenerationEngine3ArtisticInterpretationPassIdentity("association-interpret"),
                artworkPlanning: GenerationEngine3ArtworkPlanningPassIdentity("association-plan"),
                artworkAuthoring: GenerationEngine3ArtworkAuthoringPassIdentity("association-author"),
                regionConstruction: GenerationEngine3RegionConstructionPassIdentity("association-construct"),
                geometryRefinement: GenerationEngine3GeometryRefinementPassIdentity("association-refine"),
                paintabilityEvaluation: GenerationEngine3PaintabilityEvaluationPassIdentity("association-evaluate"),
                qualityValidation: GenerationEngine3QualityValidationPassIdentity("association-validate"),
                annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("association-annotate"),
                publication: GenerationEngine3PublicationPassIdentity("association-publish")
            )
        )
        let resultLabels = Mirror(reflecting: result).children.compactMap(\.label)
        let intentLabels = Mirror(reflecting: result.artisticIntent.intent).children.compactMap(\.label)
        XCTAssertFalse(resultLabels.contains { $0.localizedCaseInsensitiveContains("association") })
        XCTAssertFalse(intentLabels.contains { $0.localizedCaseInsensitiveContains("association") })
        XCTAssertFalse(result.artisticIntent.intent.orderedFindings.isEmpty)
    }

    // MARK: - Helpers

    private let analysisPass = GenerationEngine3ColourAddressedAnalysisPassIdentity(
        "pass-association-contract"
    )

    private func assertContract<T>(
        _ expression: @autoclosure () throws -> T,
        kind: GenerationEngine3FailureKind,
        detail: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertThrowsError(try expression(), file: file, line: line) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artisticInterpretation, file: file, line: line)
            XCTAssertEqual(contract?.kind, kind, file: file, line: line)
            XCTAssertEqual(contract?.detail, detail, file: file, line: line)
        }
    }

    private func admitRun(
        identifier: String
    ) throws -> (run: GenerationEngine3Run, source: GenerationEngine3SourceIdentity) {
        var run = makeRun(identifier: identifier)
        var diagnostics = GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: "association-\(identifier)",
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
                detail: "Association test admission failed."
            )
        }
        let source = try XCTUnwrap(run.provenance.sourceIdentity)
        XCTAssertEqual(run.canonicalArtwork.identity.sourceIdentity, source)
        return (run, source)
    }

    private func makeRun(identifier: String) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(identifier),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("\(identifier)-config")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("\(identifier)-artwork"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("\(identifier)-posture")
            )
        )
    }

    private func makeFindings(
        on run: GenerationEngine3Run,
        source: GenerationEngine3SourceIdentity,
        identifiers: [String]
    ) throws -> GenerationEngine3ArtisticFindingCollection {
        var collection = findingCollection(
            runIdentity: run.runIdentity,
            configuration: run.configuration.identity,
            artwork: run.provenance.artworkIdentity,
            source: source
        )
        for identifier in identifiers {
            try collection.record(
                identifier: GenerationEngine3ArtisticFindingIdentifier(identifier),
                category: .significance,
                confidence: .moderate,
                descriptor: "colourFinding.colourImportance:\(identifier)",
                sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("visual-\(identifier)")
            )
        }
        return collection
    }

    private func findingCollection(
        runIdentity: GenerationEngine3RunIdentity,
        configuration: GenerationEngine3ConfigurationIdentity,
        artwork: GenerationEngine3ArtworkIdentity,
        source: GenerationEngine3SourceIdentity
    ) -> GenerationEngine3ArtisticFindingCollection {
        GenerationEngine3ArtisticFindingCollection(
            context: GenerationEngine3ArtisticFindingContext(
                artworkIdentity: artwork,
                runIdentity: runIdentity,
                sourceIdentity: source,
                configurationIdentity: configuration,
                evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("association-evidence"),
                interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(
                    "association-interpretation"
                )
            )
        )
    }

    private func physicalIndex(
        on run: GenerationEngine3Run,
        source: GenerationEngine3SourceIdentity
    ) throws -> (
        index: GenerationEngine3ColourAddressedEvidenceIndex,
        records: [GenerationEngine3ColourAddressedEvidence]
    ) {
        let passes = try GenerationEngine3PhysicalEvidenceInputFixtures.passes(
            runIdentity: run.runIdentity,
            configurationIdentity: run.configuration.identity,
            sourceIdentity: source
        )
        let citationIndex = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: passes.palette,
            regions: passes.regions
        )
        let context = GenerationEngine3ColourAddressedEvidenceContext(
            analysisPassIdentity: analysisPass,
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
        let index = try GenerationEngine3ColourAddressedEvidenceBuilder.build(
            records: records,
            context: context,
            raster: passes.raster,
            palette: passes.palette,
            regions: passes.regions,
            citationIndex: citationIndex
        )
        return (index, records)
    }

    private func spanCount(_ region: GenerationEngine3PhysicalRegion) -> UInt64 {
        region.spans.reduce(UInt64(0)) { partial, span in
            partial + UInt64(span.xEnd - span.xStart)
        }
    }

    private func sampleColour(redBits: UInt32) -> GenerationEngine3PhysicalColourIdentity {
        GenerationEngine3PhysicalColourIdentity(
            palettePolicyIdentifier: "ge3.physical-palette.v1",
            redBits: redBits,
            greenBits: 0,
            blueBits: 0
        )
    }

    private func sampleRegion(seed: Int) -> GenerationEngine3PhysicalRegionIdentity {
        GenerationEngine3PhysicalRegionIdentity(
            regionPolicyIdentifier: "ge3.physical-regions.v1",
            colourIdentity: sampleColour(redBits: UInt32(seed + 1)),
            seedPixelIndex: seed
        )
    }

    private func keyRecord(
        scope: GenerationEngine3ColourAddressedEvidenceScope
    ) throws -> GenerationEngine3ColourAddressedEvidenceKeyRecord {
        try GenerationEngine3ColourAddressedEvidenceKeyRecord(
            GenerationEngine3ColourAddressedEvidence.Key(
                analysisPassIdentity: analysisPass,
                measurementPolicyIdentifier: "ge3.colour-addressed.region-pixel-count.v1",
                featureIdentifier: "regionPixelCount",
                scope: scope
            )
        )
    }

    private func associationRow(
        identifier: String,
        keys: [GenerationEngine3ColourAddressedEvidenceKeyRecord]
    ) throws -> GenerationEngine3ArtisticFindingEvidenceAssociationRecord {
        try GenerationEngine3ArtisticFindingEvidenceAssociationRecord(
            findingIdentifier: GenerationEngine3ArtisticFindingIdentifier(identifier),
            evidenceKeys: keys
        )
    }

}
