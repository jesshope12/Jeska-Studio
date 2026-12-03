//
//  GenerationEngine3PhysicalColourCitation.swift
//  Jeska Studio
//
//  Generation Engine 3 — physical colour citation.
//
//  Index entry naming one physical palette colour and the physical passes
//  that evidence it. Does not assign a preservation role, copy RGB or
//  sample counts, or copy region geometry.
//

import Foundation

/// One Scene Understanding citation of a physical palette colour.
///
/// Identity is the cited physical colour identity together with the palette
/// and region passes. Ordering follows `GenerationEngine3PhysicalColourIdentity`.
/// This record is not an observation and not an authored palette entry.
nonisolated struct GenerationEngine3PhysicalColourCitation: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns physical colour citations.
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    /// Physical palette pass whose colour row is cited.
    let palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity

    /// Physical region pass whose components resolve this colour.
    let regionPassIdentity: GenerationEngine3PhysicalRegionPassIdentity

    /// Physical colour being cited. Not an authored palette identity.
    let colourIdentity: GenerationEngine3PhysicalColourIdentity

    /// Source identity shared by the palette and region passes.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Run that owns both physical passes.
    let runIdentity: GenerationEngine3RunIdentity

    /// Configuration identity shared by both physical passes.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Resolves every physical region of `colourIdentity` in `collection`.
    ///
    /// Includes disconnected components. Order is physical region identity.
    /// Does not copy spans, bounds, or the label map into this citation.
    func matchingRegions(
        in collection: GenerationEngine3PhysicalRegions
    ) throws -> [GenerationEngine3PhysicalRegion] {
        guard collection.passIdentity == regionPassIdentity else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical colour citation region pass does not match the region collection."
            )
        }
        guard collection.lineage.palettePassIdentity == palettePassIdentity else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical colour citation palette pass does not match the region collection lineage."
            )
        }
        guard collection.lineage.sourceIdentity == sourceIdentity,
              collection.runIdentity == runIdentity,
              collection.configurationIdentity == configurationIdentity
        else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Physical colour citation lineage does not match the region collection."
            )
        }

        let matched = try collection.regions(matching: colourIdentity)
        for region in matched {
            guard region.colourIdentity == colourIdentity,
                  region.identity.colourIdentity == colourIdentity
            else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .contractUnmet,
                    detail: "Physical region colour identity does not match the citation."
                )
            }
        }
        return matched
    }

    static func < (
        lhs: GenerationEngine3PhysicalColourCitation,
        rhs: GenerationEngine3PhysicalColourCitation
    ) -> Bool {
        if lhs.colourIdentity != rhs.colourIdentity {
            return lhs.colourIdentity < rhs.colourIdentity
        }
        if lhs.palettePassIdentity != rhs.palettePassIdentity {
            return lhs.palettePassIdentity < rhs.palettePassIdentity
        }
        return lhs.regionPassIdentity < rhs.regionPassIdentity
    }
}
