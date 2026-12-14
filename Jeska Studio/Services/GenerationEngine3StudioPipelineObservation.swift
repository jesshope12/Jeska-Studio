//
//  GenerationEngine3StudioPipelineObservation.swift
//  Jeska Studio
//
//  S1.1 — observational record of one Studio Engine 3 production run.
//
//  Records measurements from the existing GenerationEngine3StudioService
//  path. Does not choose algorithms, thresholds, or validation outcomes.
//

import CryptoKit
import Foundation

/// Authority and failure facts from one production-path run.
///
/// Stage timings are stored separately and are not part of equivalence.
nonisolated struct GenerationEngine3StudioPipelineRecord: Sendable, Equatable, Codable {
    var sourcePixelWidth: Int?
    var sourcePixelHeight: Int?
    var encodedByteCount: Int?
    var physicalRasterWidth: Int?
    var physicalRasterHeight: Int?
    var physicalRasterPixelCount: Int?
    var sourceColourInterpretation: String?
    var decoderImplementationIdentity: String?
    var paletteCount: Int?
    var regionCount: Int?
    /// Regions whose paint number is at least `firstPaintNumber` (1).
    /// `ge3.physical-regions.v1` assigns a paint number to every materialised
    /// region. This is that count, not a second paintability classifier.
    var paintableRegionCount: Int?
    var regionCoveredPixelCount: Int?
    var qualityCoveredPixelCount: Int?
    var geometryCount: Int?
    var geometryValidatedCount: Int?
    /// `valid` when every geometry is the validated contract record and the
    /// geometry count equals the region count. Otherwise `invalid` or unset.
    var geometryValidity: String?
    var annotationCount: Int?
    var annotationValidatedCount: Int?
    var annotationValidity: String?
    var qualityOutcome: String?
    var qualityFailureCount: Int?
    var qualityDiagnosticCount: Int?
    var qualityFailureTallies: [String] = []
    var qualityDiagnostics: [String] = []
    var publicationResult: String = "not reached"
    var exportAssemblyResult: String = "not reached"
    var geometryByteCount: Int?
    var previewByteCount: Int?
    var lineArtByteCount: Int?
    var rasterSHA256: String?
    var paletteSHA256: String?
    var regionLabelMapSHA256: String?
    var annotationSHA256: String?
    var failureStage: String?
    var failureDetail: String?

    var coverageNumerator: Int? {
        qualityCoveredPixelCount ?? regionCoveredPixelCount
    }

    var coverage: String? {
        guard let covered = coverageNumerator, let pixels = physicalRasterPixelCount, pixels > 0 else {
            return nil
        }
        return "\(covered)/\(pixels)"
    }
}

/// Mutable sink filled by `GenerationEngine3StudioService` when a caller asks
/// to observe a run. A nil sink leaves production decisions unchanged.
nonisolated final class GenerationEngine3StudioPipelineObservation: @unchecked Sendable {
    private(set) var record = GenerationEngine3StudioPipelineRecord()
    private(set) var stageNanoseconds: [String: UInt64] = [:]
    /// Stage names in the order `runStage` recorded them, including a stage that threw.
    private(set) var stageOrder: [String] = []

    func addNanoseconds(_ stage: String, _ nanoseconds: UInt64) {
        stageOrder.append(stage)
        stageNanoseconds[stage] = nanoseconds
    }

    func recordSource(width: Int, height: Int, encodedByteCount: Int) {
        record.sourcePixelWidth = width
        record.sourcePixelHeight = height
        record.encodedByteCount = encodedByteCount
    }

    func recordRaster(_ decoded: GenerationEngine3DecodedSourceAuthority) {
        record.physicalRasterWidth = decoded.raster.width
        record.physicalRasterHeight = decoded.raster.height
        record.physicalRasterPixelCount = decoded.raster.pixelCount
        record.decoderImplementationIdentity = decoded.decoderImplementationIdentity
        record.sourceColourInterpretation = Self.colourInterpretation(decoded.sourceColourInterpretation)
        record.rasterSHA256 = Self.digest { hasher in
            for pixel in decoded.raster.pixels {
                var bits = (
                    pixel.red.bitPattern,
                    pixel.green.bitPattern,
                    pixel.blue.bitPattern
                )
                withUnsafeBytes(of: &bits) { hasher.update(bufferPointer: $0) }
            }
        }
    }

    func recordPalette(_ palette: GenerationEngine3PhysicalPalette) {
        record.paletteCount = palette.colourCount
        record.paletteSHA256 = Self.digest { hasher in
            for colour in palette.colours {
                var paint = UInt64(bitPattern: Int64(colour.paintNumber))
                var samples = colour.sampleCount
                var bits = (
                    colour.rgb.red.bitPattern,
                    colour.rgb.green.bitPattern,
                    colour.rgb.blue.bitPattern
                )
                withUnsafeBytes(of: &paint) { hasher.update(bufferPointer: $0) }
                withUnsafeBytes(of: &samples) { hasher.update(bufferPointer: $0) }
                withUnsafeBytes(of: &bits) { hasher.update(bufferPointer: $0) }
            }
        }
    }

    func recordRegions(_ regions: GenerationEngine3PhysicalRegions) {
        record.regionCount = regions.regionCount
        var covered: UInt64 = 0
        var paintable = 0
        for region in regions.regions {
            covered &+= region.pixelCount
            if region.paintNumber >= GenerationEngine3PhysicalPalettePolicy.firstPaintNumber {
                paintable += 1
            }
        }
        record.paintableRegionCount = paintable
        record.regionCoveredPixelCount = Int(exactly: covered)
        record.regionLabelMapSHA256 = Self.digest { hasher in
            let labels = regions.labelMap.rowMajorLabels
            labels.withUnsafeBytes { hasher.update(bufferPointer: $0) }
        }
    }

    func recordGeometry(
        _ geometries: GenerationEngine3PhysicalGeometries,
        regionCount: Int
    ) {
        let validated = geometries.geometries.filter { $0.validity == .validated }.count
        record.geometryCount = geometries.geometries.count
        record.geometryValidatedCount = validated
        record.geometryValidity =
            validated == geometries.geometries.count && geometries.geometries.count == regionCount
            ? "valid"
            : "invalid"
    }

    func recordAnnotations(
        _ annotations: GenerationEngine3PhysicalAnnotations,
        regionCount: Int
    ) {
        let validated = annotations.annotations.filter { $0.validity == .validated }.count
        record.annotationCount = annotations.annotationCount
        record.annotationValidatedCount = validated
        record.annotationValidity =
            validated == annotations.annotations.count && annotations.annotationCount == regionCount
            ? "valid"
            : "invalid"
        record.annotationSHA256 = Self.digest { hasher in
            for annotation in annotations.annotations {
                var label = annotation.regionLabel
                var paint = UInt64(bitPattern: Int64(annotation.paintNumber))
                var x = annotation.position.x.bitPattern
                var y = annotation.position.y.bitPattern
                var valid: UInt8 = annotation.validity == .validated ? 1 : 0
                withUnsafeBytes(of: &label) { hasher.update(bufferPointer: $0) }
                withUnsafeBytes(of: &paint) { hasher.update(bufferPointer: $0) }
                withUnsafeBytes(of: &x) { hasher.update(bufferPointer: $0) }
                withUnsafeBytes(of: &y) { hasher.update(bufferPointer: $0) }
                withUnsafeBytes(of: &valid) { hasher.update(bufferPointer: $0) }
            }
        }
    }

    func recordQuality(_ quality: GenerationEngine3PhysicalQualityValidationResult) {
        record.qualityOutcome = quality.outcome.rawValue
        record.qualityFailureCount = quality.measurements.failureCount
        record.qualityDiagnosticCount = quality.measurements.diagnosticCount
        record.qualityCoveredPixelCount = quality.measurements.coveredPixelCount
        record.qualityFailureTallies = quality.failureTallies
            .map { "\($0.reason.rawValue)=\($0.count)" }
            .sorted()
        record.qualityDiagnostics = quality.failures.map { diagnostic in
            let pixel = diagnostic.pixelIndex.map(String.init) ?? "-"
            let expected = diagnostic.expected ?? "-"
            let actual = diagnostic.actual ?? "-"
            return "\(diagnostic.layer.rawValue) \(diagnostic.reason.rawValue) pixel=\(pixel) expected=\(expected) actual=\(actual)"
        }
    }

    func recordPublication(_ contract: GenerationEngine3PublicationExportContract) {
        let state = contract.publication.publicationState.rawValue
        record.publicationResult = contract.isExportEligible
            ? "admitted:\(state)"
            : "rejected:\(state)"
    }

    func recordExportAssembly(_ contents: JeskaPackageContents) {
        record.exportAssemblyResult = "assembled"
        record.geometryByteCount = contents.geometryData.count
        record.previewByteCount = contents.previewData.count
        record.lineArtByteCount = contents.lineArtData.count
    }

    func recordFailure(stage: String, error: Error) {
        record.failureStage = stage
        let detail = (error as? LocalizedError)?.errorDescription ?? String(describing: error)
        if detail.count > 4_000 {
            record.failureDetail = String(detail.prefix(4_000)) + "…"
        } else {
            record.failureDetail = detail
        }
    }

    private static func colourInterpretation(
        _ interpretation: GenerationEngine3SourceColourInterpretation
    ) -> String {
        switch interpretation {
        case .untaggedSRGB:
            return "untaggedSRGB"
        case .taggedSRGB(let profileSHA256):
            return "taggedSRGB:\(profileSHA256)"
        case .taggedDisplayP3(let profileSHA256):
            return "taggedDisplayP3:\(profileSHA256)"
        }
    }

    private static func digest(_ update: (inout SHA256) -> Void) -> String {
        var hasher = SHA256()
        update(&hasher)
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }
}
