//
//  ImageImportService.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

enum ImageImportError: LocalizedError {
    case unsupportedFormat
    case unreadable
    case accessDenied

    var errorDescription: String? {
        switch self {
        case .unsupportedFormat:
            "Only PNG and JPG images are supported."
        case .unreadable:
            "The selected image could not be read."
        case .accessDenied:
            "Jeska Studio does not have permission to open this file."
        }
    }
}

/// Loads and validates PNG and JPG images for the generator workspace.
struct ImageImportService: Sendable {
    static let supportedContentTypes: [UTType] = [.png, .jpeg]

    func importImage(from url: URL) throws -> ImportedImage {
        let didStartAccessing = url.startAccessingSecurityScopedResource()
        defer {
            if didStartAccessing {
                url.stopAccessingSecurityScopedResource()
            }
        }

        guard Self.isSupported(url: url) else {
            throw ImageImportError.unsupportedFormat
        }

        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else {
            throw ImageImportError.unreadable
        }

        let normalizedImage = try PixelBuffer.normalizedImage(from: cgImage)

        return ImportedImage(cgImage: normalizedImage, sourceURL: url)
    }

    static func isSupported(url: URL) -> Bool {
        if let contentType = try? url.resourceValues(forKeys: [.contentTypeKey]).contentType {
            return contentType.conforms(to: .png) || contentType.conforms(to: .jpeg)
        }

        let ext = url.pathExtension.lowercased()
        return ext == "png" || ext == "jpg" || ext == "jpeg"
    }
}
