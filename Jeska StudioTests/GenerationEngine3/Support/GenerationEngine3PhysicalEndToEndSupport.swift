//
//  GenerationEngine3PhysicalEndToEndSupport.swift
//  Jeska StudioTests
//
//  Test-oriented composition of the existing E3.64–E3.71 production APIs.
//  This is not a second Generation Engine 3 pipeline owner.
//

import Foundation
@testable import Jeska_Studio

enum GenerationEngine3PhysicalEndToEndSupport {
    private typealias RasterSupport = GenerationEngine3PhysicalRasterTestSupport

    static let fixtureWidth = 5
    static let fixtureHeight = 5

    static let previewBytes = Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
    static let lineArtBytes = Data([0x89, 0x50, 0x4E, 0x47, 0x0A, 0x0D])

    /// Row-major RGB triples for the complete physical fixture.
    ///
    /// ```
    /// R R R G Y
    /// R B R G Y
    /// R R R G W
    /// G G G G W
    /// Y Y Y Y Y
    /// ```
    ///
    /// Exercises multiple palette colours, disconnected same-colour regions,
    /// an L-shaped concave region, a region with a hole, numeric annotations,
    /// and complete coverage.
    static let fixtureRGB: [(UInt8, UInt8, UInt8)] = [
        Channel.red, Channel.red, Channel.red, Channel.green, Channel.yellow,
        Channel.red, Channel.blue, Channel.red, Channel.green, Channel.yellow,
        Channel.red, Channel.red, Channel.red, Channel.green, Channel.white,
        Channel.green, Channel.green, Channel.green, Channel.green, Channel.white,
        Channel.yellow, Channel.yellow, Channel.yellow, Channel.yellow, Channel.yellow,
    ]

    enum Channel {
        static let red: (UInt8, UInt8, UInt8) = (255, 0, 0)
        static let blue: (UInt8, UInt8, UInt8) = (0, 0, 255)
        static let green: (UInt8, UInt8, UInt8) = (0, 255, 0)
        static let yellow: (UInt8, UInt8, UInt8) = (255, 255, 0)
        static let white: (UInt8, UInt8, UInt8) = (255, 255, 255)
    }

    struct Identities {
        let run: GenerationEngine3RunIdentity
        let configuration: GenerationEngine3ConfigurationIdentity
        let artwork: GenerationEngine3ArtworkIdentity
        let palette: GenerationEngine3PhysicalPalettePassIdentity
        let region: GenerationEngine3PhysicalRegionPassIdentity
        let geometry: GenerationEngine3PhysicalGeometryPassIdentity
        let annotation: GenerationEngine3PhysicalAnnotationPassIdentity
        let quality: GenerationEngine3PhysicalQualityPassIdentity
        let publication: GenerationEngine3PublicationPassIdentity

        static let e372 = Identities(
            run: GenerationEngine3RunIdentity("run-physical-e3-72"),
            configuration: GenerationEngine3ConfigurationIdentity("config-physical-e3-72"),
            artwork: GenerationEngine3ArtworkIdentity("artwork-physical-e3-72"),
            palette: GenerationEngine3PhysicalPalettePassIdentity("pass-physical-palette-e3-72"),
            region: GenerationEngine3PhysicalRegionPassIdentity("pass-physical-region-e3-72"),
            geometry: GenerationEngine3PhysicalGeometryPassIdentity("pass-physical-geometry-e3-72"),
            annotation: GenerationEngine3PhysicalAnnotationPassIdentity("pass-physical-annotation-e3-72"),
            quality: GenerationEngine3PhysicalQualityPassIdentity("pass-physical-quality-e3-72"),
            publication: GenerationEngine3PublicationPassIdentity("publication-physical-e3-72")
        )
    }

    struct Timings: Sendable {
        var rasterNanoseconds: UInt64 = 0
        var paletteNanoseconds: UInt64 = 0
        var regionsNanoseconds: UInt64 = 0
        var geometryNanoseconds: UInt64 = 0
        var annotationNanoseconds: UInt64 = 0
        var qualityNanoseconds: UInt64 = 0
        var publicationNanoseconds: UInt64 = 0
        var exportNanoseconds: UInt64 = 0
        var totalNanoseconds: UInt64 = 0
    }

    struct PhysicalChain {
        let decodedSource: GenerationEngine3DecodedSourceAuthority
        let palette: GenerationEngine3PhysicalPalette
        let regions: GenerationEngine3PhysicalRegions
        let geometries: GenerationEngine3PhysicalGeometries
        let annotations: GenerationEngine3PhysicalAnnotations
        let quality: GenerationEngine3PhysicalQualityValidationResult
        var timings: Timings
    }

    struct CompleteResult {
        let chain: PhysicalChain
        let publication: GenerationEngine3Publication
        let contract: GenerationEngine3PublicationExportContract
        let exportResult: GenerationEngine3PhysicalExportResult
        let packageURL: URL?
        var timings: Timings
    }

    struct ReadBackPackage {
        let manifest: JeskaPackageManifest
        let metadata: JeskaArtworkMetadata
        let palette: JeskaPackagePalette
        let geometry: PhysicalGeometryBinaryDecodedPackage
        let previewData: Data
        let lineArtData: Data
    }

    static func writeCompleteFixturePNG() throws -> URL {
        precondition(fixtureRGB.count == fixtureWidth * fixtureHeight)
        var rgba: [UInt8] = []
        rgba.reserveCapacity(fixtureRGB.count * 4)
        for colour in fixtureRGB {
            rgba.append(colour.0)
            rgba.append(colour.1)
            rgba.append(colour.2)
            rgba.append(255)
        }
        return try RasterSupport.writeUntaggedPNG(
            width: fixtureWidth,
            height: fixtureHeight,
            pixelsRGBA: rgba,
            hasAlpha: true
        )
    }

    static func expectedRasterRGB() throws -> [GenerationEngine3PhysicalRGB] {
        try fixtureRGB.map { colour in
            try GenerationEngine3PhysicalRGB(
                red: Float(colour.0) / 255,
                green: Float(colour.1) / 255,
                blue: Float(colour.2) / 255
            )
        }
    }

    static func decode(fileURL: URL) throws -> GenerationEngine3DecodedSourceAuthority {
        try RasterSupport.makeAuthority(
            fileURL: fileURL,
            sourceIdentityToken: "e372-complete-fixture"
        )
    }

    static func materializePalette(
        from decodedSource: GenerationEngine3DecodedSourceAuthority,
        identities: Identities = .e372
    ) throws -> GenerationEngine3PhysicalPalette {
        try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: decodedSource,
            runIdentity: identities.run,
            configurationIdentity: identities.configuration,
            passIdentity: identities.palette
        )
    }

    static func materializeRegions(
        from decodedSource: GenerationEngine3DecodedSourceAuthority,
        palette: GenerationEngine3PhysicalPalette,
        identities: Identities = .e372
    ) throws -> GenerationEngine3PhysicalRegions {
        try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: decodedSource,
            physicalPalette: palette,
            runIdentity: identities.run,
            configurationIdentity: identities.configuration,
            passIdentity: identities.region
        ).regions
    }

    static func materializeGeometry(
        from regions: GenerationEngine3PhysicalRegions,
        decodedSource: GenerationEngine3DecodedSourceAuthority,
        palette: GenerationEngine3PhysicalPalette,
        identities: Identities = .e372
    ) throws -> GenerationEngine3PhysicalGeometries {
        try GenerationEngine3PhysicalGeometryMaterializer.materialize(
            from: regions,
            decodedSource: decodedSource,
            physicalPalette: palette,
            runIdentity: identities.run,
            configurationIdentity: identities.configuration,
            passIdentity: identities.geometry
        )
    }

    static func materializeAnnotations(
        from regions: GenerationEngine3PhysicalRegions,
        geometries: GenerationEngine3PhysicalGeometries,
        decodedSource: GenerationEngine3DecodedSourceAuthority,
        palette: GenerationEngine3PhysicalPalette,
        identities: Identities = .e372
    ) throws -> GenerationEngine3PhysicalAnnotations {
        try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
            from: regions,
            physicalGeometries: geometries,
            decodedSource: decodedSource,
            physicalPalette: palette,
            runIdentity: identities.run,
            configurationIdentity: identities.configuration,
            passIdentity: identities.annotation
        )
    }

    static func validateQuality(
        decodedSource: GenerationEngine3DecodedSourceAuthority,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        geometries: GenerationEngine3PhysicalGeometries,
        annotations: GenerationEngine3PhysicalAnnotations,
        identities: Identities = .e372
    ) -> GenerationEngine3PhysicalQualityValidationResult {
        GenerationEngine3PhysicalQualityValidator.validate(
            decodedSource: decodedSource,
            physicalPalette: palette,
            physicalRegions: regions,
            physicalGeometries: geometries,
            physicalAnnotations: annotations,
            runIdentity: identities.run,
            configurationIdentity: identities.configuration,
            passIdentity: identities.quality
        )
    }

    static func materializePhysicalChain(
        from decodedSource: GenerationEngine3DecodedSourceAuthority,
        identities: Identities = .e372
    ) throws -> PhysicalChain {
        var timings = Timings()
        timings.rasterNanoseconds = decodedSource.metrics.totalNanoseconds

        let paletteStart = DispatchTime.now().uptimeNanoseconds
        let palette = try materializePalette(from: decodedSource, identities: identities)
        timings.paletteNanoseconds = DispatchTime.now().uptimeNanoseconds - paletteStart

        let regionStart = DispatchTime.now().uptimeNanoseconds
        let validatedRegions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: decodedSource,
            physicalPalette: palette,
            runIdentity: identities.run,
            configurationIdentity: identities.configuration,
            passIdentity: identities.region
        )
        let regions = validatedRegions.regions
        timings.regionsNanoseconds = DispatchTime.now().uptimeNanoseconds - regionStart

        let geometryStart = DispatchTime.now().uptimeNanoseconds
        let geometries = try GenerationEngine3PhysicalGeometryMaterializer.materialize(
            from: validatedRegions,
            decodedSource: decodedSource,
            physicalPalette: palette,
            runIdentity: identities.run,
            configurationIdentity: identities.configuration,
            passIdentity: identities.geometry
        )
        timings.geometryNanoseconds = DispatchTime.now().uptimeNanoseconds - geometryStart

        let annotationStart = DispatchTime.now().uptimeNanoseconds
        let annotations = try materializeAnnotations(
            from: regions,
            geometries: geometries,
            decodedSource: decodedSource,
            palette: palette,
            identities: identities
        )
        timings.annotationNanoseconds = DispatchTime.now().uptimeNanoseconds - annotationStart

        let qualityStart = DispatchTime.now().uptimeNanoseconds
        let quality = validateQuality(
            decodedSource: decodedSource,
            palette: palette,
            regions: regions,
            geometries: geometries,
            annotations: annotations,
            identities: identities
        )
        timings.qualityNanoseconds = DispatchTime.now().uptimeNanoseconds - qualityStart

        return PhysicalChain(
            decodedSource: decodedSource,
            palette: palette,
            regions: regions,
            geometries: geometries,
            annotations: annotations,
            quality: quality,
            timings: timings
        )
    }

    static func makePublication(
        for chain: PhysicalChain,
        identities: Identities = .e372
    ) throws -> GenerationEngine3Publication {
        let context = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: identities.artwork,
            runIdentity: identities.run,
            sourceIdentity: chain.decodedSource.sourceIdentity,
            configurationIdentity: identities.configuration,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-physical-e3-72"
            ),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-physical-e3-72"
            ),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-physical-e3-72"
            ),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-physical-e3-72"
            ),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(
                "validation-physical-e3-72"
            ),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
                "planning-physical-e3-72"
            ),
            publicationPassIdentity: identities.publication
        )
        var collection = GenerationEngine3PublicationDecisionCollection(context: context)
        try collection.append(
            GenerationEngine3PublicationDecision(
                identifier: GenerationEngine3PublicationDecisionIdentifier(
                    "pub-decision-physical-e3-72"
                ),
                category: .confidence,
                confidence: .strong,
                context: context,
                ordinal: 0,
                descriptor: "physical-end-to-end-integration"
            )
        )
        return try GenerationEngine3Publication(
            context: context,
            decisions: collection,
            publicationConfidence: .strong,
            publicationState: .publicationReady
        )
    }

    static func physicalRequest(
        from chain: PhysicalChain,
        publication: GenerationEngine3Publication
    ) -> GenerationEngine3PhysicalPublicationRequest {
        GenerationEngine3PhysicalPublicationRequest(
            decodedSource: chain.decodedSource,
            physicalPalette: chain.palette,
            physicalRegions: chain.regions,
            physicalGeometries: chain.geometries,
            physicalAnnotations: chain.annotations,
            physicalQuality: chain.quality,
            publicationPassIdentity: publication.context.publicationPassIdentity
        )
    }

    static func admitPublication(
        chain: PhysicalChain,
        identities: Identities = .e372
    ) throws -> (GenerationEngine3Publication, GenerationEngine3PublicationExportContract) {
        let publication = try makePublication(for: chain, identities: identities)
        let result = GenerationEngine3PublicationExportAdmissionPolicy.admit(
            publication: publication,
            physical: physicalRequest(from: chain, publication: publication)
        )
        guard let contract = result.contract else {
            throw result.error ?? GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Physical end-to-end publication admission returned neither a contract nor an error."
            )
        }
        return (publication, contract)
    }

    static func presentation(
        title: String = "E3.72 Complete Physical Fixture"
    ) -> GenerationEngine3PhysicalExportPresentation {
        GenerationEngine3PhysicalExportPresentation(
            previewData: previewBytes,
            lineArtData: lineArtBytes,
            artworkTitle: title
        )
    }

    static func composeComplete(
        fileURL: URL,
        identities: Identities = .e372,
        packageURL: URL? = nil,
        presentation: GenerationEngine3PhysicalExportPresentation = presentation()
    ) throws -> CompleteResult {
        let totalStart = DispatchTime.now().uptimeNanoseconds

        let decodeStart = DispatchTime.now().uptimeNanoseconds
        let decodedSource = try decode(fileURL: fileURL)
        let decodeElapsed = DispatchTime.now().uptimeNanoseconds - decodeStart
        var chain = try materializePhysicalChain(
            from: decodedSource,
            identities: identities
        )
        chain.timings.rasterNanoseconds = decodeElapsed

        let publicationStart = DispatchTime.now().uptimeNanoseconds
        let (publication, contract) = try admitPublication(
            chain: chain,
            identities: identities
        )
        chain.timings.publicationNanoseconds =
            DispatchTime.now().uptimeNanoseconds - publicationStart

        let exportStart = DispatchTime.now().uptimeNanoseconds
        let exportResult: GenerationEngine3PhysicalExportResult
        if let packageURL {
            exportResult = try GenerationEngine3PhysicalExport.export(
                contract: contract,
                presentation: presentation,
                to: packageURL
            )
        } else {
            exportResult = try GenerationEngine3PhysicalExport.assemble(
                contract: contract,
                presentation: presentation
            )
        }
        chain.timings.exportNanoseconds = DispatchTime.now().uptimeNanoseconds - exportStart
        chain.timings.totalNanoseconds = DispatchTime.now().uptimeNanoseconds - totalStart

        return CompleteResult(
            chain: chain,
            publication: publication,
            contract: contract,
            exportResult: exportResult,
            packageURL: packageURL,
            timings: chain.timings
        )
    }

    static func readPackage(at packageURL: URL) throws -> ReadBackPackage {
        let manifest = try JSONDecoder().decode(
            JeskaPackageManifest.self,
            from: Data(contentsOf: packageURL.appendingPathComponent("manifest.json"))
        )
        let metadata = try JSONDecoder().decode(
            JeskaArtworkMetadata.self,
            from: Data(contentsOf: packageURL.appendingPathComponent("metadata.json"))
        )
        let palette = try JSONDecoder().decode(
            JeskaPackagePalette.self,
            from: Data(contentsOf: packageURL.appendingPathComponent("palette.json"))
        )
        let geometry = try PhysicalGeometryBinaryCodec.decode(
            Data(contentsOf: packageURL.appendingPathComponent("geometry.bin"))
        )
        return ReadBackPackage(
            manifest: manifest,
            metadata: metadata,
            palette: palette,
            geometry: geometry,
            previewData: try Data(
                contentsOf: packageURL.appendingPathComponent("preview.webp")
            ),
            lineArtData: try Data(
                contentsOf: packageURL.appendingPathComponent("lineart.webp")
            )
        )
    }

    static func uncoveredRegions(
        matching lineage: GenerationEngine3PhysicalRegionLineage,
        identities: Identities = .e372
    ) throws -> GenerationEngine3PhysicalRegions {
        let zeros = Array(
            repeating: UInt32(0),
            count: lineage.width * lineage.height
        )
        return GenerationEngine3PhysicalRegions(
            policy: .physicalRegionsV1,
            passIdentity: identities.region,
            runIdentity: identities.run,
            configurationIdentity: identities.configuration,
            lineage: lineage,
            regions: [],
            labelMap: try GenerationEngine3PhysicalRegionLabelMap(
                width: lineage.width,
                height: lineage.height,
                labels: zeros
            )
        )
    }

    static func geometriesByClearingContours(
        _ geometries: GenerationEngine3PhysicalGeometries
    ) -> GenerationEngine3PhysicalGeometries {
        GenerationEngine3PhysicalGeometries(
            policy: geometries.policy,
            passIdentity: geometries.passIdentity,
            runIdentity: geometries.runIdentity,
            configurationIdentity: geometries.configurationIdentity,
            lineage: geometries.lineage,
            geometries: geometries.geometries.map { geometry in
                GenerationEngine3PhysicalGeometry(
                    identity: geometry.identity,
                    regionIdentity: geometry.regionIdentity,
                    regionLabel: geometry.regionLabel,
                    contours: [],
                    bounds: geometry.bounds,
                    rasterWidth: geometry.rasterWidth,
                    rasterHeight: geometry.rasterHeight,
                    lineage: geometry.lineage,
                    validity: geometry.validity
                )
            }
        )
    }

    static func annotationsByMovingFirstOutside(
        _ annotations: GenerationEngine3PhysicalAnnotations,
        width: Int
    ) -> GenerationEngine3PhysicalAnnotations {
        guard let first = annotations.annotations.first else {
            return annotations
        }
        let outsideX = Double(width) - 0.5
        let moved = GenerationEngine3PhysicalAnnotation(
            identity: first.identity,
            regionIdentity: first.regionIdentity,
            regionLabel: first.regionLabel,
            geometryIdentity: first.geometryIdentity,
            paintNumber: first.paintNumber,
            position: GenerationEngine3PhysicalAnnotationCoordinate(
                x: outsideX,
                y: first.position.y
            ),
            placementMethod: first.placementMethod,
            rasterWidth: first.rasterWidth,
            rasterHeight: first.rasterHeight,
            lineage: first.lineage,
            validity: first.validity
        )
        var remainder = Array(annotations.annotations.dropFirst())
        remainder.insert(moved, at: 0)
        return GenerationEngine3PhysicalAnnotations(
            policy: annotations.policy,
            passIdentity: annotations.passIdentity,
            runIdentity: annotations.runIdentity,
            configurationIdentity: annotations.configurationIdentity,
            lineage: annotations.lineage,
            annotations: remainder
        )
    }

    static func boundContractBypassingAdmission(
        chain: PhysicalChain,
        publication: GenerationEngine3Publication
    ) -> GenerationEngine3PublicationExportContract {
        let source = GenerationEngine3PublicationExportSource(publication: publication)
        let payload = GenerationEngine3PhysicalPublicationPayload(
            decodedSource: chain.decodedSource,
            physicalPalette: chain.palette,
            physicalRegions: chain.regions,
            physicalGeometries: chain.geometries,
            physicalAnnotations: chain.annotations,
            physicalQuality: chain.quality,
            publicationPassIdentity: publication.context.publicationPassIdentity
        )
        return GenerationEngine3PublicationExportContract(
            source: source,
            physicalPayload: payload
        )
    }
}
