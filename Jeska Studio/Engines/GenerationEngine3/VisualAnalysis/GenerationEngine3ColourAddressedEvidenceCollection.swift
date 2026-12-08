//
//  GenerationEngine3ColourAddressedEvidenceCollection.swift
//  Jeska Studio
//
//  Generation Engine 3 — structural colour-addressed evidence collection.
//
//  Serializable records for one analysis pass. This collection is never proof
//  that those records were validated against physical evidence.
//

import Foundation

/// Structural colour-addressed measurement records for one analysis pass.
///
/// Owned by Visual Analysis. A collection may be empty or hold structurally
/// consistent records. It is not a validated evidence index, not a Scene
/// Understanding facet, and not a Canonical Artwork Model facet.
nonisolated struct GenerationEngine3ColourAddressedEvidenceCollection: Sendable, Hashable, Codable {
    /// Domain that owns the collection.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Shared lineage for every record.
    let context: GenerationEngine3ColourAddressedEvidenceContext

    /// Records in identity-key order.
    ///
    /// Order is part of the structural contract. Decoding does not sort a
    /// list into this order.
    let records: [GenerationEngine3ColourAddressedEvidence]

    /// Number of measurement records.
    var count: Int { records.count }

    /// Whether the collection contains no measurements.
    var isEmpty: Bool { records.isEmpty }

    /// Structural collection.
    ///
    /// Fails closed when a record’s lineage differs from `context`, when a
    /// key is duplicated, or when the records are not already in key order.
    /// Does not consult a raster, palette, region pass, or feature catalogue,
    /// and does not reorder `records`. Does not produce a validated index.
    init(
        context: GenerationEngine3ColourAddressedEvidenceContext,
        records: [GenerationEngine3ColourAddressedEvidence] = []
    ) throws {
        try Self.validateStructure(records, context: context)
        self.context = context
        self.records = records
    }

    private static func validateStructure(
        _ records: [GenerationEngine3ColourAddressedEvidence],
        context: GenerationEngine3ColourAddressedEvidenceContext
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
    }

    private enum CodingKeys: String, CodingKey {
        case context
        case records
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(
            GenerationEngine3ColourAddressedEvidenceContext.self,
            forKey: .context
        )
        let records = try container.decode(
            [GenerationEngine3ColourAddressedEvidence].self,
            forKey: .records
        )
        try self.init(context: context, records: records)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(records, forKey: .records)
    }
}
