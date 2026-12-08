//
//  GenerationEngine3ColourAddressedEvidenceIndex.swift
//  Jeska Studio
//
//  Generation Engine 3 — validated colour-addressed evidence index.
//
//  Constructible only by the builder or by revalidation. Not serializable.
//  A decoded structural collection is not an index.
//

import Foundation

/// Physically validated colour-addressed evidence for one analysis pass.
///
/// Owned by Visual Analysis. This type is intentionally not serializable.
/// The only construction paths are `GenerationEngine3ColourAddressedEvidenceBuilder.build`
/// and `revalidate`. There is no decoded substitute and no validation flag
/// that a structural collection can carry.
nonisolated struct GenerationEngine3ColourAddressedEvidenceIndex: Sendable, Hashable {
    /// Domain that owns the index.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Lineage checked against the live physical passes.
    let context: GenerationEngine3ColourAddressedEvidenceContext

    /// Records in identity-key order.
    ///
    /// The builder does not sort a supplied list into this order. A list that
    /// is not already ordered fails closed.
    let records: [GenerationEngine3ColourAddressedEvidence]

    /// Number of validated measurement records.
    var count: Int { records.count }

    /// Whether validation accepted no measurements.
    var isEmpty: Bool { records.isEmpty }

    /// Accepts records the builder has already checked.
    ///
    /// File-private. Ordinary callers cannot mint an index.
    fileprivate init(
        context: GenerationEngine3ColourAddressedEvidenceContext,
        records: [GenerationEngine3ColourAddressedEvidence]
    ) {
        self.context = context
        self.records = records
    }
}

/// Validates colour-addressed evidence against live physical evidence.
///
/// The approved feature registry is empty. An empty record list is a valid
/// index. Any feature request fails closed. This type does not sort, fill,
/// or repair a record list into success, and it does not write a facet.
nonisolated enum GenerationEngine3ColourAddressedEvidenceBuilder {
    /// Domain that owns colour-addressed validation.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Approved measurement features.
    ///
    /// Derived from `GenerationEngine3ColourAddressedFeatureRegistry.entries`.
    /// Empty while that registry is empty. This is not a second admission list.
    static var approvedFeatures: Set<GenerationEngine3ColourAddressedEvidence.Feature> {
        GenerationEngine3ColourAddressedFeatureRegistry.approvedFeatures
    }

    /// Validates `records` against the live raster, palette, regions, and citation index.
    ///
    /// An empty list succeeds when those passes share `context` lineage. A
    /// non-empty list fails closed while the feature catalogue is empty.
    /// Endpoint, duplicate, and order failures are reported before that
    /// catalogue rejection. `records` is not reordered. The returned value is
    /// an index, not a structural collection.
    static func build(
        records: [GenerationEngine3ColourAddressedEvidence] = [],
        context: GenerationEngine3ColourAddressedEvidenceContext,
        raster: GenerationEngine3PhysicalRaster,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        citationIndex: GenerationEngine3PhysicalColourCitationIndex
    ) throws -> GenerationEngine3ColourAddressedEvidenceIndex {
        try validatePhysicalBasis(
            context: context,
            raster: raster,
            palette: palette,
            regions: regions,
            citationIndex: citationIndex
        )
        try validateRecords(
            records,
            context: context,
            raster: raster,
            palette: palette,
            regions: regions,
            citationIndex: citationIndex
        )
        return GenerationEngine3ColourAddressedEvidenceIndex(
            context: context,
            records: records
        )
    }

    /// Produces an index only when `restored` exactly matches a fresh build.
    ///
    /// The restored records are compared as supplied. They are not sorted,
    /// filled, deduplicated, or rewritten. `restored` is not mutated. Failure
    /// throws and does not return an index.
    static func revalidate(
        _ restored: GenerationEngine3ColourAddressedEvidenceCollection,
        raster: GenerationEngine3PhysicalRaster,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        citationIndex: GenerationEngine3PhysicalColourCitationIndex
    ) throws -> GenerationEngine3ColourAddressedEvidenceIndex {
        let rebuilt = try build(
            records: restored.records,
            context: restored.context,
            raster: raster,
            palette: palette,
            regions: regions,
            citationIndex: citationIndex
        )
        guard restored.records == rebuilt.records,
              restored.context == rebuilt.context
        else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Restored colour-addressed evidence does not match the physical evidence."
            )
        }
        return rebuilt
    }

    // MARK: - Physical basis

    private static func validatePhysicalBasis(
        context: GenerationEngine3ColourAddressedEvidenceContext,
        raster: GenerationEngine3PhysicalRaster,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        citationIndex: GenerationEngine3PhysicalColourCitationIndex
    ) throws {
        guard raster.width == palette.rasterBinding.width,
              raster.height == palette.rasterBinding.height,
              raster.pixelCount == palette.rasterBinding.pixelCount,
              raster.width == regions.lineage.width,
              raster.height == regions.lineage.height,
              raster.pixelCount == regions.lineage.pixelCount
        else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence raster does not match the physical passes."
            )
        }
        guard context.runIdentity == palette.runIdentity,
              context.runIdentity == regions.runIdentity
        else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Colour-addressed evidence run identity does not match the physical passes."
            )
        }
        guard context.configurationIdentity == palette.configurationIdentity,
              context.configurationIdentity == regions.configurationIdentity
        else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Colour-addressed evidence configuration identity does not match the physical passes."
            )
        }
        guard context.sourceIdentity == palette.rasterBinding.sourceIdentity,
              context.sourceIdentity == regions.lineage.sourceIdentity
        else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Colour-addressed evidence source identity does not match the physical passes."
            )
        }
        guard context.palettePassIdentity == palette.passIdentity,
              context.palettePassIdentity == regions.lineage.palettePassIdentity
        else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence palette pass does not match the physical palette."
            )
        }
        guard context.regionPassIdentity == regions.passIdentity else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence region pass does not match the physical regions."
            )
        }
        guard regions.lineage.palettePolicy == palette.policy else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence palette policy does not match the physical palette."
            )
        }
        // Stored lineage and structure only. These comparisons do not walk
        // pixels, recount samples, or verify source bytes.
        guard palette.rasterBinding.interpretationPolicy == regions.lineage.rasterPolicy else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence raster interpretation policy does not match across the physical passes."
            )
        }
        guard palette.rasterBinding.decoderImplementationIdentity
                == regions.lineage.decoderImplementationIdentity
        else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence decoder identity does not match across the physical passes."
            )
        }
        guard palette.rasterBinding.sourceColourInterpretation
                == regions.lineage.sourceColourInterpretation
        else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence source colour interpretation does not match across the physical passes."
            )
        }
        guard palette.rasterBinding.encodedByteCount == regions.lineage.encodedByteCount else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence encoded byte count does not match across the physical passes."
            )
        }
        guard regions.labelMap.width == raster.width,
              regions.labelMap.height == raster.height,
              regions.labelMap.pixelCount == raster.pixelCount
        else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Physical region label map does not match the physical raster."
            )
        }

        var paletteIdentities: Set<GenerationEngine3PhysicalColourIdentity> = []
        for colour in palette.colours {
            guard colour.identity.palettePolicyIdentifier == palette.policy.identifier else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Physical palette colour identity does not carry the physical palette policy."
                )
            }
            guard paletteIdentities.insert(colour.identity).inserted else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Physical palette contains a duplicate colour identity."
                )
            }
        }
        let citedIdentities = citationIndex.citations.map(\.colourIdentity)
        guard Set(citedIdentities) == paletteIdentities,
              citedIdentities.count == paletteIdentities.count
        else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Physical colour citation index does not match the physical palette."
            )
        }
        for citation in citationIndex.citations {
            guard citation.palettePassIdentity == palette.passIdentity,
                  citation.regionPassIdentity == regions.passIdentity,
                  citation.sourceIdentity == context.sourceIdentity,
                  citation.runIdentity == context.runIdentity,
                  citation.configurationIdentity == context.configurationIdentity
            else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .ownershipViolation,
                    detail: "Physical colour citation lineage does not match the colour-addressed evidence context."
                )
            }
        }

        var seenRegions: Set<GenerationEngine3PhysicalRegionIdentity> = []
        for region in regions.regions {
            guard seenRegions.insert(region.identity).inserted else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Physical region pass contains a duplicate region identity."
                )
            }
            guard region.identity.regionPolicyIdentifier == regions.policy.identifier else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Physical region identity policy does not match the physical region collection."
                )
            }
            guard region.colourIdentity.palettePolicyIdentifier == palette.policy.identifier,
                  region.identity.colourIdentity.palettePolicyIdentifier == palette.policy.identifier
            else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Physical region colour identity does not carry the physical palette policy."
                )
            }
            guard region.colourIdentity == region.identity.colourIdentity else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Physical region colour field does not match its region identity."
                )
            }
            guard paletteIdentities.contains(region.colourIdentity) else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Physical region names a colour identity absent from the physical palette."
                )
            }
            guard region.lineage == regions.lineage else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Physical region lineage does not match the physical region collection."
                )
            }
            guard region.rasterWidth == regions.lineage.width,
                  region.rasterHeight == regions.lineage.height
            else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Physical region raster dimensions do not match the physical region collection."
                )
            }
        }
    }

    // MARK: - Records

    private static func validateRecords(
        _ records: [GenerationEngine3ColourAddressedEvidence],
        context: GenerationEngine3ColourAddressedEvidenceContext,
        raster: GenerationEngine3PhysicalRaster,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        citationIndex: GenerationEngine3PhysicalColourCitationIndex
    ) throws {
        var seen: Set<GenerationEngine3ColourAddressedEvidence.Key> = []
        var previousKey: GenerationEngine3ColourAddressedEvidence.Key?
        for record in records {
            guard record.matches(context) else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .ownershipViolation,
                    detail: "Colour-addressed evidence lineage does not match the analysis collection."
                )
            }
            try validateEndpoints(
                of: record,
                palette: palette,
                regions: regions,
                citationIndex: citationIndex
            )
            guard seen.insert(record.key).inserted else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Colour-addressed evidence identity is duplicated."
                )
            }
            if let previousKey, !(previousKey < record.key) {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Colour-addressed evidence records are not in identity order."
                )
            }
            previousKey = record.key
        }
        for record in records {
            guard let entry = GenerationEngine3ColourAddressedFeatureRegistry.entry(
                for: record.feature
            ) else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Colour-addressed evidence feature is not in the approved measurement catalogue."
                )
            }
            try admit(
                record,
                entry: entry,
                raster: raster,
                palette: palette,
                regions: regions,
                citationIndex: citationIndex
            )
        }
    }

    /// Checks scope, verified assessment, and recomputed value for one admitted entry.
    ///
    /// The registry is empty, so lookup fails before this runs. The verifier
    /// does not receive the supplied canonical text. A mismatch is rejected
    /// and the record is not rewritten.
    private static func admit(
        _ record: GenerationEngine3ColourAddressedEvidence,
        entry: GenerationEngine3ColourAddressedFeatureRegistry.Entry,
        raster: GenerationEngine3PhysicalRaster,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        citationIndex: GenerationEngine3PhysicalColourCitationIndex
    ) throws {
        switch entry.certainty {
        case .verified:
            break
        }
        switch record.assessment {
        case .verified:
            break
        }
        guard entry.permits(record.scope) else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence scope is not permitted for the approved measurement."
            )
        }
        let recomputed = try entry.verifier.recompute(
            scope: record.scope,
            raster: raster,
            palette: palette,
            regions: regions,
            citationIndex: citationIndex
        )
        guard recomputed.canonicalValue == record.canonicalValue,
              recomputed.assessment == record.assessment
        else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence canonical value does not match the feature verifier."
            )
        }
    }

    private static func validateEndpoints(
        of record: GenerationEngine3ColourAddressedEvidence,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        citationIndex: GenerationEngine3PhysicalColourCitationIndex
    ) throws {
        switch record.scope {
        case let .colour(identity):
            try requireCitedColour(identity, palette: palette, citationIndex: citationIndex)
        case let .region(identity):
            try requireRegion(identity, palette: palette, regions: regions, citationIndex: citationIndex)
        case let .colourRelationship(first, second):
            try requireCitedColour(first, palette: palette, citationIndex: citationIndex)
            try requireCitedColour(second, palette: palette, citationIndex: citationIndex)
        case let .regionRelationship(first, second):
            try requireRegion(first, palette: palette, regions: regions, citationIndex: citationIndex)
            try requireRegion(second, palette: palette, regions: regions, citationIndex: citationIndex)
        }
    }

    private static func requireCitedColour(
        _ identity: GenerationEngine3PhysicalColourIdentity,
        palette: GenerationEngine3PhysicalPalette,
        citationIndex: GenerationEngine3PhysicalColourCitationIndex
    ) throws {
        guard palette.colour(identity: identity) != nil else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence names a colour identity absent from the physical palette."
            )
        }
        guard citationIndex.citations.contains(where: { $0.colourIdentity == identity }) else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence names a colour identity absent from the physical colour citation index."
            )
        }
    }

    private static func requireRegion(
        _ identity: GenerationEngine3PhysicalRegionIdentity,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        citationIndex: GenerationEngine3PhysicalColourCitationIndex
    ) throws {
        let matched = regions.regions.filter { $0.identity == identity }
        guard matched.count == 1, let region = matched.first else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence names a region identity absent from the physical region pass."
            )
        }
        guard region.colourIdentity == region.identity.colourIdentity else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Physical region colour field does not match its region identity."
            )
        }
        try requireCitedColour(
            region.colourIdentity,
            palette: palette,
            citationIndex: citationIndex
        )
    }
}
