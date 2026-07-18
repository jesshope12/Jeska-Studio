//
//  WebPImageEncoder.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Encodes `CGImage` values for `.jeska` visual assets (`preview.webp`, `lineart.webp`).
///
/// Sprint S2.2 temporary behaviour: ImageIO WebP writing is unavailable on the
/// current toolchain, so payloads are encoded as PNG. Filenames and writer
/// interfaces remain `.webp` per `EXPORT_FORMAT.md`; proper WebP encoding lands
/// in a later sprint.
nonisolated enum WebPImageEncoder {
    static func encode(_ image: CGImage, file: JeskaPackageFile) throws -> Data {
        if let webP = encode(image, as: .webP) {
            return webP
        }
        // Temporary fallback — keep package complete until WebP write support lands.
        if let png = encode(image, as: .png) {
            return png
        }
        throw JeskaPackageWriteError.encodingFailed(file)
    }

    // MARK: - Private

    private static func encode(_ image: CGImage, as type: UTType) -> Data? {
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            data as CFMutableData,
            type.identifier as CFString,
            1,
            nil
        ) else {
            return nil
        }

        CGImageDestinationAddImage(destination, image, nil)

        guard CGImageDestinationFinalize(destination), !data.isEmpty else {
            return nil
        }

        return data as Data
    }
}
