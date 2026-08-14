//
//  JeskaPackagePaletteColour.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// One palette entry written to `palette.json`.
///
/// Conceptual responsibilities from `EXPORT_FORMAT.md`: identifier, display
/// number, and display colour — populated from the generated export palette.
///
/// Engine 3 physical export additionally records IEEE-754 binary32 bit
/// patterns of the E3.65 nonlinear-sRGB components. Those bits are an additive
/// exact-colour projection, not a second palette authority. Legacy packages
/// omit them.
nonisolated struct JeskaPackagePaletteColour: Sendable, Equatable, Codable {
    let id: String
    let displayNumber: Int
    let red: UInt8
    let green: UInt8
    let blue: UInt8
    let redBits: UInt32?
    let greenBits: UInt32?
    let blueBits: UInt32?

    init(
        id: String,
        displayNumber: Int,
        red: UInt8,
        green: UInt8,
        blue: UInt8,
        redBits: UInt32? = nil,
        greenBits: UInt32? = nil,
        blueBits: UInt32? = nil
    ) {
        self.id = id
        self.displayNumber = displayNumber
        self.red = red
        self.green = green
        self.blue = blue
        self.redBits = redBits
        self.greenBits = greenBits
        self.blueBits = blueBits
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case displayNumber
        case red
        case green
        case blue
        case redBits
        case greenBits
        case blueBits
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        displayNumber = try container.decode(Int.self, forKey: .displayNumber)
        red = try container.decode(UInt8.self, forKey: .red)
        green = try container.decode(UInt8.self, forKey: .green)
        blue = try container.decode(UInt8.self, forKey: .blue)
        redBits = try container.decodeIfPresent(UInt32.self, forKey: .redBits)
        greenBits = try container.decodeIfPresent(UInt32.self, forKey: .greenBits)
        blueBits = try container.decodeIfPresent(UInt32.self, forKey: .blueBits)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(displayNumber, forKey: .displayNumber)
        try container.encode(red, forKey: .red)
        try container.encode(green, forKey: .green)
        try container.encode(blue, forKey: .blue)
        try container.encodeIfPresent(redBits, forKey: .redBits)
        try container.encodeIfPresent(greenBits, forKey: .greenBits)
        try container.encodeIfPresent(blueBits, forKey: .blueBits)
    }
}
