//
//  GenerationEngineSelection.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Temporary switch between Generation Engine v1, v2, and v3.
///
/// Sprint G4.5 / S1.0 — integration only. Flip `activeVersion` to restore the
/// Connected-Components or paintability-first paths for benchmarking. Does not
/// alter any engine’s algorithms.
enum GenerationEngineVersion: String, Sendable, CaseIterable {
    /// Colour Quantisation → Smart Segmentation → Simplification → Colouring Optimiser → …
    case v1
    /// Colour Quantisation → Visual Analysis → Paintability Decision → Region Builder → …
    case v2
    /// Generation Engine 3 physical chain (E3.64–E3.71) via Studio adapter.
    case v3
}

enum GenerationEngineSelection {
    /// Active generation path for `GeneratorViewModel`.
    ///
    /// Default is `.v3` during development so Studio exercises Generation Engine 3.
    /// Set to `.v2` or `.v1` to benchmark against the unchanged prior engines.
    static var activeVersion: GenerationEngineVersion = .v3
}
