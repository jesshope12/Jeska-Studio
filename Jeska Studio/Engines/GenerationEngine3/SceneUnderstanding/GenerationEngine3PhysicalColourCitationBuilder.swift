//
//  GenerationEngine3PhysicalColourCitationBuilder.swift
//  Jeska Studio
//
//  Generation Engine 3 — physical colour citation index builder.
//
//  Reads an immutable physical palette and immutable physical regions.
//  Does not decode a raster, assign preservation roles, or mutate either
//  physical record.
//

import Foundation

/// Builds one citation per physical palette colour.
nonisolated enum GenerationEngine3PhysicalColourCitationBuilder {
    /// Domain that owns citation construction.
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    /// Builds a complete citation index from `palette` and `regions`.
    ///
    /// Fail-closed when the region pass does not cite that palette pass, when
    /// source, run, or configuration lineage differs, when a region names an
    /// unknown colour, or when a region’s identity and colour field disagree.
    /// Does not modify `palette` or `regions`.
    static func build(
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions
    ) throws -> GenerationEngine3PhysicalColourCitationIndex {
        guard regions.lineage.palettePassIdentity == palette.passIdentity else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical region pass does not reference the physical palette pass."
            )
        }
        guard regions.lineage.palettePolicy == palette.policy else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical region pass palette policy does not match the physical palette."
            )
        }
        guard regions.lineage.sourceIdentity == palette.rasterBinding.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Physical region source identity does not match the physical palette."
            )
        }
        guard regions.runIdentity == palette.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Physical region run identity does not match the physical palette."
            )
        }
        guard regions.configurationIdentity == palette.configurationIdentity else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Physical region configuration identity does not match the physical palette."
            )
        }

        let paletteIdentities = Set(palette.colours.map(\.identity))
        guard paletteIdentities.count == palette.colours.count else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical palette contains a duplicate colour identity."
            )
        }

        for region in regions.regions {
            guard region.colourIdentity == region.identity.colourIdentity else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .contractUnmet,
                    detail: "Physical region colour field does not match its region identity."
                )
            }
            guard paletteIdentities.contains(region.colourIdentity) else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .contractUnmet,
                    detail: "Physical region names a colour identity absent from the physical palette."
                )
            }
        }

        let citations = palette.colours.map { colour in
            GenerationEngine3PhysicalColourCitation(
                palettePassIdentity: palette.passIdentity,
                regionPassIdentity: regions.passIdentity,
                colourIdentity: colour.identity,
                sourceIdentity: palette.rasterBinding.sourceIdentity,
                runIdentity: palette.runIdentity,
                configurationIdentity: palette.configurationIdentity
            )
        }
        return try GenerationEngine3PhysicalColourCitationIndex(
            citations: citations,
            covering: palette
        )
    }
}
