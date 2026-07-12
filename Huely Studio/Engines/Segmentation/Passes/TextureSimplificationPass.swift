//
//  TextureSimplificationPass.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Phase 5.0 — texture-simplification stage of the segmentation pipeline.
///
/// Architecture scaffold only: returns state unchanged.
/// Future phases may collapse photographic texture into paintable masses here.
nonisolated struct TextureSimplificationPass: PaintabilitySegmentationPass {
    var displayName: String { "Texture Simplification" }

    func process(_ state: PaintabilitySegmentationState) throws -> PaintabilitySegmentationState {
        state
    }
}
