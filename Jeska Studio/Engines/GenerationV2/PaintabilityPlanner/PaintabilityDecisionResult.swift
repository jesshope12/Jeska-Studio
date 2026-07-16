//
//  PaintabilityDecisionResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Output from Generation v2 Engine 3: Paintability Decision.
///
/// Carries upstream quantisation and analysis forward with the
/// `PaintabilityPlan` for Region Builder. Contains no region geometry.
nonisolated struct PaintabilityDecisionResult: Sendable {
    let quantisation: ColourQuantisationResult
    let analysis: VisualAnalysis
    let plan: PaintabilityPlan
}
