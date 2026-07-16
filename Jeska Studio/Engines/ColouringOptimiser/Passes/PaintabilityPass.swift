//
//  PaintabilityPass.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Phase 4.0 — paintability stage of the paintability pipeline.
///
/// Architecture scaffold only: returns state unchanged.
/// Future phases may improve region paintability here.
nonisolated struct PaintabilityPass: PaintabilityOptimisationPass {
    var displayName: String { "Paintability" }

    func process(_ state: PaintabilityPipelineState) throws -> PaintabilityPipelineState {
        state
    }
}
