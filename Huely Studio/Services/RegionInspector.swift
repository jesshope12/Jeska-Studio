//
//  RegionInspector.swift
//  Huely Studio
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

    var id: UInt32 { regionID }
}

/// Builds inspector snapshots from existing Stage 9/10 + optimisation outputs.
enum RegionInspectorSnapshotBuilder {
    static func snapshot(
        regionID: UInt32,
        paletteAssignment: PaletteAssignmentResult,
        optimisationReport: OptimisationReport?,
        importanceCache: ImportanceCache? = nil
    ) -> RegionInspectorSnapshot? {
        guard let region = paletteAssignment.regions.first(where: { $0.id == regionID }) else {
            return nil
        }

        let assignment = paletteAssignment.assignments.first(where: { $0.regionID == regionID })
        let placement = paletteAssignment.placements.first(where: { $0.regionID == regionID })
        let mergeInfo = optimisationReport.map { Self.mergeInfo(for: regionID, in: $0) }
        let importance = importanceCache?.importance(for: regionID)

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
            neighbourConsistency: importance?.neighbourConsistency
        )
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
