//
//  KMeansClusterer.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation
import simd

/// K-means clustering for RGB pixel samples.
nonisolated enum KMeansClusterer {
    typealias RGBPixel = PixelBuffer.RGBPixel

    private static let maximumTrainingSamples = 25_000
    private static let maximumIterations = 25
    private static let convergenceThreshold: Float = 0.0001

    static func cluster(pixels: [RGBPixel], count k: Int) -> [RGBPixel] {
        guard k > 0, !pixels.isEmpty else { return [] }

        let trainingSamples = trainingSet(from: pixels)
        var centroids = initialiseCentroids(from: trainingSamples, count: k)

        for _ in 0..<maximumIterations {
            var grouped = Array(repeating: [RGBPixel](), count: k)
            grouped.reserveCapacity(k)

            for pixel in trainingSamples {
                let nearestIndex = nearestCentroidIndex(for: pixel, centroids: centroids)
                grouped[nearestIndex].append(pixel)
            }

            var maxShift: Float = 0
            for index in 0..<k {
                guard !grouped[index].isEmpty else { continue }

                let updated = mean(of: grouped[index])
                maxShift = max(maxShift, distance(updated, centroids[index]))
                centroids[index] = updated
            }

            if maxShift < convergenceThreshold {
                break
            }
        }

        return centroids
    }

    static func mapPixels(_ pixels: [RGBPixel], to centroids: [RGBPixel]) -> [RGBPixel] {
        pixels.map { pixel in
            centroids[nearestCentroidIndex(for: pixel, centroids: centroids)]
        }
    }

    private static func trainingSet(from pixels: [RGBPixel]) -> [RGBPixel] {
        guard pixels.count > maximumTrainingSamples else { return pixels }

        let stride = max(pixels.count / maximumTrainingSamples, 1)
        return Swift.stride(from: 0, to: pixels.count, by: stride).map { pixels[$0] }
    }

    /// K-means++ style centroid seeding for stable palette selection.
    private static func initialiseCentroids(from pixels: [RGBPixel], count k: Int) -> [RGBPixel] {
        guard !pixels.isEmpty else { return [] }

        var centroids: [RGBPixel] = [pixels[0]]
        var generator = SystemRandomNumberGenerator()

        while centroids.count < k {
            var distances = [Float]()
            distances.reserveCapacity(pixels.count)

            for pixel in pixels {
                let nearest = centroids.map { distance(pixel, $0) }.min() ?? 0
                distances.append(nearest * nearest)
            }

            let total = distances.reduce(0, +)
            guard total > 0 else { break }

            var target = Float.random(in: 0..<total, using: &generator)
            var added = false

            for (index, value) in distances.enumerated() {
                target -= value
                if target <= 0 {
                    centroids.append(pixels[index])
                    added = true
                    break
                }
            }

            if !added {
                centroids.append(pixels[centroids.count % pixels.count])
            }
        }

        return centroids
    }

    private static func nearestCentroidIndex(for pixel: RGBPixel, centroids: [RGBPixel]) -> Int {
        var nearestIndex = 0
        var nearestDistance = Float.greatestFiniteMagnitude

        for (index, centroid) in centroids.enumerated() {
            let candidateDistance = distance(pixel, centroid)
            if candidateDistance < nearestDistance {
                nearestDistance = candidateDistance
                nearestIndex = index
            }
        }

        return nearestIndex
    }

    private static func mean(of pixels: [RGBPixel]) -> RGBPixel {
        var total = RGBPixel.zero
        for pixel in pixels {
            total += pixel
        }
        return total / Float(pixels.count)
    }

    private static func distance(_ lhs: RGBPixel, _ rhs: RGBPixel) -> Float {
        simd_distance(lhs, rhs)
    }
}

private nonisolated extension PixelBuffer.RGBPixel {
    static var zero: PixelBuffer.RGBPixel { .init(0, 0, 0) }
}
