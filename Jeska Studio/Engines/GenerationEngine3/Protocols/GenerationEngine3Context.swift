//
//  GenerationEngine3Context.swift
//  Jeska Studio
//
//  Generation Engine 3 — run-scoped context contract.
//

import Foundation

/// Run-scoped context threaded through Generation Engine 3.
///
/// Holds run identity and configuration posture only. Authored meaning lives in
/// the Canonical Artwork Model under domain ownership — not in this context.
nonisolated protocol GenerationEngine3Context: Sendable {
    associatedtype Configuration: GenerationEngine3Configuration

    /// Identity of this authoring run.
    var runIdentity: GenerationEngine3RunIdentity { get }

    /// Authoring configuration posture for the run.
    var configuration: Configuration { get }
}
