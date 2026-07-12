//
//  PaintabilityGroupingPass.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Phase 5.0 — paintability-grouping stage of the segmentation pipeline.
///
/// Architecture scaffold only: returns state unchanged.
/// Future phases may group compatible interior components into paintable regions.
nonisolated struct PaintabilityGroupingPass: PaintabilitySegmentationPass {
    var displayName: String { "Paintability Grouping" }

    func process(_ state: PaintabilitySegmentationState) throws -> PaintabilitySegmentationState {
        state
    }
}
