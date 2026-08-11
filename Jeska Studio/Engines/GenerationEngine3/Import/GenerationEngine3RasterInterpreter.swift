//
//  GenerationEngine3RasterInterpreter.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic policy-v1 raster interpretation.
//

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

nonisolated enum GenerationEngine3RasterInterpreter {
    private struct LinearPixel {
        let red: Double
        let green: Double
        let blue: Double
        let alpha: Double
    }

    private struct SourceSample {
        let red: Double
        let green: Double
        let blue: Double
        let alpha: Double
    }

    private struct RawImage {
        let image: CGImage
        let bytes: Data
        let sourceWidth: Int
        let sourceHeight: Int
        let orientation: Int
        let hasAlpha: Bool
        let isPremultiplied: Bool
        let redIndex: Int
        let greenIndex: Int
        let blueIndex: Int
        let alphaIndex: Int?
        let componentCount: Int
        let bytesPerComponent: Int
        let littleEndian16: Bool
        let reversesEightBitComponents: Bool

        func sample(x: Int, y: Int) throws -> SourceSample {
            let (rowOffset, rowOverflow) = y.multipliedReportingOverflow(by: image.bytesPerRow)
            let bytesPerPixel = componentCount * bytesPerComponent
            let (columnOffset, columnOverflow) = x.multipliedReportingOverflow(by: bytesPerPixel)
            let (pixelOffset, pixelOverflow) = rowOffset.addingReportingOverflow(columnOffset)
            guard !rowOverflow, !columnOverflow, !pixelOverflow,
                  pixelOffset >= 0,
                  pixelOffset + bytesPerPixel <= bytes.count
            else {
                throw GenerationEngine3ContractError.importFailure(
                    .invalidColourData,
                    detail: "Decoded source pixel layout exceeds its backing storage."
                )
            }

            let maximum = bytesPerComponent == 1 ? Double(UInt8.max) : Double(UInt16.max)
            func normalized(_ conceptualIndex: Int) throws -> Double {
                let physicalIndex = reversesEightBitComponents
                    ? componentCount - 1 - conceptualIndex
                    : conceptualIndex
                let componentOffset = pixelOffset + physicalIndex * bytesPerComponent
                let sample: UInt16
                if bytesPerComponent == 1 {
                    sample = UInt16(bytes[componentOffset])
                } else {
                    let first = UInt16(bytes[componentOffset])
                    let second = UInt16(bytes[componentOffset + 1])
                    sample = littleEndian16
                        ? first | (second << 8)
                        : (first << 8) | second
                }
                return Double(sample) / maximum
            }

            let alpha = try alphaIndex.map(normalized) ?? 1
            guard alpha.isFinite, (0...1).contains(alpha) else {
                throw GenerationEngine3ContractError.importFailure(
                    .invalidAlpha,
                    detail: "Decoded source alpha is non-finite or outside [0, 1]."
                )
            }
            if alpha == 0 {
                return SourceSample(red: 0, green: 0, blue: 0, alpha: 0)
            }

            var red = try normalized(redIndex)
            var green = try normalized(greenIndex)
            var blue = try normalized(blueIndex)
            if isPremultiplied {
                guard red <= alpha, green <= alpha, blue <= alpha else {
                    throw GenerationEngine3ContractError.importFailure(
                        .invalidAlpha,
                        detail: "Premultiplied source colour exceeds alpha."
                    )
                }
                red = try GenerationEngine3PhysicalRasterMath.straightComponent(
                    fromPremultiplied: red,
                    alpha: alpha
                )
                green = try GenerationEngine3PhysicalRasterMath.straightComponent(
                    fromPremultiplied: green,
                    alpha: alpha
                )
                blue = try GenerationEngine3PhysicalRasterMath.straightComponent(
                    fromPremultiplied: blue,
                    alpha: alpha
                )
            }

            guard [red, green, blue].allSatisfy({ $0.isFinite && (0...1).contains($0) }) else {
                throw GenerationEngine3ContractError.importFailure(
                    .invalidColourData,
                    detail: "Decoded straight source colour is invalid."
                )
            }
            return SourceSample(red: red, green: green, blue: blue, alpha: alpha)
        }
    }

    static func interpret(
        snapshot: GenerationEngine3EncodedSourceSnapshot,
        resourceEnvelope: GenerationEngine3RasterResourceEnvelope
    ) throws -> GenerationEngine3DecodedSourceAuthority {
        let totalStart = DispatchTime.now().uptimeNanoseconds
        let profileResult = try GenerationEngine3RasterProfilePolicy.inspect(snapshot: snapshot)

        let decodeStart = DispatchTime.now().uptimeNanoseconds
        let raw = try decodeRawImage(
            snapshot: snapshot,
            containerMetadata: profileResult.metadata,
            interpretation: profileResult.interpretation,
            resourceEnvelope: resourceEnvelope
        )
        let decodeEnd = DispatchTime.now().uptimeNanoseconds

        let finalDimensions = normalizedDimensions(
            width: raw.sourceWidth,
            height: raw.sourceHeight,
            orientation: raw.orientation
        )
        let pixelCount = try checkedProduct(
            finalDimensions.width,
            finalDimensions.height,
            reason: .invalidDimensions,
            detail: "Post-orientation pixel count overflowed."
        )
        let canonicalBytes = try checkedProduct(
            pixelCount,
            3 * MemoryLayout<Float>.size,
            reason: .resourceLimitExceeded,
            detail: "Canonical Float32 raster byte count overflowed."
        )
        guard canonicalBytes <= resourceEnvelope.maximumCanonicalRasterBytes else {
            throw GenerationEngine3ContractError.importFailure(
                .resourceLimitExceeded,
                detail: "Canonical Float32 raster exceeds the supplied resource envelope."
            )
        }

        let linearBytes = try checkedProduct(
            pixelCount,
            MemoryLayout<LinearPixel>.stride,
            reason: .resourceLimitExceeded,
            detail: "Linear conversion buffer byte count overflowed."
        )
        let predictedWorkingBytes = try checkedSum(
            [snapshot.encodedByteCount, raw.bytes.count, linearBytes, canonicalBytes],
            reason: .resourceLimitExceeded,
            detail: "Raster interpretation working-byte estimate overflowed."
        )
        guard predictedWorkingBytes <= resourceEnvelope.maximumWorkingBytes else {
            throw GenerationEngine3ContractError.importFailure(
                .resourceLimitExceeded,
                detail: "Raster interpretation exceeds the supplied working-memory envelope."
            )
        }

        let conversionStart = DispatchTime.now().uptimeNanoseconds
        var linearPixels: [LinearPixel] = []
        linearPixels.reserveCapacity(pixelCount)
        for y in 0..<finalDimensions.height {
            for x in 0..<finalDimensions.width {
                let sourceCoordinate = sourceCoordinate(
                    destinationX: x,
                    destinationY: y,
                    sourceWidth: raw.sourceWidth,
                    sourceHeight: raw.sourceHeight,
                    orientation: raw.orientation
                )
                let source = try raw.sample(x: sourceCoordinate.x, y: sourceCoordinate.y)
                if source.alpha == 0 {
                    linearPixels.append(LinearPixel(red: 0, green: 0, blue: 0, alpha: 0))
                    continue
                }

                let sourceLinear = (
                    red: GenerationEngine3PhysicalRasterMath.decodeTransfer(source.red),
                    green: GenerationEngine3PhysicalRasterMath.decodeTransfer(source.green),
                    blue: GenerationEngine3PhysicalRasterMath.decodeTransfer(source.blue)
                )
                let linearSRGB: (red: Double, green: Double, blue: Double)
                switch profileResult.interpretation {
                case .untaggedSRGB, .taggedSRGB:
                    linearSRGB = sourceLinear
                case .taggedDisplayP3:
                    linearSRGB = GenerationEngine3PhysicalRasterMath.convertDisplayP3ToLinearSRGB(
                        sourceLinear
                    )
                }
                guard [linearSRGB.red, linearSRGB.green, linearSRGB.blue].allSatisfy(\.isFinite) else {
                    throw GenerationEngine3ContractError.importFailure(
                        .colourConversionFailure,
                        detail: "Colour conversion produced a non-finite linear component."
                    )
                }
                linearPixels.append(
                    LinearPixel(
                        red: GenerationEngine3PhysicalRasterMath.clampUnit(linearSRGB.red),
                        green: GenerationEngine3PhysicalRasterMath.clampUnit(linearSRGB.green),
                        blue: GenerationEngine3PhysicalRasterMath.clampUnit(linearSRGB.blue),
                        alpha: source.alpha
                    )
                )
            }
        }
        let conversionEnd = DispatchTime.now().uptimeNanoseconds

        let compositingStart = DispatchTime.now().uptimeNanoseconds
        var canonicalPixels: [GenerationEngine3PhysicalRGB] = []
        canonicalPixels.reserveCapacity(pixelCount)
        for pixel in linearPixels {
            if pixel.alpha == 0 {
                canonicalPixels.append(try GenerationEngine3PhysicalRGB(red: 1, green: 1, blue: 1))
                continue
            }
            let red = try GenerationEngine3PhysicalRasterMath.canonicalComponent(
                linearSource: pixel.red,
                alpha: pixel.alpha
            )
            let green = try GenerationEngine3PhysicalRasterMath.canonicalComponent(
                linearSource: pixel.green,
                alpha: pixel.alpha
            )
            let blue = try GenerationEngine3PhysicalRasterMath.canonicalComponent(
                linearSource: pixel.blue,
                alpha: pixel.alpha
            )
            canonicalPixels.append(
                try GenerationEngine3PhysicalRGB(red: red, green: green, blue: blue)
            )
        }
        let compositingEnd = DispatchTime.now().uptimeNanoseconds

        let raster = try GenerationEngine3PhysicalRaster(
            width: finalDimensions.width,
            height: finalDimensions.height,
            pixels: canonicalPixels
        )
        let metrics = GenerationEngine3RasterInterpretationMetrics(
            encodedSourceBytes: snapshot.encodedByteCount,
            decodedWidth: raster.width,
            decodedHeight: raster.height,
            decodedPixelCount: raster.pixelCount,
            canonicalRasterBytes: canonicalBytes,
            decodeNanoseconds: decodeEnd - decodeStart,
            conversionNanoseconds: conversionEnd - conversionStart,
            compositingNanoseconds: compositingEnd - compositingStart,
            totalNanoseconds: compositingEnd - totalStart
        )

        return try GenerationEngine3DecodedSourceAuthority(
            sourceIdentity: snapshot.sourceIdentity,
            encodedSourceSnapshot: snapshot,
            interpretationPolicy: .physicalRasterV1,
            sourceColourInterpretation: profileResult.interpretation,
            decoderImplementationIdentity: decoderImplementationIdentity,
            raster: raster,
            metrics: metrics
        )
    }

    // MARK: - Decode

    private static func decodeRawImage(
        snapshot: GenerationEngine3EncodedSourceSnapshot,
        containerMetadata: GenerationEngine3RasterContainerMetadata,
        interpretation: GenerationEngine3SourceColourInterpretation,
        resourceEnvelope: GenerationEngine3RasterResourceEnvelope
    ) throws -> RawImage {
        let sourceOptions: CFDictionary = [
            kCGImageSourceShouldCache: false,
            kCGImageSourceShouldAllowFloat: false
        ] as CFDictionary
        guard let source = CGImageSourceCreateWithData(snapshot.encodedBytes as CFData, sourceOptions),
              CGImageSourceGetStatus(source) == .statusComplete,
              CGImageSourceGetCount(source) == 1
        else {
            throw GenerationEngine3ContractError.importFailure(
                .malformedSource,
                detail: "ImageIO could not establish one complete primary image."
            )
        }

        let expectedType: String = switch snapshot.container {
        case .png: UTType.png.identifier
        case .jpeg: UTType.jpeg.identifier
        }
        guard let detectedType = CGImageSourceGetType(source) as String?,
              detectedType == expectedType
        else {
            throw GenerationEngine3ContractError.importFailure(
                .unsupportedFormat,
                detail: "Encoded container does not match the validated PNG/JPEG reference."
            )
        }

        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = (properties[kCGImagePropertyPixelWidth] as? NSNumber)?.intValue,
              let height = (properties[kCGImagePropertyPixelHeight] as? NSNumber)?.intValue,
              width > 0,
              height > 0
        else {
            throw GenerationEngine3ContractError.importFailure(
                .invalidDimensions,
                detail: "Decoded source dimensions are missing or invalid."
            )
        }
        guard width <= resourceEnvelope.maximumWidth,
              height <= resourceEnvelope.maximumHeight
        else {
            throw GenerationEngine3ContractError.importFailure(
                .resourceLimitExceeded,
                detail: "Source dimensions exceed the supplied raster resource envelope."
            )
        }
        let pixelCount = try checkedProduct(
            width,
            height,
            reason: .invalidDimensions,
            detail: "Source pixel count overflowed."
        )
        guard pixelCount <= resourceEnvelope.maximumPixelCount else {
            throw GenerationEngine3ContractError.importFailure(
                .resourceLimitExceeded,
                detail: "Source pixel count exceeds the supplied raster resource envelope."
            )
        }

        let model = properties[kCGImagePropertyColorModel] as? String
        let isIndexed = (properties[kCGImagePropertyIsIndexed] as? NSNumber)?.boolValue ?? false
        let isFloat = (properties[kCGImagePropertyIsFloat] as? NSNumber)?.boolValue ?? false
        guard model == (kCGImagePropertyColorModelRGB as String), !isIndexed, !isFloat else {
            throw GenerationEngine3ContractError.importFailure(
                .unsupportedColourModel,
                detail: "Source must be finite integer RGB/RGBA, not grayscale, CMYK, indexed, float, or another model."
            )
        }

        let orientation = (properties[kCGImagePropertyOrientation] as? NSNumber)?.intValue ?? 1
        guard (1...8).contains(orientation) else {
            throw GenerationEngine3ContractError.importFailure(
                .malformedSource,
                detail: "Source orientation is unsupported or malformed."
            )
        }

        let metadataHasAlpha = (properties[kCGImagePropertyHasAlpha] as? NSNumber)?.boolValue ?? false
        guard metadataHasAlpha == containerMetadata.sourceHasAlpha else {
            throw GenerationEngine3ContractError.importFailure(
                .malformedSource,
                detail: "Container and ImageIO disagree about source alpha."
            )
        }

        let imageOptions: CFDictionary = [
            kCGImageSourceShouldCache: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceShouldAllowFloat: false
        ] as CFDictionary
        guard let image = CGImageSourceCreateImageAtIndex(source, 0, imageOptions),
              image.width == width,
              image.height == height,
              image.colorSpace?.model == .rgb,
              let providerData = image.dataProvider?.data as Data?
        else {
            throw GenerationEngine3ContractError.importFailure(
                .malformedSource,
                detail: "ImageIO could not expose a coherent source RGB sample buffer."
            )
        }

        // ImageIO may attach a named/default colour space to untagged sources.
        // That attachment is never profile evidence. For tagged sources, a silent
        // conversion into a different registered family is an authority conflict.
        try rejectSilentImageIOColourConversion(image: image, interpretation: interpretation)

        let layout = try componentLayout(for: image)
        let expectedStorage = try checkedProduct(
            image.bytesPerRow,
            image.height,
            reason: .invalidColourData,
            detail: "Decoded source storage byte count overflowed."
        )
        guard providerData.count >= expectedStorage else {
            throw GenerationEngine3ContractError.importFailure(
                .invalidColourData,
                detail: "Decoded source storage is shorter than its declared stride."
            )
        }

        return RawImage(
            image: image,
            bytes: providerData,
            sourceWidth: width,
            sourceHeight: height,
            orientation: orientation,
            hasAlpha: layout.alphaIndex != nil,
            isPremultiplied: layout.premultiplied,
            redIndex: layout.redIndex,
            greenIndex: layout.greenIndex,
            blueIndex: layout.blueIndex,
            alphaIndex: layout.alphaIndex,
            componentCount: layout.componentCount,
            bytesPerComponent: layout.bytesPerComponent,
            littleEndian16: layout.littleEndian16,
            reversesEightBitComponents: layout.reversesEightBitComponents
        )
    }

    private static func componentLayout(for image: CGImage) throws -> (
        redIndex: Int,
        greenIndex: Int,
        blueIndex: Int,
        alphaIndex: Int?,
        componentCount: Int,
        bytesPerComponent: Int,
        littleEndian16: Bool,
        reversesEightBitComponents: Bool,
        premultiplied: Bool
    ) {
        guard image.bitsPerComponent == 8 || image.bitsPerComponent == 16,
              image.bitsPerPixel % image.bitsPerComponent == 0
        else {
            throw GenerationEngine3ContractError.importFailure(
                .unsupportedColourModel,
                detail: "Decoded source must expose 8-bit or 16-bit integer components."
            )
        }
        let componentCount = image.bitsPerPixel / image.bitsPerComponent
        guard componentCount == 3 || componentCount == 4 else {
            throw GenerationEngine3ContractError.importFailure(
                .unsupportedColourModel,
                detail: "Decoded source must expose three RGB components and optional alpha/skip."
            )
        }

        let alphaInfo = image.alphaInfo
        let layout: (Int, Int, Int, Int?, Bool)
        switch alphaInfo {
        case .none:
            guard componentCount == 3 else {
                throw GenerationEngine3ContractError.importFailure(
                    .unsupportedColourModel,
                    detail: "Alpha-free RGB layout has an unexpected component count."
                )
            }
            layout = (0, 1, 2, nil, false)
        case .premultipliedLast:
            layout = (0, 1, 2, 3, true)
        case .last:
            layout = (0, 1, 2, 3, false)
        case .noneSkipLast:
            layout = (0, 1, 2, nil, false)
        case .premultipliedFirst:
            layout = (1, 2, 3, 0, true)
        case .first:
            layout = (1, 2, 3, 0, false)
        case .noneSkipFirst:
            layout = (1, 2, 3, nil, false)
        default:
            throw GenerationEngine3ContractError.importFailure(
                .unsupportedColourModel,
                detail: "Decoded source alpha layout is unsupported."
            )
        }

        let byteOrder = image.bitmapInfo.intersection(.byteOrderMask)
        let reversesEightBitComponents = image.bitsPerComponent == 8 && byteOrder == .byteOrder32Little
        let littleEndian16: Bool
        if image.bitsPerComponent == 16 {
            guard byteOrder == .byteOrder16Little || byteOrder == .byteOrder16Big else {
                throw GenerationEngine3ContractError.importFailure(
                    .unsupportedColourModel,
                    detail: "16-bit decoded source must declare explicit component byte order."
                )
            }
            littleEndian16 = byteOrder == .byteOrder16Little
        } else {
            guard byteOrder == [] || byteOrder == .byteOrder32Big || byteOrder == .byteOrder32Little else {
                throw GenerationEngine3ContractError.importFailure(
                    .unsupportedColourModel,
                    detail: "8-bit decoded source byte order is unsupported."
                )
            }
            littleEndian16 = false
        }

        return (
            layout.0,
            layout.1,
            layout.2,
            layout.3,
            componentCount,
            image.bitsPerComponent / 8,
            littleEndian16,
            reversesEightBitComponents,
            layout.4
        )
    }

    // MARK: - ImageIO colour-authority guard

    private static func rejectSilentImageIOColourConversion(
        image: CGImage,
        interpretation: GenerationEngine3SourceColourInterpretation
    ) throws {
        guard let colorSpace = image.colorSpace else {
            throw GenerationEngine3ContractError.importFailure(
                .colourConversionFailure,
                detail: "ImageIO exposed RGB samples without a colour space, so source encoding cannot be validated."
            )
        }

        let platformName = colorSpace.name as String?
        switch interpretation {
        case .untaggedSRGB:
            // Named/default sRGB attachment is allowed corroboration only.
            if let platformName,
               platformName != (CGColorSpace.sRGB as String),
               platformName != (CGColorSpace.displayP3 as String)
            {
                // Generic ICC/device spaces are acceptable only when no conversion
                // family claim conflicts with untagged-sRGB policy.
                break
            }
            if platformName == (CGColorSpace.displayP3 as String) {
                throw GenerationEngine3ContractError.importFailure(
                    .colourConversionFailure,
                    detail: "ImageIO attached Display P3 to an untagged source; refusing silent colour conversion."
                )
            }

        case .taggedSRGB:
            if platformName == (CGColorSpace.displayP3 as String) {
                throw GenerationEngine3ContractError.importFailure(
                    .colourConversionFailure,
                    detail: "ImageIO converted a tagged sRGB source into Display P3 before GE3 math."
                )
            }

        case .taggedDisplayP3:
            if platformName == (CGColorSpace.sRGB as String) {
                throw GenerationEngine3ContractError.importFailure(
                    .colourConversionFailure,
                    detail: "ImageIO converted a tagged Display P3 source into sRGB before GE3 math."
                )
            }
        }
    }

    // MARK: - Orientation

    private static func normalizedDimensions(
        width: Int,
        height: Int,
        orientation: Int
    ) -> (width: Int, height: Int) {
        (5...8).contains(orientation) ? (height, width) : (width, height)
    }

    private static func sourceCoordinate(
        destinationX x: Int,
        destinationY y: Int,
        sourceWidth width: Int,
        sourceHeight height: Int,
        orientation: Int
    ) -> (x: Int, y: Int) {
        switch orientation {
        case 2: (width - 1 - x, y)
        case 3: (width - 1 - x, height - 1 - y)
        case 4: (x, height - 1 - y)
        case 5: (y, x)
        case 6: (y, height - 1 - x)
        case 7: (width - 1 - y, height - 1 - x)
        case 8: (width - 1 - y, x)
        default: (x, y)
        }
    }

    // MARK: - Checked resources / provenance

    private static func checkedProduct(
        _ lhs: Int,
        _ rhs: Int,
        reason: GenerationEngine3ImportFailureReason,
        detail: String
    ) throws -> Int {
        let result = lhs.multipliedReportingOverflow(by: rhs)
        guard !result.overflow, result.partialValue >= 0 else {
            throw GenerationEngine3ContractError.importFailure(reason, detail: detail)
        }
        return result.partialValue
    }

    private static func checkedSum(
        _ values: [Int],
        reason: GenerationEngine3ImportFailureReason,
        detail: String
    ) throws -> Int {
        var total = 0
        for value in values {
            let result = total.addingReportingOverflow(value)
            guard !result.overflow, result.partialValue >= 0 else {
                throw GenerationEngine3ContractError.importFailure(reason, detail: detail)
            }
            total = result.partialValue
        }
        return total
    }

    private static var decoderImplementationIdentity: String {
        "imageio+\(ProcessInfo.processInfo.operatingSystemVersionString)+ge3-physical-raster-math-v1"
    }
}
