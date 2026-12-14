//
//  GenerationEngine3ColourAddressedFeatureRegistry.swift
//  Jeska Studio
//
//  Generation Engine 3 — central admission list for colour-addressed
//  measurements.
//
//  One constant array. An entry is added only by editing that array in this
//  file. There is no insertion method and no self-registration.
//

import Foundation

/// Scope a catalogue entry may address.
///
/// Relationship cases are symmetric. The colour-addressed scope stores an
/// undirected pair, so an asymmetric measure has no permission here.
nonisolated enum GenerationEngine3ColourAddressedFeatureScopePermission: Sendable, Hashable {
    /// An intrinsic measurement of one physical colour.
    case colour

    /// A measurement of one physical region.
    case region

    /// A symmetric measurement of two physical colours.
    case symmetricColourRelationship

    /// A symmetric measurement of two physical regions.
    case symmetricRegionRelationship
}

/// Certainty a catalogue entry requires on the measurement record.
///
/// Verified means the feature verifier accepts or rejects the canonical
/// value. This is not visual confidence.
nonisolated enum GenerationEngine3ColourAddressedMeasurementCertainty: Sendable, Hashable {
    /// The record assessment must be `verified`.
    case verified
}

/// Value recomputed from the live physical passes.
///
/// The verifier does not receive the supplied canonical text. The builder
/// compares this result with the record and does not write it back.
nonisolated struct GenerationEngine3ColourAddressedRecomputedMeasurement: Sendable, Equatable {
    /// Canonical text produced from the physical passes.
    let canonicalValue: String

    /// Assessment produced by the feature policy.
    let assessment: GenerationEngine3ColourAddressedMeasurementAssessment
}

/// Pure recomputation for one catalogue entry.
///
/// Implementations are named from the registry file when an entry is added.
/// A verifier type does not add itself to the catalogue.
nonisolated protocol GenerationEngine3ColourAddressedMeasurementVerifier: Sendable {
    /// Recomputes the measurement for `scope` from the live passes.
    ///
    /// Does not read a supplied canonical value and does not mutate the passes.
    func recompute(
        scope: GenerationEngine3ColourAddressedEvidenceScope,
        raster: GenerationEngine3PhysicalRaster,
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        citationIndex: GenerationEngine3PhysicalColourCitationIndex
    ) throws -> GenerationEngine3ColourAddressedRecomputedMeasurement
}

/// Single admission authority for colour-addressed measurements.
///
/// Owned by Visual Analysis. The builder is the production consumer.
nonisolated enum GenerationEngine3ColourAddressedFeatureRegistry {
    /// Domain that owns the catalogue.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// One approved measurement.
    ///
    /// Construction is file-private. Callers outside this file can read an
    /// entry the array already holds. They cannot create one. The verifier
    /// parameter is required, so a membership-only entry cannot be formed.
    struct Entry: Sendable {
        /// Policy-and-feature pair. This pair is the measurement's version.
        let feature: GenerationEngine3ColourAddressedEvidence.Feature

        /// Scopes this feature may address.
        let permittedScopes: Set<GenerationEngine3ColourAddressedFeatureScopePermission>

        /// Certainty the record must carry.
        let certainty: GenerationEngine3ColourAddressedMeasurementCertainty

        /// Recomputation used by the builder after admission lookup.
        let verifier: any GenerationEngine3ColourAddressedMeasurementVerifier

        /// Creates an entry.
        ///
        /// Fails closed on an empty policy, an empty feature, or an empty
        /// scope set. Does not insert the entry into `entries`.
        fileprivate init(
            feature: GenerationEngine3ColourAddressedEvidence.Feature,
            permittedScopes: Set<GenerationEngine3ColourAddressedFeatureScopePermission>,
            certainty: GenerationEngine3ColourAddressedMeasurementCertainty,
            verifier: any GenerationEngine3ColourAddressedMeasurementVerifier
        ) throws {
            if feature.measurementPolicyIdentifier.isEmpty {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Colour-addressed feature registry requires a measurement policy identifier."
                )
            }
            if feature.featureIdentifier.isEmpty {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Colour-addressed feature registry requires a feature identifier."
                )
            }
            if permittedScopes.isEmpty {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Colour-addressed feature registry requires a permitted scope."
                )
            }

            self.feature = feature
            self.permittedScopes = permittedScopes
            self.certainty = certainty
            self.verifier = verifier
        }

        /// Whether `scope` is one of this entry's permissions.
        func permits(_ scope: GenerationEngine3ColourAddressedEvidenceScope) -> Bool {
            permittedScopes.contains(Self.permission(for: scope))
        }

        private static func permission(
            for scope: GenerationEngine3ColourAddressedEvidenceScope
        ) -> GenerationEngine3ColourAddressedFeatureScopePermission {
            switch scope {
            case .colour:
                return .colour
            case .region:
                return .region
            case .colourRelationship:
                return .symmetricColourRelationship
            case .regionRelationship:
                return .symmetricRegionRelationship
            }
        }
    }

    /// Approved measurements, in review order.
    ///
    /// The only way to admit a feature is to add an entry to this constant.
    static let entries: [Entry] = [
        regionPixelCountEntry()
    ]

    /// Span-derived count of pixel positions named by one region's spans.
    ///
    /// Lengths are half-open and summed into `UInt64`. The stored region
    /// count, centroid count, raster pixels, and label-map labels are not
    /// read. Overlapping spans are rejected. The stored span array is not
    /// reordered.
    private struct RegionPixelCountVerifier: GenerationEngine3ColourAddressedMeasurementVerifier {
        func recompute(
            scope: GenerationEngine3ColourAddressedEvidenceScope,
            raster: GenerationEngine3PhysicalRaster,
            palette: GenerationEngine3PhysicalPalette,
            regions: GenerationEngine3PhysicalRegions,
            citationIndex: GenerationEngine3PhysicalColourCitationIndex
        ) throws -> GenerationEngine3ColourAddressedRecomputedMeasurement {
            _ = (raster, palette, citationIndex)
            guard case let .region(identity) = scope else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Colour-addressed region pixel count requires a region scope."
                )
            }
            let matched = regions.regions.filter { $0.identity == identity }
            guard matched.count == 1, let region = matched.first else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Colour-addressed region pixel count does not resolve exactly one region."
                )
            }
            let total = try spanLengthSum(of: region)
            guard total > 0 else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Colour-addressed region pixel count is zero."
                )
            }
            return GenerationEngine3ColourAddressedRecomputedMeasurement(
                canonicalValue: String(total),
                assessment: .verified
            )
        }

        private func spanLengthSum(
            of region: GenerationEngine3PhysicalRegion
        ) throws -> UInt64 {
            let width = region.rasterWidth
            let height = region.rasterHeight
            guard width > 0, height > 0 else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Colour-addressed region pixel count requires a positive raster domain."
                )
            }
            guard !region.spans.isEmpty else {
                throw GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Colour-addressed region pixel count requires at least one span."
                )
            }

            var coveredByRow: [Int: [(start: Int, end: Int)]] = [:]
            var total: UInt64 = 0
            for span in region.spans {
                guard span.y >= 0, span.y < height else {
                    throw GenerationEngine3ContractError(
                        domain: .visualAnalysis,
                        kind: .contractUnmet,
                        detail: "Colour-addressed region pixel count span row is outside the region raster."
                    )
                }
                guard span.xStart >= 0, span.xStart < width else {
                    throw GenerationEngine3ContractError(
                        domain: .visualAnalysis,
                        kind: .contractUnmet,
                        detail: "Colour-addressed region pixel count span start is outside the region raster."
                    )
                }
                guard span.xEnd > span.xStart else {
                    throw GenerationEngine3ContractError(
                        domain: .visualAnalysis,
                        kind: .contractUnmet,
                        detail: "Colour-addressed region pixel count span is empty or inverted."
                    )
                }
                guard span.xEnd <= width else {
                    throw GenerationEngine3ContractError(
                        domain: .visualAnalysis,
                        kind: .contractUnmet,
                        detail: "Colour-addressed region pixel count span end is outside the region raster."
                    )
                }
                let difference = span.xEnd.subtractingReportingOverflow(span.xStart)
                guard !difference.overflow, difference.partialValue > 0 else {
                    throw GenerationEngine3ContractError(
                        domain: .visualAnalysis,
                        kind: .contractUnmet,
                        detail: "Colour-addressed region pixel count span length overflowed."
                    )
                }
                guard let length = UInt64(exactly: difference.partialValue) else {
                    throw GenerationEngine3ContractError(
                        domain: .visualAnalysis,
                        kind: .contractUnmet,
                        detail: "Colour-addressed region pixel count span length overflowed."
                    )
                }
                let row = coveredByRow[span.y] ?? []
                for existing in row where span.xStart < existing.end && existing.start < span.xEnd {
                    throw GenerationEngine3ContractError(
                        domain: .visualAnalysis,
                        kind: .contractUnmet,
                        detail: "Colour-addressed region pixel count spans overlap."
                    )
                }
                coveredByRow[span.y] = row + [(start: span.xStart, end: span.xEnd)]
                let summed = total.addingReportingOverflow(length)
                guard !summed.overflow else {
                    throw GenerationEngine3ContractError(
                        domain: .visualAnalysis,
                        kind: .contractUnmet,
                        detail: "Colour-addressed region pixel count overflowed."
                    )
                }
                total = summed.partialValue
            }
            return total
        }
    }

    private static func regionPixelCountEntry() -> Entry {
        guard let entry = try? Entry(
            feature: GenerationEngine3ColourAddressedEvidence.Feature(
                measurementPolicyIdentifier: "ge3.colour-addressed.region-pixel-count.v1",
                featureIdentifier: "regionPixelCount"
            ),
            permittedScopes: [.region],
            certainty: .verified,
            verifier: RegionPixelCountVerifier()
        ) else {
            preconditionFailure(
                "Region pixel-count registry entry rejected its constant identifiers."
            )
        }
        return entry
    }

    /// Admission set derived from `entries`.
    ///
    /// Not a second list.
    static var approvedFeatures: Set<GenerationEngine3ColourAddressedEvidence.Feature> {
        Set(entries.map(\.feature))
    }

    /// The entry for `feature`, if this registry admits it.
    static func entry(
        for feature: GenerationEngine3ColourAddressedEvidence.Feature
    ) -> Entry? {
        entries.first { $0.feature == feature }
    }
}
