//
//  PipelineDiagnostics.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Accelerate
import CoreGraphics
import Foundation
import ImageIO

#if DEBUG

/// Temporary pipeline tracing — identifies the first stage where image data becomes invalid.
enum PipelineDiagnostics {
    struct StageReport: Sendable {
        let stage: String
        let details: [String]
        let passed: Bool
    }

    struct FullReport: Sendable {
        let stages: [StageReport]
        let firstFailure: String?

        var summary: String {
            var lines = ["=== Jeska Pipeline Diagnostics ==="]
            for stage in stages {
                let status = stage.passed ? "PASS" : "FAIL"
                lines.append("[\(status)] \(stage.stage)")
                lines.append(contentsOf: stage.details.map { "  \($0)" })
            }
            if let firstFailure {
                lines.append("First failure: \(firstFailure)")
            }
            return lines.joined(separator: "\n")
        }
    }

    static func trace(cgImage: CGImage, colourCount: Int = 16) -> FullReport {
        var stages: [StageReport] = []
        var firstFailure: String?

        func record(_ stage: StageReport) {
            stages.append(stage)
            if !stage.passed, firstFailure == nil {
                firstFailure = stage.stage
            }
        }

        // Stage 1: Imported CGImage
        record(inspectImportedImage(cgImage))

        // Stage 1b: Normalisation
        let normalized: CGImage
        do {
            normalized = try PixelBuffer.normalizedImage(from: cgImage)
            record(inspectNormalizedImage(normalized, source: cgImage))
        } catch {
            record(StageReport(
                stage: "1b. Image normalisation",
                details: ["Error: \(error.localizedDescription)"],
                passed: false
            ))
            return FullReport(stages: stages, firstFailure: firstFailure ?? "1b. Image normalisation")
        }

        // Stage 2: PixelBuffer extraction
        let extraction: (pixels: [PixelBuffer.RGBPixel], width: Int, height: Int)?
        do {
            let result = try PixelBuffer.extractRGB(from: normalized)
            record(inspectExtractedPixels(result.pixels, width: result.width, height: result.height))
            extraction = result
        } catch {
            record(StageReport(
                stage: "2. PixelBuffer extraction",
                details: ["Error: \(error.localizedDescription)"],
                passed: false
            ))
            extraction = nil
        }

        // Stage 3: vImage conversion (legacy comparison)
        record(inspectVImageConversion(cgImage))

        guard let extraction else {
            return FullReport(stages: stages, firstFailure: firstFailure)
        }

        // Stage 4: K-Means input
        let centroids = KMeansClusterer.cluster(pixels: extraction.pixels, count: colourCount)
        record(inspectKMeansInput(extraction.pixels, centroids: centroids, colourCount: colourCount))

        // Stage 5: Quantised image generation
        let quantisedPixels = KMeansClusterer.mapPixels(extraction.pixels, to: centroids)
        let quantisedImage: CGImage?
        do {
            let image = try PixelBuffer.makeImage(
                from: quantisedPixels,
                width: extraction.width,
                height: extraction.height
            )
            record(inspectQuantisedImage(image, sourcePixels: quantisedPixels))
            quantisedImage = image
        } catch {
            record(StageReport(
                stage: "5. Quantised image generation",
                details: ["Error: \(error.localizedDescription)"],
                passed: false
            ))
            quantisedImage = nil
        }

        guard let quantisedImage else {
            return FullReport(stages: stages, firstFailure: firstFailure)
        }

        // Stage 6: Engine 2 input
        let palette = centroids.enumerated().map { index, centroid in
            PaletteColour(
                index: index + 1,
                red: UInt8(clamping: Int((centroid.x * 255).rounded())),
                green: UInt8(clamping: Int((centroid.y * 255).rounded())),
                blue: UInt8(clamping: Int((centroid.z * 255).rounded()))
            )
        }
        record(inspectEngine2Input(quantisedImage: quantisedImage, palette: palette))

        // Stage 7: Engine 2 segmentation
        let segmentation: SmartSegmentationResult?
        do {
            let quantisationResult = ColourQuantisationResult(
                quantisedImage: quantisedImage,
                palette: palette,
                colourCount: palette.count
            )
            let result = try ConnectedComponentSmartSegmentationEngine().process(
                SmartSegmentationInput(quantisationResult: quantisationResult)
            )
            record(inspectEngine2Output(result))
            segmentation = result
        } catch {
            record(StageReport(
                stage: "7. Engine 2 segmentation",
                details: ["Error: \(error.localizedDescription)"],
                passed: false
            ))
            segmentation = nil
        }

        // Stage 8: Engine 3 colouring optimisation
        if let segmentation {
            do {
                let optimisation = try ColouringOptimiserEngine().process(
                    ColouringOptimisationInput(
                        segmentationResult: segmentation,
                        parameters: DifficultyEngine.profile(for: .classic).optimisationParameters
                    )
                )
                record(inspectEngine3Output(optimisation, source: segmentation))
                record(inspectDifficultyProfile(DifficultyEngine.classic))
            } catch {
                record(StageReport(
                    stage: "8. Engine 3 optimisation",
                    details: ["Error: \(error.localizedDescription)"],
                    passed: false
                ))
            }
        }

        return FullReport(stages: stages, firstFailure: firstFailure)
    }

    static func trace(url: URL) -> FullReport {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else {
            return FullReport(
                stages: [StageReport(
                    stage: "0. ImageIO import",
                    details: ["CGImageSourceCreateImageAtIndex returned nil"],
                    passed: false
                )],
                firstFailure: "0. ImageIO import"
            )
        }
        return trace(cgImage: cgImage)
    }

    // MARK: - Stage inspectors

    private static func inspectNormalizedImage(_ image: CGImage, source: CGImage) -> StageReport {
        let passed = image.width == source.width
            && image.height == source.height
            && image.bitsPerPixel == 32

        return StageReport(
            stage: "1b. Image normalisation",
            details: [
                "normalised dimensions: \(image.width) x \(image.height)",
                "bitsPerPixel: \(image.bitsPerPixel), alphaInfo: \(image.alphaInfo.rawValue)",
                "bitmapInfo: \(image.bitmapInfo.rawValue)",
                "bytesPerRow: \(image.bytesPerRow)",
            ],
            passed: passed
        )
    }

    private static func inspectImportedImage(_ image: CGImage) -> StageReport {
        let width = image.width
        let height = image.height
        let bitsPerPixel = image.bitsPerPixel
        let bitsPerComponent = image.bitsPerComponent
        let bytesPerRow = image.bytesPerRow
        let alphaInfo = image.alphaInfo
        let colorSpace = image.colorSpace?.name as String? ?? "nil"
        let bitmapInfo = image.bitmapInfo.rawValue

        let provider = image.dataProvider
        let data = provider?.data as Data?
        let dataLength = data?.count ?? 0

        var sample = "no provider data"
        if let data, data.count >= 16 {
            let b = [UInt8](data.prefix(16))
            sample = b.map { String(format: "%02X", $0) }.joined(separator: " ")
        }

        let passed = width > 0 && height > 0 && dataLength > 0

        return StageReport(
            stage: "1. Imported CGImage",
            details: [
                "dimensions: \(width) x \(height)",
                "bitsPerPixel: \(bitsPerPixel), bitsPerComponent: \(bitsPerComponent)",
                "bytesPerRow: \(bytesPerRow) (expected min \(width * (bitsPerPixel / 8)))",
                "alphaInfo: \(alphaInfo.rawValue), bitmapInfo: \(bitmapInfo)",
                "colorSpace: \(colorSpace)",
                "provider data length: \(dataLength)",
                "first 16 bytes: \(sample)",
            ],
            passed: passed
        )
    }

    private static func inspectExtractedPixels(
        _ pixels: [PixelBuffer.RGBPixel],
        width: Int,
        height: Int
    ) -> StageReport {
        let stats = pixelStats(pixels)
        let passed = pixels.count == width * height
            && stats.nonZeroCount > pixels.count / 10
            && stats.distinctApproximate > 1

        return StageReport(
            stage: "2. PixelBuffer extraction",
            details: [
                "pixel count: \(pixels.count) (expected \(width * height))",
                "row layout: \(width) x \(height)",
                "non-zero pixels: \(stats.nonZeroCount) / \(pixels.count)",
                "distinct colours (8-bit): \(stats.distinctApproximate)",
                "min RGB: (\(stats.minR), \(stats.minG), \(stats.minB))",
                "max RGB: (\(stats.maxR), \(stats.maxG), \(stats.maxB))",
                "sample[0]: \(formatPixel(pixels.first))",
                "sample[mid]: \(formatPixel(pixels[pixels.count / 2]))",
                "sample[last]: \(formatPixel(pixels.last))",
            ],
            passed: passed
        )
    }

    private static func inspectVImageConversion(_ image: CGImage) -> StageReport {
        var format = vImage_CGImageFormat(
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            colorSpace: Unmanaged.passUnretained(CGColorSpaceCreateDeviceRGB()),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
            version: 0,
            decode: nil,
            renderingIntent: .defaultIntent
        )

        var buffer = vImage_Buffer()
        defer { if buffer.data != nil { free(buffer.data) } }

        let error = vImageBuffer_InitWithCGImage(&buffer, &format, nil, image, vImage_Flags(kvImageNoFlags))
        guard error == kvImageNoError, let data = buffer.data else {
            return StageReport(
                stage: "3. vImage conversion",
                details: ["vImageBuffer_InitWithCGImage failed: \(error)"],
                passed: false
            )
        }

        let width = Int(buffer.width)
        let height = Int(buffer.height)
        let rowBytes = Int(buffer.rowBytes)
        let pointer = data.assumingMemoryBound(to: UInt8.self)

        var firstBytes = [String]()
        for i in 0..<min(16, width * 4) {
            firstBytes.append(String(format: "%02X", pointer[i]))
        }

        // Check if reading as RGBA vs BGRA makes a difference
        var rgbaDistinct = Set<UInt32>()
        var bgraDistinct = Set<UInt32>()
        for row in 0..<min(height, 8) {
            for col in 0..<min(width, 8) {
                let offset = (row * rowBytes) + (col * 4)
                let rgba = (UInt32(pointer[offset]) << 16)
                    | (UInt32(pointer[offset + 1]) << 8)
                    | UInt32(pointer[offset + 2])
                let bgra = (UInt32(pointer[offset + 2]) << 16)
                    | (UInt32(pointer[offset + 1]) << 8)
                    | UInt32(pointer[offset])
                rgbaDistinct.insert(rgba)
                bgraDistinct.insert(bgra)
            }
        }

        return StageReport(
            stage: "3. vImage conversion",
            details: [
                "vImage buffer: \(width) x \(height), rowBytes: \(rowBytes)",
                "first pixel bytes (RGBA order): \(firstBytes.prefix(4).joined(separator: " "))",
                "distinct colours in 8x8 (read as RGBA): \(rgbaDistinct.count)",
                "distinct colours in 8x8 (read as BGRA): \(bgraDistinct.count)",
            ],
            passed: width > 0 && height > 0
        )
    }

    private static func inspectKMeansInput(
        _ pixels: [PixelBuffer.RGBPixel],
        centroids: [PixelBuffer.RGBPixel],
        colourCount: Int
    ) -> StageReport {
        let stats = pixelStats(pixels)
        let centroidStats = pixelStats(centroids)
        let passed = centroids.count == colourCount
            && centroidStats.distinctApproximate > 1
            && centroidStats.maxR > 0.01

        return StageReport(
            stage: "4. K-Means input/output",
            details: [
                "training pixels: \(pixels.count)",
                "requested centroids: \(colourCount), received: \(centroids.count)",
                "input distinct colours: \(stats.distinctApproximate)",
                "centroid distinct colours: \(centroidStats.distinctApproximate)",
                "centroid[0]: \(formatPixel(centroids.first))",
                "centroid[1]: \(formatPixel(centroids.dropFirst().first))",
            ],
            passed: passed
        )
    }

    private static func inspectQuantisedImage(
        _ image: CGImage,
        sourcePixels: [PixelBuffer.RGBPixel]
    ) -> StageReport {
        let sourceStats = pixelStats(sourcePixels)

        var reExtracted: [PixelBuffer.RGBPixel] = []
        var reExtractError: String?
        do {
            let result = try PixelBuffer.extractRGB(from: image)
            reExtracted = result.pixels
        } catch {
            reExtractError = error.localizedDescription
        }

        let reStats = pixelStats(reExtracted)
        let passed = sourceStats.distinctApproximate > 1
            && reStats.distinctApproximate > 1
            && image.width > 0
            && image.height > 0

        var details = [
            "quantised CGImage: \(image.width) x \(image.height)",
            "source pixels distinct colours: \(sourceStats.distinctApproximate)",
            "re-extracted distinct colours: \(reStats.distinctApproximate)",
            "re-extract min RGB: (\(reStats.minR), \(reStats.minG), \(reStats.minB))",
            "re-extract max RGB: (\(reStats.maxR), \(reStats.maxG), \(reStats.maxB))",
        ]
        if let reExtractError {
            details.append("re-extract error: \(reExtractError)")
        }

        return StageReport(stage: "5. Quantised image generation", details: details, passed: passed)
    }

    private static func inspectEngine2Input(
        quantisedImage: CGImage,
        palette: [PaletteColour]
    ) -> StageReport {
        let distinctPalette = Set(palette.map { "\($0.red),\($0.green),\($0.blue)" }).count
        let passed = distinctPalette > 1 && palette.count > 1

        return StageReport(
            stage: "6. Engine 2 input",
            details: [
                "quantised image: \(quantisedImage.width) x \(quantisedImage.height)",
                "palette entries: \(palette.count)",
                "distinct palette colours: \(distinctPalette)",
                "palette[0]: rgb(\(palette[0].red),\(palette[0].green),\(palette[0].blue))",
            ],
            passed: passed
        )
    }

    private static func inspectEngine3Output(
        _ result: ColouringOptimisationResult,
        source: SmartSegmentationResult
    ) -> StageReport {
        let report = result.optimisationReport
        let passed = result.regionCount > 0
            && result.regionCount <= source.regionCount
            && report.regionsBefore == source.regionCount
            && report.regionsAfter == result.regionCount
            && source.labelMap.labels.count == source.labelMap.width * source.labelMap.height

        return StageReport(
            stage: "8. Engine 3 optimisation",
            details: [
                "regions before: \(report.regionsBefore)",
                "regions after: \(report.regionsAfter)",
                "passes completed: \(report.passesCompleted)",
                "merges applied: \(report.numberOfMergesApplied)",
                "stop reason: \(report.stopReason)",
                "percentage reduction: \(String(format: "%.1f", report.percentageReduction))%",
                "source Engine 2 region count unchanged: \(source.regionCount)",
            ],
            passed: passed
        )
    }

    private static func inspectDifficultyProfile(_ profile: DifficultyProfile) -> StageReport {
        let opt = profile.optimisationParameters
        let place = profile.placementParameters
        let authorityOK =
            ColouringOptimisationParameters.preset(for: profile.difficulty) == opt
            && NumberPlacementParameters.preset(for: profile.difficulty) == place

        return StageReport(
            stage: "8b. Difficulty Engine profile",
            details: profile.diagnosticsLines + [
                "preset authority: \(authorityOK ? "OK" : "MISMATCH")",
            ],
            passed: authorityOK && !profile.strategySummary.isEmpty
        )
    }

    private static func inspectEngine2Output(_ result: SmartSegmentationResult) -> StageReport {
        let passed = result.regionCount > 1
            && result.statistics.totalRegions > 1

        return StageReport(
            stage: "7. Engine 2 segmentation",
            details: [
                "region count: \(result.regionCount)",
                "distinct palette indices used: \(result.statistics.regionsPerPaletteIndex.count)",
                "smallest region: \(result.statistics.smallestRegionPixels) px",
                "largest region: \(result.statistics.largestRegionPixels) px",
            ] + result.paintabilitySegmentationPipeline.executions.map { execution in
                "\(execution.displayName): \(execution.regionsEntering) → \(execution.regionsLeaving)"
                    + " · candidates=\(execution.candidatesFound)"
                    + " attempted=\(execution.mergesAttempted)"
                    + " accepted=\(execution.mergesAccepted)"
                    + String(format: " · %.3fs", execution.seconds)
            },
            passed: passed
        )
    }

    // MARK: - Helpers

    private struct PixelStats {
        let nonZeroCount: Int
        let distinctApproximate: Int
        let minR: Float
        let minG: Float
        let minB: Float
        let maxR: Float
        let maxG: Float
        let maxB: Float
    }

    private static func pixelStats(_ pixels: [PixelBuffer.RGBPixel]) -> PixelStats {
        var nonZero = 0
        var distinct = Set<UInt32>()
        var minR: Float = 1, minG: Float = 1, minB: Float = 1
        var maxR: Float = 0, maxG: Float = 0, maxB: Float = 0

        for pixel in pixels {
            if pixel.x > 0.001 || pixel.y > 0.001 || pixel.z > 0.001 { nonZero += 1 }
            minR = min(minR, pixel.x); minG = min(minG, pixel.y); minB = min(minB, pixel.z)
            maxR = max(maxR, pixel.x); maxG = max(maxG, pixel.y); maxB = max(maxB, pixel.z)
            let key = (UInt32((pixel.x * 255).rounded()) << 16)
                | (UInt32((pixel.y * 255).rounded()) << 8)
                | UInt32((pixel.z * 255).rounded())
            distinct.insert(key)
        }

        return PixelStats(
            nonZeroCount: nonZero,
            distinctApproximate: distinct.count,
            minR: minR, minG: minG, minB: minB,
            maxR: maxR, maxG: maxG, maxB: maxB
        )
    }

    private static func formatPixel(_ pixel: PixelBuffer.RGBPixel?) -> String {
        guard let pixel else { return "nil" }
        return String(
            format: "(%.3f, %.3f, %.3f)",
            pixel.x, pixel.y, pixel.z
        )
    }
    static func runTestAssets() throws {
        let testAssets = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("TestAssets")

        let fixtures = [
            "test-quadrants.png",
            "test-gradient.jpg",
            "test-transparent.png",
        ]

        for fixture in fixtures {
            let url = testAssets.appendingPathComponent(fixture)
            guard FileManager.default.fileExists(atPath: url.path) else { continue }

            let report = trace(url: url)
            guard report.firstFailure == nil else {
                throw TestAssetError.failed(fixture: fixture, stage: report.firstFailure ?? "unknown")
            }
        }
    }

    enum TestAssetError: Error, CustomStringConvertible {
        case failed(fixture: String, stage: String)

        var description: String {
            switch self {
            case .failed(let fixture, let stage):
                "Pipeline test asset '\(fixture)' failed at \(stage)."
            }
        }
    }
}

#endif
