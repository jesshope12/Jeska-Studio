//
//  GenerationEngine3QualityValidationDecisionCategory.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Representation Framework category vocabulary.
//
//  Categories are defined by QUALITY_VALIDATION_ARCHITECTURE.md (E3.38) decision
//  concepts. This type does not perform Quality Validation, evaluate paintability,
//  plan annotation, or decide publication readiness.
//

import Foundation

/// Architectural category of one Quality Validation Decision record.
///
/// Category meaning is defined by `QUALITY_VALIDATION_ARCHITECTURE.md`.
/// Cases name overall-quality decision families only — they are not validation
/// algorithms, paintability evaluators, annotation planners, or publication gates.
nonisolated enum GenerationEngine3QualityValidationDecisionCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Whole-artwork coherence judgements for the completed generated artwork.
    case overallCoherence

    /// Consistency judgements across admitted structural authorities.
    case structuralConsistency

    /// Completeness judgements for required region representation.
    case regionCompleteness

    /// Consistency judgements about admitted Refined Geometry.
    case geometryConsistency

    /// Integrity / validity judgements about admitted Paintability Evaluation.
    case paintabilityResultIntegrity

    /// Completeness judgements for required Artwork Authoring output.
    case artworkCompleteness

    /// Internal consistency judgements among admitted authoritative inputs.
    case internalConsistency

    /// Identity / provenance / lineage / configuration integrity judgements.
    case generationIntegrity

    /// Colour / palette consistency where represented by admitted authoritative data.
    case colourPaletteConsistency

    /// Annotation readiness signalling as decision content.
    case validationReadiness

    /// Quality Validation Confidence markers as decision content.
    case confidence
}
