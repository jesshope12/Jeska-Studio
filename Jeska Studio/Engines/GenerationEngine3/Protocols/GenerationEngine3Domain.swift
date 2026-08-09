//
//  GenerationEngine3Domain.swift
//  Jeska Studio
//
//  Generation Engine 3 — architectural domain / subsystem ownership identities.
//

import Foundation

/// Named Generation Engine 3 domains and first-class analytical subsystems.
///
/// Each case is an ownership boundary. Domains communicate through the
/// Canonical Artwork Model and explicit contracts — not by reaching into
/// each other’s internal processing.
nonisolated enum GenerationEngine3Domain: String, Sendable, CaseIterable, Hashable, Codable {
    /// Admit source material and establish source identity.
    case `import`

    /// Observe what is structurally and visually present.
    case sceneUnderstanding

    /// Structure observations into the Visual Evidence Model under Scene Understanding ownership.
    case visualAnalysis

    /// Record artistic intent / findings for paint-by-number authorship.
    case artisticInterpretation

    /// Author the Artwork Plan and palette strategy.
    case artworkPlanning

    /// Execute the Artwork Plan through coordinated later authoring subsystems.
    case artworkAuthoring

    /// Realise paintable regions, relationships, and initial geometry.
    case regionConstruction

    /// Record paintability findings without silent geometry mutation.
    case paintabilityEvaluation

    /// Improve geometry under intent/plan constraints.
    case geometryRefinement

    /// Plan annotations and labels for Publication (architecture: Annotation & Label Planning).
    case labelPlanning

    /// Judge whole-artwork quality and Annotation & Label Planning readiness.
    case qualityValidation

    /// Publish validated authorship (architecture: Export / Publication & Export).
    case publication
}

/// Architectural primary progression (dependency / data-flow order).
///
/// This is authoring progression direction, not an opaque algorithm chain.
nonisolated enum GenerationEngine3DomainProgression {
    static let primary: [GenerationEngine3Domain] = [
        .import,
        .sceneUnderstanding,
        .visualAnalysis,
        .artisticInterpretation,
        .artworkPlanning,
        .artworkAuthoring,
        .regionConstruction,
        .paintabilityEvaluation,
        .geometryRefinement,
        .labelPlanning,
        .qualityValidation,
        .publication,
    ]
}
