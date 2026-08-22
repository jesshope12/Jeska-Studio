//
//  GenerationEngine3StudioTestFixtures.swift
//  Jeska StudioTests
//
//  Small deterministic Studio fixtures for S1.0. Does not import Engine 3
//  test-only end-to-end support.
//

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers
import XCTest
@testable import Jeska_Studio

enum GenerationEngine3StudioTestFixtures {
    static let width = 5
    static let height = 5

    /// Row-major RGB triples for a compact multi-colour physical fixture.
    static let rgb: [(UInt8, UInt8, UInt8)] = [
        (255, 0, 0), (255, 0, 0), (255, 0, 0), (0, 255, 0), (255, 255, 0),
        (255, 0, 0), (0, 0, 255), (255, 0, 0), (0, 255, 0), (255, 255, 0),
        (255, 0, 0), (255, 0, 0), (255, 0, 0), (0, 255, 0), (255, 255, 255),
        (0, 255, 0), (0, 255, 0), (0, 255, 0), (0, 255, 0), (255, 255, 255),
        (255, 255, 0), (255, 255, 0), (255, 255, 0), (255, 255, 0), (255, 255, 0),
    ]

    static func writeFixturePNG() throws -> URL {
        precondition(rgb.count == width * height)
        var rgba: [UInt8] = []
        rgba.reserveCapacity(rgb.count * 4)
        for colour in rgb {
            rgba.append(colour.0)
            rgba.append(colour.1)
            rgba.append(colour.2)
            rgba.append(255)
        }

        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else {
            throw XCTSkip("sRGB colour space is unavailable.")
        }
        let bitmapInfo = CGBitmapInfo.byteOrder32Big.union(
            CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue)
        )
        guard let provider = CGDataProvider(data: Data(rgba) as CFData),
              let image = CGImage(
                width: width,
                height: height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: bitmapInfo,
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .relativeColorimetric
              )
        else {
            throw XCTSkip("Unable to construct Studio Engine 3 PNG fixture.")
        }

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("studio-e3-\(UUID().uuidString).png")
        guard let destination = CGImageDestinationCreateWithURL(
            url as CFURL,
            UTType.png.identifier as CFString,
            1,
            nil
        ) else {
            throw XCTSkip("Unable to create PNG destination for Studio Engine 3 fixture.")
        }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else {
            throw XCTSkip("Unable to finalize Studio Engine 3 PNG fixture.")
        }
        return url
    }

    static func writeInvalidPNGNamedFile() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("studio-e3-invalid-\(UUID().uuidString).png")
        try Data("not-a-png".utf8).write(to: url)
        return url
    }
}

@MainActor
enum GenerationEngine3StudioTestWait {
    static func untilGenerationSettles(
        _ viewModel: GeneratorViewModel,
        timeout: TimeInterval = 60
    ) async {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if !viewModel.isGenerating,
               viewModel.completedGenerationArtwork != nil
                || viewModel.quantisationErrorMessage != nil
                || viewModel.importErrorMessage != nil
                || viewModel.segmentationErrorMessage != nil
                || viewModel.optimisationErrorMessage != nil
                || viewModel.numberPlacementErrorMessage != nil
                || viewModel.paletteAssignmentErrorMessage != nil
                || viewModel.exportErrorMessage != nil
            {
                return
            }
            try? await Task.sleep(for: .milliseconds(50))
        }
    }
}

final class RecordingArtworkRepository: ArtworkRepository, @unchecked Sendable {
    private(set) var artworks: [Artwork] = []
    private(set) var savedAssets: ArtworkRuntimeAssets?
    private(set) var savedArtworkID: UUID?
    private(set) var saveRuntimeAssetsCallCount = 0

    func fetchAll() throws -> [Artwork] { artworks }

    func fetch(id: UUID) throws -> Artwork? {
        artworks.first { $0.id == id }
    }

    func create(_ artwork: Artwork) throws {
        artworks.append(artwork)
    }

    func create(_ artwork: Artwork, copyingSourceImageFrom sourceURL: URL) throws {
        artworks.append(artwork)
    }

    func update(_ artwork: Artwork) throws {
        guard let index = artworks.firstIndex(where: { $0.id == artwork.id }) else { return }
        artworks[index] = artwork
    }

    func delete(id: UUID) throws {
        artworks.removeAll { $0.id == id }
    }

    func duplicate(id: UUID) throws -> Artwork {
        guard let original = artworks.first(where: { $0.id == id }) else {
            throw ArtworkPersistenceError.packageNotFound(URL(fileURLWithPath: "/"))
        }
        let copy = Artwork(id: UUID(), name: original.name + " (Copy)")
        artworks.append(copy)
        return copy
    }

    func sourceImageURL(for id: UUID) throws -> URL? { nil }

    func saveRuntimeAssets(_ assets: ArtworkRuntimeAssets, for id: UUID) throws {
        saveRuntimeAssetsCallCount += 1
        savedAssets = assets
        savedArtworkID = id
    }

    func loadRuntimeAssets(for id: UUID) throws -> ArtworkRuntimeAssets? {
        guard savedArtworkID == id else { return nil }
        return savedAssets
    }
}

final class RecordingGenerationEngine3StudioService: GenerationEngine3StudioGenerating, @unchecked Sendable {
    private let inner = GenerationEngine3StudioService()
    private(set) var callCount = 0
    private(set) var sourceURLs: [URL] = []
    private(set) var lastResult: GenerationEngine3StudioGenerationResult?

    func generate(
        sourceURL: URL,
        artworkIdentifier: String,
        artworkTitle: String
    ) throws -> GenerationEngine3StudioGenerationResult {
        callCount += 1
        sourceURLs.append(sourceURL)
        let result = try inner.generate(
            sourceURL: sourceURL,
            artworkIdentifier: artworkIdentifier,
            artworkTitle: artworkTitle
        )
        lastResult = result
        return result
    }
}

final class ThrowingGenerationEngine3StudioService: GenerationEngine3StudioGenerating, @unchecked Sendable {
    func generate(
        sourceURL: URL,
        artworkIdentifier: String,
        artworkTitle: String
    ) throws -> GenerationEngine3StudioGenerationResult {
        throw GenerationEngine3ContractError(
            domain: .import,
            kind: .admissionRejected,
            detail: "Forced Engine 3 failure for Studio integration test."
        )
    }
}
