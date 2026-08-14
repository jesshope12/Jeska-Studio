//
//  GenerationEngine3PhysicalQualityValidator.swift
//  Jeska Studio
//
//  Generation Engine 3 — observational Physical Quality Validation.
//
//  Validates the complete physical chain under `ge3.physical-quality.v1`.
//  Does not generate, repair, sort in-place, or promote legacy output.
//  Semantic Quality Validation decisions and Publication remain untouched.
//

import Foundation

/// Physical Quality Validation entrypoint.
///
/// Observes Physical Raster, Physical Palette, Physical Regions, Physical
/// Geometry, and Physical Annotations. Returns a structured pass/fail result.
/// Never mutates the supplied authorities.
nonisolated enum GenerationEngine3PhysicalQualityValidator {
    static func validate(
        decodedSource: GenerationEngine3DecodedSourceAuthority?,
        physicalPalette: GenerationEngine3PhysicalPalette?,
        physicalRegions: GenerationEngine3PhysicalRegions?,
        physicalGeometries: GenerationEngine3PhysicalGeometries?,
        physicalAnnotations: GenerationEngine3PhysicalAnnotations?,
        runIdentity: GenerationEngine3RunIdentity?,
        configurationIdentity: GenerationEngine3ConfigurationIdentity?,
        passIdentity: GenerationEngine3PhysicalQualityPassIdentity?,
        qualityPolicy: GenerationEngine3PhysicalQualityPolicy = .physicalQualityV1
    ) -> GenerationEngine3PhysicalQualityValidationResult {
        validate(
            request: GenerationEngine3PhysicalQualityRequest(
                decodedSource: decodedSource,
                physicalPalette: physicalPalette,
                physicalRegions: physicalRegions,
                physicalGeometries: physicalGeometries,
                physicalAnnotations: physicalAnnotations,
                runIdentity: runIdentity,
                configurationIdentity: configurationIdentity,
                passIdentity: passIdentity,
                qualityPolicy: qualityPolicy
            )
        )
    }

    static func validate(
        request: GenerationEngine3PhysicalQualityRequest
    ) -> GenerationEngine3PhysicalQualityValidationResult {
        var collector = DiagnosticCollector(
            cap: GenerationEngine3PhysicalQualityPolicy.maxDiagnosticsPerReason
        )
        let policy = request.qualityPolicy ?? GenerationEngine3PhysicalQualityPolicy(identifier: "")
        if request.qualityPolicy == nil || policy != .physicalQualityV1 {
            collector.record(.unknownQualityPolicy, .lineage) {
                $0.expected = GenerationEngine3PhysicalQualityPolicy.physicalQualityV1.identifier
                $0.actual = request.qualityPolicy?.identifier ?? ""
            }
        }

        let recordedPass = request.passIdentity ?? GenerationEngine3PhysicalQualityPassIdentity("")
        if request.passIdentity == nil || recordedPass == GenerationEngine3PhysicalQualityPassIdentity("") {
            collector.record(.missingQualityPassIdentity, .lineage)
        }
        if request.runIdentity == nil {
            collector.record(.missingRunIdentity, .lineage)
        }
        if request.configurationIdentity == nil {
            collector.record(.missingConfigurationIdentity, .lineage)
        }

        let rasterAuthority = request.decodedSource
        let palette = request.physicalPalette
        let regions = request.physicalRegions
        let geometries = request.physicalGeometries
        let annotations = request.physicalAnnotations

        var coveredPixelCount = 0
        validateRaster(rasterAuthority, collector: &collector)
        validatePalette(palette, rasterAuthority: rasterAuthority, collector: &collector)
        validateRasterPaletteConsistency(
            rasterAuthority: rasterAuthority,
            palette: palette,
            collector: &collector
        )
        if let regions {
            coveredPixelCount = validateRegions(
                regions,
                rasterAuthority: rasterAuthority,
                palette: palette,
                collector: &collector
            )
        } else {
            collector.record(.missingPhysicalRegions, .regions)
        }
        validateGeometry(
            geometries,
            regions: regions,
            rasterAuthority: rasterAuthority,
            palette: palette,
            collector: &collector
        )
        validateAnnotations(
            annotations,
            regions: regions,
            geometries: geometries,
            rasterAuthority: rasterAuthority,
            palette: palette,
            collector: &collector
        )
        validateCardinality(
            regions: regions,
            geometries: geometries,
            annotations: annotations,
            collector: &collector
        )
        validateLineage(request: request, collector: &collector)

        let failures = collector.orderedDiagnostics()
        let tallies = collector.orderedTallies()
        let outcome: GenerationEngine3PhysicalQualityOutcome =
            collector.totalCount == 0 ? .valid : .invalid
        let measurements = GenerationEngine3PhysicalQualityMeasurements(
            rasterPixelCount: rasterAuthority?.raster.pixelCount ?? 0,
            paletteColourCount: palette?.colourCount ?? 0,
            regionCount: regions?.regionCount ?? 0,
            geometryCount: geometries?.geometryCount ?? 0,
            annotationCount: annotations?.annotationCount ?? 0,
            coveredPixelCount: coveredPixelCount,
            failureCount: collector.totalCount,
            diagnosticCount: failures.count,
            suppressedDiagnosticCount: max(0, collector.totalCount - failures.count)
        )

        return GenerationEngine3PhysicalQualityValidationResult(
            outcome: outcome,
            policy: .physicalQualityV1,
            passIdentity: recordedPass,
            runIdentity: request.runIdentity,
            configurationIdentity: request.configurationIdentity,
            lineage: assembleLineage(request: request),
            measurements: measurements,
            failures: failures,
            failureTallies: tallies
        )
    }

    struct DiagnosticCollector {
    let cap: Int
    private var records: [GenerationEngine3PhysicalQualityDiagnostic]
    private var counts: [GenerationEngine3PhysicalQualityFailureReason: Int]

    init(cap: Int) {
        self.cap = cap
        self.records = []
        self.counts = [:]
    }

    var totalCount: Int {
        counts.values.reduce(0, +)
    }

    mutating func record(
        _ reason: GenerationEngine3PhysicalQualityFailureReason,
        _ layer: GenerationEngine3PhysicalQualityLayer
    ) {
        record(reason, layer) { _ in }
    }

    mutating func record(
        _ reason: GenerationEngine3PhysicalQualityFailureReason,
        _ layer: GenerationEngine3PhysicalQualityLayer,
        _ configure: (inout DiagnosticDraft) -> Void
    ) {
        var draft = DiagnosticDraft(reason: reason, layer: layer)
        configure(&draft)
        counts[reason, default: 0] += 1
        guard (counts[reason] ?? 0) <= cap else { return }
        records.append(draft.makeDiagnostic())
    }

    func contains(_ reason: GenerationEngine3PhysicalQualityFailureReason) -> Bool {
        (counts[reason] ?? 0) > 0
    }

    func orderedDiagnostics() -> [GenerationEngine3PhysicalQualityDiagnostic] {
        records.sorted(by: diagnosticLess)
    }

    func orderedTallies() -> [GenerationEngine3PhysicalQualityFailureTally] {
        GenerationEngine3PhysicalQualityFailureReason.allCases.compactMap { reason in
            guard let count = counts[reason], count > 0 else { return nil }
            return GenerationEngine3PhysicalQualityFailureTally(reason: reason, count: count)
        }
    }

    private func diagnosticLess(
        _ lhs: GenerationEngine3PhysicalQualityDiagnostic,
        _ rhs: GenerationEngine3PhysicalQualityDiagnostic
    ) -> Bool {
        let leftLayer = layerRank(lhs.layer)
        let rightLayer = layerRank(rhs.layer)
        if leftLayer != rightLayer { return leftLayer < rightLayer }
        if lhs.reason.rawValue != rhs.reason.rawValue {
            return lhs.reason.rawValue < rhs.reason.rawValue
        }
        switch (lhs.regionIdentity, rhs.regionIdentity) {
        case let (l?, r?) where l != r: return l < r
        case (nil, .some): return true
        case (.some, nil): return false
        default: break
        }
        switch (lhs.geometryIdentity, rhs.geometryIdentity) {
        case let (l?, r?) where l != r: return l < r
        case (nil, .some): return true
        case (.some, nil): return false
        default: break
        }
        switch (lhs.annotationIdentity, rhs.annotationIdentity) {
        case let (l?, r?) where l != r: return l < r
        case (nil, .some): return true
        case (.some, nil): return false
        default: break
        }
        switch (lhs.pixelIndex, rhs.pixelIndex) {
        case let (l?, r?) where l != r: return l < r
        case (nil, .some): return true
        case (.some, nil): return false
        default: break
        }
        switch (lhs.x, rhs.x) {
        case let (l?, r?) where l != r: return l < r
        case (nil, .some): return true
        case (.some, nil): return false
        default: break
        }
        switch (lhs.y, rhs.y) {
        case let (l?, r?) where l != r: return l < r
        case (nil, .some): return true
        case (.some, nil): return false
        default: break
        }
        switch (lhs.expected, rhs.expected) {
        case let (l?, r?) where l != r: return l < r
        case (nil, .some): return true
        case (.some, nil): return false
        default: break
        }
        switch (lhs.actual, rhs.actual) {
        case let (l?, r?) where l != r: return l < r
        case (nil, .some): return true
        case (.some, nil): return false
        default: return false
        }
    }

    private func layerRank(_ layer: GenerationEngine3PhysicalQualityLayer) -> Int {
        GenerationEngine3PhysicalQualityLayer.allCases.firstIndex(of: layer) ?? 0
    }
}

struct DiagnosticDraft {
    var reason: GenerationEngine3PhysicalQualityFailureReason
    var layer: GenerationEngine3PhysicalQualityLayer
    var regionIdentity: GenerationEngine3PhysicalRegionIdentity? = nil
    var geometryIdentity: GenerationEngine3PhysicalGeometryIdentity? = nil
    var annotationIdentity: GenerationEngine3PhysicalAnnotationIdentity? = nil
    var pixelIndex: Int? = nil
    var x: Int? = nil
    var y: Int? = nil
    var expected: String? = nil
    var actual: String? = nil

    func makeDiagnostic() -> GenerationEngine3PhysicalQualityDiagnostic {
        GenerationEngine3PhysicalQualityDiagnostic(
            reason: reason,
            layer: layer,
            regionIdentity: regionIdentity,
            geometryIdentity: geometryIdentity,
            annotationIdentity: annotationIdentity,
            pixelIndex: pixelIndex,
            x: x,
            y: y,
            expected: expected,
            actual: actual
        )
    }
}

struct PhysicalQualityDirectedCrack: Hashable {
    let x0: Int
    let y0: Int
    let x1: Int
    let y1: Int

    init(x0: Int, y0: Int, x1: Int, y1: Int) {
        self.x0 = x0
        self.y0 = y0
        self.x1 = x1
        self.y1 = y1
    }

    init(start: GenerationEngine3PhysicalGeometryVertex, end: GenerationEngine3PhysicalGeometryVertex) {
        self.x0 = start.x
        self.y0 = start.y
        self.x1 = end.x
        self.y1 = end.y
    }
}

struct PhysicalQualityUndirectedCrack: Hashable {
    let ax: Int
    let ay: Int
    let bx: Int
    let by: Int

    init(_ a: GenerationEngine3PhysicalGeometryVertex, _ b: GenerationEngine3PhysicalGeometryVertex) {
        if a < b {
            ax = a.x
            ay = a.y
            bx = b.x
            by = b.y
        } else {
            ax = b.x
            ay = b.y
            bx = a.x
            by = a.y
        }
    }
}

enum PhysicalQualityCardinal: Int {
    case east = 0
    case south = 1
    case west = 2
    case north = 3

    static func of(
        from: GenerationEngine3PhysicalGeometryVertex,
        to: GenerationEngine3PhysicalGeometryVertex
    ) -> PhysicalQualityCardinal? {
        switch (to.x - from.x, to.y - from.y) {
        case (1, 0): return .east
        case (0, 1): return .south
        case (-1, 0): return .west
        case (0, -1): return .north
        default: return nil
        }
    }
}
}
