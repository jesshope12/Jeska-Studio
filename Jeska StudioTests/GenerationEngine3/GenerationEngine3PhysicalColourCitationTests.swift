//
//  GenerationEngine3PhysicalColourCitationTests.swift
//  Jeska StudioTests
//
//  E3.74G — Scene Understanding physical colour citation index.
//  Synthetic physical palette and region fixtures only.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalColourCitationTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    func testOneCitationCoversEveryPhysicalPaletteColour() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )

        XCTAssertEqual(index.citations.count, palette.colourCount)
        XCTAssertEqual(
            Set(index.citations.map(\.colourIdentity)),
            Set(palette.colours.map(\.identity))
        )
        XCTAssertEqual(index.citations, index.citations.sorted())
    }

    func testCitationOrderFollowsPhysicalColourIdentityNotPaletteArrayOrder() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        let paletteOrder = palette.colours.map(\.identity)
        let identityOrder = paletteOrder.sorted()

        XCTAssertNotEqual(paletteOrder, identityOrder)
        XCTAssertEqual(index.citations.map(\.colourIdentity), identityOrder)
    }

    func testDisconnectedRegionsResolveInRegionIdentityOrder() throws {
        let (regions, palette) = try materialize(pixels: diagonalPixels(), width: 2, height: 2)
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let redIdentity = try GenerationEngine3PhysicalPaletteColourKey.make(red).identity(
            policy: palette.policy
        )
        let citation = try XCTUnwrap(
            index.citations.first { $0.colourIdentity == redIdentity }
        )
        let matched = try citation.matchingRegions(in: regions)

        XCTAssertEqual(matched.count, 2)
        XCTAssertEqual(matched.map(\.colourIdentity), [redIdentity, redIdentity])
        XCTAssertEqual(matched.map(\.identity), matched.map(\.identity).sorted())
        XCTAssertLessThan(matched[0].identity.seedPixelIndex, matched[1].identity.seedPixelIndex)
        XCTAssertEqual(
            try regions.regions(matching: redIdentity).map(\.identity),
            matched.map(\.identity)
        )
    }

    func testRepeatedBuildsAreDeterministicAndDoNotMutatePhysicalRecords() throws {
        let (regions, palette) = try materialize(pixels: diagonalPixels(), width: 2, height: 2)
        let regionsBefore = regions
        let paletteBefore = palette
        let first = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        let second = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )

        XCTAssertEqual(first, second)
        XCTAssertEqual(regions, regionsBefore)
        XCTAssertEqual(palette, paletteBefore)
    }

    func testDuplicatePhysicalColourIsRejected() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        let duplicated = GenerationEngine3PhysicalPalette(
            policy: palette.policy,
            passIdentity: palette.passIdentity,
            runIdentity: palette.runIdentity,
            configurationIdentity: palette.configurationIdentity,
            rasterBinding: palette.rasterBinding,
            colours: palette.colours + [palette.colours[0]]
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalColourCitationBuilder.build(
                palette: duplicated,
                regions: regions
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .sceneUnderstanding)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testUnknownPhysicalColourIsRejected() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        let foreign = GenerationEngine3PhysicalColourIdentity(
            palettePolicyIdentifier: palette.policy.identifier,
            redBits: 1,
            greenBits: 2,
            blueBits: 3
        )
        let altered = regions.regions[0]
        let replaced = GenerationEngine3PhysicalRegion(
            identity: GenerationEngine3PhysicalRegionIdentity(
                regionPolicyIdentifier: altered.identity.regionPolicyIdentifier,
                colourIdentity: foreign,
                seedPixelIndex: altered.identity.seedPixelIndex
            ),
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
        var regionRecords = regions.regions
        regionRecords[0] = replaced
        let unknown = GenerationEngine3PhysicalRegions(
            policy: regions.policy,
            passIdentity: regions.passIdentity,
            runIdentity: regions.runIdentity,
            configurationIdentity: regions.configurationIdentity,
            lineage: regions.lineage,
            regions: regionRecords,
            labelMap: regions.labelMap
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalColourCitationBuilder.build(
                palette: palette,
                regions: unknown
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .sceneUnderstanding)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPalettePassMismatchIsRejected() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        let mismatched = replacing(regions, palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity("other-palette-pass"))

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalColourCitationBuilder.build(
                palette: palette,
                regions: mismatched
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testSourceRunAndConfigurationMismatchesAreRejected() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalColourCitationBuilder.build(
                palette: palette,
                regions: replacing(regions, sourceIdentity: GenerationEngine3SourceIdentity("other-source"))
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalColourCitationBuilder.build(
                palette: palette,
                regions: replacing(regions, runIdentity: GenerationEngine3RunIdentity("other-run"))
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalColourCitationBuilder.build(
                palette: palette,
                regions: replacing(regions, configurationIdentity: GenerationEngine3ConfigurationIdentity("other-config"))
            )
        )
    }

    func testIncompleteCoverageIsRejectedWithoutPublishing() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        var run = makeRun(matching: palette)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalColourCitationIndex(
                citations: [index.citations[0]],
                covering: palette
            )
        )
        XCTAssertFalse(run.canonicalArtwork.sceneUnderstanding.isCitationIndex)
        XCTAssertTrue(run.canonicalArtwork.sceneUnderstanding.citations.isEmpty)
    }

    func testPublicationPreservesPaletteDesignAndDoesNotRequireAnObservation() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        var run = makeRun(matching: palette)
        try publishStrategy(on: &run, palette: palette)
        let paletteDesignBefore = run.canonicalArtwork.paletteDesign
        let presenceBefore = run.canonicalArtwork.sceneUnderstanding.presence
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        try run.writePhysicalColourCitationIndex(index)

        XCTAssertTrue(run.canonicalArtwork.sceneUnderstanding.isCitationIndex)
        XCTAssertEqual(run.canonicalArtwork.sceneUnderstanding.presence, presenceBefore)
        XCTAssertEqual(run.canonicalArtwork.paletteDesign, paletteDesignBefore)
        XCTAssertEqual(run.canonicalArtwork.paletteDesign.presence, .provisional)
        XCTAssertTrue(run.canonicalArtwork.paletteDesign.isStrategyStage)
        XCTAssertEqual(index.citations.count, palette.colourCount)
    }

    func testFailedSecondWriteDoesNotReplaceThePublishedIndex() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        var run = makeRun(matching: palette)
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        try run.writePhysicalColourCitationIndex(index)
        let published = run.canonicalArtwork.sceneUnderstanding

        XCTAssertThrowsError(try run.writePhysicalColourCitationIndex(index)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(run.canonicalArtwork.sceneUnderstanding, published)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
    }

    func testInconsistentRegionColourFieldIsRejected() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        let altered = regions.regions[0]
        let foreign = GenerationEngine3PhysicalColourIdentity(
            palettePolicyIdentifier: palette.policy.identifier,
            redBits: 9,
            greenBits: 9,
            blueBits: 9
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
        var records = regions.regions
        records[0] = replaced
        let inconsistent = GenerationEngine3PhysicalRegions(
            policy: regions.policy,
            passIdentity: regions.passIdentity,
            runIdentity: regions.runIdentity,
            configurationIdentity: regions.configurationIdentity,
            lineage: regions.lineage,
            regions: records,
            labelMap: regions.labelMap
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalColourCitationBuilder.build(
                palette: palette,
                regions: inconsistent
            )
        )
    }

    func testOlderPresenceOnlySceneUnderstandingFacetDecodesWithoutACitationIndex() throws {
        let data = Data(#"{"presence":"provisional"}"#.utf8)
        let decoded = try JSONDecoder().decode(
            GenerationEngine3SceneUnderstandingFacet.self,
            from: data
        )

        XCTAssertEqual(decoded.presence, .provisional)
        XCTAssertTrue(decoded.citations.isEmpty)
        XCTAssertFalse(decoded.isCitationIndex)
    }

    func testDecodedCitationRecordsRemainStructuralAndAreNotPaletteValidated() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        var run = makeRun(matching: palette)
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        try run.writePhysicalColourCitationIndex(index)
        let published = run.canonicalArtwork.sceneUnderstanding
        let data = try JSONEncoder().encode(published)
        let decoded = try JSONDecoder().decode(
            GenerationEngine3SceneUnderstandingFacet.self,
            from: data
        )

        XCTAssertEqual(decoded.presence, published.presence)
        XCTAssertEqual(decoded.citations, published.citations)
        XCTAssertTrue(published.isCitationIndex)
        XCTAssertFalse(decoded.isCitationIndex)
        XCTAssertNotEqual(decoded, published)

        let indexType: Any.Type = GenerationEngine3PhysicalColourCitationIndex.self
        XCTAssertNil(indexType as? Decodable.Type)
        XCTAssertNil(indexType as? Encodable.Type)

        let reproven = try GenerationEngine3PhysicalColourCitationIndex(
            citations: decoded.citations,
            covering: palette
        )
        XCTAssertEqual(reproven.citations, decoded.citations)
        let reduced = GenerationEngine3PhysicalPalette(
            policy: palette.policy,
            passIdentity: palette.passIdentity,
            runIdentity: palette.runIdentity,
            configurationIdentity: palette.configurationIdentity,
            rasterBinding: palette.rasterBinding,
            colours: [palette.colours[0]]
        )
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalColourCitationIndex(
                citations: decoded.citations,
                covering: reduced
            )
        )
    }

    func testMalformedSerializedCitationRecordsAreRejected() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        let duplicated = GenerationEngine3SceneUnderstandingFacet(
            presence: .absent,
            citations: [index.citations[0], index.citations[0]]
        )
        let duplicateData = try JSONEncoder().encode(duplicated)
        XCTAssertThrowsError(
            try JSONDecoder().decode(
                GenerationEngine3SceneUnderstandingFacet.self,
                from: duplicateData
            )
        ) { error in
            XCTAssertTrue(error is DecodingError)
        }

        let unsorted = GenerationEngine3SceneUnderstandingFacet(
            presence: .absent,
            citations: Array(index.citations.reversed())
        )
        let unsortedData = try JSONEncoder().encode(unsorted)
        XCTAssertThrowsError(
            try JSONDecoder().decode(
                GenerationEngine3SceneUnderstandingFacet.self,
                from: unsortedData
            )
        ) { error in
            XCTAssertTrue(error is DecodingError)
        }

        let missingField = Data(#"{"presence":"absent","citations":[{}]}"#.utf8)
        XCTAssertThrowsError(
            try JSONDecoder().decode(
                GenerationEngine3SceneUnderstandingFacet.self,
                from: missingField
            )
        ) { error in
            XCTAssertTrue(error is DecodingError)
        }
    }

    func testModelWriterRejectsConfigurationMismatchWithoutPublishing() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        let run = makeRun(matching: palette)
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        var model = run.canonicalArtwork
        let before = model.sceneUnderstanding

        XCTAssertThrowsError(
            try model.writePhysicalColourCitationIndex(
                index,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("other-config"),
                by: .sceneUnderstanding
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .sceneUnderstanding)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertEqual(model.sceneUnderstanding, before)
        XCTAssertFalse(model.sceneUnderstanding.isCitationIndex)
        XCTAssertTrue(model.sceneUnderstanding.citations.isEmpty)
    }

    func testResolutionRejectsTheWrongRegionPass() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        let mismatched = GenerationEngine3PhysicalRegions(
            policy: regions.policy,
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("other-region-pass"),
            runIdentity: regions.runIdentity,
            configurationIdentity: regions.configurationIdentity,
            lineage: regions.lineage,
            regions: regions.regions,
            labelMap: regions.labelMap
        )

        XCTAssertThrowsError(
            try index.citations[0].matchingRegions(in: mismatched)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .sceneUnderstanding)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testRegionIdentityAndColourFieldDisagreementIsRejected() throws {
        let (regions, palette) = try materialize(pixels: diagonalPixels(), width: 2, height: 2)
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        let altered = regions.regions[0]
        let cited = altered.identity.colourIdentity
        let foreign = GenerationEngine3PhysicalColourIdentity(
            palettePolicyIdentifier: palette.policy.identifier,
            redBits: 4,
            greenBits: 5,
            blueBits: 6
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
        var records = regions.regions
        records[0] = replaced
        let inconsistent = GenerationEngine3PhysicalRegions(
            policy: regions.policy,
            passIdentity: regions.passIdentity,
            runIdentity: regions.runIdentity,
            configurationIdentity: regions.configurationIdentity,
            lineage: regions.lineage,
            regions: records,
            labelMap: regions.labelMap
        )
        let citation = try XCTUnwrap(index.citations.first { $0.colourIdentity == cited })

        XCTAssertThrowsError(try inconsistent.regions(matching: cited)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertThrowsError(try citation.matchingRegions(in: inconsistent))
    }

    func testFailedModelWriteLeavesThePublishedCitationFacetUnchanged() throws {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        var run = makeRun(matching: palette)
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        try run.writePhysicalColourCitationIndex(index)
        let published = run.canonicalArtwork.sceneUnderstanding
        var model = run.canonicalArtwork

        XCTAssertThrowsError(
            try model.writePhysicalColourCitationIndex(
                index,
                configurationIdentity: palette.configurationIdentity,
                by: .sceneUnderstanding
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(model.sceneUnderstanding, published)
        XCTAssertEqual(run.canonicalArtwork.sceneUnderstanding, published)
        XCTAssertTrue(published.isCitationIndex)
    }

    func testSavedCitationsRevalidateWhenTheyMatchTheBuilder() throws {
        let fixture = try restorationFixture(presence: .provisional)
        var model = fixture.model
        let restored = model.sceneUnderstanding.citations
        let rebuilt = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: fixture.palette,
            regions: fixture.regions
        )

        try model.revalidatePhysicalColourCitations(
            restored,
            palette: fixture.palette,
            regions: fixture.regions,
            configurationIdentity: fixture.configuration,
            by: .sceneUnderstanding
        )

        XCTAssertTrue(model.sceneUnderstanding.isCitationIndex)
        XCTAssertEqual(model.sceneUnderstanding.citations, restored)
        XCTAssertEqual(model.sceneUnderstanding.citations, rebuilt.citations)
        XCTAssertEqual(model.sceneUnderstanding.presence, .provisional)
        XCTAssertEqual(model.sceneUnderstanding.citations, fixture.model.sceneUnderstanding.citations)
    }

    func testRevalidationRejectsAMissingPaletteCitation() throws {
        let fixture = try restorationFixture()
        let missing = try modelByEditingCitations(fixture.model) { citations in
            citations.removeLast()
        }
        assertRevalidationLeavesFacetUnchanged(missing, fixture: fixture)
    }

    func testRevalidationRejectsADuplicateCitation() throws {
        let fixture = try restorationFixture()
        var duplicated = fixture.model.sceneUnderstanding.citations
        duplicated.append(duplicated[0])
        assertRevalidationLeavesFacetUnchanged(
            fixture.model,
            fixture: fixture,
            citations: duplicated
        )
        XCTAssertThrowsError(
            try modelByEditingCitations(fixture.model) { citations in
                citations.append(citations[0])
            }
        ) { error in
            XCTAssertTrue(error is DecodingError)
        }
    }

    func testRevalidationRejectsAnUnknownColourIdentity() throws {
        let fixture = try restorationFixture()
        let unknown = try modelByEditingCitations(fixture.model) { citations in
            var colour = citations[0]["colourIdentity"] as! [String: Any]
            colour["greenBits"] = 7
            citations[0]["colourIdentity"] = colour
        }
        assertRevalidationLeavesFacetUnchanged(unknown, fixture: fixture)
    }

    func testRevalidationRejectsAnIncorrectPalettePass() throws {
        let fixture = try restorationFixture()
        let mismatched = try modelByEditingCitations(fixture.model) { citations in
            citations = citations.map { citation in
                var copy = citation
                var pass = copy["palettePassIdentity"] as! [String: Any]
                pass["rawValue"] = "other-palette-pass"
                copy["palettePassIdentity"] = pass
                return copy
            }
        }
        assertRevalidationLeavesFacetUnchanged(mismatched, fixture: fixture)
    }

    func testRevalidationRejectsAnIncorrectRegionPass() throws {
        let fixture = try restorationFixture()
        let mismatched = try modelByEditingCitations(fixture.model) { citations in
            citations = citations.map { citation in
                var copy = citation
                var pass = copy["regionPassIdentity"] as! [String: Any]
                pass["rawValue"] = "other-region-pass"
                copy["regionPassIdentity"] = pass
                return copy
            }
        }
        assertRevalidationLeavesFacetUnchanged(mismatched, fixture: fixture)
    }

    func testRevalidationRejectsMismatchedSourceRunOrConfiguration() throws {
        let fixture = try restorationFixture()
        for key in ["sourceIdentity", "runIdentity", "configurationIdentity"] {
            let mismatched = try modelByEditingCitations(fixture.model) { citations in
                citations = citations.map { citation in
                    var copy = citation
                    var identity = copy[key] as! [String: Any]
                    identity["rawValue"] = "other-\(key)"
                    copy[key] = identity
                    return copy
                }
            }
            assertRevalidationLeavesFacetUnchanged(mismatched, fixture: fixture)
        }

        var model = fixture.model
        let before = model.sceneUnderstanding
        XCTAssertThrowsError(
            try model.revalidatePhysicalColourCitations(
                model.sceneUnderstanding.citations,
                palette: fixture.palette,
                regions: fixture.regions,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("other-config"),
                by: .sceneUnderstanding
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertEqual(model.sceneUnderstanding, before)
        XCTAssertFalse(model.sceneUnderstanding.isCitationIndex)
    }

    func testRevalidationRejectsAnInvalidRegionRelationship() throws {
        let fixture = try restorationFixture()
        let altered = fixture.regions.regions[0]
        let foreign = GenerationEngine3PhysicalColourIdentity(
            palettePolicyIdentifier: fixture.palette.policy.identifier,
            redBits: 4,
            greenBits: 5,
            blueBits: 6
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
        var records = fixture.regions.regions
        records[0] = replaced
        let inconsistent = GenerationEngine3PhysicalRegions(
            policy: fixture.regions.policy,
            passIdentity: fixture.regions.passIdentity,
            runIdentity: fixture.regions.runIdentity,
            configurationIdentity: fixture.regions.configurationIdentity,
            lineage: fixture.regions.lineage,
            regions: records,
            labelMap: fixture.regions.labelMap
        )
        var model = fixture.model
        let before = model.sceneUnderstanding
        XCTAssertThrowsError(
            try model.revalidatePhysicalColourCitations(
                model.sceneUnderstanding.citations,
                palette: fixture.palette,
                regions: inconsistent,
                configurationIdentity: fixture.configuration,
                by: .sceneUnderstanding
            )
        )
        XCTAssertEqual(model.sceneUnderstanding, before)
        XCTAssertFalse(before.isCitationIndex)
    }

    func testAlreadyValidatedCitationPublicationCannotBeReplaced() throws {
        let fixture = try restorationFixture()
        var run = fixture.run
        let published = run.canonicalArtwork.sceneUnderstanding
        XCTAssertTrue(published.isCitationIndex)
        XCTAssertThrowsError(
            try run.revalidatePhysicalColourCitations(
                published.citations,
                palette: fixture.palette,
                regions: fixture.regions
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(run.canonicalArtwork.sceneUnderstanding, published)
    }

    func testPromotedFacetEncodesWithoutAProofMarkAndRevalidatesAgain() throws {
        let fixture = try restorationFixture(presence: .provisional)
        var model = fixture.model
        try model.revalidatePhysicalColourCitations(
            model.sceneUnderstanding.citations,
            palette: fixture.palette,
            regions: fixture.regions,
            configurationIdentity: fixture.configuration,
            by: .sceneUnderstanding
        )
        let encoded = try JSONEncoder().encode(model.sceneUnderstanding)
        let text = try XCTUnwrap(String(data: encoded, encoding: .utf8))
        XCTAssertFalse(text.contains("publishedFromPaletteValidatedIndex"))
        XCTAssertFalse(text.contains("isCitationIndex"))

        let decodedFacet = try JSONDecoder().decode(
            GenerationEngine3SceneUnderstandingFacet.self,
            from: encoded
        )
        XCTAssertFalse(decodedFacet.isCitationIndex)
        XCTAssertEqual(decodedFacet.citations, fixture.model.sceneUnderstanding.citations)
        XCTAssertEqual(decodedFacet.presence, .provisional)

        let restoredAgain = try JSONDecoder().decode(
            GenerationEngine3CanonicalArtworkModel.self,
            from: JSONEncoder().encode(model)
        )
        XCTAssertFalse(restoredAgain.sceneUnderstanding.isCitationIndex)
        var second = restoredAgain
        try second.revalidatePhysicalColourCitations(
            second.sceneUnderstanding.citations,
            palette: fixture.palette,
            regions: fixture.regions,
            configurationIdentity: fixture.configuration,
            by: .sceneUnderstanding
        )
        XCTAssertTrue(second.sceneUnderstanding.isCitationIndex)
        XCTAssertEqual(
            second.sceneUnderstanding.citations,
            fixture.model.sceneUnderstanding.citations
        )
        XCTAssertEqual(second.sceneUnderstanding.presence, .provisional)
    }

    // MARK: - Fixtures

    private func frequencyPixels() throws -> [GenerationEngine3PhysicalRGB] {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        return [red, red, red, blue]
    }

    private func diagonalPixels() throws -> [GenerationEngine3PhysicalRGB] {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        return [red, blue, blue, red]
    }

    private func materialize(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int
    ) throws -> (GenerationEngine3PhysicalRegions, GenerationEngine3PhysicalPalette) {
        let sourceIdentity = GenerationEngine3SourceIdentity("source-colour-citation")
        let runIdentity = GenerationEngine3RunIdentity("run-colour-citation")
        let configurationIdentity = GenerationEngine3ConfigurationIdentity("config-colour-citation")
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
            decoderImplementationIdentity: "colour-citation-test",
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
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-palette-citation")
        )
        let validated = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-region-citation")
        )
        return (validated.regions, palette)
    }

    private func makeRun(
        matching palette: GenerationEngine3PhysicalPalette
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: palette.runIdentity,
            configuration: GenerationEngine3RunConfiguration(identity: palette.configurationIdentity),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-colour-citation"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-colour-citation"),
                sourceIdentityLinkage: GenerationEngine3SourceIdentityLinkage(
                    palette.rasterBinding.sourceIdentity
                )
            )
        )
    }

    private func publishStrategy(
        on run: inout GenerationEngine3Run,
        palette: GenerationEngine3PhysicalPalette
    ) throws {
        let context = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: palette.rasterBinding.sourceIdentity,
            configurationIdentity: palette.configurationIdentity,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(
                "interpretation-pass-citation"
            ),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-citation")
        )
        let decision = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("palette-strategy-citation"),
            category: .palette,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "paletteStrategy.harmony:fixture",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-citation")
        )
        try run.writePaletteDesignStrategy([decision])
    }

    private func replacing(
        _ regions: GenerationEngine3PhysicalRegions,
        palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity? = nil,
        sourceIdentity: GenerationEngine3SourceIdentity? = nil,
        runIdentity: GenerationEngine3RunIdentity? = nil,
        configurationIdentity: GenerationEngine3ConfigurationIdentity? = nil
    ) -> GenerationEngine3PhysicalRegions {
        let lineage = GenerationEngine3PhysicalRegionLineage(
            sourceIdentity: sourceIdentity ?? regions.lineage.sourceIdentity,
            rasterPolicy: regions.lineage.rasterPolicy,
            palettePolicy: regions.lineage.palettePolicy,
            palettePassIdentity: palettePassIdentity ?? regions.lineage.palettePassIdentity,
            decoderImplementationIdentity: regions.lineage.decoderImplementationIdentity,
            sourceColourInterpretation: regions.lineage.sourceColourInterpretation,
            width: regions.lineage.width,
            height: regions.lineage.height,
            pixelCount: regions.lineage.pixelCount,
            encodedByteCount: regions.lineage.encodedByteCount
        )
        return GenerationEngine3PhysicalRegions(
            policy: regions.policy,
            passIdentity: regions.passIdentity,
            runIdentity: runIdentity ?? regions.runIdentity,
            configurationIdentity: configurationIdentity ?? regions.configurationIdentity,
            lineage: lineage,
            regions: regions.regions,
            labelMap: regions.labelMap
        )
    }

    private struct RestorationFixture {
        let model: GenerationEngine3CanonicalArtworkModel
        let palette: GenerationEngine3PhysicalPalette
        let regions: GenerationEngine3PhysicalRegions
        let configuration: GenerationEngine3ConfigurationIdentity
        let run: GenerationEngine3Run
    }

    private func restorationFixture(
        presence: GenerationEngine3FacetPresence? = nil
    ) throws -> RestorationFixture {
        let (regions, palette) = try materialize(pixels: frequencyPixels(), width: 2, height: 2)
        var run = makeRun(matching: palette)
        let index = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        try run.writePhysicalColourCitationIndex(index)
        if let presence {
            try run.transitionFacetPresence(
                .sceneUnderstanding,
                to: presence,
                by: .sceneUnderstanding
            )
        }
        let decoded = try JSONDecoder().decode(
            GenerationEngine3CanonicalArtworkModel.self,
            from: JSONEncoder().encode(run.canonicalArtwork)
        )
        return RestorationFixture(
            model: decoded,
            palette: palette,
            regions: regions,
            configuration: run.configuration.identity,
            run: run
        )
    }

    private func modelByEditingCitations(
        _ model: GenerationEngine3CanonicalArtworkModel,
        _ edit: (inout [[String: Any]]) -> Void
    ) throws -> GenerationEngine3CanonicalArtworkModel {
        let data = try JSONEncoder().encode(model)
        guard var root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              var facets = root["facets"] as? [String: Any],
              var scene = facets["sceneUnderstanding"] as? [String: Any],
              var citations = scene["citations"] as? [[String: Any]]
        else {
            throw DecodingError.dataCorrupted(
                .init(codingPath: [], debugDescription: "Citation JSON shape was not editable.")
            )
        }
        edit(&citations)
        scene["citations"] = citations
        facets["sceneUnderstanding"] = scene
        root["facets"] = facets
        let edited = try JSONSerialization.data(withJSONObject: root)
        return try JSONDecoder().decode(
            GenerationEngine3CanonicalArtworkModel.self,
            from: edited
        )
    }

    private func assertRevalidationLeavesFacetUnchanged(
        _ model: GenerationEngine3CanonicalArtworkModel,
        fixture: RestorationFixture,
        citations: [GenerationEngine3PhysicalColourCitation]? = nil
    ) {
        var model = model
        let before = model.sceneUnderstanding
        let restored = citations ?? model.sceneUnderstanding.citations
        XCTAssertThrowsError(
            try model.revalidatePhysicalColourCitations(
                restored,
                palette: fixture.palette,
                regions: fixture.regions,
                configurationIdentity: fixture.configuration,
                by: .sceneUnderstanding
            )
        )
        XCTAssertEqual(model.sceneUnderstanding, before)
        XCTAssertFalse(model.sceneUnderstanding.isCitationIndex)
    }
}
