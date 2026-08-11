//
//  GenerationEngine3PhysicalRasterMath.swift
//  Jeska Studio
//
//  Generation Engine 3 — policy-v1 scalar colour and alpha arithmetic.
//

import Foundation

nonisolated enum GenerationEngine3PhysicalRasterMath {
    @inline(never)
    static func roundedMultiply(_ lhs: Double, _ rhs: Double) -> Double { lhs * rhs }

    @inline(never)
    static func roundedAdd(_ lhs: Double, _ rhs: Double) -> Double { lhs + rhs }

    @inline(never)
    static func roundedSubtract(_ lhs: Double, _ rhs: Double) -> Double { lhs - rhs }

    @inline(never)
    static func roundedDivide(_ lhs: Double, _ rhs: Double) -> Double { lhs / rhs }

    static func straightComponent(
        fromPremultiplied component: Double,
        alpha: Double
    ) throws -> Double {
        guard component.isFinite, alpha.isFinite, alpha > 0, alpha <= 1,
              component >= 0, component <= alpha
        else {
            throw GenerationEngine3ContractError.importFailure(
                .invalidAlpha,
                detail: "Premultiplied source component/alpha pair is invalid."
            )
        }
        let straight = roundedDivide(component, alpha)
        guard straight.isFinite, (0...1).contains(straight) else {
            throw GenerationEngine3ContractError.importFailure(
                .invalidColourData,
                detail: "Unpremultiplication produced invalid straight colour."
            )
        }
        return straight
    }

    static func decodeTransfer(_ encoded: Double) -> Double {
        if encoded <= 0.04045 {
            return roundedDivide(encoded, 12.92)
        }
        let numerator = roundedAdd(encoded, 0.055)
        let base = roundedDivide(numerator, 1.055)
        return Foundation.pow(base, 2.4)
    }

    static func encodeTransfer(_ linear: Double) -> Double {
        if linear <= 0.0031308 {
            return roundedMultiply(12.92, linear)
        }
        let power = Foundation.pow(linear, roundedDivide(1, 2.4))
        return roundedSubtract(roundedMultiply(1.055, power), 0.055)
    }

    static func convertDisplayP3ToLinearSRGB(
        _ source: (red: Double, green: Double, blue: Double)
    ) -> (red: Double, green: Double, blue: Double) {
        let red = roundedAdd(
            roundedMultiply(0x1.3995adecae757p+0, source.red),
            roundedMultiply(-0x1.ccad6f6573abcp-3, source.green)
        )
        let green = roundedAdd(
            roundedMultiply(-0x1.5887d3a184d2ep-5, source.red),
            roundedMultiply(0x1.0ac43e9d0c269p+0, source.green)
        )
        let blueRG = roundedAdd(
            roundedMultiply(-0x1.41bddfaf4a27bp-6, source.red),
            roundedMultiply(-0x1.4217debed3e32p-4, source.green)
        )
        let blue = roundedAdd(
            blueRG,
            roundedMultiply(0x1.1928756aaa66dp+0, source.blue)
        )
        return (red, green, blue)
    }

    static func canonicalComponent(linearSource: Double, alpha: Double) throws -> Float {
        guard linearSource.isFinite, alpha.isFinite,
              (0...1).contains(linearSource), (0...1).contains(alpha)
        else {
            throw GenerationEngine3ContractError.importFailure(
                .invalidColourData,
                detail: "Linear colour or alpha is invalid before compositing."
            )
        }
        let oneMinusAlpha = roundedSubtract(1, alpha)
        let sourceTerm = roundedMultiply(alpha, linearSource)
        let whiteTerm = roundedMultiply(oneMinusAlpha, 1)
        let composited = roundedAdd(sourceTerm, whiteTerm)
        let encoded = clampUnit(encodeTransfer(clampUnit(composited)))
        let result = Float(encoded)
        guard result.isFinite, (0...1).contains(result) else {
            throw GenerationEngine3ContractError.importFailure(
                .invalidColourData,
                detail: "Canonical Float32 conversion produced an invalid component."
            )
        }
        return result == 0 ? 0 : result
    }

    static func clampUnit(_ value: Double) -> Double {
        min(1, max(0, value))
    }
}
