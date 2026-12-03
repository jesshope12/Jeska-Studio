//
//  GenerationEngine3PhysicalColourCitationIndex.swift
//  Jeska Studio
//
//  Generation Engine 3 — completed physical colour citation index.
//
//  One citation for every colour in one physical palette. Not a preservation
//  binding and not an authored palette.
//

import Foundation

/// Palette-validated citation index for one physical palette pass.
///
/// This type is intentionally not `Codable`. A serialized citation list is
/// structural evidence only. Complete coverage of a physical palette exists
/// only when this initializer accepts that palette. Decoding cannot mint one.
nonisolated struct GenerationEngine3PhysicalColourCitationIndex: Sendable, Hashable {
    /// Domain that owns the index.
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    /// Citations in physical colour identity order.
    let citations: [GenerationEngine3PhysicalColourCitation]

    /// Creates an index that covers every colour in `palette` exactly once.
    ///
    /// Fail-closed on duplicates, unknown identities, incomplete coverage,
    /// or citations that do not share the palette’s lineage. This is the only
    /// construction path. There is no decoded substitute.
    init(
        citations: [GenerationEngine3PhysicalColourCitation],
        covering palette: GenerationEngine3PhysicalPalette
    ) throws {
        let paletteIdentities = palette.colours.map(\.identity)
        var seenPalette: Set<GenerationEngine3PhysicalColourIdentity> = []
        for identity in paletteIdentities {
            guard seenPalette.insert(identity).inserted else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .contractUnmet,
                    detail: "Physical colour citation index rejects a duplicate physical palette colour identity."
                )
            }
        }

        guard !paletteIdentities.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical colour citation index requires a non-empty physical palette."
            )
        }

        let ordered = citations.sorted()
        var seenCitation: Set<GenerationEngine3PhysicalColourIdentity> = []
        for citation in ordered {
            guard seenCitation.insert(citation.colourIdentity).inserted else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .contractUnmet,
                    detail: "Physical colour citation index rejects a duplicate citation."
                )
            }
            guard seenPalette.contains(citation.colourIdentity) else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .contractUnmet,
                    detail: "Physical colour citation names a colour identity absent from the physical palette."
                )
            }
            guard citation.palettePassIdentity == palette.passIdentity,
                  citation.sourceIdentity == palette.rasterBinding.sourceIdentity,
                  citation.runIdentity == palette.runIdentity,
                  citation.configurationIdentity == palette.configurationIdentity
            else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .ownershipViolation,
                    detail: "Physical colour citation lineage does not match the physical palette."
                )
            }
        }

        guard seenCitation == seenPalette else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical colour citation index does not cover every physical palette colour."
            )
        }

        self.citations = ordered
    }
}
