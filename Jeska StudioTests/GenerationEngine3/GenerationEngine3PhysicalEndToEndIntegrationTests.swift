//
//  GenerationEngine3PhysicalEndToEndIntegrationTests.swift
//  Jeska StudioTests
//
//  E3.72 — end-to-end Engine 3 physical integration validation.
//  Composes the existing E3.64–E3.71 production APIs. Does not add a second
//  pipeline owner, generation algorithm, or production-artwork measurement.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalEndToEndIntegrationTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalEndToEndSupport

    // MARK: - Complete happy path

    func testCompletePhysicalChainFromSourceToJeskaPackage() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let packageURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("e3-72-complete.jeska", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: packageURL) }

        let result = try Support.composeComplete(fileURL: url, packageURL: packageURL)
        let chain = result.chain
        let expectedRGB = try Support.expectedRasterRGB()

        XCTAssertEqual(chain.decodedSource.interpretationPolicy, .physicalRasterV1)
        XCTAssertEqual(chain.decodedSource.raster.width, Support.fixtureWidth)
        XCTAssertEqual(chain.decodedSource.raster.height, Support.fixtureHeight)
        XCTAssertEqual(chain.decodedSource.raster.pixelCount, expectedRGB.count)
        XCTAssertEqual(chain.decodedSource.raster.pixels, expectedRGB)
        XCTAssertEqual(
            chain.decodedSource.sourceIdentity,
            chain.decodedSource.encodedSourceSnapshot.sourceIdentity
        )

        XCTAssertEqual(chain.palette.policy, .physicalPaletteV1)
        XCTAssertEqual(chain.palette.rasterBinding.sourceIdentity, chain.decodedSource.sourceIdentity)
        XCTAssertEqual(chain.palette.colourCount, 5)
        XCTAssertEqual(
            Set(chain.palette.colours.map(\.paintNumber)),
            Set(1...chain.palette.colourCount)
        )
        for pixel in chain.decodedSource.raster.pixels {
            let key = try GenerationEngine3PhysicalPaletteColourKey.make(pixel)
            XCTAssertNotNil(chain.palette.colour(identity: key.identity(policy: chain.palette.policy)))
        }

        XCTAssertEqual(chain.regions.policy, .physicalRegionsV1)
        XCTAssertEqual(chain.regions.lineage.palettePassIdentity, chain.palette.passIdentity)
        XCTAssertEqual(chain.regions.regionCount, 6)
        var owned = 0
        for y in 0..<Support.fixtureHeight {
            for x in 0..<Support.fixtureWidth {
                let label = try chain.regions.labelMap.label(x: x, y: y)
                XCTAssertGreaterThan(label, 0)
                owned += 1
            }
        }
        XCTAssertEqual(owned, Support.fixtureWidth * Support.fixtureHeight)

        let holeFill = try XCTUnwrap(chain.regions.region(x: 1, y: 1))
        let ring = try XCTUnwrap(chain.regions.region(x: 0, y: 0))
        XCTAssertNotEqual(holeFill.identity, ring.identity)
        XCTAssertEqual(ring.pixelCount, 8)

        let yellowTop = try XCTUnwrap(chain.regions.region(x: 4, y: 0))
        let yellowBottom = try XCTUnwrap(chain.regions.region(x: 0, y: 4))
        XCTAssertEqual(yellowTop.paintNumber, yellowBottom.paintNumber)
        XCTAssertEqual(yellowTop.colourIdentity, yellowBottom.colourIdentity)
        XCTAssertNotEqual(yellowTop.identity, yellowBottom.identity)

        let concave = try XCTUnwrap(chain.regions.region(x: 3, y: 0))
        let boundArea =
            (concave.bounds.maxX - concave.bounds.minX + 1)
            * (concave.bounds.maxY - concave.bounds.minY + 1)
        XCTAssertLessThan(Int(concave.pixelCount), boundArea)

        XCTAssertEqual(chain.geometries.policy, .physicalGeometryV1)
        XCTAssertEqual(chain.geometries.geometryCount, chain.regions.regionCount)
        let ringGeometry = try XCTUnwrap(
            chain.geometries.geometry(regionIdentity: ring.identity)
        )
        XCTAssertFalse(ringGeometry.holeContours.isEmpty)
        XCTAssertEqual(ringGeometry.regionIdentity, ring.identity)
        let concaveGeometry = try XCTUnwrap(
            chain.geometries.geometry(regionIdentity: concave.identity)
        )
        XCTAssertTrue(concaveGeometry.holeContours.isEmpty)
        XCTAssertGreaterThan(concaveGeometry.outerContours.first?.vertices.count ?? 0, 4)

        XCTAssertEqual(chain.annotations.policy, .physicalAnnotationV1)
        XCTAssertEqual(chain.annotations.annotationCount, chain.regions.regionCount)
        for region in chain.regions.regions {
            let annotation = try XCTUnwrap(
                chain.annotations.annotation(regionIdentity: region.identity)
            )
            XCTAssertEqual(annotation.paintNumber, region.paintNumber)
            XCTAssertEqual(annotation.regionIdentity, region.identity)
            let pixelX = Int(annotation.position.x.rounded(.down))
            let pixelY = Int(annotation.position.y.rounded(.down))
            XCTAssertEqual(try chain.regions.labelMap.label(x: pixelX, y: pixelY), region.label)
        }

        XCTAssertEqual(chain.quality.outcome, .valid)
        XCTAssertEqual(chain.quality.policy, .physicalQualityV1)
        XCTAssertEqual(chain.quality.lineage.sourceIdentity, chain.decodedSource.sourceIdentity)
        XCTAssertEqual(chain.quality.lineage.palettePassIdentity, chain.palette.passIdentity)
        XCTAssertEqual(chain.quality.lineage.regionPassIdentity, chain.regions.passIdentity)
        XCTAssertEqual(chain.quality.lineage.geometryPassIdentity, chain.geometries.passIdentity)
        XCTAssertEqual(chain.quality.lineage.annotationPassIdentity, chain.annotations.passIdentity)
        XCTAssertEqual(
            chain.quality.measurements.coveredPixelCount,
            Support.fixtureWidth * Support.fixtureHeight
        )
        XCTAssertEqual(chain.quality.measurements.geometryCount, chain.regions.regionCount)
        XCTAssertEqual(chain.quality.measurements.annotationCount, chain.regions.regionCount)

        XCTAssertTrue(result.contract.isPhysicallyAdmitted)
        XCTAssertEqual(result.contract.publicationState, .publicationReady)
        let payload = try XCTUnwrap(result.contract.physicalPayload)
        XCTAssertEqual(payload.decodedSource, chain.decodedSource)
        XCTAssertEqual(payload.physicalPalette, chain.palette)
        XCTAssertEqual(payload.physicalRegions, chain.regions)
        XCTAssertEqual(payload.physicalGeometries, chain.geometries)
        XCTAssertEqual(payload.physicalAnnotations, chain.annotations)
        XCTAssertEqual(payload.physicalQuality, chain.quality)

        XCTAssertEqual(result.exportResult.writeResult?.packageURL, packageURL)
        XCTAssertEqual(result.exportResult.contents.palette.colours.count, chain.palette.colourCount)
        XCTAssertEqual(
            result.exportResult.contents.manifest.formatVersion,
            JeskaPackageContentsBuilder.formatVersion
        )
    }

    // MARK: - Round-trip

    func testWrittenPackageRoundTripsPhysicalAuthorities() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let packageURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("e3-72-round-trip.jeska", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: packageURL) }

        let result = try Support.composeComplete(fileURL: url, packageURL: packageURL)
        let chain = result.chain
        let read = try Support.readPackage(at: packageURL)

        XCTAssertEqual(Set(read.manifest.files), Set(JeskaPackageFile.allCases.map(\.fileName)))
        XCTAssertEqual(read.manifest.formatVersion, JeskaPackageContentsBuilder.formatVersion)
        XCTAssertEqual(
            read.manifest.packageIdentifier,
            result.publication.context.artworkIdentity.provenanceString
        )

        let expectedPalette = chain.palette.colours.sorted { $0.paintNumber < $1.paintNumber }
        XCTAssertEqual(read.palette.colours.count, expectedPalette.count)
        for (exported, colour) in zip(read.palette.colours, expectedPalette) {
            XCTAssertEqual(exported.displayNumber, colour.paintNumber)
            XCTAssertEqual(exported.id, "paint-\(colour.paintNumber)")
            XCTAssertEqual(exported.redBits, colour.identity.redBits)
            XCTAssertEqual(exported.greenBits, colour.identity.greenBits)
            XCTAssertEqual(exported.blueBits, colour.identity.blueBits)
            XCTAssertEqual(
                exported.red,
                GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.red)
            )
            XCTAssertEqual(
                exported.green,
                GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.green)
            )
            XCTAssertEqual(
                exported.blue,
                GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.blue)
            )
        }

        XCTAssertEqual(read.geometry.formatVersion, PhysicalGeometryBinaryCodec.formatVersion)
        XCTAssertEqual(Int(read.geometry.width), chain.regions.labelMap.width)
        XCTAssertEqual(Int(read.geometry.height), chain.regions.labelMap.height)
        XCTAssertEqual(read.geometry.labelMap, chain.regions.labelMap.rowMajorLabels)
        XCTAssertEqual(read.geometry.regions.count, chain.regions.regionCount)
        XCTAssertTrue(read.geometry.regions.contains { region in
            region.contours.contains { $0.kind == .hole }
        })

        for region in chain.regions.regions {
            let geometry = try XCTUnwrap(
                chain.geometries.geometry(regionIdentity: region.identity)
            )
            let annotation = try XCTUnwrap(
                chain.annotations.annotation(regionIdentity: region.identity)
            )
            let exported = try XCTUnwrap(
                read.geometry.regions.first { $0.regionID == region.label }
            )
            XCTAssertEqual(Int(exported.paintNumber), region.paintNumber)
            XCTAssertEqual(Int(exported.pixelCount), Int(region.pixelCount))
            XCTAssertEqual(exported.labelX, annotation.position.x)
            XCTAssertEqual(exported.labelY, annotation.position.y)
            XCTAssertEqual(exported.centroidX, region.centroid.x)
            XCTAssertEqual(exported.centroidY, region.centroid.y)
            XCTAssertEqual(exported.contours.count, geometry.contours.count)
            for (exportedContour, contour) in zip(exported.contours, geometry.contours) {
                XCTAssertEqual(
                    exportedContour.kind == .hole,
                    contour.kind == .hole
                )
                XCTAssertEqual(exportedContour.vertices.count, contour.vertices.count)
                for (exportedVertex, vertex) in zip(exportedContour.vertices, contour.vertices) {
                    XCTAssertEqual(Int(exportedVertex.x), vertex.x)
                    XCTAssertEqual(Int(exportedVertex.y), vertex.y)
                }
            }
        }

        let lineage = try XCTUnwrap(read.metadata.physicalLineage)
        XCTAssertEqual(lineage.generationEngine, "generation-engine-3")
        XCTAssertEqual(lineage.exportSchema, "ge3.physical-export.v1")
        XCTAssertEqual(lineage.sourceIdentity, chain.decodedSource.sourceIdentity)
        XCTAssertEqual(lineage.runIdentity, chain.regions.runIdentity)
        XCTAssertEqual(lineage.configurationIdentity, chain.regions.configurationIdentity)
        XCTAssertEqual(lineage.publicationPassIdentity, result.publication.context.publicationPassIdentity)
        XCTAssertEqual(lineage.rasterPolicy, "ge3.physical-raster.v1")
        XCTAssertEqual(lineage.palettePolicy, "ge3.physical-palette.v1")
        XCTAssertEqual(lineage.regionPolicy, "ge3.physical-regions.v1")
        XCTAssertEqual(lineage.geometryPolicy, "ge3.physical-geometry.v1")
        XCTAssertEqual(lineage.annotationPolicy, "ge3.physical-annotation.v1")
        XCTAssertEqual(lineage.qualityPolicy, "ge3.physical-quality.v1")
        XCTAssertEqual(lineage.palettePassIdentity, chain.palette.passIdentity)
        XCTAssertEqual(lineage.regionPassIdentity, chain.regions.passIdentity)
        XCTAssertEqual(lineage.geometryPassIdentity, chain.geometries.passIdentity)
        XCTAssertEqual(lineage.annotationPassIdentity, chain.annotations.passIdentity)
        XCTAssertEqual(lineage.qualityPassIdentity, chain.quality.passIdentity)
        XCTAssertEqual(read.previewData, Support.previewBytes)
        XCTAssertEqual(read.lineArtData, Support.lineArtBytes)
    }

    // MARK: - Determinism

    func testCompletePipelineIsDeterministicForIdenticalSource() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }

        let first = try Support.composeComplete(fileURL: url)
        let second = try Support.composeComplete(fileURL: url)

        XCTAssertEqual(first.chain.decodedSource.raster, second.chain.decodedSource.raster)
        XCTAssertEqual(
            first.chain.decodedSource.sourceIdentity,
            second.chain.decodedSource.sourceIdentity
        )
        XCTAssertEqual(
            first.chain.decodedSource.interpretationPolicy,
            second.chain.decodedSource.interpretationPolicy
        )
        XCTAssertEqual(
            first.chain.decodedSource.encodedSourceSnapshot.encodedBytes,
            second.chain.decodedSource.encodedSourceSnapshot.encodedBytes
        )
        XCTAssertEqual(
            first.chain.decodedSource.sourceColourInterpretation,
            second.chain.decodedSource.sourceColourInterpretation
        )
        XCTAssertEqual(
            first.chain.decodedSource.decoderImplementationIdentity,
            second.chain.decodedSource.decoderImplementationIdentity
        )
        XCTAssertEqual(first.chain.palette, second.chain.palette)
        XCTAssertEqual(first.chain.regions, second.chain.regions)
        XCTAssertEqual(first.chain.geometries, second.chain.geometries)
        XCTAssertEqual(first.chain.annotations, second.chain.annotations)
        XCTAssertEqual(first.chain.quality, second.chain.quality)
        XCTAssertEqual(first.publication, second.publication)
        let firstPayload = try XCTUnwrap(first.contract.physicalPayload)
        let secondPayload = try XCTUnwrap(second.contract.physicalPayload)
        XCTAssertEqual(firstPayload.physicalPalette, secondPayload.physicalPalette)
        XCTAssertEqual(firstPayload.physicalRegions, secondPayload.physicalRegions)
        XCTAssertEqual(firstPayload.physicalGeometries, secondPayload.physicalGeometries)
        XCTAssertEqual(firstPayload.physicalAnnotations, secondPayload.physicalAnnotations)
        XCTAssertEqual(firstPayload.physicalQuality, secondPayload.physicalQuality)
        XCTAssertEqual(
            firstPayload.publicationPassIdentity,
            secondPayload.publicationPassIdentity
        )
        XCTAssertEqual(
            firstPayload.decodedSource.raster,
            secondPayload.decodedSource.raster
        )
        XCTAssertEqual(
            first.exportResult.contents.geometryData,
            second.exportResult.contents.geometryData
        )
        XCTAssertEqual(first.exportResult.contents.palette, second.exportResult.contents.palette)
        XCTAssertEqual(first.exportResult.contents.manifest, second.exportResult.contents.manifest)
        XCTAssertEqual(first.exportResult.contents.metadata, second.exportResult.contents.metadata)

        let firstPaletteBytes = try PackageJSONEncoder.encode(
            first.exportResult.contents.palette,
            file: .palette
        )
        let secondPaletteBytes = try PackageJSONEncoder.encode(
            second.exportResult.contents.palette,
            file: .palette
        )
        XCTAssertEqual(firstPaletteBytes, secondPaletteBytes)
        let firstMetadataBytes = try PackageJSONEncoder.encode(
            first.exportResult.contents.metadata,
            file: .metadata
        )
        let secondMetadataBytes = try PackageJSONEncoder.encode(
            second.exportResult.contents.metadata,
            file: .metadata
        )
        XCTAssertEqual(firstMetadataBytes, secondMetadataBytes)
    }

    // MARK: - Lineage

    func testLineageIsContinuousFromSourceThroughExport() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let result = try Support.composeComplete(fileURL: url)
        let chain = result.chain
        let source = chain.decodedSource.sourceIdentity
        let run = Support.Identities.e372.run
        let configuration = Support.Identities.e372.configuration

        XCTAssertEqual(chain.palette.rasterBinding.sourceIdentity, source)
        XCTAssertEqual(chain.palette.runIdentity, run)
        XCTAssertEqual(chain.palette.configurationIdentity, configuration)
        XCTAssertEqual(chain.palette.policy, .physicalPaletteV1)

        XCTAssertEqual(chain.regions.lineage.sourceIdentity, source)
        XCTAssertEqual(chain.regions.runIdentity, run)
        XCTAssertEqual(chain.regions.configurationIdentity, configuration)
        XCTAssertEqual(chain.regions.lineage.palettePassIdentity, chain.palette.passIdentity)
        XCTAssertEqual(chain.regions.lineage.rasterPolicy, .physicalRasterV1)

        XCTAssertEqual(chain.geometries.lineage.sourceIdentity, source)
        XCTAssertEqual(chain.geometries.runIdentity, run)
        XCTAssertEqual(chain.geometries.lineage.regionPassIdentity, chain.regions.passIdentity)

        XCTAssertEqual(chain.annotations.lineage.sourceIdentity, source)
        XCTAssertEqual(chain.annotations.runIdentity, run)
        XCTAssertEqual(chain.annotations.lineage.geometryPassIdentity, chain.geometries.passIdentity)

        XCTAssertEqual(chain.quality.lineage.sourceIdentity, source)
        XCTAssertEqual(chain.quality.runIdentity, run)
        XCTAssertEqual(chain.quality.configurationIdentity, configuration)
        XCTAssertEqual(chain.quality.lineage.annotationPassIdentity, chain.annotations.passIdentity)

        XCTAssertEqual(result.publication.context.sourceIdentity, source)
        XCTAssertEqual(result.publication.context.runIdentity, run)
        XCTAssertEqual(result.publication.context.configurationIdentity, configuration)

        let payload = try XCTUnwrap(result.contract.physicalPayload)
        XCTAssertEqual(payload.sourceIdentity, source)
        XCTAssertEqual(payload.runIdentity, run)
        XCTAssertEqual(payload.configurationIdentity, configuration)

        let lineage = try XCTUnwrap(result.exportResult.contents.metadata.physicalLineage)
        XCTAssertEqual(lineage.sourceIdentity, source)
        XCTAssertEqual(lineage.runIdentity, run)
        XCTAssertEqual(lineage.configurationIdentity, configuration)
        XCTAssertEqual(
            lineage.publicationPassIdentity,
            result.publication.context.publicationPassIdentity
        )
    }

    // MARK: - Non-mutation

    func testPublicationAndExportDoNotMutatePhysicalAuthorities() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let decoded = try Support.decode(fileURL: url)
        let chain = try Support.materializePhysicalChain(from: decoded)

        let beforeRaster = chain.decodedSource
        let beforePalette = chain.palette
        let beforeRegions = chain.regions
        let beforeGeometries = chain.geometries
        let beforeAnnotations = chain.annotations
        let beforeQuality = chain.quality

        let (publication, contract) = try Support.admitPublication(chain: chain)
        let exported = try GenerationEngine3PhysicalExport.assemble(
            contract: contract,
            presentation: Support.presentation()
        )

        XCTAssertEqual(chain.decodedSource, beforeRaster)
        XCTAssertEqual(chain.palette, beforePalette)
        XCTAssertEqual(chain.regions, beforeRegions)
        XCTAssertEqual(chain.geometries, beforeGeometries)
        XCTAssertEqual(chain.annotations, beforeAnnotations)
        XCTAssertEqual(chain.quality, beforeQuality)
        XCTAssertEqual(contract.physicalPayload?.decodedSource, beforeRaster)
        XCTAssertEqual(contract.physicalPayload?.physicalPalette, beforePalette)
        XCTAssertEqual(contract.physicalPayload?.physicalRegions, beforeRegions)
        XCTAssertEqual(contract.physicalPayload?.physicalGeometries, beforeGeometries)
        XCTAssertEqual(contract.physicalPayload?.physicalAnnotations, beforeAnnotations)
        XCTAssertEqual(contract.physicalPayload?.physicalQuality, beforeQuality)
        XCTAssertEqual(contract.publication, publication)
        XCTAssertEqual(exported.contents.palette.colours.count, beforePalette.colourCount)
        XCTAssertFalse(exported.contents.geometryData.isEmpty)
    }

    // MARK: - Negative A. Missing physical palette

    func testMissingPhysicalPaletteFailsBeforeRegions() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let decoded = try Support.decode(fileURL: url)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.materialize(
                request: GenerationEngine3PhysicalRegionRequest(
                    decodedSource: decoded,
                    physicalPalette: nil,
                    runIdentity: Support.Identities.e372.run,
                    configurationIdentity: Support.Identities.e372.configuration,
                    passIdentity: Support.Identities.e372.region
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.physicalRegionReason, .missingPhysicalPalette)
        }
    }

    // MARK: - Negative B. Invalid physical regions

    func testInvalidPhysicalRegionsFailBeforeGeometry() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let decoded = try Support.decode(fileURL: url)
        let palette = try Support.materializePalette(from: decoded)
        let invalid = try Support.uncoveredRegions(
            matching: GenerationEngine3PhysicalRegionLineage(
                sourceIdentity: decoded.sourceIdentity,
                rasterPolicy: decoded.interpretationPolicy,
                palettePolicy: palette.policy,
                palettePassIdentity: palette.passIdentity,
                decoderImplementationIdentity: decoded.decoderImplementationIdentity,
                sourceColourInterpretation: decoded.sourceColourInterpretation,
                width: decoded.raster.width,
                height: decoded.raster.height,
                pixelCount: decoded.raster.pixelCount,
                encodedByteCount: decoded.encodedSourceSnapshot.encodedByteCount
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.validate(invalid, palette: palette)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.physicalRegionReason, .unassignedPixel)
        }
        XCTAssertThrowsError(
            try Support.materializeGeometry(
                from: invalid,
                decodedSource: decoded,
                palette: palette
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.physicalGeometryReason, .invalidMembership)
        }
    }

    // MARK: - Negative C. Invalid geometry

    func testInvalidGeometryFailsBeforeAnnotationAndPublication() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let decoded = try Support.decode(fileURL: url)
        var chain = try Support.materializePhysicalChain(from: decoded)
        let invalidGeometry = Support.geometriesByClearingContours(chain.geometries)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.validate(
                invalidGeometry,
                regions: chain.regions
            )
        )
        XCTAssertThrowsError(
            try Support.materializeAnnotations(
                from: chain.regions,
                geometries: invalidGeometry,
                decodedSource: decoded,
                palette: chain.palette
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.physicalAnnotationReason, .invalidGeometry)
        }

        chain = PhysicalChainReplacing.geometries(chain, invalidGeometry)
        let publication = try Support.makePublication(for: chain)
        let admitted = GenerationEngine3PublicationExportAdmissionPolicy.admit(
            publication: publication,
            physical: Support.physicalRequest(from: chain, publication: publication)
        )
        XCTAssertNil(admitted.contract)
        XCTAssertNotNil(admitted.error)
    }

    // MARK: - Negative D. Invalid annotation

    func testInvalidAnnotationFailsPhysicalQuality() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let decoded = try Support.decode(fileURL: url)
        let chain = try Support.materializePhysicalChain(from: decoded)
        XCTAssertEqual(chain.quality.outcome, .valid)

        let invalidAnnotations = Support.annotationsByMovingFirstOutside(
            chain.annotations,
            width: decoded.raster.width
        )
        let quality = Support.validateQuality(
            decodedSource: decoded,
            palette: chain.palette,
            regions: chain.regions,
            geometries: chain.geometries,
            annotations: invalidAnnotations
        )
        XCTAssertEqual(quality.outcome, .invalid)
        XCTAssertTrue(
            quality.failures.contains { $0.reason == .annotationOutsideRegion }
        )
    }

    // MARK: - Negative E. Invalid physical quality

    func testInvalidPhysicalQualityIsRejectedByPublication() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let decoded = try Support.decode(fileURL: url)
        var chain = try Support.materializePhysicalChain(from: decoded)
        chain = PhysicalChainReplacing.annotations(
            chain,
            Support.annotationsByMovingFirstOutside(
                chain.annotations,
                width: decoded.raster.width
            )
        )
        chain = PhysicalChainReplacing.quality(
            chain,
            Support.validateQuality(
                decodedSource: decoded,
                palette: chain.palette,
                regions: chain.regions,
                geometries: chain.geometries,
                annotations: chain.annotations
            )
        )
        XCTAssertEqual(chain.quality.outcome, .invalid)

        let publication = try Support.makePublication(for: chain)
        let admitted = GenerationEngine3PublicationExportAdmissionPolicy.admit(
            publication: publication,
            physical: Support.physicalRequest(from: chain, publication: publication)
        )
        XCTAssertEqual(
            admitted.error?.physicalPublicationReason,
            .invalidPhysicalQualityResult
        )
        XCTAssertNil(admitted.contract)
    }

    // MARK: - Negative F. Missing physical Publication payload

    func testMissingPhysicalPublicationPayloadIsRejectedByExport() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let decoded = try Support.decode(fileURL: url)
        let chain = try Support.materializePhysicalChain(from: decoded)
        let publication = try Support.makePublication(for: chain)
        let semantic = GenerationEngine3PublicationExportAdmissionPolicy.admit(
            publication: publication
        )
        let contract = try XCTUnwrap(semantic.contract)
        XCTAssertNil(contract.physicalPayload)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalExport.assemble(
                contract: contract,
                presentation: Support.presentation()
            )
        ) { error in
            XCTAssertEqual(
                (error as? GenerationEngine3PhysicalExportError)?.reason,
                .missingPhysicalPayload
            )
        }
    }

    // MARK: - Negative G. Legacy fallback

    func testIncompletePhysicalChainDoesNotFallBackToLegacySystems() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let decoded = try Support.decode(fileURL: url)
        let chain = try Support.materializePhysicalChain(from: decoded)
        let publication = try Support.makePublication(for: chain)
        let incomplete = GenerationEngine3PhysicalPublicationRequest(
            decodedSource: chain.decodedSource,
            physicalPalette: nil,
            physicalRegions: chain.regions,
            physicalGeometries: chain.geometries,
            physicalAnnotations: chain.annotations,
            physicalQuality: chain.quality,
            publicationPassIdentity: publication.context.publicationPassIdentity
        )
        let admitted = GenerationEngine3PublicationExportAdmissionPolicy.admit(
            publication: publication,
            physical: incomplete
        )
        XCTAssertEqual(admitted.error?.physicalPublicationReason, .missingPhysicalPalette)
        XCTAssertTrue(admitted.error?.detail.contains("Legacy palette") == true)
        XCTAssertTrue(admitted.error?.detail.contains("PaintableRegion") == true)
        XCTAssertNil(admitted.contract)

        let semantic = try XCTUnwrap(
            GenerationEngine3PublicationExportAdmissionPolicy.admit(
                publication: publication
            ).contract
        )
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalExport.assemble(
                contract: semantic,
                presentation: Support.presentation()
            )
        ) { error in
            let exportError = error as? GenerationEngine3PhysicalExportError
            XCTAssertEqual(exportError?.reason, .missingPhysicalPayload)
            XCTAssertTrue(exportError?.detail.contains("ExportEngine") == true)
            XCTAssertTrue(exportError?.detail.contains("PaintableRegion") == true)
            XCTAssertTrue(exportError?.detail.contains("RegionLabelMap") == true)
        }
    }

    // MARK: - Negative H. Lineage mismatch

    func testLineageMismatchFailsClosedAtDownstreamStage() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let decoded = try Support.decode(fileURL: url)
        let palette = try Support.materializePalette(from: decoded)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.materialize(
                from: decoded,
                physicalPalette: palette,
                runIdentity: GenerationEngine3RunIdentity("run-from-another-artwork"),
                configurationIdentity: Support.Identities.e372.configuration,
                passIdentity: Support.Identities.e372.region
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.physicalRegionReason, .lineageMismatch)
        }

        let chain = try Support.materializePhysicalChain(from: decoded)
        XCTAssertThrowsError(
            try Support.materializeGeometry(
                from: chain.regions,
                decodedSource: decoded,
                palette: chain.palette,
                identities: Support.Identities(
                    run: GenerationEngine3RunIdentity("run-geometry-mismatch"),
                    configuration: Support.Identities.e372.configuration,
                    artwork: Support.Identities.e372.artwork,
                    palette: Support.Identities.e372.palette,
                    region: Support.Identities.e372.region,
                    geometry: Support.Identities.e372.geometry,
                    annotation: Support.Identities.e372.annotation,
                    quality: Support.Identities.e372.quality,
                    publication: Support.Identities.e372.publication
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.physicalGeometryReason, .lineageMismatch)
        }
    }

    // MARK: - Negative I. Publication bypass

    func testExportRejectsUnvalidatedPhysicalPayload() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let decoded = try Support.decode(fileURL: url)
        var chain = try Support.materializePhysicalChain(from: decoded)
        chain = PhysicalChainReplacing.annotations(
            chain,
            Support.annotationsByMovingFirstOutside(
                chain.annotations,
                width: decoded.raster.width
            )
        )
        chain = PhysicalChainReplacing.quality(
            chain,
            Support.validateQuality(
                decodedSource: decoded,
                palette: chain.palette,
                regions: chain.regions,
                geometries: chain.geometries,
                annotations: chain.annotations
            )
        )
        XCTAssertEqual(chain.quality.outcome, .invalid)

        let publication = try Support.makePublication(for: chain)
        let bypassed = Support.boundContractBypassingAdmission(
            chain: chain,
            publication: publication
        )
        XCTAssertNotNil(bypassed.physicalPayload)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalExport.assemble(
                contract: bypassed,
                presentation: Support.presentation()
            )
        ) { error in
            XCTAssertEqual(
                (error as? GenerationEngine3PhysicalExportError)?.reason,
                .invalidPhysicalQuality
            )
        }
    }

    // MARK: - Negative J. Export corruption

    func testCorruptedPackageFailsReadBackVerification() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let packageURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("e3-72-corrupt.jeska", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: packageURL) }

        _ = try Support.composeComplete(fileURL: url, packageURL: packageURL)
        let geometryURL = packageURL.appendingPathComponent("geometry.bin")
        try Data("not-a-jskg-package".utf8).write(to: geometryURL, options: .atomic)

        XCTAssertThrowsError(
            try PhysicalGeometryBinaryCodec.decode(Data(contentsOf: geometryURL))
        ) { error in
            XCTAssertEqual(
                (error as? GenerationEngine3PhysicalExportError)?.reason,
                .invalidSerialisationContract
            )
        }
    }

    // MARK: - Timing

    func testCompletePipelineRecordsStageTimings() throws {
        let url = try Support.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: url) }
        let result = try Support.composeComplete(fileURL: url)
        let timings = result.timings

        XCTAssertGreaterThan(timings.rasterNanoseconds, 0)
        XCTAssertGreaterThan(timings.paletteNanoseconds, 0)
        XCTAssertGreaterThan(timings.regionsNanoseconds, 0)
        XCTAssertGreaterThan(timings.geometryNanoseconds, 0)
        XCTAssertGreaterThan(timings.annotationNanoseconds, 0)
        XCTAssertGreaterThan(timings.qualityNanoseconds, 0)
        XCTAssertGreaterThan(timings.publicationNanoseconds, 0)
        XCTAssertGreaterThan(timings.exportNanoseconds, 0)
        XCTAssertGreaterThan(timings.totalNanoseconds, 0)

        let milliseconds: (UInt64) -> String = { nanoseconds in
            String(format: "%.3f", Double(nanoseconds) / 1_000_000)
        }
        print(
            """
            E3.72 end-to-end timings (ms): \
            total=\(milliseconds(timings.totalNanoseconds)) \
            raster=\(milliseconds(timings.rasterNanoseconds)) \
            palette=\(milliseconds(timings.paletteNanoseconds)) \
            regions=\(milliseconds(timings.regionsNanoseconds)) \
            geometry=\(milliseconds(timings.geometryNanoseconds)) \
            annotations=\(milliseconds(timings.annotationNanoseconds)) \
            quality=\(milliseconds(timings.qualityNanoseconds)) \
            publication=\(milliseconds(timings.publicationNanoseconds)) \
            export=\(milliseconds(timings.exportNanoseconds))
            """
        )
    }
}

private enum PhysicalChainReplacing {
    static func geometries(
        _ chain: GenerationEngine3PhysicalEndToEndSupport.PhysicalChain,
        _ geometries: GenerationEngine3PhysicalGeometries
    ) -> GenerationEngine3PhysicalEndToEndSupport.PhysicalChain {
        GenerationEngine3PhysicalEndToEndSupport.PhysicalChain(
            decodedSource: chain.decodedSource,
            palette: chain.palette,
            regions: chain.regions,
            geometries: geometries,
            annotations: chain.annotations,
            quality: chain.quality,
            timings: chain.timings
        )
    }

    static func annotations(
        _ chain: GenerationEngine3PhysicalEndToEndSupport.PhysicalChain,
        _ annotations: GenerationEngine3PhysicalAnnotations
    ) -> GenerationEngine3PhysicalEndToEndSupport.PhysicalChain {
        GenerationEngine3PhysicalEndToEndSupport.PhysicalChain(
            decodedSource: chain.decodedSource,
            palette: chain.palette,
            regions: chain.regions,
            geometries: chain.geometries,
            annotations: annotations,
            quality: chain.quality,
            timings: chain.timings
        )
    }

    static func quality(
        _ chain: GenerationEngine3PhysicalEndToEndSupport.PhysicalChain,
        _ quality: GenerationEngine3PhysicalQualityValidationResult
    ) -> GenerationEngine3PhysicalEndToEndSupport.PhysicalChain {
        GenerationEngine3PhysicalEndToEndSupport.PhysicalChain(
            decodedSource: chain.decodedSource,
            palette: chain.palette,
            regions: chain.regions,
            geometries: chain.geometries,
            annotations: chain.annotations,
            quality: quality,
            timings: chain.timings
        )
    }
}
