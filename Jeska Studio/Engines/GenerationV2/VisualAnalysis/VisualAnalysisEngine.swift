//
//  VisualAnalysisEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import CoreGraphics
import Foundation

/// Generation v2 Engine 2 — analyses the quantised image for paintability-relevant structure.
///
/// Responsibility: derive descriptive edge, gradient, texture, noise, colour-continuity,
/// and saliency maps that later v2 engines use to plan and build regions.
///
/// Purely descriptive: analyses the image only. Must not create, merge, split, or
/// score regions, and must not mutate the quantised image or palette.
///
/// Independent from Generation v1 Smart Segmentation and Colouring Optimiser.
nonisolated protocol VisualAnalysisEngine: GeneratorEngine
where Input == VisualAnalysisInput, Output == VisualAnalysisResult {}

/// Generation v2 Visual Analysis engine.
///
/// Computes real edge, gradient, texture, colour-continuity, and noise maps via
/// deterministic analyzers. Saliency remains a sized placeholder.
/// Passes quantisation through unchanged.
nonisolated struct PlaceholderVisualAnalysisEngine: VisualAnalysisEngine {
    func process(_ input: VisualAnalysisInput) throws -> VisualAnalysisResult {
        let image = input.quantisation.quantisedImage
        let width = image.width
        let height = image.height

        let edgeMap = try EdgeAnalyzer.analyze(quantisedImage: image)
        let gradientMap = try GradientAnalyzer.analyze(quantisedImage: image)
        let textureMap = try TextureAnalyzer.analyze(quantisedImage: image)
        let colourContinuityMap = try ColourContinuityAnalyzer.analyze(
            edgeMap: edgeMap,
            gradientMap: gradientMap,
            textureMap: textureMap
        )
        let noiseMap = try NoiseAnalyzer.analyze(
            quantisedImage: image,
            edgeMap: edgeMap,
            gradientMap: gradientMap,
            textureMap: textureMap,
            colourContinuityMap: colourContinuityMap
        )

        let analysis = VisualAnalysis(
            width: width,
            height: height,
            edgeMap: edgeMap,
            gradientMap: gradientMap,
            textureMap: textureMap,
            noiseMap: noiseMap,
            colourContinuityMap: colourContinuityMap,
            saliencyMap: .placeholder(width: width, height: height)
        )

        return VisualAnalysisResult(
            quantisation: input.quantisation,
            analysis: analysis
        )
    }
}
