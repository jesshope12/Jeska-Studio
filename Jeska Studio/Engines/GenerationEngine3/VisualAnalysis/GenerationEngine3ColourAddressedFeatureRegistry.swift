//
//  GenerationEngine3ColourAddressedFeatureRegistry.swift
//  Jeska Studio
//
//  Generation Engine 3 — central admission list for colour-addressed
//  measurements.
//
//  One constant array. Empty. An entry is added only by editing that array
//  in this file. There is no insertion method and no self-registration.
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
    /// Empty by contract. The only way to admit a feature is to add an entry
    /// to this constant. No feature identifier is declared here.
    static let entries: [Entry] = []

    /// Admission set derived from `entries`.
    ///
    /// Not a second list. An empty registry produces an empty set.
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
