//
//  GenerationEngine3.swift
//  Jeska Studio
//
//  Generation Engine 3 — top-level engine contract.
//

import Foundation

/// Top-level contract for Generation Engine 3.
///
/// Generation Engine 3 is a deterministic paint-by-number artwork authoring
/// system. It owns authorship from source admission through validated
/// publication. It does not own Painting Engine behaviour, freehand
/// interaction, or consumer progress.
///
/// This protocol defines compositional contracts only. No generation behaviour
/// is provided here.
nonisolated protocol GenerationEngine3: Sendable {
    /// Authoring configuration posture type used by this engine.
    associatedtype Configuration: GenerationEngine3Configuration

    /// Pipeline progression contract used by this engine.
    associatedtype Pipeline: GenerationEngine3Pipeline

    /// Run-scoped context type threaded through the engine.
    associatedtype Context: GenerationEngine3Context where Context.Configuration == Configuration
}
