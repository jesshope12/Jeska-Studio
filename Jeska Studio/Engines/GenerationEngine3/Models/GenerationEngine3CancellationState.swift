//
//  GenerationEngine3CancellationState.swift
//  Jeska Studio
//
//  Generation Engine 3 — Generation Run cancellation (execution state only).
//

import Foundation

/// Cancellation flag for one Generation Run.
///
/// Represents execution state only. No cancellation behaviour or pipeline
/// interruption is defined here.
nonisolated enum GenerationEngine3CancellationState: String, Sendable, Hashable {
    case notCancelled
    case cancelled

    var isCancelled: Bool { self == .cancelled }
}
