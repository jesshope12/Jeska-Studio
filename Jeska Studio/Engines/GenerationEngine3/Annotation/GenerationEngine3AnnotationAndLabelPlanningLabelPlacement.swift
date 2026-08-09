//
//  GenerationEngine3AnnotationAndLabelPlanningLabelPlacement.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Representation Framework
//  planned label placement record.
//
//  Passive result representation for planned label / number placement intent.
//  Does not calculate position, measure fonts, solve collisions, or render.
//

import Foundation

/// Passive placement status for a planned label placement result.
///
/// Status vocabulary only. Does not perform placement or publish readiness.
nonisolated enum GenerationEngine3AnnotationAndLabelPlanningLabelPlacementStatus: String, Sendable, Hashable, Codable, CaseIterable {
    /// Placement intent has not been established.
    case unspecified

    /// Placement intent is recorded as a candidate.
    case candidate

    /// Placement intent is recorded as accepted planning truth for later Publication consumption.
    case planned

    /// Placement intent is explicitly rejected / unavailable as planning truth.
    case rejected
}

/// Passive planned label placement result.
///
/// Stores authoritative placement material produced later by planning subsystems.
/// Position, orientation, and rationale are opaque descriptors — never computed here.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningLabelPlacement: Sendable, Hashable, Codable {
    /// Domain that owns Annotation & Label Planning placement records.
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    /// Explicit placement status for this record.
    let status: GenerationEngine3AnnotationAndLabelPlanningLabelPlacementStatus

    /// Opaque position descriptor for planned placement intent.
    let positionDescriptor: String

    /// Opaque orientation descriptor for planned placement intent.
    let orientationDescriptor: String

    /// Opaque rationale / explanation descriptor for planned placement intent.
    let rationaleDescriptor: String

    /// Explicit planning certainty for this placement result.
    let confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence

    /// Creates a passive planned label placement record.
    init(
        status: GenerationEngine3AnnotationAndLabelPlanningLabelPlacementStatus,
        positionDescriptor: String,
        orientationDescriptor: String = "",
        rationaleDescriptor: String = "",
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
    ) {
        self.status = status
        self.positionDescriptor = positionDescriptor
        self.orientationDescriptor = orientationDescriptor
        self.rationaleDescriptor = rationaleDescriptor
        self.confidence = confidence
    }
}
