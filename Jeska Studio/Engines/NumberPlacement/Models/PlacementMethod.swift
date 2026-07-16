//
//  PlacementMethod.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// How a label position was selected for a region.
nonisolated enum PlacementMethod: Sendable, Equatable, CustomStringConvertible {
    /// Scored interior candidate with positive edge clearance.
    case primary
    /// Deterministic fallback when no ideal interior position exists
    /// (e.g. single-pixel or fully boundary-thin regions).
    case fallback

    var description: String {
        switch self {
        case .primary:
            "primary"
        case .fallback:
            "fallback"
        }
    }
}
