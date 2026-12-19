//
//  GenerationEngine3StudioPreviewRendererTests.swift
//  Jeska StudioTests
//
//  E3.74L.8 — physical preview presentation. These tests render existing
//  physical authorities. They do not generate a palette or regions.
//

import CoreGraphics
import ImageIO
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3StudioPreviewRendererTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    func testAdjacentOnePixelRegionsKeepDistinctFills() throws {
        let presentation = try makePresentation(pixels: [
            rgb(1, 0, 0), rgb(0, 1, 0),
            rgb(0, 0, 1), rgb(1, 1, 0)
        ], width: 2, height: 2)

        let preview = try pixels(of: presentation.previewImage)
        XCTAssertEqual(preview.width, 2)
        XCTAssertEqual(preview.height, 2)

        let red = preview.pixel(x: 0, y: 0)
        let green = preview.pixel(x: 1, y: 0)
        let blue = preview.pixel(x: 0, y: 1)
        let yellow = preview.pixel(x: 1, y: 1)

        XCTAssertGreaterThan(red.r, 180)
        XCTAssertLessThan(red.g, 20)
        XCTAssertLessThan(red.b, 20)
        XCTAssertGreaterThan(green.g, 180)
        XCTAssertLessThan(green.r, 20)
        XCTAssertGreaterThan(blue.b, 180)
        XCTAssertLessThan(blue.r, 20)
        XCTAssertGreaterThan(yellow.r, 180)
        XCTAssertGreaterThan(yellow.g, 180)
        XCTAssertLessThan(yellow.b, 20)
        XCTAssertNotEqual(red, green)
        XCTAssertNotEqual(red, blue)
        XCTAssertNotEqual(green, yellow)
    }

    func testInteriorOfALargeRegionKeepsItsFill() throws {
        let presentation = try makePresentation(
            pixels: Array(repeating: rgb(1, 0, 0), count: 32 * 32),
            width: 32,
            height: 32,
            includeAnnotations: false
        )
        let preview = try pixels(of: presentation.previewImage)
        let lineArt = try pixels(of: try image(from: presentation.lineArtData))

        XCTAssertEqual(preview.pixel(x: 10, y: 12), RGB(r: 255, g: 0, b: 0))
        XCTAssertEqual(lineArt.pixel(x: 10, y: 12), RGB(r: 255, g: 255, b: 255))
        XCTAssertEqual(preview.width, 32)
        XCTAssertEqual(lineArt.width, 32)
        XCTAssertEqual(lineArt.height, 32)
    }

    func testSharedBoundaryDarkensTheSeamAndLeavesTheInterior() throws {
        var source: [GenerationEngine3PhysicalRGB] = []
        let red = rgb(1, 0, 0)
        let blue = rgb(0, 0, 1)
        for _ in 0..<8 {
            for x in 0..<16 {
                source.append(x < 8 ? red : blue)
            }
        }
        let presentation = try makePresentation(
            pixels: source,
            width: 16,
            height: 8,
            includeAnnotations: false
        )
        let preview = try pixels(of: presentation.previewImage)
        let lineArt = try pixels(of: try image(from: presentation.lineArtData))

        XCTAssertEqual(preview.pixel(x: 3, y: 3), RGB(r: 255, g: 0, b: 0))
        XCTAssertEqual(preview.pixel(x: 12, y: 3), RGB(r: 0, g: 0, b: 255))
        let seam = preview.pixel(x: 7, y: 3)
        XCTAssertGreaterThan(seam.r, 0)
        XCTAssertLessThan(seam.r, 255)
        XCTAssertEqual(seam.g, 0)
        XCTAssertEqual(seam.b, 0)
        XCTAssertEqual(lineArt.pixel(x: 3, y: 3), RGB(r: 255, g: 255, b: 255))
        let lineSeam = lineArt.pixel(x: 7, y: 3)
        XCTAssertGreaterThan(lineSeam.r, 0)
        XCTAssertLessThan(lineSeam.r, 255)
        XCTAssertEqual(lineSeam.r, lineSeam.g)
        XCTAssertEqual(lineSeam.g, lineSeam.b)
    }

    func testImageEdgeDarkensWithoutPaintingTheRasterBlack() throws {
        let presentation = try makePresentation(
            pixels: Array(repeating: rgb(1, 0, 0), count: 32 * 32),
            width: 32,
            height: 32,
            includeAnnotations: false
        )
        let preview = try pixels(of: presentation.previewImage)
        let lineArt = try pixels(of: try image(from: presentation.lineArtData))
        let corner = preview.pixel(x: 0, y: 0)
        let lineCorner = lineArt.pixel(x: 0, y: 0)

        XCTAssertGreaterThan(corner.r, 0)
        XCTAssertLessThan(corner.r, 255)
        XCTAssertEqual(corner.g, 0)
        XCTAssertEqual(corner.b, 0)
        XCTAssertNotEqual(lineCorner, RGB(r: 0, g: 0, b: 0))
        XCTAssertNotEqual(lineCorner, RGB(r: 255, g: 255, b: 255))
        XCTAssertEqual(preview.pixel(x: 16, y: 16), RGB(r: 255, g: 0, b: 0))
    }

    func testNumberBadgesAreOmittedWhenTheyDoNotFit() throws {
        let withBadges = try makePresentation(pixels: [
            rgb(1, 0, 0), rgb(0, 1, 0),
            rgb(0, 0, 1), rgb(1, 1, 0)
        ], width: 2, height: 2, includeAnnotations: true)
        let withoutBadges = try makePresentation(pixels: [
            rgb(1, 0, 0), rgb(0, 1, 0),
            rgb(0, 0, 1), rgb(1, 1, 0)
        ], width: 2, height: 2, includeAnnotations: false)

        let announced = try pixels(of: withBadges.previewImage)
        let silent = try pixels(of: withoutBadges.previewImage)
        XCTAssertEqual(announced.storage, silent.storage)
        XCTAssertFalse(announced.storage.contains { pixel in
            pixel.r > 240 && pixel.g > 240 && pixel.b > 240
        })
    }

    func testNumberBadgesAreDrawnWhenTheyFitInsideTheRegion() throws {
        let source = Array(repeating: rgb(1, 0, 0), count: 32 * 32)
        let withBadges = try makePresentation(
            pixels: source,
            width: 32,
            height: 32,
            includeAnnotations: true
        )
        let withoutBadges = try makePresentation(
            pixels: source,
            width: 32,
            height: 32,
            includeAnnotations: false
        )
        let announced = try pixels(of: withBadges.previewImage)
        let silent = try pixels(of: withoutBadges.previewImage)

        XCTAssertEqual(silent.pixel(x: 16, y: 16), RGB(r: 255, g: 0, b: 0))
        XCTAssertNotEqual(announced.pixel(x: 16, y: 16), RGB(r: 255, g: 0, b: 0))
        XCTAssertEqual(announced.pixel(x: 2, y: 2), RGB(r: 255, g: 0, b: 0))
        XCTAssertNotEqual(announced.storage, silent.storage)
    }

    func testLineArtOfSinglePixelRegionsIsNotBlack() throws {
        let presentation = try makePresentation(pixels: [
            rgb(1, 0, 0), rgb(0, 1, 0), rgb(0, 0, 1),
            rgb(1, 1, 0), rgb(1, 0, 1), rgb(0, 1, 1)
        ], width: 3, height: 2)
        let lineArt = try pixels(of: try image(from: presentation.lineArtData))

        XCTAssertEqual(lineArt.width, 3)
        XCTAssertEqual(lineArt.height, 2)
        XCTAssertFalse(lineArt.storage.allSatisfy { $0 == RGB(r: 0, g: 0, b: 0) })
        XCTAssertTrue(lineArt.storage.allSatisfy { $0.r > 0 && $0.g > 0 && $0.b > 0 })
    }

    func testPreviewOfSinglePixelRegionsIsNotWhite() throws {
        let presentation = try makePresentation(pixels: [
            rgb(1, 0, 0), rgb(0, 1, 0), rgb(0, 0, 1),
            rgb(1, 1, 0), rgb(1, 0, 1), rgb(0, 1, 1)
        ], width: 3, height: 2)
        let preview = try pixels(of: presentation.previewImage)

        XCTAssertFalse(preview.storage.allSatisfy { $0.r > 240 && $0.g > 240 && $0.b > 240 })
        let nearWhite = preview.storage.filter { $0.r > 240 && $0.g > 240 && $0.b > 240 }
        XCTAssertEqual(nearWhite.count, 0)
        XCTAssertGreaterThan(preview.pixel(x: 0, y: 0).r, 180)
    }

    func testRenderingTheSameAuthoritiesTwiceIsIdentical() throws {
        var source: [GenerationEngine3PhysicalRGB] = []
        let red = rgb(1, 0, 0)
        let blue = rgb(0, 0, 1)
        for _ in 0..<8 {
            for x in 0..<16 {
                source.append(x < 8 ? red : blue)
            }
        }
        let first = try makePresentation(pixels: source, width: 16, height: 8)
        let second = try makePresentation(pixels: source, width: 16, height: 8)
        let firstPreview = try pixels(of: first.previewImage)
        let secondPreview = try pixels(of: second.previewImage)
        let firstLine = try pixels(of: try image(from: first.lineArtData))
        let secondLine = try pixels(of: try image(from: second.lineArtData))

        XCTAssertEqual(firstPreview.storage, secondPreview.storage)
        XCTAssertEqual(firstLine.storage, secondLine.storage)
        XCTAssertEqual(first.previewData, second.previewData)
        XCTAssertEqual(first.lineArtData, second.lineArtData)
    }

    func testSavedGoldenRetrieverGeometryRendersVisibleFills() throws {
        let package = try savedGoldenRetrieverPackage()
        let geometry = try PhysicalGeometryBinaryCodec.decode(
            Data(contentsOf: package.appendingPathComponent("runtime/geometry.bin"))
        )
        let paletteFile = try JSONDecoder().decode(
            JeskaPackagePalette.self,
            from: Data(contentsOf: package.appendingPathComponent("runtime/palette.json"))
        )
        let authorities = try SavedArtworkRendererInput.make(
            geometry: geometry,
            paletteFile: paletteFile
        )

        let presented = try GenerationEngine3StudioPreviewRenderer.render(
            palette: authorities.palette,
            regions: authorities.regions,
            annotations: authorities.annotations
        )
        let silentAnnotations = GenerationEngine3PhysicalAnnotations(
            policy: authorities.annotations.policy,
            passIdentity: authorities.annotations.passIdentity,
            runIdentity: authorities.annotations.runIdentity,
            configurationIdentity: authorities.annotations.configurationIdentity,
            lineage: authorities.annotations.lineage,
            annotations: []
        )
        let silent = try GenerationEngine3StudioPreviewRenderer.render(
            palette: authorities.palette,
            regions: authorities.regions,
            annotations: silentAnnotations
        )
        let repeated = try GenerationEngine3StudioPreviewRenderer.render(
            palette: authorities.palette,
            regions: authorities.regions,
            annotations: authorities.annotations
        )

        let preview = try pixels(of: presented.previewImage)
        let lineArt = try pixels(of: try image(from: presented.lineArtData))
        XCTAssertEqual(preview.width, 64)
        XCTAssertEqual(preview.height, 42)
        XCTAssertEqual(lineArt.width, 64)
        XCTAssertEqual(lineArt.height, 42)
        XCTAssertEqual(preview.storage, try pixels(of: silent.previewImage).storage)
        XCTAssertEqual(presented.previewData, repeated.previewData)
        XCTAssertEqual(presented.lineArtData, repeated.lineArtData)

        let labels = geometry.labelMap
        var fillDistance = 0
        var whiteDistance = 0
        var distinct: Set<RGB> = []
        var boundaryCount = 0
        for index in labels.indices {
            let label = labels[index]
            let colour = try XCTUnwrap(authorities.display[label])
            let pixel = preview.storage[index]
            let x = index % preview.width
            let y = index / preview.width
            let boundary = GenerationEngine3StudioPreviewRenderer.isBoundary(
                labels: labels,
                width: preview.width,
                height: preview.height,
                x: x,
                y: y
            )
            if boundary { boundaryCount += 1 }
            let amount: UInt8 = boundary
                ? GenerationEngine3StudioPreviewRenderer.previewBoundaryDarkening
                : 0
            let expected = RGB(
                r: GenerationEngine3StudioPreviewRenderer.blendTowardBlack(colour.r, amount: amount),
                g: GenerationEngine3StudioPreviewRenderer.blendTowardBlack(colour.g, amount: amount),
                b: GenerationEngine3StudioPreviewRenderer.blendTowardBlack(colour.b, amount: amount)
            )
            if pixel != expected {
                XCTFail("Preview pixel \(x),\(y) is \(pixel), expected \(expected) for label \(label) colour \(colour).")
                return
            }
            let lineAmount: UInt8 = boundary
                ? GenerationEngine3StudioPreviewRenderer.lineArtBoundaryDarkening
                : 0
            let expectedLine = RGB(
                r: GenerationEngine3StudioPreviewRenderer.blendTowardBlack(255, amount: lineAmount),
                g: GenerationEngine3StudioPreviewRenderer.blendTowardBlack(255, amount: lineAmount),
                b: GenerationEngine3StudioPreviewRenderer.blendTowardBlack(255, amount: lineAmount)
            )
            if lineArt.storage[index] != expectedLine {
                XCTFail("Line art pixel \(x),\(y) is \(lineArt.storage[index]), expected \(expectedLine).")
                return
            }
            fillDistance += abs(Int(pixel.r) - Int(colour.r))
            fillDistance += abs(Int(pixel.g) - Int(colour.g))
            fillDistance += abs(Int(pixel.b) - Int(colour.b))
            whiteDistance += abs(Int(pixel.r) - 255)
            whiteDistance += abs(Int(pixel.g) - 255)
            whiteDistance += abs(Int(pixel.b) - 255)
            distinct.insert(pixel)
        }

        let channelCount = labels.count * 3
        XCTAssertEqual(boundaryCount, labels.count)
        XCTAssertLessThan(fillDistance / channelCount, 40)
        XCTAssertGreaterThan(whiteDistance / channelCount, 40)
        XCTAssertGreaterThan(distinct.count, 500)
        XCTAssertFalse(lineArt.storage.contains(RGB(r: 0, g: 0, b: 0)))
    }

    // MARK: - Fixtures

    private func makePresentation(
        pixels sourcePixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        includeAnnotations: Bool = true
    ) throws -> GenerationEngine3StudioPreviewRenderer.Presentation {
        let sourceIdentity = GenerationEngine3SourceIdentity("source-preview-renderer")
        let runIdentity = GenerationEngine3RunIdentity("run-preview-renderer")
        let configurationIdentity = GenerationEngine3ConfigurationIdentity("config-preview-renderer")
        let authority = try makeAuthority(
            pixels: sourcePixels,
            width: width,
            height: height,
            sourceIdentity: sourceIdentity
        )
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-preview-palette")
        )
        let regions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-preview-regions")
        ).regions
        let geometries = try GenerationEngine3PhysicalGeometryMaterializer.materialize(
            from: regions,
            decodedSource: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-preview-geometry")
        )
        let annotations = try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
            from: regions,
            physicalGeometries: geometries,
            decodedSource: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity("pass-preview-annotations")
        )
        let renderedAnnotations = includeAnnotations
            ? annotations
            : GenerationEngine3PhysicalAnnotations(
                policy: annotations.policy,
                passIdentity: annotations.passIdentity,
                runIdentity: annotations.runIdentity,
                configurationIdentity: annotations.configurationIdentity,
                lineage: annotations.lineage,
                annotations: []
            )
        return try GenerationEngine3StudioPreviewRenderer.render(
            palette: palette,
            regions: regions,
            annotations: renderedAnnotations
        )
    }

    private func makeAuthority(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity
    ) throws -> GenerationEngine3DecodedSourceAuthority {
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
        return try GenerationEngine3DecodedSourceAuthority(
            sourceIdentity: sourceIdentity,
            encodedSourceSnapshot: GenerationEngine3EncodedSourceSnapshot(
                sourceIdentity: sourceIdentity,
                sourceReference: reference,
                encodedBytes: encodedBytes,
                container: .png
            ),
            interpretationPolicy: .physicalRasterV1,
            sourceColourInterpretation: .untaggedSRGB,
            decoderImplementationIdentity: "test-preview-renderer-fixture",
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
    }

    private func rgb(_ red: Float, _ green: Float, _ blue: Float) -> GenerationEngine3PhysicalRGB {
        try! GenerationEngine3PhysicalRGB(red: red, green: green, blue: blue)
    }

    private func savedGoldenRetrieverPackage() throws -> URL {
        let home = FileManager.default.homeDirectoryForCurrentUser
        let candidates = [
            home.appendingPathComponent(
                "Library/Containers/com.jeska.Jeska-Studio/Data/Library/Application Support/Jeska Studio/Artworks/DF6CDC8B-4352-40DD-8823-BEE4C379086E.artwork"
            ),
            home.appendingPathComponent(
                "Library/Application Support/Jeska Studio/Artworks/DF6CDC8B-4352-40DD-8823-BEE4C379086E.artwork"
            )
        ]
        guard let package = candidates.first(where: {
            FileManager.default.fileExists(atPath: $0.appendingPathComponent("runtime/geometry.bin").path)
        }) else {
            throw XCTSkip("Saved golden retriever artwork DF6CDC8B-4352-40DD-8823-BEE4C379086E is not on this machine.")
        }
        return package
    }

    private func image(from data: Data) throws -> CGImage {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else {
            XCTFail("Presentation bytes did not decode to an image.")
            throw PreviewRendererTestError.undecodable
        }
        return image
    }

    private func pixels(of image: CGImage) throws -> Raster {
        let width = image.width
        let height = image.height
        var storage = [UInt8](repeating: 0, count: width * height * 4)
        let drew = storage.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(
                data: raw.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
                    | CGBitmapInfo.byteOrder32Big.rawValue
            ) else {
                return false
            }
            context.interpolationQuality = .none
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drew else {
            XCTFail("Unable to read presentation pixels.")
            throw PreviewRendererTestError.undecodable
        }
        var colours: [RGB] = []
        colours.reserveCapacity(width * height)
        for index in 0..<(width * height) {
            let offset = index * 4
            colours.append(RGB(r: storage[offset], g: storage[offset + 1], b: storage[offset + 2]))
        }
        return Raster(width: width, height: height, storage: colours)
    }
}

private struct RGB: Equatable, Hashable {
    var r: UInt8
    var g: UInt8
    var b: UInt8
}

private struct Raster {
    var width: Int
    var height: Int
    var storage: [RGB]

    func pixel(x: Int, y: Int) -> RGB {
        storage[(y * width) + x]
    }
}

private enum PreviewRendererTestError: Error {
    case undecodable
}

/// Renderer inputs reconstructed from a saved package. This does not run
/// palette or region materialisation.
private struct SavedArtworkRendererInput {
    let palette: GenerationEngine3PhysicalPalette
    let regions: GenerationEngine3PhysicalRegions
    let annotations: GenerationEngine3PhysicalAnnotations
    let display: [UInt32: RGB]

    static func make(
        geometry: PhysicalGeometryBinaryDecodedPackage,
        paletteFile: JeskaPackagePalette
    ) throws -> SavedArtworkRendererInput {
        let width = Int(geometry.width)
        let height = Int(geometry.height)
        let sourceIdentity = GenerationEngine3SourceIdentity("saved-golden-retriever")
        let runIdentity = GenerationEngine3RunIdentity("saved-golden-retriever")
        let configurationIdentity = GenerationEngine3ConfigurationIdentity("saved-golden-retriever")
        let palettePass = GenerationEngine3PhysicalPalettePassIdentity("saved-golden-retriever-palette")
        let regionPass = GenerationEngine3PhysicalRegionPassIdentity("saved-golden-retriever-regions")
        let geometryPass = GenerationEngine3PhysicalGeometryPassIdentity("saved-golden-retriever-geometry")
        let palettePolicy = GenerationEngine3PhysicalPalettePolicy.physicalPaletteV1
        let regionPolicy = GenerationEngine3PhysicalRegionPolicy.physicalRegionsV1

        var coloursByNumber: [Int: GenerationEngine3PhysicalPaletteColour] = [:]
        var displayByNumber: [Int: RGB] = [:]
        var colours: [GenerationEngine3PhysicalPaletteColour] = []
        for entry in paletteFile.colours {
            guard let redBits = entry.redBits, let greenBits = entry.greenBits, let blueBits = entry.blueBits else {
                throw PreviewRendererTestError.undecodable
            }
            let rgb = try GenerationEngine3PhysicalRGB(
                red: Float(bitPattern: redBits),
                green: Float(bitPattern: greenBits),
                blue: Float(bitPattern: blueBits)
            )
            let identity = try GenerationEngine3PhysicalPaletteColourKey.make(rgb).identity(policy: palettePolicy)
            let colour = GenerationEngine3PhysicalPaletteColour(
                identity: identity,
                paintNumber: entry.displayNumber,
                rgb: rgb,
                sampleCount: 1
            )
            colours.append(colour)
            coloursByNumber[entry.displayNumber] = colour
            displayByNumber[entry.displayNumber] = RGB(
                r: GenerationEngine3PhysicalExportColourProjection.displayByte(from: rgb.red),
                g: GenerationEngine3PhysicalExportColourProjection.displayByte(from: rgb.green),
                b: GenerationEngine3PhysicalExportColourProjection.displayByte(from: rgb.blue)
            )
        }

        let lineage = GenerationEngine3PhysicalRegionLineage(
            sourceIdentity: sourceIdentity,
            rasterPolicy: .physicalRasterV1,
            palettePolicy: palettePolicy,
            palettePassIdentity: palettePass,
            decoderImplementationIdentity: "saved-package-readback",
            sourceColourInterpretation: .untaggedSRGB,
            width: width,
            height: height,
            pixelCount: width * height,
            encodedByteCount: 0
        )
        var records = Array(
            repeating: RegionRecord?.none,
            count: geometry.regions.count
        )
        for region in geometry.regions {
            let label = Int(region.regionID)
            guard label >= 1, label <= records.count, records[label - 1] == nil else {
                throw PreviewRendererTestError.undecodable
            }
            records[label - 1] = RegionRecord(region)
        }
        guard records.allSatisfy({ $0 != nil }) else {
            throw PreviewRendererTestError.undecodable
        }

        struct Accumulator {
            var count: UInt64 = 0
            var sumX: Int64 = 0
            var sumY: Int64 = 0
            var minX = Int.max
            var minY = Int.max
            var maxX = 0
            var maxY = 0
            var seed = 0
        }
        var accumulators = Array(repeating: Accumulator(), count: records.count)
        for (index, label) in geometry.labelMap.enumerated() {
            guard label >= 1, Int(label) <= accumulators.count else {
                throw PreviewRendererTestError.undecodable
            }
            let slot = Int(label) - 1
            let x = index % width
            let y = index / width
            if accumulators[slot].count == 0 {
                accumulators[slot].seed = index
                accumulators[slot].minX = x
                accumulators[slot].minY = y
                accumulators[slot].maxX = x
                accumulators[slot].maxY = y
            }
            accumulators[slot].count += 1
            accumulators[slot].sumX += Int64(x)
            accumulators[slot].sumY += Int64(y)
            accumulators[slot].minX = min(accumulators[slot].minX, x)
            accumulators[slot].minY = min(accumulators[slot].minY, y)
            accumulators[slot].maxX = max(accumulators[slot].maxX, x)
            accumulators[slot].maxY = max(accumulators[slot].maxY, y)
        }

        var built: [GenerationEngine3PhysicalRegion] = []
        var annotations: [GenerationEngine3PhysicalAnnotation] = []
        var display: [UInt32: RGB] = [:]
        let annotationLineage = GenerationEngine3PhysicalAnnotationLineage(
            sourceIdentity: sourceIdentity,
            rasterPolicy: .physicalRasterV1,
            palettePolicy: palettePolicy,
            palettePassIdentity: palettePass,
            regionPolicy: regionPolicy,
            regionPassIdentity: regionPass,
            geometryPolicy: .physicalGeometryV1,
            geometryPassIdentity: geometryPass,
            decoderImplementationIdentity: "saved-package-readback",
            sourceColourInterpretation: .untaggedSRGB,
            width: width,
            height: height,
            pixelCount: width * height,
            encodedByteCount: 0
        )
        for (offset, record) in records.enumerated() {
            guard let record else { throw PreviewRendererTestError.undecodable }
            guard let colour = coloursByNumber[Int(record.paintNumber)],
                  let shown = displayByNumber[Int(record.paintNumber)]
            else {
                throw PreviewRendererTestError.undecodable
            }
            let stats = accumulators[offset]
            guard stats.count == UInt64(record.pixelCount) else {
                throw PreviewRendererTestError.undecodable
            }
            let identity = GenerationEngine3PhysicalRegionIdentity(
                regionPolicyIdentifier: regionPolicy.identifier,
                colourIdentity: colour.identity,
                seedPixelIndex: stats.seed
            )
            let label = UInt32(offset + 1)
            display[label] = shown
            built.append(
                GenerationEngine3PhysicalRegion(
                    identity: identity,
                    label: label,
                    colourIdentity: colour.identity,
                    paintNumber: colour.paintNumber,
                    pixelCount: stats.count,
                    bounds: GenerationEngine3PhysicalRegionBounds(
                        minX: stats.minX,
                        minY: stats.minY,
                        maxX: stats.maxX,
                        maxY: stats.maxY
                    ),
                    centroid: GenerationEngine3PhysicalRegionCentroid(
                        sumX: stats.sumX,
                        sumY: stats.sumY,
                        pixelCount: stats.count
                    ),
                    spans: [],
                    rasterWidth: width,
                    rasterHeight: height,
                    lineage: lineage
                )
            )
            annotations.append(
                GenerationEngine3PhysicalAnnotation(
                    identity: GenerationEngine3PhysicalAnnotationIdentity(
                        annotationPolicyIdentifier: GenerationEngine3PhysicalAnnotationPolicy.physicalAnnotationV1.identifier,
                        regionIdentity: identity
                    ),
                    regionIdentity: identity,
                    regionLabel: label,
                    geometryIdentity: GenerationEngine3PhysicalGeometryIdentity(
                        geometryPolicyIdentifier: GenerationEngine3PhysicalGeometryPolicy.physicalGeometryV1.identifier,
                        regionIdentity: identity
                    ),
                    paintNumber: colour.paintNumber,
                    position: GenerationEngine3PhysicalAnnotationCoordinate(
                        x: record.labelX,
                        y: record.labelY
                    ),
                    placementMethod: .roundedCentroid,
                    rasterWidth: width,
                    rasterHeight: height,
                    lineage: annotationLineage,
                    validity: .validated
                )
            )
        }

        let palette = GenerationEngine3PhysicalPalette(
            policy: palettePolicy,
            passIdentity: palettePass,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            rasterBinding: GenerationEngine3PhysicalPaletteRasterBinding(
                sourceIdentity: sourceIdentity,
                interpretationPolicy: .physicalRasterV1,
                decoderImplementationIdentity: "saved-package-readback",
                sourceColourInterpretation: .untaggedSRGB,
                width: width,
                height: height,
                pixelCount: width * height,
                encodedByteCount: 0
            ),
            colours: colours
        )
        let regions = GenerationEngine3PhysicalRegions(
            policy: regionPolicy,
            passIdentity: regionPass,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            lineage: lineage,
            regions: built,
            labelMap: try GenerationEngine3PhysicalRegionLabelMap(
                width: width,
                height: height,
                labels: geometry.labelMap
            )
        )
        let annotationSet = GenerationEngine3PhysicalAnnotations(
            policy: .physicalAnnotationV1,
            passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity("saved-golden-retriever-annotations"),
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            lineage: annotationLineage,
            annotations: annotations
        )
        return SavedArtworkRendererInput(
            palette: palette,
            regions: regions,
            annotations: annotationSet,
            display: display
        )
    }
}

private struct RegionRecord {
    let paintNumber: UInt32
    let pixelCount: UInt32
    let labelX: Double
    let labelY: Double

    init(_ region: PhysicalGeometryBinaryDecodedRegion) {
        paintNumber = region.paintNumber
        pixelCount = region.pixelCount
        labelX = region.labelX
        labelY = region.labelY
    }
}
