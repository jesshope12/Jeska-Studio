//
//  GenerationEngine3ColourAddressedEvidenceTests.swift
//  Jeska StudioTests
//
//  E3.74K / E3.74L.1A/B — colour-addressed visual evidence contract.
//  Synthetic physical palette and region fixtures only. No measurement feature.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ColourAddressedEvidenceTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    func testEmptyRegistryDerivesAnEmptyApprovedFeatureSet() {
        XCTAssertTrue(GenerationEngine3ColourAddressedFeatureRegistry.entries.isEmpty)
        XCTAssertEqual(
            GenerationEngine3ColourAddressedFeatureRegistry.approvedFeatures,
            Set(GenerationEngine3ColourAddressedFeatureRegistry.entries.map(\.feature))
        )
        XCTAssertEqual(
            GenerationEngine3ColourAddressedEvidenceBuilder.approvedFeatures,
            GenerationEngine3ColourAddressedFeatureRegistry.approvedFeatures
        )
        XCTAssertTrue(GenerationEngine3ColourAddressedEvidenceBuilder.approvedFeatures.isEmpty)
        XCTAssertEqual(
            GenerationEngine3ColourAddressedFeatureRegistry.owningDomain,
            .visualAnalysis
        )
        XCTAssertEqual(
            GenerationEngine3VisualEvidenceConfidence.allCases.map(\.rawValue),
            ["strong", "moderate", "weak", "ambiguous", "conflicting"]
        )
    }

    func testEmptyBuildIsValidatedAndDeterministic() throws {
        let fixture = try makeFixture()
        XCTAssertTrue(GenerationEngine3ColourAddressedEvidenceBuilder.approvedFeatures.isEmpty)

        let first = try build(fixture)
        let second = try build(fixture)

        XCTAssertTrue(first.isEmpty)
        XCTAssertEqual(first.count, 0)
        XCTAssertEqual(first, second)
        XCTAssertEqual(first.context, fixture.context)
        XCTAssertEqual(first.records, [])
        XCTAssertEqual(
            GenerationEngine3ColourAddressedEvidenceIndex.owningDomain,
            .visualAnalysis
        )
        XCTAssertEqual(
            GenerationEngine3ColourAddressedEvidenceCollection.owningDomain,
            .visualAnalysis
        )
    }

    func testEmptyBuildDoesNotMutatePhysicalRecordsOrArtworkFacets() throws {
        let fixture = try makeFixture()
        var run = makeRun(matching: fixture.palette)
        try run.writePhysicalColourCitationIndex(fixture.citationIndex)
        let artworkBefore = run.canonicalArtwork
        let regionsBefore = fixture.regions
        let paletteBefore = fixture.palette
        let citationsBefore = fixture.citationIndex.citations

        _ = try build(fixture)

        XCTAssertEqual(run.canonicalArtwork, artworkBefore)
        XCTAssertEqual(fixture.regions, regionsBefore)
        XCTAssertEqual(fixture.palette, paletteBefore)
        XCTAssertEqual(fixture.citationIndex.citations, citationsBefore)
        XCTAssertTrue(run.canonicalArtwork.sceneUnderstanding.isCitationIndex)
        XCTAssertEqual(run.canonicalArtwork.artisticIntent.presence, .absent)
    }

    func testLineageMismatchesFailClosed() throws {
        let fixture = try makeFixture()
        let mismatches: [GenerationEngine3ColourAddressedEvidenceContext] = [
            replacing(fixture.context, sourceIdentity: GenerationEngine3SourceIdentity("other-source")),
            replacing(fixture.context, runIdentity: GenerationEngine3RunIdentity("other-run")),
            replacing(
                fixture.context,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("other-config")
            ),
            replacing(
                fixture.context,
                palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity("other-palette-pass")
            ),
            replacing(
                fixture.context,
                regionPassIdentity: GenerationEngine3PhysicalRegionPassIdentity("other-region-pass")
            ),
        ]

        for context in mismatches {
            XCTAssertThrowsError(try build(fixture, context: context)) { error in
                let contract = error as? GenerationEngine3ContractError
                XCTAssertEqual(contract?.domain, .visualAnalysis)
                XCTAssertTrue(
                    contract?.kind == .ownershipViolation || contract?.kind == .contractUnmet
                )
            }
        }
    }

    func testCitationIndexThatDoesNotMatchPaletteFailsClosed() throws {
        let fixture = try makeFixture()
        let shortened = GenerationEngine3PhysicalPalette(
            policy: fixture.palette.policy,
            passIdentity: fixture.palette.passIdentity,
            runIdentity: fixture.palette.runIdentity,
            configurationIdentity: fixture.palette.configurationIdentity,
            rasterBinding: fixture.palette.rasterBinding,
            colours: [fixture.palette.colours[0]]
        )

        XCTAssertThrowsError(try build(fixture, palette: shortened)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testInconsistentRegionColourFailsClosedBeforeAnyMeasurement() throws {
        let fixture = try makeFixture()
        let altered = fixture.regions.regions[0]
        let foreign = GenerationEngine3PhysicalColourIdentity(
            palettePolicyIdentifier: fixture.palette.policy.identifier,
            redBits: 1,
            greenBits: 2,
            blueBits: 3
        )
        let replaced = GenerationEngine3PhysicalRegion(
            identity: altered.identity,
            label: altered.label,
            colourIdentity: foreign,
            paintNumber: altered.paintNumber,
            pixelCount: altered.pixelCount,
            bounds: altered.bounds,
            centroid: altered.centroid,
            spans: altered.spans,
            rasterWidth: altered.rasterWidth,
            rasterHeight: altered.rasterHeight,
            lineage: altered.lineage
        )
        var regionRecords = fixture.regions.regions
        regionRecords[0] = replaced
        let inconsistent = GenerationEngine3PhysicalRegions(
            policy: fixture.regions.policy,
            passIdentity: fixture.regions.passIdentity,
            runIdentity: fixture.regions.runIdentity,
            configurationIdentity: fixture.regions.configurationIdentity,
            lineage: fixture.regions.lineage,
            regions: regionRecords,
            labelMap: fixture.regions.labelMap
        )

        XCTAssertThrowsError(try build(fixture, regions: inconsistent)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertTrue(contract?.detail.contains("does not match its region identity") == true)
        }
    }

    func testUnknownFeatureFailsClosedForEveryScope() throws {
        let fixture = try makeFixture()
        let colours = fixture.palette.colours.map(\.identity).sorted()
        let regions = fixture.regions.regions.map(\.identity).sorted()
        let scopes = [
            GenerationEngine3ColourAddressedEvidenceScope.colour(colours[0]),
            .region(regions[0]),
            try .resolvingColourRelationship(colours[0], colours[1]),
            try .resolvingRegionRelationship(regions[0], regions[1]),
        ]

        for scope in scopes {
            let record = try proposal(fixture, scope: scope, featureIdentifier: "not-a-feature")
            XCTAssertThrowsError(try build(fixture, records: [record])) { error in
                let contract = error as? GenerationEngine3ContractError
                XCTAssertEqual(contract?.domain, .visualAnalysis)
                XCTAssertEqual(contract?.kind, .contractUnmet)
                XCTAssertTrue(
                    contract?.detail.contains("approved measurement catalogue") == true
                )
            }
        }
    }

    func testReversedRelationshipResolvesToOneKeyAndDuplicateIsRejected() throws {
        let fixture = try makeFixture()
        let colours = fixture.palette.colours.map(\.identity).sorted()
        let forward = try GenerationEngine3ColourAddressedEvidenceScope.resolvingColourRelationship(
            colours[0],
            colours[1]
        )
        let reversed = try GenerationEngine3ColourAddressedEvidenceScope.resolvingColourRelationship(
            colours[1],
            colours[0]
        )
        XCTAssertEqual(forward, reversed)
        XCTAssertTrue(forward.isCanonicallyOrdered)

        let first = try proposal(fixture, scope: forward, canonicalValue: "one")
        let second = try proposal(fixture, scope: reversed, canonicalValue: "two")
        XCTAssertEqual(first.key, second.key)
        XCTAssertNotEqual(first, second)

        XCTAssertThrowsError(try build(fixture, records: [first, second])) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertTrue(contract?.detail.contains("duplicated") == true)
        }
    }

    func testEqualRelationshipEndpointsAreRejected() throws {
        let fixture = try makeFixture()
        let colour = fixture.palette.colours.map(\.identity).sorted()[0]
        let region = fixture.regions.regions.map(\.identity).sorted()[0]

        XCTAssertThrowsError(
            try GenerationEngine3ColourAddressedEvidenceScope.resolvingColourRelationship(colour, colour)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertTrue(contract?.detail.contains("distinct") == true)
        }
        XCTAssertThrowsError(
            try GenerationEngine3ColourAddressedEvidenceScope.resolvingRegionRelationship(region, region)
        )
        XCTAssertThrowsError(
            try proposal(
                fixture,
                scope: .colourRelationship(colour, colour)
            )
        )
    }

    func testNonCanonicalRelationshipScopeCannotBeStored() throws {
        let fixture = try makeFixture()
        let colours = fixture.palette.colours.map(\.identity).sorted()
        let storedReversed = GenerationEngine3ColourAddressedEvidenceScope.colourRelationship(
            colours[1],
            colours[0]
        )
        XCTAssertFalse(storedReversed.isCanonicallyOrdered)
        XCTAssertThrowsError(try proposal(fixture, scope: storedReversed)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertTrue(contract?.detail.contains("canonical order") == true)
        }
    }

    func testUnknownColourAndUnknownRegionFailClosed() throws {
        let fixture = try makeFixture()
        let foreign = GenerationEngine3PhysicalColourIdentity(
            palettePolicyIdentifier: fixture.palette.policy.identifier,
            redBits: 1,
            greenBits: 2,
            blueBits: 3
        )
        let unknownColour = try proposal(fixture, scope: .colour(foreign))
        XCTAssertThrowsError(try build(fixture, records: [unknownColour])) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertTrue(contract?.detail.contains("absent from the physical palette") == true)
        }

        let unknownRegion = GenerationEngine3PhysicalRegionIdentity(
            regionPolicyIdentifier: fixture.regions.policy.identifier,
            colourIdentity: fixture.palette.colours[0].identity,
            seedPixelIndex: -1
        )
        let unknownRegionRecord = try proposal(fixture, scope: .region(unknownRegion))
        XCTAssertThrowsError(try build(fixture, records: [unknownRegionRecord])) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertTrue(contract?.detail.contains("absent from the physical region pass") == true)
        }
    }

    func testOutOfOrderRecordsAreRejectedWithoutReordering() throws {
        let fixture = try makeFixture()
        let colours = fixture.palette.colours.map(\.identity).sorted()
        let lower = try proposal(fixture, scope: .colour(colours[0]), featureIdentifier: "alpha")
        let higher = try proposal(fixture, scope: .colour(colours[1]), featureIdentifier: "alpha")
        XCTAssertLessThan(lower.key, higher.key)

        XCTAssertThrowsError(try build(fixture, records: [higher, lower])) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertTrue(contract?.detail.contains("not in identity order") == true)
        }
        XCTAssertThrowsError(
            try GenerationEngine3ColourAddressedEvidenceCollection(
                context: fixture.context,
                records: [higher, lower]
            )
        )
    }

    func testCanonicalValueParticipatesInEqualityButNotIdentity() throws {
        let fixture = try makeFixture()
        let colour = fixture.palette.colours.map(\.identity).sorted()[0]
        let one = try proposal(fixture, scope: .colour(colour), canonicalValue: "1")
        let two = try proposal(fixture, scope: .colour(colour), canonicalValue: "2")

        XCTAssertEqual(one.key, two.key)
        XCTAssertNotEqual(one, two)
        XCTAssertEqual(one.canonicalValue, "1")
        XCTAssertEqual(one.assessment, .verified)
        XCTAssertEqual(two.assessment, .verified)
    }

    func testRecordDoesNotCopyPhysicalPayload() throws {
        let fixture = try makeFixture()
        let region = fixture.regions.regions[0]
        let record = try proposal(fixture, scope: .region(region.identity), canonicalValue: "held")
        let text = try XCTUnwrap(
            String(data: JSONEncoder().encode(record), encoding: .utf8)
        )

        XCTAssertFalse(text.contains("paintNumber"))
        XCTAssertFalse(text.contains("sampleCount"))
        XCTAssertFalse(text.contains("spans"))
        XCTAssertFalse(text.contains("centroid"))
        XCTAssertFalse(text.contains("labelMap"))
        XCTAssertFalse(text.contains("bounds"))
        XCTAssertTrue(text.contains("canonicalValue"))
        XCTAssertTrue(text.contains("\"assessment\""))
        XCTAssertTrue(text.contains("\"verified\""))
        XCTAssertFalse(text.contains("\"confidence\""))
        XCTAssertFalse(text.contains("subjectDistinction"))
    }

    func testEncodingStoresStructureOnlyAndRevalidationRebuildsExactly() throws {
        let fixture = try makeFixture()
        let validated = try build(fixture)
        let structural = try GenerationEngine3ColourAddressedEvidenceCollection(
            context: fixture.context,
            records: validated.records
        )
        let encoded = try JSONEncoder().encode(structural)
        let text = try XCTUnwrap(String(data: encoded, encoding: .utf8))
        XCTAssertFalse(text.contains("validatedAgainstPhysicalEvidence"))
        XCTAssertFalse(text.contains("isValidated"))

        let decoded = try JSONDecoder().decode(
            GenerationEngine3ColourAddressedEvidenceCollection.self,
            from: encoded
        )
        XCTAssertEqual(decoded, structural)
        XCTAssertEqual(decoded.records, validated.records)
        XCTAssertEqual(decoded.context, validated.context)

        let promoted = try revalidate(decoded, fixture: fixture)
        XCTAssertEqual(promoted.records, decoded.records)
        XCTAssertEqual(promoted.context, decoded.context)
        XCTAssertEqual(promoted, validated)
        XCTAssertEqual(decoded, structural)
    }

    func testFailedRevalidationDoesNotProduceAnIndexOrMutateTheCollection() throws {
        let fixture = try makeFixture()
        let record = try proposal(
            fixture,
            scope: .colour(fixture.palette.colours.map(\.identity).sorted()[0])
        )
        let structural = try GenerationEngine3ColourAddressedEvidenceCollection(
            context: fixture.context,
            records: [record]
        )
        let before = structural
        XCTAssertThrowsError(try revalidate(structural, fixture: fixture)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertTrue(contract?.detail.contains("approved measurement catalogue") == true)
        }
        XCTAssertEqual(structural, before)
        XCTAssertEqual(structural.records, [record])
    }

    func testStructuralCollectionCannotSatisfyAValidatedIndexRequirement() throws {
        let fixture = try makeFixture()
        let index = try build(fixture)
        let structural = try GenerationEngine3ColourAddressedEvidenceCollection(
            context: fixture.context,
            records: []
        )

        XCTAssertEqual(lineageRequired(by: index), fixture.context)
        XCTAssertEqual(structural.context, fixture.context)
        XCTAssertEqual(structural.records, index.records)
        XCTAssertNotEqual(
            String(reflecting: type(of: structural)),
            String(reflecting: type(of: index))
        )
    }

    func testValidatedIndexIsNotSerializable() throws {
        let fixture = try makeFixture()
        let index = try build(fixture)
        XCTAssertFalse((index as Any) is any Encodable)
        XCTAssertFalse((index as Any) is any Decodable)
    }

    func testValidatedIndexCannotBeDirectlyConstructed() throws {
        let fixture = try makeFixture()
        let built = try build(fixture)
        let restored = try GenerationEngine3ColourAddressedEvidenceCollection(
            context: built.context,
            records: built.records
        )
        let revalidated = try revalidate(restored, fixture: fixture)

        XCTAssertEqual(revalidated, built)
        XCTAssertFalse((built as Any) is any Decodable)
        XCTAssertFalse((built as Any) is any Encodable)
        XCTAssertThrowsError(
            try JSONDecoder().decode(
                GenerationEngine3ColourAddressedEvidenceCollection.self,
                from: Data("{}".utf8)
            )
        )
    }

    func testRasterThatDoesNotMatchThePhysicalPassesFailsClosed() throws {
        let fixture = try makeFixture()
        let pixel = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 0)
        let other = try GenerationEngine3PhysicalRaster(width: 1, height: 1, pixels: [pixel])

        XCTAssertThrowsError(try build(fixture, raster: other)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertTrue(contract?.detail.contains("raster does not match") == true)
        }
    }

    func testDecodedNonCanonicalRelationshipIsRejectedWithoutRepair() throws {
        let fixture = try makeFixture()
        let colours = fixture.palette.colours.map(\.identity).sorted()
        let canonical = try GenerationEngine3ColourAddressedEvidenceScope.resolvingColourRelationship(
            colours[1],
            colours[0]
        )
        let record = try proposal(fixture, scope: canonical)
        let encoded = try JSONEncoder().encode(record)
        guard var object = try JSONSerialization.jsonObject(with: encoded) as? [String: Any],
              var scope = object["scope"] as? [String: Any],
              let first = scope["firstColourIdentity"],
              let second = scope["secondColourIdentity"]
        else {
            XCTFail("Relationship scope was not encoded with canonical colour endpoints.")
            return
        }
        scope["firstColourIdentity"] = second
        scope["secondColourIdentity"] = first
        object["scope"] = scope
        let swapped = try JSONSerialization.data(withJSONObject: object)

        XCTAssertThrowsError(
            try JSONDecoder().decode(GenerationEngine3ColourAddressedEvidence.self, from: swapped)
        )
    }

    func testEmptyMeasurementIdentifiersAndValueAreRejected() throws {
        let fixture = try makeFixture()
        let colour = fixture.palette.colours.map(\.identity).sorted()[0]
        XCTAssertThrowsError(
            try proposal(fixture, scope: .colour(colour), measurementPolicyIdentifier: "")
        )
        XCTAssertThrowsError(
            try proposal(fixture, scope: .colour(colour), featureIdentifier: "")
        )
        XCTAssertThrowsError(
            try proposal(fixture, scope: .colour(colour), canonicalValue: "")
        )
    }

    func testMissingOrUnknownAssessmentFailsDecoding() throws {
        let fixture = try makeFixture()
        let colour = fixture.palette.colours.map(\.identity).sorted()[0]
        let record = try proposal(fixture, scope: .colour(colour))
        let encoded = try JSONEncoder().encode(record)
        guard var object = try JSONSerialization.jsonObject(with: encoded) as? [String: Any] else {
            XCTFail("Colour-addressed evidence did not encode as an object.")
            return
        }

        object.removeValue(forKey: "assessment")
        let missing = try JSONSerialization.data(withJSONObject: object)
        XCTAssertThrowsError(
            try JSONDecoder().decode(GenerationEngine3ColourAddressedEvidence.self, from: missing)
        )

        object["assessment"] = ["kind": "strong"]
        let visualName = try JSONSerialization.data(withJSONObject: object)
        XCTAssertThrowsError(
            try JSONDecoder().decode(GenerationEngine3ColourAddressedEvidence.self, from: visualName)
        )

        object["assessment"] = ["kind": "visual"]
        let visualCase = try JSONSerialization.data(withJSONObject: object)
        XCTAssertThrowsError(
            try JSONDecoder().decode(GenerationEngine3ColourAddressedEvidence.self, from: visualCase)
        )

        object.removeValue(forKey: "assessment")
        object["confidence"] = "strong"
        let legacy = try JSONSerialization.data(withJSONObject: object)
        XCTAssertThrowsError(
            try JSONDecoder().decode(GenerationEngine3ColourAddressedEvidence.self, from: legacy)
        ) { error in
            guard case DecodingError.dataCorrupted(let context) = error else {
                XCTFail("Legacy confidence was not rejected as a corrupt assessment.")
                return
            }
            XCTAssertTrue(context.debugDescription.contains("Legacy confidence"))
        }

        object["assessment"] = ["kind": "verified"]
        object["confidence"] = "moderate"
        let migrated = try JSONSerialization.data(withJSONObject: object)
        XCTAssertThrowsError(
            try JSONDecoder().decode(GenerationEngine3ColourAddressedEvidence.self, from: migrated)
        ) { error in
            guard case DecodingError.dataCorrupted(let context) = error else {
                XCTFail("A legacy confidence key was accepted beside a verified assessment.")
                return
            }
            XCTAssertTrue(context.debugDescription.contains("Legacy confidence"))
        }
    }

    // MARK: - Fixtures

    private struct Fixture {
        let raster: GenerationEngine3PhysicalRaster
        let palette: GenerationEngine3PhysicalPalette
        let regions: GenerationEngine3PhysicalRegions
        let citationIndex: GenerationEngine3PhysicalColourCitationIndex
        let context: GenerationEngine3ColourAddressedEvidenceContext
    }

    /// Downstream-shaped requirement. The parameter is the validated index.
    private func lineageRequired(
        by index: GenerationEngine3ColourAddressedEvidenceIndex
    ) -> GenerationEngine3ColourAddressedEvidenceContext {
        index.context
    }

    private func makeFixture() throws -> Fixture {
        let (raster, regions, palette) = try materialize(
            pixels: try frequencyPixels(),
            width: 2,
            height: 2
        )
        let citationIndex = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        let context = GenerationEngine3ColourAddressedEvidenceContext(
            analysisPassIdentity: GenerationEngine3ColourAddressedAnalysisPassIdentity(
                "pass-colour-addressed"
            ),
            sourceIdentity: palette.rasterBinding.sourceIdentity,
            runIdentity: palette.runIdentity,
            configurationIdentity: palette.configurationIdentity,
            palettePassIdentity: palette.passIdentity,
            regionPassIdentity: regions.passIdentity
        )
        return Fixture(
            raster: raster,
            palette: palette,
            regions: regions,
            citationIndex: citationIndex,
            context: context
        )
    }

    private func build(
        _ fixture: Fixture,
        records: [GenerationEngine3ColourAddressedEvidence] = [],
        context: GenerationEngine3ColourAddressedEvidenceContext? = nil,
        raster: GenerationEngine3PhysicalRaster? = nil,
        palette: GenerationEngine3PhysicalPalette? = nil,
        regions: GenerationEngine3PhysicalRegions? = nil
    ) throws -> GenerationEngine3ColourAddressedEvidenceIndex {
        try GenerationEngine3ColourAddressedEvidenceBuilder.build(
            records: records,
            context: context ?? fixture.context,
            raster: raster ?? fixture.raster,
            palette: palette ?? fixture.palette,
            regions: regions ?? fixture.regions,
            citationIndex: fixture.citationIndex
        )
    }

    private func revalidate(
        _ restored: GenerationEngine3ColourAddressedEvidenceCollection,
        fixture: Fixture
    ) throws -> GenerationEngine3ColourAddressedEvidenceIndex {
        try GenerationEngine3ColourAddressedEvidenceBuilder.revalidate(
            restored,
            raster: fixture.raster,
            palette: fixture.palette,
            regions: fixture.regions,
            citationIndex: fixture.citationIndex
        )
    }

    private func proposal(
        _ fixture: Fixture,
        scope: GenerationEngine3ColourAddressedEvidenceScope,
        measurementPolicyIdentifier: String = "ge3.colour-addressed.unapproved",
        featureIdentifier: String = "unapproved",
        canonicalValue: String = "value",
        assessment: GenerationEngine3ColourAddressedMeasurementAssessment = .verified
    ) throws -> GenerationEngine3ColourAddressedEvidence {
        try GenerationEngine3ColourAddressedEvidence(
            analysisPassIdentity: fixture.context.analysisPassIdentity,
            measurementPolicyIdentifier: measurementPolicyIdentifier,
            featureIdentifier: featureIdentifier,
            scope: scope,
            sourceIdentity: fixture.context.sourceIdentity,
            runIdentity: fixture.context.runIdentity,
            configurationIdentity: fixture.context.configurationIdentity,
            palettePassIdentity: fixture.context.palettePassIdentity,
            regionPassIdentity: fixture.context.regionPassIdentity,
            canonicalValue: canonicalValue,
            assessment: assessment
        )
    }

    private func replacing(
        _ context: GenerationEngine3ColourAddressedEvidenceContext,
        sourceIdentity: GenerationEngine3SourceIdentity? = nil,
        runIdentity: GenerationEngine3RunIdentity? = nil,
        configurationIdentity: GenerationEngine3ConfigurationIdentity? = nil,
        palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity? = nil,
        regionPassIdentity: GenerationEngine3PhysicalRegionPassIdentity? = nil
    ) -> GenerationEngine3ColourAddressedEvidenceContext {
        GenerationEngine3ColourAddressedEvidenceContext(
            analysisPassIdentity: context.analysisPassIdentity,
            sourceIdentity: sourceIdentity ?? context.sourceIdentity,
            runIdentity: runIdentity ?? context.runIdentity,
            configurationIdentity: configurationIdentity ?? context.configurationIdentity,
            palettePassIdentity: palettePassIdentity ?? context.palettePassIdentity,
            regionPassIdentity: regionPassIdentity ?? context.regionPassIdentity
        )
    }

    private func frequencyPixels() throws -> [GenerationEngine3PhysicalRGB] {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        return [red, red, red, blue]
    }

    private func materialize(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int
    ) throws -> (
        GenerationEngine3PhysicalRaster,
        GenerationEngine3PhysicalRegions,
        GenerationEngine3PhysicalPalette
    ) {
        let sourceIdentity = GenerationEngine3SourceIdentity("source-colour-addressed")
        let runIdentity = GenerationEngine3RunIdentity("run-colour-addressed")
        let configurationIdentity = GenerationEngine3ConfigurationIdentity("config-colour-addressed")
        let raster = try GenerationEngine3PhysicalRaster(width: width, height: height, pixels: pixels)
        let url = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [0, 0, 0, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let reference = try GenerationEngine3SourceReference(localFileURL: url)
        let encodedBytes = try Data(contentsOf: url)
        let snapshot = GenerationEngine3EncodedSourceSnapshot(
            sourceIdentity: sourceIdentity,
            sourceReference: reference,
            encodedBytes: encodedBytes,
            container: .png
        )
        let authority = try GenerationEngine3DecodedSourceAuthority(
            sourceIdentity: sourceIdentity,
            encodedSourceSnapshot: snapshot,
            interpretationPolicy: .physicalRasterV1,
            sourceColourInterpretation: .untaggedSRGB,
            decoderImplementationIdentity: "colour-addressed-test",
            raster: raster,
            metrics: GenerationEngine3RasterInterpretationMetrics(
                encodedSourceBytes: encodedBytes.count,
                decodedWidth: width,
                decodedHeight: height,
                decodedPixelCount: pixels.count,
                canonicalRasterBytes: pixels.count * 12,
                decodeNanoseconds: 0,
                conversionNanoseconds: 0,
                compositingNanoseconds: 0,
                totalNanoseconds: 0
            )
        )
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-palette-addressed")
        )
        let validated = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-region-addressed")
        )
        return (raster, validated.regions, palette)
    }

    private func makeRun(
        matching palette: GenerationEngine3PhysicalPalette
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: palette.runIdentity,
            configuration: GenerationEngine3RunConfiguration(identity: palette.configurationIdentity),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-colour-addressed"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-colour-addressed"),
                sourceIdentityLinkage: GenerationEngine3SourceIdentityLinkage(
                    palette.rasterBinding.sourceIdentity
                )
            )
        )
    }
}
