//
//  RegionInspector.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

/// Development-only Region Inspector controls.
///
/// The inspector reads existing pipeline outputs and never mutates engines,
/// export packages, or generation behaviour.
enum RegionInspector {
    #if DEBUG
    static var isEnabled = true
    #else
    static var isEnabled = false
    #endif
}

/// Display toggles for the interactive paint-by-number preview.
struct RegionInspectorDisplayOptions: Equatable, Sendable {
    var showOutlines: Bool = true
    var showNumbers: Bool = true
    var showFilledColours: Bool = false
    /// When true, non-selected regions are dimmed / omitted from outlines & numbers.
    var highlightSelectedOnly: Bool = false

    static let `default` = RegionInspectorDisplayOptions()

    /// True when the inspector can reuse the stock generation preview image.
    var matchesStockPreview: Bool {
        showOutlines
            && showNumbers
            && !showFilledColours
            && !highlightSelectedOnly
    }
}

/// Compact per-neighbour merge-candidate row for the Region Inspector.
struct RegionMergeCandidateInspection: Equatable, Sendable, Identifiable {
    let neighbourRegionID: UInt32
    let finalScore: Double
    let accepted: Bool
    let primaryRejectionReason: MergeDecisionReason?
    let importancePenalty: Double
    let passIndex: Int
    let candidateID: String
    /// Phase 3.6.C colour-pair diagnostics (nil when analysis unavailable).
    let paletteIndexA: Int?
    let paletteIndexB: Int?
    let redA: UInt8?
    let greenA: UInt8?
    let blueA: UInt8?
    let redB: UInt8?
    let greenB: UInt8?
    let blueB: UInt8?
    let rgbDistance: Int?
    let hueDifference: Double?
    let saturationDifference: Double?
    let brightnessDifference: Double?
    let normalisedCompatibility: Double?

    var id: String { candidateID }
}

/// Read-only metadata for the currently selected region.
struct RegionInspectorSnapshot: Equatable, Sendable, Identifiable {
    let regionID: UInt32
    let paletteIndex: Int
    let paintNumber: Int
    let red: UInt8
    let green: UInt8
    let blue: UInt8
    let pixelCount: Int
    let boundingBox: CGRect
    let centroid: CGPoint
    let numberWasPlaced: Bool
    let numberPosition: CGPoint?
    let mergePass: Int?
    let mergeScore: Double?
    let parentRegionID: UInt32?
    let absorbedRegionIDs: [UInt32]
    /// Phase 3.6.1a visual-importance breakdown (nil when analysis unavailable).
    let visualImportance: Double?
    let edgeStrength: Double?
    let colourContrast: Double?
    let regionSizeScore: Double?
    let shapeStability: Double?
    let neighbourConsistency: Double?
    /// Phase 3.6.B merge candidates involving this region (developer diagnostics).
    let mergeCandidates: [RegionMergeCandidateInspection]
    /// Phase 4.1 noise-removal info when this region was absorbed as noise.
    let removedByNoiseRemoval: Bool
    let noiseRemovalMergeTargetID: UInt32?
    let noiseRemovalReason: String?
    let noiseRemovalColourCompatibility: Double?
    let noiseRemovalVisualImportance: Double?
    /// Noise regions absorbed into this survivor (Phase 4.1).
    let absorbedNoiseRegionIDs: [UInt32]
    /// Phase 4.2 shape-recovery info when this region was absorbed.
    let recoveredByShapeRecovery: Bool
    let shapeRecoveryMergeTargetID: UInt32?
    let shapeRecoveryReason: String?
    let shapeRecoveryColourCompatibility: Double?
    let shapeRecoveryVisualImportance: Double?
    /// Interior fragments recovered into this survivor (Phase 4.2).
    let absorbedShapeRecoveryRegionIDs: [UInt32]
    /// Phase 5.1 texture-simplification info when this region was absorbed.
    let textureSimplified: Bool
    let textureSimplificationMergeTargetID: UInt32?
    let textureSimplificationReason: String?
    let textureSimplificationColourCompatibility: Double?
    let textureSimplificationVisualImportance: Double?
    /// Texture fragments absorbed into this survivor (Phase 5.1).
    let absorbedTextureRegionIDs: [UInt32]
    /// Phase 5.2 paintability-grouping info when this region was absorbed.
    let groupedByPaintability: Bool
    let paintabilityGroupingMergeTargetID: UInt32?
    let paintabilityGroupingReason: String?
    let paintabilityGroupingColourCompatibility: Double?
    let paintabilityGroupingVisualImportance: Double?
    /// Fragments grouped into this survivor (Phase 5.2).
    let absorbedPaintabilityGroupedRegionIDs: [UInt32]

    var id: UInt32 { regionID }
}

/// Builds inspector snapshots from existing Stage 9/10 + optimisation outputs.
enum RegionInspectorSnapshotBuilder {
    static func snapshot(
        regionID: UInt32,
        paletteAssignment: PaletteAssignmentResult,
        optimisationReport: OptimisationReport?,
        importanceCache: ImportanceCache? = nil,
        segmentationPipeline: PaintabilitySegmentationPipelineReport? = nil
    ) -> RegionInspectorSnapshot? {
        guard let region = paletteAssignment.regions.first(where: { $0.id == regionID }) else {
            return nil
        }

        let assignment = paletteAssignment.assignments.first(where: { $0.regionID == regionID })
        let placement = paletteAssignment.placements.first(where: { $0.regionID == regionID })
        let mergeInfo = optimisationReport.map { Self.mergeInfo(for: regionID, in: $0) }
        let importance = importanceCache?.importance(for: regionID)
        let mergeCandidates = optimisationReport.map {
            Self.mergeCandidates(for: regionID, in: $0)
        } ?? []
        let noiseInfo = optimisationReport.map {
            Self.noiseRemovalInfo(for: regionID, in: $0)
        }
        let shapeInfo = optimisationReport.map {
            Self.shapeRecoveryInfo(for: regionID, in: $0)
        }
        let textureInfo = segmentationPipeline.map {
            Self.textureSimplificationInfo(for: regionID, in: $0)
        }
        let groupingInfo = segmentationPipeline.map {
            Self.paintabilityGroupingInfo(for: regionID, in: $0)
        }

        return RegionInspectorSnapshot(
            regionID: regionID,
            paletteIndex: assignment?.paletteIndex ?? region.paletteIndex,
            paintNumber: assignment?.paintNumber ?? 0,
            red: assignment?.red ?? 0,
            green: assignment?.green ?? 0,
            blue: assignment?.blue ?? 0,
            pixelCount: region.pixelCount,
            boundingBox: region.boundingBox,
            centroid: region.centroid,
            numberWasPlaced: placement != nil,
            numberPosition: placement?.position,
            mergePass: mergeInfo?.pass,
            mergeScore: mergeInfo?.score,
            parentRegionID: mergeInfo?.parentRegionID,
            absorbedRegionIDs: mergeInfo?.absorbedRegionIDs ?? [],
            visualImportance: importance?.visualImportance,
            edgeStrength: importance?.edgeStrength,
            colourContrast: importance?.colourContrast,
            regionSizeScore: importance?.regionSizeScore,
            shapeStability: importance?.shapeStability,
            neighbourConsistency: importance?.neighbourConsistency,
            mergeCandidates: mergeCandidates,
            removedByNoiseRemoval: noiseInfo?.removed ?? false,
            noiseRemovalMergeTargetID: noiseInfo?.mergeTargetID,
            noiseRemovalReason: noiseInfo?.reason,
            noiseRemovalColourCompatibility: noiseInfo?.colourCompatibility,
            noiseRemovalVisualImportance: noiseInfo?.visualImportance
                ?? importance?.visualImportance,
            absorbedNoiseRegionIDs: noiseInfo?.absorbedNoiseIDs ?? [],
            recoveredByShapeRecovery: shapeInfo?.recovered ?? false,
            shapeRecoveryMergeTargetID: shapeInfo?.mergeTargetID,
            shapeRecoveryReason: shapeInfo?.reason,
            shapeRecoveryColourCompatibility: shapeInfo?.colourCompatibility,
            shapeRecoveryVisualImportance: shapeInfo?.visualImportance
                ?? importance?.visualImportance,
            absorbedShapeRecoveryRegionIDs: shapeInfo?.absorbedIDs ?? [],
            textureSimplified: textureInfo?.simplified ?? false,
            textureSimplificationMergeTargetID: textureInfo?.mergeTargetID,
            textureSimplificationReason: textureInfo?.reason,
            textureSimplificationColourCompatibility: textureInfo?.colourCompatibility,
            textureSimplificationVisualImportance: textureInfo?.visualImportance
                ?? importance?.visualImportance,
            absorbedTextureRegionIDs: textureInfo?.absorbedIDs ?? [],
            groupedByPaintability: groupingInfo?.grouped ?? false,
            paintabilityGroupingMergeTargetID: groupingInfo?.mergeTargetID,
            paintabilityGroupingReason: groupingInfo?.reason,
            paintabilityGroupingColourCompatibility: groupingInfo?.colourCompatibility,
            paintabilityGroupingVisualImportance: groupingInfo?.visualImportance
                ?? importance?.visualImportance,
            absorbedPaintabilityGroupedRegionIDs: groupingInfo?.absorbedIDs ?? []
        )
    }

    private static func noiseRemovalInfo(
        for regionID: UInt32,
        in report: OptimisationReport
    ) -> (
        removed: Bool,
        mergeTargetID: UInt32?,
        reason: String?,
        colourCompatibility: Double?,
        visualImportance: Double?,
        absorbedNoiseIDs: [UInt32]
    ) {
        let noise = report.paintabilityPipeline.noiseRemoval
        if let record = noise.record(forRemovedRegionID: regionID) {
            return (
                true,
                record.mergeTargetID,
                record.reason.description,
                record.colourCompatibility,
                record.visualImportance,
                []
            )
        }
        let absorbed = noise.recordsAbsorbing(into: regionID).map(\.removedRegionID).sorted()
        return (false, nil, nil, nil, nil, absorbed)
    }

    private static func shapeRecoveryInfo(
        for regionID: UInt32,
        in report: OptimisationReport
    ) -> (
        recovered: Bool,
        mergeTargetID: UInt32?,
        reason: String?,
        colourCompatibility: Double?,
        visualImportance: Double?,
        absorbedIDs: [UInt32]
    ) {
        let shape = report.paintabilityPipeline.shapeRecoveryReport
        if let record = shape.record(forRemovedRegionID: regionID) {
            return (
                true,
                record.mergeTargetID,
                record.reason.description,
                record.colourCompatibility,
                record.visualImportance,
                []
            )
        }
        let absorbed = shape.recordsAbsorbing(into: regionID).map(\.removedRegionID).sorted()
        return (false, nil, nil, nil, nil, absorbed)
    }

    private static func textureSimplificationInfo(
        for regionID: UInt32,
        in report: PaintabilitySegmentationPipelineReport
    ) -> (
        simplified: Bool,
        mergeTargetID: UInt32?,
        reason: String?,
        colourCompatibility: Double?,
        visualImportance: Double?,
        absorbedIDs: [UInt32]
    ) {
        let texture = report.textureSimplificationReport
        if let record = texture.record(forRemovedRegionID: regionID) {
            return (
                true,
                record.mergeTargetID,
                record.reason.description,
                record.colourCompatibility,
                record.visualImportance,
                []
            )
        }
        let absorbed = texture.recordsAbsorbing(into: regionID).map(\.removedRegionID).sorted()
        return (false, nil, nil, nil, nil, absorbed)
    }

    private static func paintabilityGroupingInfo(
        for regionID: UInt32,
        in report: PaintabilitySegmentationPipelineReport
    ) -> (
        grouped: Bool,
        mergeTargetID: UInt32?,
        reason: String?,
        colourCompatibility: Double?,
        visualImportance: Double?,
        absorbedIDs: [UInt32]
    ) {
        let grouping = report.paintabilityGroupingReport
        if let record = grouping.record(forRemovedRegionID: regionID) {
            return (
                true,
                record.mergeTargetID,
                record.reason.description,
                record.colourCompatibility,
                record.visualImportance,
                []
            )
        }
        let absorbed = grouping.recordsAbsorbing(into: regionID).map(\.removedRegionID).sorted()
        return (false, nil, nil, nil, nil, absorbed)
    }

    /// All audited merge candidates that involve `regionID`, ordered by score.
    private static func mergeCandidates(
        for regionID: UInt32,
        in report: OptimisationReport
    ) -> [RegionMergeCandidateInspection] {
        var colourByID: [String: ColourCompatibilitySample] = [:]
        for sample in report.colourCompatibilitySamples {
            colourByID[sample.candidateID] = sample
        }

        return report.mergeDecisionAudits
            .compactMap { audit -> RegionMergeCandidateInspection? in
                guard let neighbour = audit.neighbour(of: regionID) else { return nil }
                let colour = colourByID[audit.candidateID]
                let colourForSelectedIsA = colour.map { $0.regionA == regionID } ?? true

                return RegionMergeCandidateInspection(
                    neighbourRegionID: neighbour,
                    finalScore: audit.finalScore,
                    accepted: audit.accepted,
                    primaryRejectionReason: audit.primaryRejectionReason,
                    importancePenalty: audit.importancePenalty,
                    passIndex: audit.passIndex,
                    candidateID: audit.candidateID,
                    paletteIndexA: colourForSelectedIsA ? colour?.paletteIndexA : colour?.paletteIndexB,
                    paletteIndexB: colourForSelectedIsA ? colour?.paletteIndexB : colour?.paletteIndexA,
                    redA: colourForSelectedIsA ? colour?.redA : colour?.redB,
                    greenA: colourForSelectedIsA ? colour?.greenA : colour?.greenB,
                    blueA: colourForSelectedIsA ? colour?.blueA : colour?.blueB,
                    redB: colourForSelectedIsA ? colour?.redB : colour?.redA,
                    greenB: colourForSelectedIsA ? colour?.greenB : colour?.greenA,
                    blueB: colourForSelectedIsA ? colour?.blueB : colour?.blueA,
                    rgbDistance: colour?.rgbDistance,
                    hueDifference: colour?.hueDifference,
                    saturationDifference: colour?.saturationDifference,
                    brightnessDifference: colour?.brightnessDifference,
                    normalisedCompatibility: colour?.normalisedCompatibility ?? audit.colourCompatibility
                )
            }
            .sorted { lhs, rhs in
                if lhs.finalScore != rhs.finalScore {
                    return lhs.finalScore > rhs.finalScore
                }
                if lhs.passIndex != rhs.passIndex {
                    return lhs.passIndex < rhs.passIndex
                }
                return lhs.neighbourRegionID < rhs.neighbourRegionID
            }
    }

    /// Infers merge pass / score / parent from the optimisation audit trail.
    private static func mergeInfo(
        for regionID: UInt32,
        in report: OptimisationReport
    ) -> (pass: Int?, score: Double?, parentRegionID: UInt32?, absorbedRegionIDs: [UInt32]) {
        var absorbed: [UInt32] = []
        var latestSurvivorPass: Int?
        var latestSurvivorScore: Double?
        var parentRegionID: UInt32?
        var absorbedAsChildPass: Int?
        var mergeIndex = 0

        for summary in report.passSummaries {
            let end = min(mergeIndex + summary.mergesApplied, report.mergesApplied.count)
            guard mergeIndex < end else {
                mergeIndex = end
                continue
            }

            for merge in report.mergesApplied[mergeIndex..<end] {
                if merge.survivingRegionID == regionID {
                    absorbed.append(merge.absorbedRegionID)
                    latestSurvivorPass = summary.passIndex
                    latestSurvivorScore = merge.mergeScore
                }
                if merge.absorbedRegionID == regionID {
                    parentRegionID = merge.survivingRegionID
                    absorbedAsChildPass = summary.passIndex
                    latestSurvivorScore = merge.mergeScore
                }
            }

            mergeIndex = end
        }

        // Final regions are survivors; parent only appears if this ID was absorbed
        // (normally unreachable via click). Prefer survivor merge metadata.
        let pass = latestSurvivorPass ?? absorbedAsChildPass
        let score = latestSurvivorScore

        return (pass, score, parentRegionID, absorbed)
    }
}
