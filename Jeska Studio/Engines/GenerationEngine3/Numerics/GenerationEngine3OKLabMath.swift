//
//  GenerationEngine3OKLabMath.swift
//  Jeska Studio
//
//  Generation Engine 3 — CSS Color 4 D65 OKLab numerical conversion kernel.
//
//  Canonical nonlinear-sRGB Float32 is promoted exactly to binary64, decoded
//  with the existing physical transfer authority, then converted by the
//  two-step XYZ D65 and LMS matrices. Cube roots use the CORE-MATH authority.
//  This kernel does not measure rasters, compute ΔE_OK, or alter physical
//  colour identity.
//

import Foundation

/// Pure OKLab conversion authority.
///
/// Matrix coefficients are the CSS Color 4 D65 binary64 values frozen for
/// Generation Engine 3. The fused Ottosson linear-sRGB-to-LMS matrix is not
/// used. Each row is evaluated left-to-right with the existing rounded
/// multiply and add barriers.
nonisolated enum GenerationEngine3OKLabMath {
    enum Failure: Error, Equatable, Sendable {
        case rejectedInput
        case rejectedNonFiniteIntermediate
        case rejectedNegativeLMS
        case rejectedNegativeZeroLMS
        case rejectedCubeRoot
    }

    /// Converts one canonical nonlinear-sRGB Float32 pixel to OKLab.
    static func convert(
        canonicalNonlinearSRGB pixel: GenerationEngine3PhysicalRGB
    ) throws -> GenerationEngine3OKLab {
        try convertCanonicalNonlinearSRGB(
            red: pixel.red,
            green: pixel.green,
            blue: pixel.blue
        )
    }

    /// Converts canonical nonlinear-sRGB Float32 components to OKLab.
    ///
    /// Components must be finite Float32 values in `[0, 1]`. Signed zero is
    /// canonicalised to positive zero before promotion. The conversion does
    /// not clamp OKLab output.
    static func convertCanonicalNonlinearSRGB(
        red: Float,
        green: Float,
        blue: Float
    ) throws -> GenerationEngine3OKLab {
        let canonicalRed = try canonicalFloat32Component(red)
        let canonicalGreen = try canonicalFloat32Component(green)
        let canonicalBlue = try canonicalFloat32Component(blue)

        let linearRed = try decodeFinite(Double(canonicalRed))
        let linearGreen = try decodeFinite(Double(canonicalGreen))
        let linearBlue = try decodeFinite(Double(canonicalBlue))

        return try convertLinearSRGB(
            red: linearRed,
            green: linearGreen,
            blue: linearBlue
        )
    }

    /// Linear-sRGB to OKLab conversion used after transfer decode.
    ///
    /// Production conversion reaches this path only with finite decoded
    /// components. Tests also use it to exercise LMS admission.
    static func convertLinearSRGB(
        red: Double,
        green: Double,
        blue: Double
    ) throws -> GenerationEngine3OKLab {
        guard red.isFinite, green.isFinite, blue.isFinite else {
            throw Failure.rejectedNonFiniteIntermediate
        }

        let x = try finiteRow(
            0x1.a649c610130b1p-2, 0x1.6e2a96ccdcb17p-2, 0x1.719fe95deff92p-3,
            red, green, blue
        )
        let y = try finiteRow(
            0x1.b37c144093a36p-3, 0x1.6e2a96ccdcb17p-1, 0x1.27b32117f32dbp-4,
            red, green, blue
        )
        let z = try finiteRow(
            0x1.3cb7548c0e484p-6, 0x1.e838c9112641fp-4, 0x1.e6ac26776ae5ep-1,
            red, green, blue
        )

        let lmsL = try admittedLMS(
            finiteRow(
                0x1.a356e8b3c5a56p-1, 0x1.72978dfc944fcp-2, -0x1.07eefa278e51fp-3,
                x, y, z
            )
        )
        let lmsM = try admittedLMS(
            finiteRow(
                0x1.0e33bc5e266c8p-5, 0x1.dbcb7cce3b4d4p-1, 0x1.2818dbfcd3b01p-5,
                x, y, z
            )
        )
        let lmsS = try admittedLMS(
            finiteRow(
                0x1.8aaae396cf22cp-5, 0x1.0e94ceccc0da3p-2, 0x1.4460618774bf8p-1,
                x, y, z
            )
        )

        let lRoot = try cubeRoot(lmsL)
        let mRoot = try cubeRoot(lmsM)
        let sRoot = try cubeRoot(lmsS)

        let L = try finiteRow(
            0x1.af02a5bd89727p-3, 0x1.965511a7bdcc2p-1, -0x1.0add8b9014550p-8,
            lRoot, mRoot, sRoot
        )
        let a = try finiteRow(
            0x1.fa5e1ca053eeep+0, -0x1.36dc1c4f757ffp+1, 0x1.cd686ffa5c437p-2,
            lRoot, mRoot, sRoot
        )
        let b = try finiteRow(
            0x1.a8696dce517a5p-6, 0x1.90c774327a5efp-1, -0x1.9e0abfa0eceacp-1,
            lRoot, mRoot, sRoot
        )

        return try GenerationEngine3OKLab(L: L, a: a, b: b)
    }

    /// Rejects LMS values that the cube-root authority cannot accept.
    static func admittedLMS(_ value: Double) throws -> Double {
        guard value.isFinite else {
            throw Failure.rejectedNonFiniteIntermediate
        }
        if value.bitPattern == 0x8000_0000_0000_0000 {
            throw Failure.rejectedNegativeZeroLMS
        }
        guard value >= 0 else {
            throw Failure.rejectedNegativeLMS
        }
        return value
    }

    private static func canonicalFloat32Component(_ value: Float) throws -> Float {
        guard value.isFinite, (0...1).contains(value) else {
            throw Failure.rejectedInput
        }
        return value == 0 ? 0 : value
    }

    private static func decodeFinite(_ encoded: Double) throws -> Double {
        let linear = GenerationEngine3PhysicalRasterMath.decodeTransfer(encoded)
        guard linear.isFinite else {
            throw Failure.rejectedNonFiniteIntermediate
        }
        return linear
    }

    private static func finiteRow(
        _ m0: Double,
        _ m1: Double,
        _ m2: Double,
        _ x: Double,
        _ y: Double,
        _ z: Double
    ) throws -> Double {
        let term0 = GenerationEngine3PhysicalRasterMath.roundedMultiply(m0, x)
        let term1 = GenerationEngine3PhysicalRasterMath.roundedMultiply(m1, y)
        let term2 = GenerationEngine3PhysicalRasterMath.roundedMultiply(m2, z)
        let sum01 = GenerationEngine3PhysicalRasterMath.roundedAdd(term0, term1)
        let result = GenerationEngine3PhysicalRasterMath.roundedAdd(sum01, term2)
        guard term0.isFinite, term1.isFinite, term2.isFinite,
              sum01.isFinite, result.isFinite
        else {
            throw Failure.rejectedNonFiniteIntermediate
        }
        return result
    }

    private static func cubeRoot(_ value: Double) throws -> Double {
        do {
            let root = try GenerationEngine3CubeRootMath.correctlyRoundedCubeRoot(
                ofNonnegativeFinite: value
            )
            guard root.isFinite else {
                throw Failure.rejectedNonFiniteIntermediate
            }
            return root
        } catch let failure as Failure {
            throw failure
        } catch {
            throw Failure.rejectedCubeRoot
        }
    }
}
