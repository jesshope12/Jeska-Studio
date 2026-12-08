//
//  GenerationEngine3ColourAddressedEvidenceScope.swift
//  Jeska Studio
//
//  Generation Engine 3 — scope of one colour-addressed measurement.
//
//  Three scopes only: one physical colour, one physical region, or an
//  undirected pair of colours or regions. No boundary scope and no mixed
//  colour-region endpoint.
//

import Foundation

/// What one colour-addressed measurement applies to.
///
/// Colour scope does not store a region list. Region scope does not store a
/// second colour identity. Relationship endpoints are distinct and undirected.
/// Stored pairs are in `Comparable` order. Constructing either direction
/// resolves to that same stored pair.
nonisolated enum GenerationEngine3ColourAddressedEvidenceScope: Sendable, Hashable, Codable, Comparable {
    /// An intrinsic measurement of one physical colour, constant for every
    /// component of that colour.
    case colour(GenerationEngine3PhysicalColourIdentity)

    /// A measurement of one connected component. The region identity embeds
    /// its physical colour.
    case region(GenerationEngine3PhysicalRegionIdentity)

    /// An undirected measurement of two physical colours. Endpoints are stored
    /// in physical-colour identity order.
    case colourRelationship(
        GenerationEngine3PhysicalColourIdentity,
        GenerationEngine3PhysicalColourIdentity
    )

    /// An undirected measurement of two physical regions, including a future
    /// boundary-local measurement. Endpoints are stored in physical-region
    /// identity order. No contour, edge list, or pixel index is stored.
    case regionRelationship(
        GenerationEngine3PhysicalRegionIdentity,
        GenerationEngine3PhysicalRegionIdentity
    )

    /// Resolves either argument order to one canonical colour pair.
    ///
    /// Equal endpoints fail closed. The reversed pair compares equal to the
    /// forward pair.
    static func resolvingColourRelationship(
        _ first: GenerationEngine3PhysicalColourIdentity,
        _ second: GenerationEngine3PhysicalColourIdentity
    ) throws -> GenerationEngine3ColourAddressedEvidenceScope {
        let (lower, higher) = try orderedEndpoints(first, second)
        return .colourRelationship(lower, higher)
    }

    /// Resolves either argument order to one canonical region pair.
    ///
    /// Equal endpoints fail closed. The reversed pair compares equal to the
    /// forward pair.
    static func resolvingRegionRelationship(
        _ first: GenerationEngine3PhysicalRegionIdentity,
        _ second: GenerationEngine3PhysicalRegionIdentity
    ) throws -> GenerationEngine3ColourAddressedEvidenceScope {
        let (lower, higher) = try orderedEndpoints(first, second)
        return .regionRelationship(lower, higher)
    }

    /// Whether stored relationship endpoints are distinct and in identity order.
    ///
    /// Colour and region scopes are already single endpoints.
    var isCanonicallyOrdered: Bool {
        switch self {
        case .colour, .region:
            return true
        case let .colourRelationship(first, second):
            return first < second
        case let .regionRelationship(first, second):
            return first < second
        }
    }

    static func < (
        lhs: GenerationEngine3ColourAddressedEvidenceScope,
        rhs: GenerationEngine3ColourAddressedEvidenceScope
    ) -> Bool {
        if lhs.kindRank != rhs.kindRank {
            return lhs.kindRank < rhs.kindRank
        }
        switch (lhs, rhs) {
        case let (.colour(lhsColour), .colour(rhsColour)):
            return lhsColour < rhsColour
        case let (.region(lhsRegion), .region(rhsRegion)):
            return lhsRegion < rhsRegion
        case let (
            .colourRelationship(lhsFirst, lhsSecond),
            .colourRelationship(rhsFirst, rhsSecond)
        ):
            if lhsFirst != rhsFirst {
                return lhsFirst < rhsFirst
            }
            return lhsSecond < rhsSecond
        case let (
            .regionRelationship(lhsFirst, lhsSecond),
            .regionRelationship(rhsFirst, rhsSecond)
        ):
            if lhsFirst != rhsFirst {
                return lhsFirst < rhsFirst
            }
            return lhsSecond < rhsSecond
        default:
            return false
        }
    }

    private var kindRank: Int {
        switch self {
        case .colour:
            return 0
        case .region:
            return 1
        case .colourRelationship:
            return 2
        case .regionRelationship:
            return 3
        }
    }

    private static func orderedEndpoints<Endpoint: Comparable>(
        _ first: Endpoint,
        _ second: Endpoint
    ) throws -> (Endpoint, Endpoint) {
        if first == second {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed relationship endpoints must be distinct."
            )
        }
        if first < second {
            return (first, second)
        }
        return (second, first)
    }

    private enum CodingKeys: String, CodingKey {
        case kind
        case colourIdentity
        case regionIdentity
        case firstColourIdentity
        case secondColourIdentity
        case firstRegionIdentity
        case secondRegionIdentity
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decode(String.self, forKey: .kind)
        switch kind {
        case "colour":
            self = .colour(try container.decode(
                GenerationEngine3PhysicalColourIdentity.self,
                forKey: .colourIdentity
            ))
        case "region":
            self = .region(try container.decode(
                GenerationEngine3PhysicalRegionIdentity.self,
                forKey: .regionIdentity
            ))
        case "colourRelationship":
            let first = try container.decode(
                GenerationEngine3PhysicalColourIdentity.self,
                forKey: .firstColourIdentity
            )
            let second = try container.decode(
                GenerationEngine3PhysicalColourIdentity.self,
                forKey: .secondColourIdentity
            )
            guard first < second else {
                throw DecodingError.dataCorruptedError(
                    forKey: .secondColourIdentity,
                    in: container,
                    debugDescription: "Colour-addressed colour relationship is not a canonical distinct pair."
                )
            }
            self = .colourRelationship(first, second)
        case "regionRelationship":
            let first = try container.decode(
                GenerationEngine3PhysicalRegionIdentity.self,
                forKey: .firstRegionIdentity
            )
            let second = try container.decode(
                GenerationEngine3PhysicalRegionIdentity.self,
                forKey: .secondRegionIdentity
            )
            guard first < second else {
                throw DecodingError.dataCorruptedError(
                    forKey: .secondRegionIdentity,
                    in: container,
                    debugDescription: "Colour-addressed region relationship is not a canonical distinct pair."
                )
            }
            self = .regionRelationship(first, second)
        default:
            throw DecodingError.dataCorruptedError(
                forKey: .kind,
                in: container,
                debugDescription: "Colour-addressed evidence scope kind is not colour, region, or relationship."
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case let .colour(identity):
            try container.encode("colour", forKey: .kind)
            try container.encode(identity, forKey: .colourIdentity)
        case let .region(identity):
            try container.encode("region", forKey: .kind)
            try container.encode(identity, forKey: .regionIdentity)
        case let .colourRelationship(first, second):
            try container.encode("colourRelationship", forKey: .kind)
            try container.encode(first, forKey: .firstColourIdentity)
            try container.encode(second, forKey: .secondColourIdentity)
        case let .regionRelationship(first, second):
            try container.encode("regionRelationship", forKey: .kind)
            try container.encode(first, forKey: .firstRegionIdentity)
            try container.encode(second, forKey: .secondRegionIdentity)
        }
    }
}
