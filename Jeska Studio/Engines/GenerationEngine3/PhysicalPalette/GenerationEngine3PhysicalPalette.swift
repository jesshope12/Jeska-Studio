//
//  GenerationEngine3PhysicalPalette.swift
//  Jeska Studio
//
//  Generation Engine 3 — immutable physical palette authority.
//
//  Physical Palette Materialization owns this representation. It consumes the
//  E3.64 canonical physical raster and does not mutate it. It is not Palette
//  Design facet content, not region membership, and not Engine 1 palette output.
//

import Foundation

/// Immutable identity of the approved physical-palette materialisation contract.
nonisolated struct GenerationEngine3PhysicalPalettePolicy: Sendable, Hashable, Codable {
    let identifier: String

    static let physicalPaletteV1 = GenerationEngine3PhysicalPalettePolicy(
        identifier: "ge3.physical-palette.v1"
    )

    /// First painter-facing paint number. Numbers are consecutive with no gaps.
    static let firstPaintNumber = 1
}

/// Stable identity of one intentional Physical Palette Materialization pass.
///
/// Callers supply a deterministic raw value. This type never invents UUIDs,
/// timestamps, or process-order identifiers.
nonisolated struct GenerationEngine3PhysicalPalettePassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3PhysicalPalettePassIdentity,
        rhs: GenerationEngine3PhysicalPalettePassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Bit-exact physical colour identity under `ge3.physical-palette.v1`.
///
/// Identity is the palette policy identifier together with the IEEE-754 binary32
/// bit patterns of the canonicalized nonlinear-sRGB Float32 components. Identity
/// is not a decimal string, UUID, object identity, or serialisation format.
nonisolated struct GenerationEngine3PhysicalColourIdentity: Hashable, Sendable, Codable, Comparable {
    let palettePolicyIdentifier: String
    let redBits: UInt32
    let greenBits: UInt32
    let blueBits: UInt32

    static func < (
        lhs: GenerationEngine3PhysicalColourIdentity,
        rhs: GenerationEngine3PhysicalColourIdentity
    ) -> Bool {
        if lhs.palettePolicyIdentifier != rhs.palettePolicyIdentifier {
            return lhs.palettePolicyIdentifier < rhs.palettePolicyIdentifier
        }
        if lhs.redBits != rhs.redBits {
            return lhs.redBits < rhs.redBits
        }
        if lhs.greenBits != rhs.greenBits {
            return lhs.greenBits < rhs.greenBits
        }
        return lhs.blueBits < rhs.blueBits
    }
}

/// Explicit equality key for one canonical physical colour.
///
/// Comparison space is canonical nonlinear sRGB Float32 from
/// `ge3.physical-raster.v1`. Equality is bit-exact after signed-zero
/// canonicalisation. No linearization, Lab, distance, or clustering.
nonisolated struct GenerationEngine3PhysicalPaletteColourKey: Hashable, Sendable, Comparable {
    let redBits: UInt32
    let greenBits: UInt32
    let blueBits: UInt32

    /// Validates raw Float32 components and encodes their canonical bit patterns.
    static func make(red: Float, green: Float, blue: Float) throws -> GenerationEngine3PhysicalPaletteColourKey {
        let components = [red, green, blue]
        guard components.allSatisfy({ $0.isFinite && (0...1).contains($0) }) else {
            throw GenerationEngine3ContractError.physicalPaletteFailure(
                .invalidRasterValues,
                detail: "Physical palette colours require finite Float32 RGB components in [0, 1].",
                importReason: .invalidColourData
            )
        }
        let canonicalRed: Float = red == 0 ? 0 : red
        let canonicalGreen: Float = green == 0 ? 0 : green
        let canonicalBlue: Float = blue == 0 ? 0 : blue
        return GenerationEngine3PhysicalPaletteColourKey(
            redBits: canonicalRed.bitPattern,
            greenBits: canonicalGreen.bitPattern,
            blueBits: canonicalBlue.bitPattern
        )
    }

    static func make(
        _ rgb: GenerationEngine3PhysicalRGB
    ) throws -> GenerationEngine3PhysicalPaletteColourKey {
        try make(red: rgb.red, green: rgb.green, blue: rgb.blue)
    }

    func identity(
        policy: GenerationEngine3PhysicalPalettePolicy
    ) -> GenerationEngine3PhysicalColourIdentity {
        GenerationEngine3PhysicalColourIdentity(
            palettePolicyIdentifier: policy.identifier,
            redBits: redBits,
            greenBits: greenBits,
            blueBits: blueBits
        )
    }

    static func < (
        lhs: GenerationEngine3PhysicalPaletteColourKey,
        rhs: GenerationEngine3PhysicalPaletteColourKey
    ) -> Bool {
        if lhs.redBits != rhs.redBits {
            return lhs.redBits < rhs.redBits
        }
        if lhs.greenBits != rhs.greenBits {
            return lhs.greenBits < rhs.greenBits
        }
        return lhs.blueBits < rhs.blueBits
    }
}

/// Lineage binding from a materialised palette to the consumed physical raster.
///
/// Stores identity and dimension facts only. Does not copy raster storage and
/// does not record region membership.
nonisolated struct GenerationEngine3PhysicalPaletteRasterBinding: Sendable, Hashable {
    let sourceIdentity: GenerationEngine3SourceIdentity
    let interpretationPolicy: GenerationEngine3RasterInterpretationPolicy
    let decoderImplementationIdentity: String
    let sourceColourInterpretation: GenerationEngine3SourceColourInterpretation
    let width: Int
    let height: Int
    let pixelCount: Int
    let encodedByteCount: Int
}

/// One immutable physical palette colour.
nonisolated struct GenerationEngine3PhysicalPaletteColour: Sendable, Hashable {
    let identity: GenerationEngine3PhysicalColourIdentity
    let paintNumber: Int
    let rgb: GenerationEngine3PhysicalRGB
    let sampleCount: UInt64
}

/// Immutable physical palette produced from one decoded physical raster.
nonisolated struct GenerationEngine3PhysicalPalette: Sendable, Hashable {
    let policy: GenerationEngine3PhysicalPalettePolicy
    let passIdentity: GenerationEngine3PhysicalPalettePassIdentity
    let runIdentity: GenerationEngine3RunIdentity
    let configurationIdentity: GenerationEngine3ConfigurationIdentity
    let rasterBinding: GenerationEngine3PhysicalPaletteRasterBinding
    let colours: [GenerationEngine3PhysicalPaletteColour]

    var colourCount: Int { colours.count }

    func colour(paintNumber: Int) -> GenerationEngine3PhysicalPaletteColour? {
        colours.first { $0.paintNumber == paintNumber }
    }

    func colour(
        identity: GenerationEngine3PhysicalColourIdentity
    ) -> GenerationEngine3PhysicalPaletteColour? {
        colours.first { $0.identity == identity }
    }
}
