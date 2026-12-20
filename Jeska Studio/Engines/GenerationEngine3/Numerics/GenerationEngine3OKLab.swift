//
//  GenerationEngine3OKLab.swift
//  Jeska Studio
//
//  Generation Engine 3 — immutable binary64 OKLab triple.
//
//  One stored L, a and b. The L accessor reads this stored triple.
//  This value does not clamp, interpret, or replace physical colour identity.
//

import Foundation

/// Immutable binary64 OKLab colour.
///
/// Construction canonicalises signed zero to positive zero. It does not
/// clamp components and does not admit non-finite values.
nonisolated struct GenerationEngine3OKLab: Sendable, Hashable {
    let L: Double
    let a: Double
    let b: Double

    init(L: Double, a: Double, b: Double) throws {
        guard L.isFinite, a.isFinite, b.isFinite else {
            throw GenerationEngine3OKLabMath.Failure.rejectedNonFiniteIntermediate
        }
        self.L = L == 0 ? 0 : L
        self.a = a == 0 ? 0 : a
        self.b = b == 0 ? 0 : b
    }
}
