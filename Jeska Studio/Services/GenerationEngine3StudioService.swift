//
//  GenerationEngine3StudioService.swift
//  Jeska Studio
//
//  S1.0 — Studio integration adapter for Generation Engine 3.
//
//  Orchestrates the existing E3.64–E3.71 production APIs. Does not implement
//  palette, segmentation, geometry, annotation, quality, Publication, or
//  export encoding, and does not modify Engine 3.
//

import CoreGraphics
import Foundation
import ImageIO

/// Studio-facing product of one Generation Engine 3 run.
nonisolated struct GenerationEngine3StudioGenerationResult: Sendable {
    let packageContents: JeskaPackageContents
    let runtimeAssets: ArtworkRuntimeAssets
    let previewImage: CGImage
    let physicalColourCount: Int
    let physicalRegionCount: Int
    let publicationExportContract: GenerationEngine3PublicationExportContract
    /// Immutable Visual Analysis measurements of the admitted decoded source.
    /// Retained for later typed consumption. Palette, regions, evidence, and
    /// export do not read this value in the current production path.
    let rasterMeasurements: GenerationEngine3RasterMeasurements
    /// Immutable unified OKLab perceptual measurements of the admitted decoded
    /// source. Retained for later typed consumption. Palette, regions, evidence,
    /// geometry, annotations, quality, publication, preview and export do not
    /// read this value in the current production path.
    let perceptualMeasurements: GenerationEngine3OKLabPerceptualMeasurements
}

/// Studio-side integration failure that is not an Engine 3 domain decision.
nonisolated enum GenerationEngine3StudioServiceError: Error, LocalizedError {
    case missingSourceFile

    var errorDescription: String? {
        switch self {
        case .missingSourceFile:
            "Engine 3 generation requires the original imported source file."
        }
    }
}

/// Studio generation adapter for Generation Engine 3.
///
/// Constructed identities are derived from the Studio artwork identifier and
/// the admitted source. They are not timestamps or unrelated per-stage UUIDs.
nonisolated protocol GenerationEngine3StudioGenerating: Sendable {
    func generate(
        sourceURL: URL,
        artworkIdentifier: String,
        artworkTitle: String
    ) throws -> GenerationEngine3StudioGenerationResult
}

nonisolated struct GenerationEngine3StudioService: GenerationEngine3StudioGenerating {
    func generate(
        sourceURL: URL,
        artworkIdentifier: String,
        artworkTitle: String
    ) throws -> GenerationEngine3StudioGenerationResult {
        try generate(
            sourceURL: sourceURL,
            artworkIdentifier: artworkIdentifier,
            artworkTitle: artworkTitle,
            observation: nil
        )
    }

    /// Same production path as `generate`. `observation` records stage facts
    /// and does not change admission, materialisation, validation, or export.
    func generate(
        sourceURL: URL,
        artworkIdentifier: String,
        artworkTitle: String,
        observation: GenerationEngine3StudioPipelineObservation?
    ) throws -> GenerationEngine3StudioGenerationResult {
        GenerationEngine3StudioStageLog.start()

        let admitted = try runStage("source admission", observation: observation) {
            let sourceReference = try GenerationEngine3SourceReference(localFileURL: sourceURL)
            let descriptor = GenerationEngine3SourceDescriptor(sourceReference: sourceReference)
            let identities = StudioIdentities.make(
                artworkIdentifier: artworkIdentifier,
                sourceIdentity: descriptor.derivedSourceIdentity
            )
            let sourceGuard = try StudioDevelopmentSafetyGuard.make(
                from: sourceReference
            )
            observation?.recordSource(
                width: sourceGuard.sourcePixelWidth,
                height: sourceGuard.sourcePixelHeight,
                encodedByteCount: sourceGuard.encodedByteCount
            )
            let developmentSafetyGuard = sourceGuard.envelope

            var physicalRun = identities.makeSourcedRun()
            var diagnostics = GenerationEngine3DiagnosticCollector(
                runIdentity: physicalRun.runIdentity
            )
            let admissionResult = try GenerationEngine3SourceAdmission.admit(
                descriptor: descriptor,
                into: &physicalRun,
                diagnostics: &diagnostics
            )
            guard let admittedRecord = admissionResult.record else {
                throw admissionResult.error ?? GenerationEngine3ContractError(
                    domain: .import,
                    kind: .admissionRejected,
                    detail: "Engine 3 source admission failed closed."
                )
            }
            guard admittedRecord.sourceIdentity == identities.source else {
                throw GenerationEngine3ContractError(
                    domain: .import,
                    kind: .ownershipViolation,
                    detail: "Admitted Source Identity does not match the Studio Engine 3 source identity."
                )
            }
            return (
                sourceReference,
                descriptor,
                identities,
                developmentSafetyGuard,
                admittedRecord
            )
        }
        let sourceReference = admitted.0
        let descriptor = admitted.1
        let identities = admitted.2
        let developmentSafetyGuard = admitted.3
        let admittedRecord = admitted.4

        let decoded = try runStage("raster", observation: observation) {
            let provider = try GenerationEngine3RasterSourceProvider(admittedRecord: admittedRecord)
            let decodedSource = try GenerationEngine3DecodedSourceFactory.makeAuthority(
                admittedRecord: admittedRecord,
                provider: provider,
                sourceReference: sourceReference,
                resourceEnvelope: developmentSafetyGuard
            )
            observation?.recordRaster(decodedSource)
            return (provider, decodedSource)
        }
        let provider = decoded.0
        let decodedSource = decoded.1

        let rasterMeasurements = try runStage("rasterMeasurement", observation: observation) {
            let measurements = try GenerationEngine3RasterMeasurementPass.measure(
                decodedSource: decodedSource,
                runIdentity: identities.run,
                configurationIdentity: identities.configuration,
                passIdentity: identities.rasterMeasurementPass
            )
            try measurements.validate(against: decodedSource)
            return measurements
        }

        let perceptualMeasurements = try runStage("oklabPerceptualMeasurement", observation: observation) {
            let measurements = try GenerationEngine3OKLabPerceptualMeasurementPass.measure(
                decodedSource: decodedSource,
                runIdentity: identities.run,
                configurationIdentity: identities.configuration,
                oklabPassIdentity: identities.oklabRasterMeasurementPass,
                differencePassIdentity: identities.oklabDifferenceMeasurementPass
            )
            try measurements.validate(against: decodedSource)
            return measurements
        }

        let palette = try runStage("palette", observation: observation) {
            let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
                from: decodedSource,
                runIdentity: identities.run,
                configurationIdentity: identities.configuration,
                passIdentity: identities.palettePass
            )
            observation?.recordPalette(palette)
            return palette
        }
        GenerationEngine3StudioStageLog.regionNote(
            "input | width=\(decodedSource.raster.width) height=\(decodedSource.raster.height) pixels=\(decodedSource.raster.pixelCount) paletteSize=\(palette.colourCount)"
        )
        let validatedRegions = try runStage("regions", observation: observation) {
            let validatedRegions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
                from: decodedSource,
                physicalPalette: palette,
                runIdentity: identities.run,
                configurationIdentity: identities.configuration,
                passIdentity: identities.regionPass
            )
            observation?.recordRegions(validatedRegions.regions)
            return validatedRegions
        }
        let regions = validatedRegions.regions
        let citationIndex = try runStage("colourCitations", observation: observation) {
            try GenerationEngine3PhysicalColourCitationBuilder.build(
                palette: palette,
                regions: regions
            )
        }
        let colourAddressedEvidence = try runStage("colourAddressedEvidence", observation: observation) {
            let context = GenerationEngine3ColourAddressedEvidenceContext(
                analysisPassIdentity: identities.colourAddressedAnalysisPass,
                sourceIdentity: palette.rasterBinding.sourceIdentity,
                runIdentity: palette.runIdentity,
                configurationIdentity: palette.configurationIdentity,
                palettePassIdentity: palette.passIdentity,
                regionPassIdentity: regions.passIdentity
            )
            return try GenerationEngine3ColourAddressedEvidenceBuilder.build(
                records: [],
                context: context,
                raster: decodedSource.raster,
                palette: palette,
                regions: regions,
                citationIndex: citationIndex
            )
        }
        let geometries = try runStage("geometry", observation: observation) {
            let geometries = try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                from: validatedRegions,
                decodedSource: decodedSource,
                physicalPalette: palette,
                runIdentity: identities.run,
                configurationIdentity: identities.configuration,
                passIdentity: identities.geometryPass
            )
            observation?.recordGeometry(geometries, regionCount: regions.regionCount)
            return geometries
        }
        let annotations = try runStage("annotations", observation: observation) {
            let annotations = try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                from: regions,
                physicalGeometries: geometries,
                decodedSource: decodedSource,
                physicalPalette: palette,
                runIdentity: identities.run,
                configurationIdentity: identities.configuration,
                passIdentity: identities.annotationPass
            )
            observation?.recordAnnotations(annotations, regionCount: regions.regionCount)
            return annotations
        }
        let quality = try runStage("quality", observation: observation) {
            let quality = GenerationEngine3PhysicalQualityValidator.validate(
                decodedSource: decodedSource,
                physicalPalette: palette,
                physicalRegions: regions,
                physicalGeometries: geometries,
                physicalAnnotations: annotations,
                runIdentity: identities.run,
                configurationIdentity: identities.configuration,
                passIdentity: identities.qualityPass
            )
            observation?.recordQuality(quality)
            guard quality.outcome == .valid else {
                throw GenerationEngine3ContractError.physicalQualityFailure(
                    .invalidPhysicalArtwork,
                    detail: "Engine 3 physical quality validation did not pass. Publication is not admitted."
                )
            }
            return quality
        }

        let composition = try runStage("publication", observation: observation) {
            let physicalPublication = GenerationEngine3PhysicalPublicationRequest(
                decodedSource: decodedSource,
                physicalPalette: palette,
                physicalRegions: regions,
                physicalGeometries: geometries,
                physicalAnnotations: annotations,
                physicalQuality: quality,
                publicationPassIdentity: identities.passIdentities.publication
            )

            // Composer performs its own Import admission and requires a sourced run
            // VALUE. Identities are shared; this is not a second unrelated run.
            let composition = try GenerationEngine3RuntimeComposer.compose(
                descriptor: descriptor,
                provider: provider,
                run: identities.makeSourcedRun(),
                passIdentities: identities.passIdentities,
                physicalPublication: physicalPublication,
                colourAddressedEvidence: colourAddressedEvidence
            )
            observation?.recordPublication(composition.publicationExportContract)
            return composition
        }

        let assembled = try runStage("export", observation: observation) {
            let preview = try GenerationEngine3StudioPreviewRenderer.render(
                palette: palette,
                regions: regions,
                annotations: annotations
            )
            let presentation = GenerationEngine3PhysicalExportPresentation(
                previewData: preview.previewData,
                lineArtData: preview.lineArtData,
                artworkTitle: artworkTitle
            )
            let assembled = try GenerationEngine3PhysicalExport.assemble(
                contract: composition.publicationExportContract,
                presentation: presentation
            )
            let runtimeAssets = try GenerationEngine3ArtworkRuntimeMapper.map(assembled.contents)
            observation?.recordExportAssembly(assembled.contents)
            return (preview, assembled, runtimeAssets)
        }
        let preview = assembled.0
        let assembledPackage = assembled.1
        let runtimeAssets = assembled.2

        return GenerationEngine3StudioGenerationResult(
            packageContents: assembledPackage.contents,
            runtimeAssets: runtimeAssets,
            previewImage: preview.previewImage,
            physicalColourCount: palette.colourCount,
            physicalRegionCount: regions.regionCount,
            publicationExportContract: composition.publicationExportContract,
            rasterMeasurements: rasterMeasurements,
            perceptualMeasurements: perceptualMeasurements
        )
    }

    private func runStage<T>(
        _ name: String,
        observation: GenerationEngine3StudioPipelineObservation?,
        _ body: () throws -> T
    ) throws -> T {
        let started = DispatchTime.now().uptimeNanoseconds
        do {
            let value = try GenerationEngine3StudioStageLog.stage(name, body)
            observation?.addNanoseconds(name, DispatchTime.now().uptimeNanoseconds &- started)
            return value
        } catch {
            observation?.addNanoseconds(name, DispatchTime.now().uptimeNanoseconds &- started)
            observation?.recordFailure(stage: name, error: error)
            throw error
        }
    }
}

extension GenerationEngine3ContractError: LocalizedError {
    var errorDescription: String? { detail }
}

// MARK: - Identities

private struct StudioIdentities: Sendable {
    let artwork: GenerationEngine3ArtworkIdentity
    let run: GenerationEngine3RunIdentity
    let configuration: GenerationEngine3ConfigurationIdentity
    let posture: GenerationEngine3EnginePostureIdentity
    let source: GenerationEngine3SourceIdentity
    let passIdentities: GenerationEngine3RuntimePassIdentities
    let rasterMeasurementPass: GenerationEngine3RasterMeasurementPassIdentity
    let oklabRasterMeasurementPass: GenerationEngine3OKLabRasterMeasurementPassIdentity
    let oklabDifferenceMeasurementPass: GenerationEngine3OKLabDifferenceMeasurementPassIdentity
    let palettePass: GenerationEngine3PhysicalPalettePassIdentity
    let regionPass: GenerationEngine3PhysicalRegionPassIdentity
    let colourAddressedAnalysisPass: GenerationEngine3ColourAddressedAnalysisPassIdentity
    let geometryPass: GenerationEngine3PhysicalGeometryPassIdentity
    let annotationPass: GenerationEngine3PhysicalAnnotationPassIdentity
    let qualityPass: GenerationEngine3PhysicalQualityPassIdentity

    static func make(
        artworkIdentifier: String,
        sourceIdentity: GenerationEngine3SourceIdentity
    ) -> StudioIdentities {
        let token = artworkIdentifier
        return StudioIdentities(
            artwork: GenerationEngine3ArtworkIdentity(token),
            run: GenerationEngine3RunIdentity("studio-v3-run:\(token)"),
            configuration: GenerationEngine3ConfigurationIdentity("studio-v3-configuration"),
            posture: GenerationEngine3EnginePostureIdentity("studio-generation-engine-3"),
            source: sourceIdentity,
            passIdentities: GenerationEngine3RuntimePassIdentities(
                observation: GenerationEngine3ObservationPassIdentity("studio-v3-observe:\(token)"),
                visualEvidence: GenerationEngine3VisualEvidencePassIdentity(
                    "studio-v3-visual:\(token)"
                ),
                artisticInterpretation: GenerationEngine3ArtisticInterpretationPassIdentity(
                    "studio-v3-interpret:\(token)"
                ),
                artworkPlanning: GenerationEngine3ArtworkPlanningPassIdentity(
                    "studio-v3-plan:\(token)"
                ),
                artworkAuthoring: GenerationEngine3ArtworkAuthoringPassIdentity(
                    "studio-v3-author:\(token)"
                ),
                regionConstruction: GenerationEngine3RegionConstructionPassIdentity(
                    "studio-v3-construct:\(token)"
                ),
                geometryRefinement: GenerationEngine3GeometryRefinementPassIdentity(
                    "studio-v3-refine:\(token)"
                ),
                paintabilityEvaluation: GenerationEngine3PaintabilityEvaluationPassIdentity(
                    "studio-v3-evaluate:\(token)"
                ),
                qualityValidation: GenerationEngine3QualityValidationPassIdentity(
                    "studio-v3-validate:\(token)"
                ),
                annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
                    "studio-v3-annotate:\(token)"
                ),
                publication: GenerationEngine3PublicationPassIdentity("studio-v3-publish:\(token)")
            ),
            rasterMeasurementPass: GenerationEngine3RasterMeasurementPassIdentity(
                "studio-v3-raster-measurement:\(token)"
            ),
            oklabRasterMeasurementPass: GenerationEngine3OKLabRasterMeasurementPassIdentity(
                "studio-v3-oklab-raster:\(token)"
            ),
            oklabDifferenceMeasurementPass: GenerationEngine3OKLabDifferenceMeasurementPassIdentity(
                "studio-v3-oklab-difference:\(token)"
            ),
            palettePass: GenerationEngine3PhysicalPalettePassIdentity(
                "studio-v3-physical-palette:\(token)"
            ),
            regionPass: GenerationEngine3PhysicalRegionPassIdentity(
                "studio-v3-physical-region:\(token)"
            ),
            colourAddressedAnalysisPass: GenerationEngine3ColourAddressedAnalysisPassIdentity(
                "studio-v3-colour-addressed:\(token)"
            ),
            geometryPass: GenerationEngine3PhysicalGeometryPassIdentity(
                "studio-v3-physical-geometry:\(token)"
            ),
            annotationPass: GenerationEngine3PhysicalAnnotationPassIdentity(
                "studio-v3-physical-annotation:\(token)"
            ),
            qualityPass: GenerationEngine3PhysicalQualityPassIdentity(
                "studio-v3-physical-quality:\(token)"
            )
        )
    }

    func makeSourcedRun() -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: run,
            configuration: GenerationEngine3RunConfiguration(identity: configuration),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: artwork,
                enginePostureIdentity: posture
            )
        )
    }
}

// MARK: - Development safety guard

/// Per-source decode bound constructed from the imported file.
///
/// DEVELOPMENT SAFETY GUARD — NOT A PRODUCTION LIMIT.
///
/// There is currently no approved production raster envelope. This guard is
/// not a product limit, not production validation, and not a copy of the
/// Engine 3 test-only `developmentEnvelope()`. Bounds are derived from the
/// actual imported source using the same URL/ImageIO keys Engine 3 uses.
private nonisolated struct StudioDevelopmentSourceGuard {
    let envelope: GenerationEngine3RasterResourceEnvelope
    let sourcePixelWidth: Int
    let sourcePixelHeight: Int
    let encodedByteCount: Int
}

private nonisolated enum StudioDevelopmentSafetyGuard {
    static func make(
        from sourceReference: GenerationEngine3SourceReference
    ) throws -> StudioDevelopmentSourceGuard {
        let encodedByteCount = try encodedByteCount(at: sourceReference.url)
        let dimensions = try imageIODimensions(at: sourceReference.url)
        let pixelCount = try checkedProduct(
            dimensions.width,
            dimensions.height,
            detail: "Source pixel count overflowed while constructing the development safety guard."
        )
        let canonicalRasterBytes = try checkedProduct(
            pixelCount,
            3 * MemoryLayout<Float>.size,
            detail: "Canonical Float32 raster byte count overflowed while constructing the development safety guard."
        )

        // Smallest defensible working-byte bound from information Studio can
        // observe without performing Engine 3 decode:
        //   encoded snapshot
        // + worst-case ImageIO 16-bit RGBA storage with 64-byte row alignment
        // + linear conversion buffer (4 × Double per pixel, matching Engine 3)
        // + canonical Float32 RGB raster (3 × Float per pixel)
        let alignedRowBytes = aligned(
            dimensions.width * 8,
            to: 64
        )
        let decodedStorageBytes = try checkedProduct(
            alignedRowBytes,
            dimensions.height,
            detail: "Decoded storage estimate overflowed while constructing the development safety guard."
        )
        let linearBytes = try checkedProduct(
            pixelCount,
            MemoryLayout<Double>.size * 4,
            detail: "Linear conversion buffer estimate overflowed while constructing the development safety guard."
        )
        let maximumWorkingBytes = try checkedSum(
            [
                encodedByteCount,
                decodedStorageBytes,
                linearBytes,
                canonicalRasterBytes
            ],
            detail: "Working-byte estimate overflowed while constructing the development safety guard."
        )

        let envelope = try GenerationEngine3RasterResourceEnvelope(
            maximumEncodedBytes: encodedByteCount,
            maximumWidth: dimensions.width,
            maximumHeight: dimensions.height,
            maximumPixelCount: pixelCount,
            maximumCanonicalRasterBytes: canonicalRasterBytes,
            maximumWorkingBytes: maximumWorkingBytes
        )
        return StudioDevelopmentSourceGuard(
            envelope: envelope,
            sourcePixelWidth: dimensions.width,
            sourcePixelHeight: dimensions.height,
            encodedByteCount: encodedByteCount
        )
    }

    /// Same encoded-byte source Engine 3 snapshot acquisition uses (`fileSizeKey`).
    private static func encodedByteCount(at url: URL) throws -> Int {
        let values: URLResourceValues
        do {
            values = try url.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey])
        } catch {
            throw GenerationEngine3ContractError.importFailure(
                .sourceSnapshotFailure,
                detail: "Studio could not read encoded source size for the development safety guard."
            )
        }
        guard values.isRegularFile == true, let fileSize = values.fileSize, fileSize > 0 else {
            throw GenerationEngine3ContractError.importFailure(
                .sourceSnapshotFailure,
                detail: "Studio development safety guard requires a non-empty regular source file."
            )
        }
        return fileSize
    }

    /// Same ImageIO dimension keys Engine 3 raster interpretation uses.
    private static func imageIODimensions(
        at url: URL
    ) throws -> (width: Int, height: Int) {
        let options: CFDictionary = [
            kCGImageSourceShouldCache: false,
            kCGImageSourceShouldAllowFloat: false
        ] as CFDictionary
        guard let source = CGImageSourceCreateWithURL(url as CFURL, options),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = (properties[kCGImagePropertyPixelWidth] as? NSNumber)?.intValue,
              let height = (properties[kCGImagePropertyPixelHeight] as? NSNumber)?.intValue,
              width > 0,
              height > 0
        else {
            throw GenerationEngine3ContractError.importFailure(
                .invalidDimensions,
                detail: "Studio could not read ImageIO pixel width/height for the development safety guard."
            )
        }
        let orientation = (properties[kCGImagePropertyOrientation] as? NSNumber)?.intValue ?? 1
        guard (1...8).contains(orientation) else {
            throw GenerationEngine3ContractError.importFailure(
                .malformedSource,
                detail: "Source orientation is unsupported or malformed."
            )
        }
        // Envelope width/height are the ImageIO pixel dimensions Engine 3 checks
        // before orientation normalisation. Do not swap here.
        return (width, height)
    }

    private static func aligned(_ value: Int, to alignment: Int) -> Int {
        let remainder = value % alignment
        return remainder == 0 ? value : value + (alignment - remainder)
    }

    private static func checkedProduct(_ lhs: Int, _ rhs: Int, detail: String) throws -> Int {
        let result = lhs.multipliedReportingOverflow(by: rhs)
        guard !result.overflow, result.partialValue > 0 else {
            throw GenerationEngine3ContractError.importFailure(
                .resourceLimitExceeded,
                detail: detail
            )
        }
        return result.partialValue
    }

    private static func checkedSum(_ values: [Int], detail: String) throws -> Int {
        var total = 0
        for value in values {
            let result = total.addingReportingOverflow(value)
            guard !result.overflow, result.partialValue > 0 else {
                throw GenerationEngine3ContractError.importFailure(
                    .resourceLimitExceeded,
                    detail: detail
                )
            }
            total = result.partialValue
        }
        return total
    }
}

// MARK: - DEBUG stage logging

/// Studio-only diagnostics around existing Engine 3 production calls.
/// Does not change algorithms, timings, or Engine 3 behaviour.
nonisolated enum GenerationEngine3StudioStageLog {
    static func start() {
        #if DEBUG
        emit("START | mainThread=\(Thread.isMainThread)")
        #endif
    }

    static func complete() {
        #if DEBUG
        emit("COMPLETE | mainThread=\(Thread.isMainThread)")
        #endif
    }

    static func stage<T>(_ name: String, _ work: () throws -> T) rethrows -> T {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        emit("BEGIN \(name) | mainThread=\(Thread.isMainThread)")
        do {
            let value = try work()
            emit("END \(name) | \(formatMilliseconds(since: started))")
            return value
        } catch {
            emit("FAIL \(name) | \(formatMilliseconds(since: started)) | \(error)")
            throw error
        }
        #else
        return try work()
        #endif
    }

    /// DEBUG-only compose() substage timing. Does not change Engine 3 behaviour.
    static func publicationSubstage<T>(_ name: String, _ work: () throws -> T) rethrows -> T {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        emit("BEGIN publication.\(name)")
        do {
            let value = try work()
            emit("END publication.\(name) | \(formatMilliseconds(since: started))")
            return value
        } catch {
            emit("FAIL publication.\(name) | \(formatMilliseconds(since: started)) | \(error)")
            throw error
        }
        #else
        return try work()
        #endif
    }

    /// DEBUG-only cardinality / probe note. Does not change Engine 3 behaviour.
    static func publicationNote(_ name: String, _ detail: String) {
        #if DEBUG
        emit("NOTE publication.\(name) | \(detail)")
        #endif
    }

    /// DEBUG-only Physical Region Materialization substage timing.
    /// Does not change Engine 3 behaviour.
    static func regionSubstage<T>(_ name: String, _ work: () throws -> T) rethrows -> T {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        emit("BEGIN regions.\(name)")
        do {
            let value = try work()
            emit("END regions.\(name) | \(formatMilliseconds(since: started))")
            return value
        } catch {
            emit("FAIL regions.\(name) | \(formatMilliseconds(since: started)) | \(error)")
            throw error
        }
        #else
        return try work()
        #endif
    }

    /// DEBUG-only Physical Region cardinality / probe note.
    /// Does not change Engine 3 behaviour.
    static func regionNote(_ detail: String) {
        #if DEBUG
        emit("NOTE regions.\(detail)")
        #endif
    }

    /// DEBUG-only Physical Geometry Materialization substage timing.
    /// Does not change Engine 3 behaviour.
    static func geometrySubstage<T>(_ name: String, _ work: () throws -> T) rethrows -> T {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        emit("BEGIN geometry.\(name)")
        do {
            let value = try work()
            emit("END geometry.\(name) | \(formatMilliseconds(since: started))")
            return value
        } catch {
            emit("FAIL geometry.\(name) | \(formatMilliseconds(since: started)) | \(error)")
            throw error
        }
        #else
        return try work()
        #endif
    }

    /// DEBUG-only Physical Geometry cardinality / probe note.
    /// Does not change Engine 3 behaviour.
    static func geometryNote(_ detail: String) {
        #if DEBUG
        emit("NOTE geometry.\(detail)")
        #endif
    }

    static func stageAsync<T>(
        _ name: String,
        _ work: () async throws -> T
    ) async rethrows -> T {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        emit("BEGIN \(name) | mainThread=\(Thread.isMainThread)")
        do {
            let value = try await work()
            emit("END \(name) | \(formatMilliseconds(since: started))")
            return value
        } catch {
            emit("FAIL \(name) | \(formatMilliseconds(since: started)) | \(error)")
            throw error
        }
        #else
        return try await work()
        #endif
    }

    #if DEBUG
    private static func formatMilliseconds(since started: CFAbsoluteTime) -> String {
        String(format: "%.0fms", (CFAbsoluteTimeGetCurrent() - started) * 1000)
    }

    private static func emit(_ message: String) {
        fputs("[GenerationEngine3] \(message)\n", stderr)
        fflush(stderr)
    }
    #endif
}
