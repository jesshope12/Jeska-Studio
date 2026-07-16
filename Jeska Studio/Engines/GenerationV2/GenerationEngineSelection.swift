//
//  GenerationEngineSelection.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Temporary switch between Generation Engine v1 and Generation Engine v2.
///
/// Sprint G4.5 — integration only. Flip `activeVersion` to restore the
/// Connected-Components production path for benchmarking. Does not alter
/// either engine’s algorithms.
enum GenerationEngineVersion: String, Sendable, CaseIterable {
    /// Colour Quantisation → Smart Segmentation → Simplification → Colouring Optimiser → …
    case v1
    /// Colour Quantisation → Visual Analysis → Paintability Decision → Region Builder → …
    case v2
}

enum GenerationEngineSelection {
    /// Active generation path for `GeneratorViewModel`.
    ///
    /// Default is `.v2` during development so Studio exercises the paintability-first
    /// pipeline. Set to `.v1` to benchmark against the unchanged production engine.
    static var activeVersion: GenerationEngineVersion = .v2
}
