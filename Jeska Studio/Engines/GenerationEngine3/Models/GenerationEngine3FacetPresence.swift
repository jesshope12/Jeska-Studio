//
//  GenerationEngine3FacetPresence.swift
//  Jeska Studio
//
//  Generation Engine 3 — architectural facet presence and slot identity.
//

import Foundation

/// Named architectural facet slots of the Canonical Artwork Model.
nonisolated enum GenerationEngine3FacetSlot: String, Sendable, CaseIterable, Hashable, Codable {
    case sourceIdentity
    case sceneUnderstanding
    case artisticIntent
    case artworkPlan
    case paletteDesign
    case regionDesign
    case geometry
    case paintabilityFindings
    case labelPlan
    case qualityRecord
    case publicationReadiness
}

/// Architectural presence of authored meaning for one facet.
///
/// Absence is meaningful. Domains must not fabricate missing upstream facets.
nonisolated enum GenerationEngine3FacetPresence: String, Sendable, CaseIterable, Hashable, Codable {
    /// Not yet written; later domains that require it must not pretend it exists.
    case absent

    /// Written but expected to be refined by a lawful later owner.
    case provisional

    /// Present and considered the active authored value for that facet.
    case current

    /// Replaced by a lawful refinement in the same run.
    case supersededWithinRun

    /// Voided by intentional return to an earlier domain until rewritten.
    case invalidatedByReentry
}
