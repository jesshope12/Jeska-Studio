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
///
/// CaseIterable order matches `GenerationEngine3DomainProgression.primary`.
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

    /// Improve geometry under intent/plan constraints.
    case geometryRefinement

    /// Record paintability findings without silent geometry mutation.
    case paintabilityEvaluation

    /// Judge whole-artwork quality and Annotation & Label Planning readiness.
    case qualityValidation

    /// Plan annotations and labels for Publication (architecture: Annotation & Label Planning).
    case labelPlanning

    /// Publish validated authorship for later Export projection.
    case publication
}

/// Architectural primary progression (dependency / data-flow order).
///
/// This is authoring progression direction, not an opaque algorithm chain.
/// Late-stage order: Geometry Refinement → Paintability Evaluation →
/// Quality Validation → Annotation & Label Planning → Publication.
/// Export is not a Generation Engine 3 domain case; it remains downstream.
nonisolated enum GenerationEngine3DomainProgression {
    static let primary: [GenerationEngine3Domain] = [
        .import,
        .sceneUnderstanding,
        .visualAnalysis,
        .artisticInterpretation,
        .artworkPlanning,
        .artworkAuthoring,
        .regionConstruction,
        .geometryRefinement,
        .paintabilityEvaluation,
        .qualityValidation,
        .labelPlanning,
        .publication,
    ]
}
