//
//  GenerationEngine3PhysicalExportColourProjection.swift
//  Jeska Studio
//
//  Same-space 8-bit projection of E3.65 nonlinear-sRGB Float32 components.
//  This is not a colour-space conversion and not a new palette authority.
//

import Foundation

nonisolated enum GenerationEngine3PhysicalExportColourProjection {
    /// Projects a canonical nonlinear-sRGB Float32 component in `[0, 1]` to a
    /// display byte. Exact IEEE-754 bits remain recorded separately in
    /// `palette.json` when the physical export path writes them.
    static func displayByte(from component: Float) -> UInt8 {
        let scaled = Double(component) * 255.0
        let rounded = scaled.rounded(.toNearestOrAwayFromZero)
        if rounded >= 255 { return 255 }
        if rounded <= 0 { return 0 }
        return UInt8(rounded)
    }
}
