//
//  GeneratorEngine.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// A single step in the Huely Studio generator pipeline.
///
/// Each engine accepts typed input, produces typed output, and can be composed
/// independently. Region detection and numbering will be added as separate engines.
nonisolated protocol GeneratorEngine: Sendable {
    associatedtype Input: Sendable
    associatedtype Output: Sendable

    nonisolated func process(_ input: Input) throws -> Output
}
