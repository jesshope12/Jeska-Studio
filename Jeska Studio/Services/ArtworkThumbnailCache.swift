//
//  ArtworkThumbnailCache.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import AppKit
import Foundation

/// In-memory cache of decoded artwork thumbnails for Studio UI.
///
/// UI-layer only: does not touch repositories, persistence, or package writers.
/// Avoids repeatedly decoding large source images while scrolling grids.
final class ArtworkThumbnailCache: @unchecked Sendable {
    static let shared = ArtworkThumbnailCache()

    private let cache = NSCache<NSString, NSImage>()

    init(countLimit: Int = 256, totalCostLimit: Int = 64 * 1024 * 1024) {
        cache.countLimit = countLimit
        cache.totalCostLimit = totalCostLimit
    }

    func image(for key: String) -> NSImage? {
        cache.object(forKey: key as NSString)
    }

    func setImage(_ image: NSImage, for key: String, cost: Int? = nil) {
        let resolvedCost = cost ?? approximateCost(of: image)
        cache.setObject(image, forKey: key as NSString, cost: resolvedCost)
    }

    func removeImage(for key: String) {
        cache.removeObject(forKey: key as NSString)
    }

    func removeAll() {
        cache.removeAllObjects()
    }

    /// Drops every cached entry for an artwork (all size variants).
    func removeAll(forArtworkID id: UUID) {
        // NSCache does not support key enumeration; size-tier keys are removed
        // opportunistically via explicit invalidation of known tiers.
        for size in ThumbnailPixelSize.allCases {
            removeImage(for: Self.cacheKey(artworkID: id, maxPixelSize: size.rawValue))
        }
    }

    static func cacheKey(artworkID: UUID, maxPixelSize: Int) -> String {
        "\(artworkID.uuidString)#\(maxPixelSize)"
    }

    private func approximateCost(of image: NSImage) -> Int {
        if let rep = image.representations.first as? NSBitmapImageRep {
            return max(rep.pixelsWide * rep.pixelsHigh * 4, 1)
        }
        return max(Int(image.size.width * image.size.height) * 4, 1)
    }
}

/// Discrete thumbnail decode sizes used by Studio surfaces.
enum ThumbnailPixelSize: Int, CaseIterable {
    case compact = 320
    case detail = 720
}
