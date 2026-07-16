//
//  RegionHitTesting.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

/// Maps preview view taps onto `RegionLabelMap` pixel coordinates.
///
/// Display-only — does not mutate label maps or engine state.
enum RegionHitTesting {
    /// Converts a point in the preview container into a region ID.
    ///
    /// - Parameters:
    ///   - location: Tap location in the container’s coordinate space.
    ///   - containerSize: Size of the tappable preview container.
    ///   - imageWidth / imageHeight: Pixel dimensions of the label map / preview.
    ///   - labelMap: Final post-optimisation label map.
    /// - Returns: Region ID (> 0), or `nil` when the tap misses the fitted image
    ///   or lands on an unassigned pixel.
    static func regionID(
        at location: CGPoint,
        containerSize: CGSize,
        imageWidth: Int,
        imageHeight: Int,
        labelMap: RegionLabelMap
    ) -> UInt32? {
        guard imageWidth > 0,
              imageHeight > 0,
              containerSize.width > 0,
              containerSize.height > 0,
              labelMap.width == imageWidth,
              labelMap.height == imageHeight
        else {
            return nil
        }

        let fitted = fittedImageRect(
            containerSize: containerSize,
            imageWidth: imageWidth,
            imageHeight: imageHeight
        )

        guard fitted.contains(location) else {
            return nil
        }

        let relativeX = (location.x - fitted.minX) / fitted.width
        let relativeY = (location.y - fitted.minY) / fitted.height
        let pixelX = Int(relativeX * CGFloat(imageWidth))
        let pixelY = Int(relativeY * CGFloat(imageHeight))

        guard pixelX >= 0, pixelX < imageWidth, pixelY >= 0, pixelY < imageHeight else {
            return nil
        }

        let label = labelMap.label(atX: pixelX, y: pixelY)
        return label > 0 ? label : nil
    }

    /// Aspect-fit rectangle of the image inside its container (letterboxing aware).
    static func fittedImageRect(
        containerSize: CGSize,
        imageWidth: Int,
        imageHeight: Int
    ) -> CGRect {
        let imageSize = CGSize(width: imageWidth, height: imageHeight)
        let scale = min(
            containerSize.width / imageSize.width,
            containerSize.height / imageSize.height
        )
        let drawnSize = CGSize(
            width: imageSize.width * scale,
            height: imageSize.height * scale
        )
        return CGRect(
            x: (containerSize.width - drawnSize.width) / 2,
            y: (containerSize.height - drawnSize.height) / 2,
            width: drawnSize.width,
            height: drawnSize.height
        )
    }
}
