//
//  GenerationEngine3CubeRootMath.swift
//  Jeska Studio
//
//  Generation Engine 3 — provisional correctly rounded binary64 cube root.
//
//  This authority is not accepted until the independent extended audit
//  passes. It is not connected to raster measurement or OKLab.
//

import Foundation

nonisolated enum GenerationEngine3CubeRootMath {
    enum Failure: Error, Equatable, Sendable {
        case rejectedInput
        case rejectedRoundingMode
        case rejectedNonFiniteResult
        case unexpectedStatus(Int32)
    }

    /// Correctly rounded binary64 cube root for finite `x > 0` and `+0`.
    ///
    /// Fail-closes for `-0`, negative values, NaN, infinities, a non-default
    /// rounding mode, and any non-finite result. Does not call platform
    /// `cbrt` or `pow(x, 1/3)`.
    static func correctlyRoundedCubeRoot(ofNonnegativeFinite x: Double) throws -> Double {
        var result = 0.0
        let status = jeska_ge3_cbrt_nonnegative(x, &result)
        switch status {
        case 0:
            return result
        case 1:
            throw Failure.rejectedInput
        case 2:
            throw Failure.rejectedRoundingMode
        case 3:
            throw Failure.rejectedNonFiniteResult
        default:
            throw Failure.unexpectedStatus(status)
        }
    }
}
