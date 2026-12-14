//
//  GenerationEngine3ColourAddressedEvidenceTests.swift
//  Jeska StudioTests
//
//  E3.74K / E3.74L.1A/B / E3.74L.2 / E3.74L.3 / E3.74L.4 — colour-addressed visual evidence.
//  Synthetic physical fixtures. Span-derived region pixel count, bounding-box
//  width, and bounding-box height.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ColourAddressedEvidenceTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    func testRegistryAdmitsRegionPixelCountAndBoundingBoxExtents() {
        let entries = GenerationEngine3ColourAddressedFeatureRegistry.entries
        XCTAssertEqual(entries.count, 3)
        XCTAssertEqual(
            entries.map(\.feature.featureIdentifier),
            ["regionPixelCount", "regionBoundingBoxWidth", "regionBoundingBoxHeight"]
        )
        XCTAssertEqual(
            entries.map(\.feature.measurementPolicyIdentifier),
            [
                "ge3.colour-addressed.region-pixel-count.v1",
                "ge3.colour-addressed.region-bounding-box-width.v1",
                "ge3.colour-addressed.region-bounding-box-height.v1",
            ]
        )
        XCTAssertFalse(
            entries.contains { $0.feature.featureIdentifier == "regionBoundingBoxArea" }
        )
        for entry in entries {
            XCTAssertEqual(entry.permittedScopes, [.region])
            XCTAssertEqual(entry.certainty, .verified)
        }
        XCTAssertEqual(
            GenerationEngine3ColourAddressedFeatureRegistry.approvedFeatures,
            Set(entries.map(\.feature))
        )
        XCTAssertEqual(
            GenerationEngine3ColourAddressedEvidenceBuilder.approvedFeatures,
            GenerationEngine3ColourAddressedFeatureRegistry.approvedFeatures
        )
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

    func testConsistentPhysicalBasisProducesEmptyValidatedIndex() throws {
        let fixture = try makeFixture()
        let binding = fixture.palette.rasterBinding
        let lineage = fixture.regions.lineage
        XCTAssertEqual(binding.interpretationPolicy, lineage.rasterPolicy)
        XCTAssertEqual(binding.decoderImplementationIdentity, lineage.decoderImplementationIdentity)
        XCTAssertEqual(binding.sourceColourInterpretation, lineage.sourceColourInterpretation)
        XCTAssertEqual(binding.encodedByteCount, lineage.encodedByteCount)
        XCTAssertEqual(fixture.regions.labelMap.width, fixture.raster.width)
        XCTAssertEqual(fixture.regions.labelMap.height, fixture.raster.height)
        XCTAssertEqual(fixture.regions.labelMap.pixelCount, fixture.raster.pixelCount)
        XCTAssertFalse(fixture.palette.colours.isEmpty)
        XCTAssertFalse(fixture.regions.regions.isEmpty)
        for colour in fixture.palette.colours {
            XCTAssertEqual(colour.identity.palettePolicyIdentifier, fixture.palette.policy.identifier)
        }
        for region in fixture.regions.regions {
            XCTAssertEqual(region.lineage, lineage)
            XCTAssertEqual(region.identity.regionPolicyIdentifier, fixture.regions.policy.identifier)
            XCTAssertEqual(
                region.colourIdentity.palettePolicyIdentifier,
                fixture.palette.policy.identifier
            )
            XCTAssertEqual(
                region.identity.colourIdentity.palettePolicyIdentifier,
                fixture.palette.policy.identifier
            )
            XCTAssertEqual(region.rasterWidth, lineage.width)
            XCTAssertEqual(region.rasterHeight, lineage.height)
        }

        let rasterBefore = fixture.raster
        let paletteBefore = fixture.palette
        let regionsBefore = fixture.regions
        let citationsBefore = fixture.citationIndex
        let index = try build(fixture, records: [])

        XCTAssertTrue(index.isEmpty)
        XCTAssertEqual(index.count, 0)
        XCTAssertEqual(index.records, [])
        XCTAssertEqual(index.context, fixture.context)
        XCTAssertEqual(fixture.raster, rasterBefore)
        XCTAssertEqual(fixture.palette, paletteBefore)
        XCTAssertEqual(fixture.regions, regionsBefore)
        XCTAssertEqual(fixture.citationIndex, citationsBefore)
    }

    func testMaterializedRegionPixelCountMatchesSpanLengths() throws {
        let fixture = try makeFixture()
        let region = fixture.regions.regions[0]
        let count = spanDerivedCount(region)
        XCTAssertGreaterThan(count, 0)
        let record = try regionPixelCountRecord(fixture, region: region)
        let spansBefore = region.spans
        let index = try build(fixture, records: [record])

        XCTAssertEqual(index.count, 1)
        XCTAssertEqual(index.records, [record])
        XCTAssertEqual(record.canonicalValue, String(count))
        XCTAssertEqual(record.assessment, .verified)
        XCTAssertFalse(record.canonicalValue.hasPrefix("0"))
        XCTAssertEqual(region.spans, spansBefore)
    }

    func testRegionPixelCountIgnoresStoredRegionCount() throws {
        let fixture = try makeFixture()
        let region = fixture.regions.regions[0]
        let count = spanDerivedCount(region)
        let altered = copy(region, pixelCount: region.pixelCount &+ 100)
        XCTAssertNotEqual(altered.pixelCount, count)
        XCTAssertEqual(altered.spans, region.spans)
        let regions = replacingRegion(in: fixture.regions, at: 0, with: altered)
        let record = try regionPixelCountRecord(fixture, region: altered)
        let index = try build(fixture, records: [record], regions: regions)

        XCTAssertEqual(index.records, [record])
        XCTAssertEqual(record.canonicalValue, String(count))
        XCTAssertEqual(regions.regions[0].pixelCount, altered.pixelCount)
        XCTAssertEqual(regions.regions[0].spans, altered.spans)

        let storedText = try regionPixelCountRecord(
            fixture,
            region: altered,
            canonicalValue: String(altered.pixelCount)
        )
        XCTAssertThrowsError(try build(fixture, records: [storedText], regions: regions)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertTrue(
                contract?.detail.contains("does not match the feature verifier") == true
            )
        }
        XCTAssertEqual(regions.regions[0], altered)
    }

    func testRegionPixelCountIgnoresCentroidCount() throws {
        let fixture = try makeFixture()
        let region = fixture.regions.regions[0]
        let count = spanDerivedCount(region)
        let centroid = GenerationEngine3PhysicalRegionCentroid(
            sumX: region.centroid.sumX,
            sumY: region.centroid.sumY,
            pixelCount: region.centroid.pixelCount &+ 50
        )
        let altered = copy(region, centroid: centroid)
        XCTAssertNotEqual(altered.centroid.pixelCount, count)
        let regions = replacingRegion(in: fixture.regions, at: 0, with: altered)
        let record = try regionPixelCountRecord(fixture, region: altered)
        let index = try build(fixture, records: [record], regions: regions)

        XCTAssertEqual(index.records, [record])
        XCTAssertEqual(record.canonicalValue, String(count))

        let centroidText = try regionPixelCountRecord(
            fixture,
            region: altered,
            canonicalValue: String(altered.centroid.pixelCount)
        )
        XCTAssertThrowsError(try build(fixture, records: [centroidText], regions: regions)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(regions.regions[0].centroid, centroid)
        XCTAssertEqual(regions.regions[0].spans, region.spans)
    }

    func testAdjacentSpansAreAcceptedForRegionPixelCount() throws {
        let fixture = try makeFixture()
        let region = fixture.regions.regions[0]
        XCTAssertGreaterThanOrEqual(region.rasterWidth, 2)
        let spans = [
            GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 0, xEnd: 1),
            GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 1, xEnd: 2),
        ]
        XCTAssertEqual(spans[0].xEnd, spans[1].xStart)
        let altered = copy(region, spans: spans)
        let regions = replacingRegion(in: fixture.regions, at: 0, with: altered)
        let record = try regionPixelCountRecord(fixture, region: altered)
        let index = try build(fixture, records: [record], regions: regions)

        XCTAssertEqual(record.canonicalValue, "2")
        XCTAssertEqual(index.records, [record])
        XCTAssertEqual(regions.regions[0].spans, spans)
    }

    func testSpanPermutationProducesTheSameRegionPixelCount() throws {
        let fixture = try makeFixture()
        let region = fixture.regions.regions[0]
        let forward = [
            GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 0, xEnd: 1),
            GenerationEngine3PhysicalRegionSpan(y: 1, xStart: 0, xEnd: 1),
        ]
        let reversed = Array(forward.reversed())
        XCTAssertNotEqual(forward.map(\.y), reversed.map(\.y))
        let altered = copy(region, spans: reversed)
        let regions = replacingRegion(in: fixture.regions, at: 0, with: altered)
        let record = try regionPixelCountRecord(fixture, region: altered)
        let index = try build(fixture, records: [record], regions: regions)

        XCTAssertEqual(record.canonicalValue, "2")
        XCTAssertEqual(index.records, [record])
        XCTAssertEqual(regions.regions[0].spans.map(\.y), reversed.map(\.y))
    }

    func testRegionPixelCountRestoresAndRevalidates() throws {
        let fixture = try makeFixture()
        let region = fixture.regions.regions[0]
        let record = try regionPixelCountRecord(fixture, region: region)
        let index = try build(fixture, records: [record])
        let structural = try GenerationEngine3ColourAddressedEvidenceCollection(
            context: fixture.context,
            records: index.records
        )
        let decoded = try JSONDecoder().decode(
            GenerationEngine3ColourAddressedEvidenceCollection.self,
            from: JSONEncoder().encode(structural)
        )
        let revalidated = try revalidate(decoded, fixture: fixture)

        XCTAssertEqual(revalidated, index)
        XCTAssertEqual(revalidated.records, [record])
        XCTAssertEqual(decoded, structural)
    }

    func testChangedSpansFailRegionPixelCountRevalidation() throws {
        let fixture = try makeFixture()
        let region = fixture.regions.regions[0]
        let record = try regionPixelCountRecord(fixture, region: region)
        let structural = try GenerationEngine3ColourAddressedEvidenceCollection(
            context: fixture.context,
            records: [record]
        )
        let before = structural
        let replacementCount: UInt64 = spanDerivedCount(region) == 1 ? 2 : 1
        let staleSpans = [
            GenerationEngine3PhysicalRegionSpan(
                y: 0,
                xStart: 0,
                xEnd: Int(replacementCount)
            ),
        ]
        XCTAssertNotEqual(spanDerivedCount(copy(region, spans: staleSpans)), spanDerivedCount(region))
        let regions = replacingRegion(
            in: fixture.regions,
            at: 0,
            with: copy(region, spans: staleSpans)
        )
        XCTAssertThrowsError(
            try GenerationEngine3ColourAddressedEvidenceBuilder.revalidate(
                structural,
                raster: fixture.raster,
                palette: fixture.palette,
                regions: regions,
                citationIndex: fixture.citationIndex
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(structural, before)
        XCTAssertEqual(structural.records, [record])
    }

    func testEmptyEvidenceStillProducesEmptyIndex() throws {
        let fixture = try makeFixture()
        XCTAssertEqual(GenerationEngine3ColourAddressedFeatureRegistry.entries.count, 3)
        let index = try build(fixture, records: [])

        XCTAssertTrue(index.isEmpty)
        XCTAssertEqual(index.records, [])
        XCTAssertEqual(index.context, fixture.context)
    }

    func testRegionPixelCountRejectsEmptySpans() throws {
        let fixture = try makeFixture()
        let region = copy(fixture.regions.regions[0], spans: [])
        try expectRegionPixelCountRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: region),
            detail: "Colour-addressed region pixel count requires at least one span."
        )
    }

    func testRegionPixelCountRejectsZeroLengthSpan() throws {
        let fixture = try makeFixture()
        let region = copy(
            fixture.regions.regions[0],
            spans: [GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 0, xEnd: 0)]
        )
        try expectRegionPixelCountRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: region),
            detail: "Colour-addressed region pixel count span is empty or inverted."
        )
    }

    func testRegionPixelCountRejectsInvertedSpan() throws {
        let fixture = try makeFixture()
        let region = copy(
            fixture.regions.regions[0],
            spans: [GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 1, xEnd: 0)]
        )
        try expectRegionPixelCountRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: region),
            detail: "Colour-addressed region pixel count span is empty or inverted."
        )
    }

    func testRegionPixelCountRejectsOutOfRangeXStart() throws {
        let fixture = try makeFixture()
        let width = fixture.regions.regions[0].rasterWidth
        let negative = copy(
            fixture.regions.regions[0],
            spans: [GenerationEngine3PhysicalRegionSpan(y: 0, xStart: -1, xEnd: 1)]
        )
        try expectRegionPixelCountRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: negative),
            detail: "Colour-addressed region pixel count span start is outside the region raster."
        )
        let atWidth = copy(
            fixture.regions.regions[0],
            spans: [
                GenerationEngine3PhysicalRegionSpan(y: 0, xStart: width, xEnd: width + 1),
            ]
        )
        try expectRegionPixelCountRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: atWidth),
            detail: "Colour-addressed region pixel count span start is outside the region raster."
        )
    }

    func testRegionPixelCountRejectsXEndBeyondWidth() throws {
        let fixture = try makeFixture()
        let width = fixture.regions.regions[0].rasterWidth
        let region = copy(
            fixture.regions.regions[0],
            spans: [
                GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 0, xEnd: width + 1),
            ]
        )
        try expectRegionPixelCountRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: region),
            detail: "Colour-addressed region pixel count span end is outside the region raster."
        )
    }

    func testRegionPixelCountRejectsOutOfRangeY() throws {
        let fixture = try makeFixture()
        let height = fixture.regions.regions[0].rasterHeight
        let negative = copy(
            fixture.regions.regions[0],
            spans: [GenerationEngine3PhysicalRegionSpan(y: -1, xStart: 0, xEnd: 1)]
        )
        try expectRegionPixelCountRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: negative),
            detail: "Colour-addressed region pixel count span row is outside the region raster."
        )
        let atHeight = copy(
            fixture.regions.regions[0],
            spans: [GenerationEngine3PhysicalRegionSpan(y: height, xStart: 0, xEnd: 1)]
        )
        try expectRegionPixelCountRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: atHeight),
            detail: "Colour-addressed region pixel count span row is outside the region raster."
        )
    }

    func testRegionPixelCountRejectsOverlappingSpans() throws {
        let fixture = try makeFixture()
        let region = copy(
            fixture.regions.regions[0],
            spans: [
                GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 0, xEnd: 2),
                GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 1, xEnd: 2),
            ]
        )
        try expectRegionPixelCountRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: region),
            detail: "Colour-addressed region pixel count spans overlap."
        )
    }

    func testRasterInterpretationPolicyMismatchFailsClosed() throws {
        let fixture = try makeFixture()
        let binding = copy(
            fixture.palette.rasterBinding,
            interpretationPolicy: GenerationEngine3RasterInterpretationPolicy(
                identifier: "ge3.physical-raster.other"
            )
        )
        expectPhysicalBasisRejection(
            fixture,
            palette: copy(fixture.palette, rasterBinding: binding),
            detail: "Colour-addressed evidence raster interpretation policy does not match across the physical passes."
        )
    }

    func testDecoderIdentityMismatchFailsClosed() throws {
        let fixture = try makeFixture()
        let binding = copy(
            fixture.palette.rasterBinding,
            decoderImplementationIdentity: fixture.palette.rasterBinding.decoderImplementationIdentity + "-other"
        )
        expectPhysicalBasisRejection(
            fixture,
            palette: copy(fixture.palette, rasterBinding: binding),
            detail: "Colour-addressed evidence decoder identity does not match across the physical passes."
        )
    }

    func testSourceColourInterpretationMismatchFailsClosed() throws {
        let fixture = try makeFixture()
        let binding = copy(
            fixture.palette.rasterBinding,
            sourceColourInterpretation: .taggedSRGB(profileSHA256: "other-profile")
        )
        expectPhysicalBasisRejection(
            fixture,
            palette: copy(fixture.palette, rasterBinding: binding),
            detail: "Colour-addressed evidence source colour interpretation does not match across the physical passes."
        )
    }

    func testEncodedByteCountMismatchFailsClosed() throws {
        let fixture = try makeFixture()
        let binding = copy(
            fixture.palette.rasterBinding,
            encodedByteCount: fixture.palette.rasterBinding.encodedByteCount + 1
        )
        expectPhysicalBasisRejection(
            fixture,
            palette: copy(fixture.palette, rasterBinding: binding),
            detail: "Colour-addressed evidence encoded byte count does not match across the physical passes."
        )
    }

    func testIndividualRegionLineageMismatchFailsClosed() throws {
        let fixture = try makeFixture()
        let region = fixture.regions.regions[0]
        let altered = copy(
            region,
            lineage: copy(region.lineage, encodedByteCount: region.lineage.encodedByteCount + 1)
        )
        expectPhysicalBasisRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: altered),
            detail: "Physical region lineage does not match the physical region collection."
        )
    }

    func testRegionPolicyIdentifierMismatchFailsClosed() throws {
        let fixture = try makeFixture()
        let region = fixture.regions.regions[0]
        let altered = copy(
            region,
            identity: GenerationEngine3PhysicalRegionIdentity(
                regionPolicyIdentifier: "ge3.physical-regions.other",
                colourIdentity: region.identity.colourIdentity,
                seedPixelIndex: region.identity.seedPixelIndex
            )
        )
        expectPhysicalBasisRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: altered),
            detail: "Physical region identity policy does not match the physical region collection."
        )
    }

    func testPaletteColourPolicyIdentifierMismatchFailsClosed() throws {
        let fixture = try makeFixture()
        let colour = fixture.palette.colours[0]
        var colours = fixture.palette.colours
        colours[0] = GenerationEngine3PhysicalPaletteColour(
            identity: GenerationEngine3PhysicalColourIdentity(
                palettePolicyIdentifier: "ge3.physical-palette.other",
                redBits: colour.identity.redBits,
                greenBits: colour.identity.greenBits,
                blueBits: colour.identity.blueBits
            ),
            paintNumber: colour.paintNumber,
            rgb: colour.rgb,
            sampleCount: colour.sampleCount
        )
        expectPhysicalBasisRejection(
            fixture,
            palette: copy(fixture.palette, colours: colours),
            detail: "Physical palette colour identity does not carry the physical palette policy."
        )
    }

    func testRegionColourPolicyIdentifierMismatchFailsClosed() throws {
        let fixture = try makeFixture()
        let region = fixture.regions.regions[0]
        let altered = copy(
            region,
            colourIdentity: GenerationEngine3PhysicalColourIdentity(
                palettePolicyIdentifier: "ge3.physical-palette.other",
                redBits: region.colourIdentity.redBits,
                greenBits: region.colourIdentity.greenBits,
                blueBits: region.colourIdentity.blueBits
            )
        )
        expectPhysicalBasisRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: altered),
            detail: "Physical region colour identity does not carry the physical palette policy."
        )
    }

    func testRegionRasterDimensionMismatchFailsClosed() throws {
        let fixture = try makeFixture()
        let region = fixture.regions.regions[0]
        let altered = copy(region, rasterWidth: region.rasterWidth + 1)
        expectPhysicalBasisRejection(
            fixture,
            regions: replacingRegion(in: fixture.regions, at: 0, with: altered),
            detail: "Physical region raster dimensions do not match the physical region collection."
        )
    }

    func testLabelMapDimensionMismatchFailsClosed() throws {
        let fixture = try makeFixture()
        let labelMap = try GenerationEngine3PhysicalRegionLabelMap(
            width: 1,
            height: 1,
            labels: [0]
        )
        XCTAssertNotEqual(labelMap.width, fixture.raster.width)
        XCTAssertNotEqual(labelMap.height, fixture.raster.height)
        XCTAssertNotEqual(labelMap.pixelCount, fixture.raster.pixelCount)
        expectPhysicalBasisRejection(
            fixture,
            regions: copy(fixture.regions, labelMap: labelMap),
            detail: "Physical region label map does not match the physical raster."
        )
    }

    func testOnePixelRegionBoundingBoxIsOneByOne() throws {
        let fixture = try makeFixture()
        let region = try onePixelRegion(in: fixture)
        XCTAssertEqual(region.bounds.minX, 1)
        XCTAssertEqual(region.bounds.minY, 1)
        XCTAssertEqual(region.bounds.maxX, 1)
        XCTAssertEqual(region.bounds.maxY, 1)
        XCTAssertEqual(spanDerivedCount(region), 1)
        let records = try extentRecords(
            fixture,
            region: region,
            width: "1",
            height: "1",
            pixelCount: "1"
        )
        let spansBefore = region.spans
        let index = try build(fixture, records: records)

        XCTAssertEqual(index.records, records)
        XCTAssertEqual(records.map(\.canonicalValue), ["1", "1", "1"])
        XCTAssertEqual(records.map(\.assessment), [.verified, .verified, .verified])
        XCTAssertEqual(region.spans, spansBefore)
        for record in records {
            XCTAssertEqual(UInt64(record.canonicalValue).map(String.init), record.canonicalValue)
        }
    }

    func testLShapedRegionBoundingBoxIsTwoByTwoWhilePixelCountIsThree() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        XCTAssertEqual(region.bounds.minX, 0)
        XCTAssertEqual(region.bounds.minY, 0)
        XCTAssertEqual(region.bounds.maxX, 1)
        XCTAssertEqual(region.bounds.maxY, 1)
        XCTAssertEqual(spanDerivedCount(region), 3)
        let records = try extentRecords(
            fixture,
            region: region,
            width: "2",
            height: "2",
            pixelCount: "3"
        )
        let spansBefore = region.spans
        let index = try build(fixture, records: records)

        XCTAssertEqual(index.records, records)
        XCTAssertEqual(records.map(\.canonicalValue), ["2", "2", "3"])
        XCTAssertNotEqual(records[0].canonicalValue, records[2].canonicalValue)
        XCTAssertEqual(region.spans, spansBefore)
    }

    func testSolidRectangleBoundingBoxMatchesItsPixelExtent() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let fixture = try makeFixture(pixels: [red, red, red, red], width: 2, height: 2)
        XCTAssertEqual(fixture.regions.regions.count, 1)
        let region = fixture.regions.regions[0]
        XCTAssertEqual(region.bounds.minX, 0)
        XCTAssertEqual(region.bounds.minY, 0)
        XCTAssertEqual(region.bounds.maxX, 1)
        XCTAssertEqual(region.bounds.maxY, 1)
        XCTAssertEqual(spanDerivedCount(region), 4)
        let records = try extentRecords(
            fixture,
            region: region,
            width: "2",
            height: "2",
            pixelCount: "4"
        )
        let index = try build(fixture, records: records)

        XCTAssertEqual(index.records, records)
        XCTAssertEqual(records.map(\.canonicalValue), ["2", "2", "4"])
        XCTAssertNotEqual(records[0].canonicalValue, records[2].canonicalValue)
    }

    func testAdjacentSpansProduceBoundingBoxWidthTwoAndHeightOne() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        XCTAssertGreaterThanOrEqual(region.rasterWidth, 2)
        let spans = [
            GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 0, xEnd: 1),
            GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 1, xEnd: 2),
        ]
        XCTAssertEqual(spans[0].xEnd, spans[1].xStart)
        let altered = copy(
            region,
            bounds: GenerationEngine3PhysicalRegionBounds(minX: 0, minY: 0, maxX: 1, maxY: 0),
            spans: spans
        )
        let regions = replacingRegion(in: fixture.regions, at: 0, with: altered)
        let records = try extentRecords(fixture, region: altered, width: "2", height: "1")
        let index = try build(fixture, records: records, regions: regions)

        XCTAssertEqual(index.records, records)
        XCTAssertEqual(records.map(\.canonicalValue), ["1", "2"])
        XCTAssertEqual(regions.regions[0].spans, spans)
    }

    func testPermutedSpansProduceTheSameBoundingBox() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        let forward = region.spans
        let reversed = Array(forward.reversed())
        XCTAssertGreaterThanOrEqual(forward.count, 2)
        XCTAssertNotEqual(forward.map(\.y), reversed.map(\.y))
        let altered = copy(region, spans: reversed)
        let regions = replacingRegion(in: fixture.regions, at: 0, with: altered)
        let records = try extentRecords(fixture, region: altered, width: "2", height: "2")
        let index = try build(fixture, records: records, regions: regions)

        XCTAssertEqual(index.records, records)
        XCTAssertEqual(regions.regions[0].spans, reversed)
        XCTAssertEqual(regions.regions[0].bounds, region.bounds)
    }

    func testBoundingBoxIgnoresStoredPixelCountAndCentroid() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        let centroid = GenerationEngine3PhysicalRegionCentroid(
            sumX: region.centroid.sumX,
            sumY: region.centroid.sumY,
            pixelCount: region.centroid.pixelCount &+ 50
        )
        let altered = copy(region, pixelCount: region.pixelCount &+ 100, centroid: centroid)
        XCTAssertNotEqual(String(altered.pixelCount), "2")
        XCTAssertNotEqual(String(altered.centroid.pixelCount), "2")
        let regions = replacingRegion(in: fixture.regions, at: 0, with: altered)
        let records = try extentRecords(fixture, region: altered, width: "2", height: "2")
        let index = try build(fixture, records: records, regions: regions)

        XCTAssertEqual(index.records, records)
        XCTAssertEqual(regions.regions[0].pixelCount, altered.pixelCount)
        XCTAssertEqual(regions.regions[0].centroid, centroid)
        XCTAssertEqual(regions.regions[0].spans, region.spans)

        for side in [BoundingBoxSide.height, .width] {
            for stale in [String(altered.pixelCount), String(altered.centroid.pixelCount)] {
                try expectBoundingBoxRejection(
                    fixture,
                    regions: regions,
                    side: side,
                    canonicalValue: stale,
                    detail: "Colour-addressed evidence canonical value does not match the feature verifier."
                )
            }
        }
    }

    func testBoundingBoxRestoresAndRevalidates() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        let records = try extentRecords(
            fixture,
            region: region,
            width: "2",
            height: "2",
            pixelCount: "3"
        )
        let index = try build(fixture, records: records)
        let structural = try GenerationEngine3ColourAddressedEvidenceCollection(
            context: fixture.context,
            records: index.records
        )
        let decoded = try JSONDecoder().decode(
            GenerationEngine3ColourAddressedEvidenceCollection.self,
            from: JSONEncoder().encode(structural)
        )
        let revalidated = try revalidate(decoded, fixture: fixture)

        XCTAssertEqual(revalidated, index)
        XCTAssertEqual(revalidated.records.map(\.canonicalValue), ["2", "2", "3"])
        XCTAssertEqual(decoded, structural)
    }

    func testChangedSpansFailBoundingBoxRevalidation() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        for side in [BoundingBoxSide.height, .width] {
            let record = try boundingBoxRecord(
                fixture,
                region: region,
                side: side,
                canonicalValue: "2"
            )
            let structural = try GenerationEngine3ColourAddressedEvidenceCollection(
                context: fixture.context,
                records: [record]
            )
            let before = structural
            let replacement = copy(
                region,
                bounds: GenerationEngine3PhysicalRegionBounds(minX: 0, minY: 0, maxX: 0, maxY: 0),
                spans: [GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 0, xEnd: 1)]
            )
            let regions = replacingRegion(in: fixture.regions, at: 0, with: replacement)
            XCTAssertThrowsError(
                try GenerationEngine3ColourAddressedEvidenceBuilder.revalidate(
                    structural,
                    raster: fixture.raster,
                    palette: fixture.palette,
                    regions: regions,
                    citationIndex: fixture.citationIndex
                )
            ) { error in
                let contract = error as? GenerationEngine3ContractError
                XCTAssertEqual(contract?.kind, .contractUnmet)
                XCTAssertEqual(
                    contract?.detail,
                    "Colour-addressed evidence canonical value does not match the feature verifier."
                )
            }
            XCTAssertEqual(structural, before)
            XCTAssertEqual(structural.records, [record])
            XCTAssertEqual(fixture.regions.regions[0].spans, region.spans)
        }
    }

    func testChangedBoundsFailBoundingBoxRevalidation() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        for side in [BoundingBoxSide.height, .width] {
            let record = try boundingBoxRecord(
                fixture,
                region: region,
                side: side,
                canonicalValue: "2"
            )
            let structural = try GenerationEngine3ColourAddressedEvidenceCollection(
                context: fixture.context,
                records: [record]
            )
            let before = structural
            let replacement = copy(
                region,
                bounds: GenerationEngine3PhysicalRegionBounds(
                    minX: region.bounds.minX,
                    minY: region.bounds.minY,
                    maxX: region.bounds.maxX + 1,
                    maxY: region.bounds.maxY
                )
            )
            let regions = replacingRegion(in: fixture.regions, at: 0, with: replacement)
            XCTAssertThrowsError(
                try GenerationEngine3ColourAddressedEvidenceBuilder.revalidate(
                    structural,
                    raster: fixture.raster,
                    palette: fixture.palette,
                    regions: regions,
                    citationIndex: fixture.citationIndex
                )
            ) { error in
                let contract = error as? GenerationEngine3ContractError
                XCTAssertEqual(contract?.kind, .contractUnmet)
                XCTAssertEqual(
                    contract?.detail,
                    "Colour-addressed region bounding box disagrees with the stored region bounds."
                )
            }
            XCTAssertEqual(structural, before)
            XCTAssertEqual(region.bounds.maxX, 1)
            XCTAssertEqual(fixture.regions.regions[0].bounds, region.bounds)
        }
    }

    func testBoundingBoxRejectsEmptyAndInvalidSpans() throws {
        let fixture = try makeFixture()
        let base = try lShapedRegion(in: fixture)
        let cases: [(spans: [GenerationEngine3PhysicalRegionSpan], detail: String)] = [
            ([], "Colour-addressed region bounding box requires at least one span."),
            (
                [GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 0, xEnd: 0)],
                "Colour-addressed region bounding box span is empty or inverted."
            ),
            (
                [GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 1, xEnd: 0)],
                "Colour-addressed region bounding box span is empty or inverted."
            ),
        ]
        for side in [BoundingBoxSide.height, .width] {
            for item in cases {
                let region = copy(base, spans: item.spans)
                try expectBoundingBoxRejection(
                    fixture,
                    regions: replacingRegion(in: fixture.regions, at: 0, with: region),
                    side: side,
                    canonicalValue: "1",
                    detail: item.detail
                )
            }
        }
    }

    func testBoundingBoxRejectsOutOfRangeCoordinates() throws {
        let fixture = try makeFixture()
        let base = try lShapedRegion(in: fixture)
        let width = base.rasterWidth
        let height = base.rasterHeight
        let cases: [(spans: [GenerationEngine3PhysicalRegionSpan], detail: String)] = [
            (
                [GenerationEngine3PhysicalRegionSpan(y: 0, xStart: -1, xEnd: 1)],
                "Colour-addressed region bounding box span start is outside the region raster."
            ),
            (
                [GenerationEngine3PhysicalRegionSpan(y: 0, xStart: width, xEnd: width + 1)],
                "Colour-addressed region bounding box span start is outside the region raster."
            ),
            (
                [GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 0, xEnd: width + 1)],
                "Colour-addressed region bounding box span end is outside the region raster."
            ),
            (
                [GenerationEngine3PhysicalRegionSpan(y: -1, xStart: 0, xEnd: 1)],
                "Colour-addressed region bounding box span row is outside the region raster."
            ),
            (
                [GenerationEngine3PhysicalRegionSpan(y: height, xStart: 0, xEnd: 1)],
                "Colour-addressed region bounding box span row is outside the region raster."
            ),
        ]
        for side in [BoundingBoxSide.height, .width] {
            for item in cases {
                let region = copy(base, spans: item.spans)
                try expectBoundingBoxRejection(
                    fixture,
                    regions: replacingRegion(in: fixture.regions, at: 0, with: region),
                    side: side,
                    canonicalValue: "1",
                    detail: item.detail
                )
            }
        }
    }

    func testBoundingBoxRejectsOverlappingSpans() throws {
        let fixture = try makeFixture()
        let base = try lShapedRegion(in: fixture)
        let region = copy(
            base,
            spans: [
                GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 0, xEnd: 2),
                GenerationEngine3PhysicalRegionSpan(y: 0, xStart: 1, xEnd: 2),
            ]
        )
        for side in [BoundingBoxSide.height, .width] {
            try expectBoundingBoxRejection(
                fixture,
                regions: replacingRegion(in: fixture.regions, at: 0, with: region),
                side: side,
                canonicalValue: "2",
                detail: "Colour-addressed region bounding box spans overlap."
            )
        }
    }

    func testBoundingBoxRejectsNonPositiveRasterDimensions() throws {
        let fixture = try makeFixture()
        let base = try lShapedRegion(in: fixture)
        for side in [BoundingBoxSide.height, .width] {
            for region in [
                copy(base, rasterWidth: 0),
                copy(base, rasterHeight: -1),
            ] {
                try expectBoundingBoxRejection(
                    fixture,
                    regions: replacingRegion(in: fixture.regions, at: 0, with: region),
                    side: side,
                    canonicalValue: "2",
                    detail: "Physical region raster dimensions do not match the physical region collection."
                )
            }
        }
    }

    func testBoundingBoxRejectsStoredBoundsThatDisagreeWithSpans() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        let altered = copy(
            region,
            bounds: GenerationEngine3PhysicalRegionBounds(
                minX: region.bounds.minX,
                minY: region.bounds.minY,
                maxX: region.bounds.maxX + 1,
                maxY: region.bounds.maxY
            )
        )
        XCTAssertEqual(altered.spans, region.spans)
        for side in [BoundingBoxSide.height, .width] {
            try expectBoundingBoxRejection(
                fixture,
                regions: replacingRegion(in: fixture.regions, at: 0, with: altered),
                side: side,
                canonicalValue: "2",
                detail: "Colour-addressed region bounding box disagrees with the stored region bounds."
            )
        }
    }

    func testBoundingBoxRejectsRegionRasterDimensionsThatDisagreeWithTheRaster() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        let widened = copy(region, rasterWidth: region.rasterWidth + 1)
        let relineaged = copy(
            region,
            lineage: copy(region.lineage, width: region.lineage.width + 1)
        )
        for side in [BoundingBoxSide.height, .width] {
            try expectBoundingBoxRejection(
                fixture,
                regions: replacingRegion(in: fixture.regions, at: 0, with: widened),
                side: side,
                canonicalValue: "2",
                detail: "Physical region raster dimensions do not match the physical region collection."
            )
            try expectBoundingBoxRejection(
                fixture,
                regions: replacingRegion(in: fixture.regions, at: 0, with: relineaged),
                side: side,
                canonicalValue: "2",
                detail: "Physical region lineage does not match the physical region collection."
            )
        }
    }

    func testBoundingBoxRejectsWrongScope() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        let other = try onePixelRegion(in: fixture)
        let colourScope = try proposal(
            fixture,
            scope: .colour(region.colourIdentity),
            measurementPolicyIdentifier: BoundingBoxSide.width.measurementPolicyIdentifier,
            featureIdentifier: BoundingBoxSide.width.featureIdentifier,
            canonicalValue: "2"
        )
        let relationship = try GenerationEngine3ColourAddressedEvidenceScope.resolvingRegionRelationship(
            region.identity,
            other.identity
        )
        let relationshipScope = try proposal(
            fixture,
            scope: relationship,
            measurementPolicyIdentifier: BoundingBoxSide.height.measurementPolicyIdentifier,
            featureIdentifier: BoundingBoxSide.height.featureIdentifier,
            canonicalValue: "2"
        )
        for record in [colourScope, relationshipScope] {
            let records = [record]
            let before = records
            let regionsBefore = fixture.regions
            let rasterBefore = fixture.raster
            XCTAssertThrowsError(try build(fixture, records: records)) { error in
                let contract = error as? GenerationEngine3ContractError
                XCTAssertEqual(contract?.domain, .visualAnalysis)
                XCTAssertEqual(contract?.kind, .contractUnmet)
                XCTAssertEqual(
                    contract?.detail,
                    "Colour-addressed evidence scope is not permitted for the approved measurement."
                )
            }
            XCTAssertEqual(records, before)
            XCTAssertEqual(fixture.regions, regionsBefore)
            XCTAssertEqual(fixture.raster, rasterBefore)
        }
    }

    func testBoundingBoxAreaIsNotAnApprovedFeature() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        let record = try proposal(
            fixture,
            scope: .region(region.identity),
            measurementPolicyIdentifier: "ge3.colour-addressed.region-bounding-box-area.v1",
            featureIdentifier: "regionBoundingBoxArea",
            canonicalValue: "4"
        )
        let records = [record]
        let before = records
        let regionsBefore = fixture.regions
        XCTAssertThrowsError(try build(fixture, records: records)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertEqual(
                contract?.detail,
                "Colour-addressed evidence feature is not in the approved measurement catalogue."
            )
        }
        XCTAssertEqual(records, before)
        XCTAssertEqual(fixture.regions, regionsBefore)
        XCTAssertNil(
            GenerationEngine3ColourAddressedFeatureRegistry.entry(for: record.feature)
        )
    }

    func testBoundingBoxRejectsIncorrectCanonicalStrings() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        let regions = fixture.regions
        let rejected = ["02", " 2", "2 ", "+2", "2px", "3", "4", "0"]
        for side in [BoundingBoxSide.height, .width] {
            for canonicalValue in rejected {
                try expectBoundingBoxRejection(
                    fixture,
                    regions: regions,
                    side: side,
                    canonicalValue: canonicalValue,
                    detail: "Colour-addressed evidence canonical value does not match the feature verifier."
                )
            }
        }
    }

    func testBoundingBoxRejectsDuplicateIdentities() throws {
        let fixture = try makeFixture()
        let region = try lShapedRegion(in: fixture)
        let first = try boundingBoxRecord(
            fixture,
            region: region,
            side: .width,
            canonicalValue: "2"
        )
        let second = try boundingBoxRecord(
            fixture,
            region: region,
            side: .width,
            canonicalValue: "1"
        )
        XCTAssertEqual(first.key, second.key)
        XCTAssertNotEqual(first, second)
        let records = [first, second]
        let before = records
        let regionsBefore = fixture.regions
        let rasterBefore = fixture.raster
        XCTAssertThrowsError(try build(fixture, records: records)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertEqual(
                contract?.detail,
                "Colour-addressed evidence identity is duplicated."
            )
        }
        XCTAssertEqual(records, before)
        XCTAssertEqual(fixture.regions, regionsBefore)
        XCTAssertEqual(fixture.raster, rasterBefore)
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
        try makeFixture(pixels: try frequencyPixels(), width: 2, height: 2)
    }

    private func makeFixture(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int
    ) throws -> Fixture {
        let (raster, regions, palette) = try materialize(
            pixels: pixels,
            width: width,
            height: height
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

    private func expectPhysicalBasisRejection(
        _ fixture: Fixture,
        palette: GenerationEngine3PhysicalPalette? = nil,
        regions: GenerationEngine3PhysicalRegions? = nil,
        detail: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let suppliedPalette = palette ?? fixture.palette
        let suppliedRegions = regions ?? fixture.regions
        let originalPalette = fixture.palette
        let originalRegions = fixture.regions
        let paletteBefore = suppliedPalette
        let regionsBefore = suppliedRegions
        let rasterBefore = fixture.raster
        let citationsBefore = fixture.citationIndex
        let contextBefore = fixture.context
        do {
            _ = try build(fixture, palette: suppliedPalette, regions: suppliedRegions)
            XCTFail(
                "Validation produced an index for an inconsistent physical basis.",
                file: file,
                line: line
            )
        } catch {
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis, file: file, line: line)
            XCTAssertEqual(contract?.kind, .contractUnmet, file: file, line: line)
            XCTAssertEqual(contract?.detail, detail, file: file, line: line)
        }
        XCTAssertEqual(suppliedPalette, paletteBefore, file: file, line: line)
        XCTAssertEqual(suppliedRegions, regionsBefore, file: file, line: line)
        XCTAssertEqual(fixture.palette, originalPalette, file: file, line: line)
        XCTAssertEqual(fixture.regions, originalRegions, file: file, line: line)
        XCTAssertEqual(fixture.raster, rasterBefore, file: file, line: line)
        XCTAssertEqual(fixture.citationIndex, citationsBefore, file: file, line: line)
        XCTAssertEqual(fixture.context, contextBefore, file: file, line: line)
    }

    private func copy(
        _ binding: GenerationEngine3PhysicalPaletteRasterBinding,
        interpretationPolicy: GenerationEngine3RasterInterpretationPolicy? = nil,
        decoderImplementationIdentity: String? = nil,
        sourceColourInterpretation: GenerationEngine3SourceColourInterpretation? = nil,
        encodedByteCount: Int? = nil
    ) -> GenerationEngine3PhysicalPaletteRasterBinding {
        GenerationEngine3PhysicalPaletteRasterBinding(
            sourceIdentity: binding.sourceIdentity,
            interpretationPolicy: interpretationPolicy ?? binding.interpretationPolicy,
            decoderImplementationIdentity: decoderImplementationIdentity ?? binding.decoderImplementationIdentity,
            sourceColourInterpretation: sourceColourInterpretation ?? binding.sourceColourInterpretation,
            width: binding.width,
            height: binding.height,
            pixelCount: binding.pixelCount,
            encodedByteCount: encodedByteCount ?? binding.encodedByteCount
        )
    }

    private func copy(
        _ palette: GenerationEngine3PhysicalPalette,
        rasterBinding: GenerationEngine3PhysicalPaletteRasterBinding? = nil,
        colours: [GenerationEngine3PhysicalPaletteColour]? = nil
    ) -> GenerationEngine3PhysicalPalette {
        GenerationEngine3PhysicalPalette(
            policy: palette.policy,
            passIdentity: palette.passIdentity,
            runIdentity: palette.runIdentity,
            configurationIdentity: palette.configurationIdentity,
            rasterBinding: rasterBinding ?? palette.rasterBinding,
            colours: colours ?? palette.colours
        )
    }

    private func copy(
        _ lineage: GenerationEngine3PhysicalRegionLineage,
        width: Int? = nil,
        height: Int? = nil,
        encodedByteCount: Int? = nil
    ) -> GenerationEngine3PhysicalRegionLineage {
        GenerationEngine3PhysicalRegionLineage(
            sourceIdentity: lineage.sourceIdentity,
            rasterPolicy: lineage.rasterPolicy,
            palettePolicy: lineage.palettePolicy,
            palettePassIdentity: lineage.palettePassIdentity,
            decoderImplementationIdentity: lineage.decoderImplementationIdentity,
            sourceColourInterpretation: lineage.sourceColourInterpretation,
            width: width ?? lineage.width,
            height: height ?? lineage.height,
            pixelCount: lineage.pixelCount,
            encodedByteCount: encodedByteCount ?? lineage.encodedByteCount
        )
    }

    private func copy(
        _ region: GenerationEngine3PhysicalRegion,
        identity: GenerationEngine3PhysicalRegionIdentity? = nil,
        colourIdentity: GenerationEngine3PhysicalColourIdentity? = nil,
        pixelCount: UInt64? = nil,
        bounds: GenerationEngine3PhysicalRegionBounds? = nil,
        centroid: GenerationEngine3PhysicalRegionCentroid? = nil,
        spans: [GenerationEngine3PhysicalRegionSpan]? = nil,
        rasterWidth: Int? = nil,
        rasterHeight: Int? = nil,
        lineage: GenerationEngine3PhysicalRegionLineage? = nil
    ) -> GenerationEngine3PhysicalRegion {
        GenerationEngine3PhysicalRegion(
            identity: identity ?? region.identity,
            label: region.label,
            colourIdentity: colourIdentity ?? region.colourIdentity,
            paintNumber: region.paintNumber,
            pixelCount: pixelCount ?? region.pixelCount,
            bounds: bounds ?? region.bounds,
            centroid: centroid ?? region.centroid,
            spans: spans ?? region.spans,
            rasterWidth: rasterWidth ?? region.rasterWidth,
            rasterHeight: rasterHeight ?? region.rasterHeight,
            lineage: lineage ?? region.lineage
        )
    }

    private func copy(
        _ regions: GenerationEngine3PhysicalRegions,
        labelMap: GenerationEngine3PhysicalRegionLabelMap
    ) -> GenerationEngine3PhysicalRegions {
        GenerationEngine3PhysicalRegions(
            policy: regions.policy,
            passIdentity: regions.passIdentity,
            runIdentity: regions.runIdentity,
            configurationIdentity: regions.configurationIdentity,
            lineage: regions.lineage,
            regions: regions.regions,
            labelMap: labelMap
        )
    }

    private func replacingRegion(
        in regions: GenerationEngine3PhysicalRegions,
        at index: Int,
        with region: GenerationEngine3PhysicalRegion
    ) -> GenerationEngine3PhysicalRegions {
        var records = regions.regions
        records[index] = region
        return GenerationEngine3PhysicalRegions(
            policy: regions.policy,
            passIdentity: regions.passIdentity,
            runIdentity: regions.runIdentity,
            configurationIdentity: regions.configurationIdentity,
            lineage: regions.lineage,
            regions: records,
            labelMap: regions.labelMap
        )
    }

    private func spanDerivedCount(
        _ region: GenerationEngine3PhysicalRegion
    ) -> UInt64 {
        region.spans.reduce(UInt64(0)) { partial, span in
            let length = span.xEnd.subtractingReportingOverflow(span.xStart)
            guard !length.overflow, length.partialValue > 0,
                  let magnitude = UInt64(exactly: length.partialValue)
            else {
                return partial
            }
            return partial + magnitude
        }
    }

    private func regionPixelCountRecord(
        _ fixture: Fixture,
        region: GenerationEngine3PhysicalRegion,
        canonicalValue: String? = nil
    ) throws -> GenerationEngine3ColourAddressedEvidence {
        try proposal(
            fixture,
            scope: .region(region.identity),
            measurementPolicyIdentifier: "ge3.colour-addressed.region-pixel-count.v1",
            featureIdentifier: "regionPixelCount",
            canonicalValue: canonicalValue ?? String(spanDerivedCount(region))
        )
    }

    private enum BoundingBoxSide {
        case width
        case height

        var featureIdentifier: String {
            switch self {
            case .width:
                return "regionBoundingBoxWidth"
            case .height:
                return "regionBoundingBoxHeight"
            }
        }

        var measurementPolicyIdentifier: String {
            switch self {
            case .width:
                return "ge3.colour-addressed.region-bounding-box-width.v1"
            case .height:
                return "ge3.colour-addressed.region-bounding-box-height.v1"
            }
        }
    }

    private func lShapedRegion(
        in fixture: Fixture
    ) throws -> GenerationEngine3PhysicalRegion {
        let region = try XCTUnwrap(fixture.regions.regions.first { spanDerivedCount($0) == 3 })
        XCTAssertEqual(fixture.regions.regions[0].identity, region.identity)
        return region
    }

    private func onePixelRegion(
        in fixture: Fixture
    ) throws -> GenerationEngine3PhysicalRegion {
        try XCTUnwrap(fixture.regions.regions.first { spanDerivedCount($0) == 1 })
    }

    private func boundingBoxRecord(
        _ fixture: Fixture,
        region: GenerationEngine3PhysicalRegion,
        side: BoundingBoxSide,
        canonicalValue: String
    ) throws -> GenerationEngine3ColourAddressedEvidence {
        try proposal(
            fixture,
            scope: .region(region.identity),
            measurementPolicyIdentifier: side.measurementPolicyIdentifier,
            featureIdentifier: side.featureIdentifier,
            canonicalValue: canonicalValue
        )
    }

    /// Height, then width, then pixel count when supplied. That is identity order.
    private func extentRecords(
        _ fixture: Fixture,
        region: GenerationEngine3PhysicalRegion,
        width: String,
        height: String,
        pixelCount: String? = nil
    ) throws -> [GenerationEngine3ColourAddressedEvidence] {
        let heightRecord = try boundingBoxRecord(
            fixture,
            region: region,
            side: .height,
            canonicalValue: height
        )
        let widthRecord = try boundingBoxRecord(
            fixture,
            region: region,
            side: .width,
            canonicalValue: width
        )
        XCTAssertLessThan(heightRecord.key, widthRecord.key)
        var records = [heightRecord, widthRecord]
        if let pixelCount {
            let countRecord = try regionPixelCountRecord(
                fixture,
                region: region,
                canonicalValue: pixelCount
            )
            XCTAssertLessThan(widthRecord.key, countRecord.key)
            records.append(countRecord)
        }
        return records
    }

    private func expectBoundingBoxRejection(
        _ fixture: Fixture,
        regions: GenerationEngine3PhysicalRegions,
        side: BoundingBoxSide,
        canonicalValue: String,
        detail: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let region = try XCTUnwrap(regions.regions.first, file: file, line: line)
        let record = try boundingBoxRecord(
            fixture,
            region: region,
            side: side,
            canonicalValue: canonicalValue
        )
        let regionsBefore = regions
        let rasterBefore = fixture.raster
        let paletteBefore = fixture.palette
        let citationsBefore = fixture.citationIndex
        do {
            _ = try build(fixture, records: [record], regions: regions)
            XCTFail(
                "Validation produced an index for an invalid bounding box.",
                file: file,
                line: line
            )
        } catch {
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis, file: file, line: line)
            XCTAssertEqual(contract?.kind, .contractUnmet, file: file, line: line)
            XCTAssertEqual(contract?.detail, detail, file: file, line: line)
        }
        XCTAssertEqual(regions, regionsBefore, file: file, line: line)
        XCTAssertEqual(fixture.raster, rasterBefore, file: file, line: line)
        XCTAssertEqual(fixture.palette, paletteBefore, file: file, line: line)
        XCTAssertEqual(fixture.citationIndex, citationsBefore, file: file, line: line)
        XCTAssertEqual(record.canonicalValue, canonicalValue, file: file, line: line)
    }

    private func expectRegionPixelCountRejection(
        _ fixture: Fixture,
        regions: GenerationEngine3PhysicalRegions,
        detail: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let region = try XCTUnwrap(regions.regions.first, file: file, line: line)
        let record = try regionPixelCountRecord(
            fixture,
            region: region,
            canonicalValue: "1"
        )
        let regionsBefore = regions
        let rasterBefore = fixture.raster
        let paletteBefore = fixture.palette
        let citationsBefore = fixture.citationIndex
        do {
            _ = try build(fixture, records: [record], regions: regions)
            XCTFail(
                "Validation produced an index for an invalid span set.",
                file: file,
                line: line
            )
        } catch {
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis, file: file, line: line)
            XCTAssertEqual(contract?.kind, .contractUnmet, file: file, line: line)
            XCTAssertEqual(contract?.detail, detail, file: file, line: line)
        }
        XCTAssertEqual(regions, regionsBefore, file: file, line: line)
        XCTAssertEqual(fixture.raster, rasterBefore, file: file, line: line)
        XCTAssertEqual(fixture.palette, paletteBefore, file: file, line: line)
        XCTAssertEqual(fixture.citationIndex, citationsBefore, file: file, line: line)
        XCTAssertEqual(record.canonicalValue, "1", file: file, line: line)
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
