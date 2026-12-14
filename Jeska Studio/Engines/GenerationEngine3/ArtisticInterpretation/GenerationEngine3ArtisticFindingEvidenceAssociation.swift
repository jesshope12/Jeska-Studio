//
//  GenerationEngine3ArtisticFindingEvidenceAssociation.swift
//  Jeska Studio
//
//  Generation Engine 3 — finding-to-evidence association.
//
//  A structural collection records links. Only the builder produces a
//  validated index, by resolving those links against a live evidence index.
//  Neither form copies measurement values.
//

import Foundation

/// One structural link from an artistic finding identifier to evidence keys.
///
/// Owned by Artistic Interpretation. Decoding this record does not admit
/// the link. Keys must already be unique and in identity order.
nonisolated struct GenerationEngine3ArtisticFindingEvidenceAssociationRecord: Sendable, Hashable, Codable {
    /// Domain that owns finding-to-evidence association.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Finding this row cites.
    let findingIdentifier: GenerationEngine3ArtisticFindingIdentifier

    /// Evidence keys in strict `Key` order.
    let evidenceKeys: [GenerationEngine3ColourAddressedEvidenceKeyRecord]

    /// Creates a structural row.
    ///
    /// Fails closed on an empty key list, a duplicate key, or keys that are
    /// not already in identity order. Does not sort, deduplicate, or consult
    /// an evidence index.
    init(
        findingIdentifier: GenerationEngine3ArtisticFindingIdentifier,
        evidenceKeys: [GenerationEngine3ColourAddressedEvidenceKeyRecord]
    ) throws {
        if evidenceKeys.isEmpty {
            throw GenerationEngine3ArtisticFindingEvidenceAssociationFailure.unmet(
                "Artistic finding evidence association requires at least one evidence key."
            )
        }
        var seen: Set<GenerationEngine3ColourAddressedEvidence.Key> = []
        var previous: GenerationEngine3ColourAddressedEvidence.Key?
        for record in evidenceKeys {
            let key = record.key
            guard seen.insert(key).inserted else {
                throw GenerationEngine3ArtisticFindingEvidenceAssociationFailure.unmet(
                    "Artistic finding evidence association evidence key is duplicated."
                )
            }
            if let previous, !(previous < key) {
                throw GenerationEngine3ArtisticFindingEvidenceAssociationFailure.unmet(
                    "Artistic finding evidence association evidence keys are not in identity order."
                )
            }
            previous = key
        }
        self.findingIdentifier = findingIdentifier
        self.evidenceKeys = evidenceKeys
    }

    private enum CodingKeys: String, CodingKey {
        case findingIdentifier
        case evidenceKeys
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let findingIdentifier = try container.decode(
            GenerationEngine3ArtisticFindingIdentifier.self,
            forKey: .findingIdentifier
        )
        let evidenceKeys = try container.decode(
            [GenerationEngine3ColourAddressedEvidenceKeyRecord].self,
            forKey: .evidenceKeys
        )
        try self.init(findingIdentifier: findingIdentifier, evidenceKeys: evidenceKeys)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(findingIdentifier, forKey: .findingIdentifier)
        try container.encode(evidenceKeys, forKey: .evidenceKeys)
    }
}

/// Structural finding-to-evidence links for one interpretation pass.
///
/// Owned by Artistic Interpretation. A collection may be empty. It is not
/// a validated association index and it is not an Artistic Intent.
nonisolated struct GenerationEngine3ArtisticFindingEvidenceAssociationCollection: Sendable, Hashable, Codable {
    /// Domain that owns finding-to-evidence association.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Rows in strict finding-identifier order.
    let associations: [GenerationEngine3ArtisticFindingEvidenceAssociationRecord]

    /// Creates a structural collection.
    ///
    /// Fails closed when a finding identifier is duplicated or rows are not
    /// already in finding-identifier order. Does not sort, deduplicate, or
    /// resolve findings.
    init(
        associations: [GenerationEngine3ArtisticFindingEvidenceAssociationRecord] = []
    ) throws {
        var seen: Set<GenerationEngine3ArtisticFindingIdentifier> = []
        var previous: GenerationEngine3ArtisticFindingIdentifier?
        for association in associations {
            guard seen.insert(association.findingIdentifier).inserted else {
                throw GenerationEngine3ArtisticFindingEvidenceAssociationFailure.unmet(
                    "Artistic finding evidence association finding identifier is duplicated."
                )
            }
            if let previous, !(previous < association.findingIdentifier) {
                throw GenerationEngine3ArtisticFindingEvidenceAssociationFailure.unmet(
                    "Artistic finding evidence association rows are not in finding-identifier order."
                )
            }
            previous = association.findingIdentifier
        }
        self.associations = associations
    }

    private enum CodingKeys: String, CodingKey {
        case associations
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let associations = try container.decode(
            [GenerationEngine3ArtisticFindingEvidenceAssociationRecord].self,
            forKey: .associations
        )
        try self.init(associations: associations)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(associations, forKey: .associations)
    }
}

/// One admitted link from a finding identifier to evidence keys.
///
/// Owned by Artistic Interpretation. Constructible only by the association
/// builder. Not serializable. Stores keys, not measurement values.
nonisolated struct GenerationEngine3ArtisticFindingEvidenceAssociation: Sendable, Hashable {
    /// Finding this admitted row cites.
    let findingIdentifier: GenerationEngine3ArtisticFindingIdentifier

    /// Evidence keys in the order the structural row supplied.
    let evidenceKeys: [GenerationEngine3ColourAddressedEvidence.Key]

    fileprivate init(
        findingIdentifier: GenerationEngine3ArtisticFindingIdentifier,
        evidenceKeys: [GenerationEngine3ColourAddressedEvidence.Key]
    ) {
        self.findingIdentifier = findingIdentifier
        self.evidenceKeys = evidenceKeys
    }
}

/// Validated finding-to-evidence links for one interpretation pass.
///
/// Owned by Artistic Interpretation. Not serializable. The only construction
/// path is `GenerationEngine3ArtisticFindingEvidenceAssociationBuilder.build`.
/// A decoded structural collection is not an index.
nonisolated struct GenerationEngine3ArtisticFindingEvidenceAssociationIndex: Sendable, Hashable {
    /// Domain that owns finding-to-evidence association.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Finding-collection context checked against the Generation Run.
    let findingContext: GenerationEngine3ArtisticFindingContext

    /// Evidence-index context checked against the Generation Run.
    ///
    /// Nil when no evidence index was supplied. An empty association is the
    /// only lawful result in that case.
    let evidenceContext: GenerationEngine3ColourAddressedEvidenceContext?

    /// Admitted rows in the structural collection’s order.
    let associations: [GenerationEngine3ArtisticFindingEvidenceAssociation]

    fileprivate init(
        findingContext: GenerationEngine3ArtisticFindingContext,
        evidenceContext: GenerationEngine3ColourAddressedEvidenceContext?,
        associations: [GenerationEngine3ArtisticFindingEvidenceAssociation]
    ) {
        self.findingContext = findingContext
        self.evidenceContext = evidenceContext
        self.associations = associations
    }
}

/// Admits structural finding-to-evidence links against a live evidence index.
///
/// Owned by Artistic Interpretation. Does not rerun measurement verifiers,
/// sort input, or copy canonical measurement values.
nonisolated enum GenerationEngine3ArtisticFindingEvidenceAssociationBuilder {
    /// Domain that owns finding-to-evidence association.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Resolves `collection` against `findings` and `colourAddressedEvidence`.
    ///
    /// An empty collection with a nil index is admitted. An empty collection
    /// with a supplied index still requires that index to match the run.
    /// A non-empty collection requires the index. Does not mutate `findings`
    /// or the run.
    static func build(
        collection: GenerationEngine3ArtisticFindingEvidenceAssociationCollection,
        findings: GenerationEngine3ArtisticFindingCollection,
        colourAddressedEvidence: GenerationEngine3ColourAddressedEvidenceIndex?,
        run: GenerationEngine3Run
    ) throws -> GenerationEngine3ArtisticFindingEvidenceAssociationIndex {
        if let colourAddressedEvidence,
           let lineageError = GenerationEngine3ColourAddressedEvidenceRunLineage.mismatch(
               index: colourAddressedEvidence,
               run: run
           ) {
            throw lineageError
        }
        try validateFindingContext(findings.context, against: run)

        if collection.associations.isEmpty {
            return GenerationEngine3ArtisticFindingEvidenceAssociationIndex(
                findingContext: findings.context,
                evidenceContext: colourAddressedEvidence?.context,
                associations: []
            )
        }

        guard let colourAddressedEvidence else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .missingRequiredFacet,
                detail: "Artistic finding evidence association requires a colour-addressed evidence index."
            )
        }

        var admitted: [GenerationEngine3ArtisticFindingEvidenceAssociation] = []
        for row in collection.associations {
            guard let finding = findings.finding(for: row.findingIdentifier) else {
                throw GenerationEngine3ArtisticFindingEvidenceAssociationFailure.unmet(
                    "Artistic finding evidence association finding identifier is not in the Artistic Finding collection."
                )
            }
            guard finding.context == findings.context else {
                throw GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .ownershipViolation,
                    detail: "Artistic finding evidence association finding context does not match the Artistic Finding collection."
                )
            }
            var keys: [GenerationEngine3ColourAddressedEvidence.Key] = []
            for evidenceKey in row.evidenceKeys {
                let key = evidenceKey.key
                guard colourAddressedEvidence.records.contains(where: { $0.key == key }) else {
                    throw GenerationEngine3ArtisticFindingEvidenceAssociationFailure.unmet(
                        "Artistic finding evidence association evidence key is not in the colour-addressed evidence index."
                    )
                }
                keys.append(key)
            }
            admitted.append(
                GenerationEngine3ArtisticFindingEvidenceAssociation(
                    findingIdentifier: row.findingIdentifier,
                    evidenceKeys: keys
                )
            )
        }

        return GenerationEngine3ArtisticFindingEvidenceAssociationIndex(
            findingContext: findings.context,
            evidenceContext: colourAddressedEvidence.context,
            associations: admitted
        )
    }

    private static func validateFindingContext(
        _ context: GenerationEngine3ArtisticFindingContext,
        against run: GenerationEngine3Run
    ) throws {
        guard context.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Artistic finding evidence association context run identity does not match Generation Run identity."
            )
        }
        guard context.configurationIdentity == run.configuration.identity else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Artistic finding evidence association context configuration identity does not match Generation Run configuration."
            )
        }
        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Artistic finding evidence association context artwork identity does not match Generation Run provenance."
            )
        }
        guard let runSource = run.provenance.sourceIdentity,
              let modelSource = run.canonicalArtwork.identity.sourceIdentity
        else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .missingRequiredFacet,
                detail: "Artistic finding evidence association requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
            )
        }
        guard context.sourceIdentity == runSource, context.sourceIdentity == modelSource else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Artistic finding evidence association Source Identity does not match the Generation Run or Canonical Artwork Model."
            )
        }
    }
}

private nonisolated enum GenerationEngine3ArtisticFindingEvidenceAssociationFailure {
    static func unmet(_ detail: String) -> GenerationEngine3ContractError {
        GenerationEngine3ContractError(
            domain: .artisticInterpretation,
            kind: .contractUnmet,
            detail: detail
        )
    }
}
