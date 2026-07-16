//
//  PaintabilityPlan.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// High-level plan describing how the quantised image should become paintable regions.
///
/// Produced by Generation v2 Engine 3 (Paintability Planner). Properties are architectural
/// placeholders until planning algorithms are implemented.
nonisolated struct PaintabilityPlan: Sendable, Equatable {
    /// `true` while this plan has not been populated by a real planner pass.
    let isPlaceholder: Bool
    /// Reserved target region budget (unset in the scaffold).
    let targetRegionCount: Int?
    /// Reserved notes for region-construction guidance.
    let guidance: String?

    /// Empty plan used by the Generation v2 architectural scaffold.
    static let empty = PaintabilityPlan(
        isPlaceholder: true,
        targetRegionCount: nil,
        guidance: nil
    )
}
