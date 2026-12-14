//
//  GenerationEngine3ColourAddressedEvidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — one proposed colour-addressed measurement.
//
//  Identity is the analysis pass, measurement policy, feature, and scope.
//  There is no separate opaque identifier. The canonical value participates
//  in record equality and is not part of that identity.
//

import Foundation

/// One colour-addressed measurement proposal.
///
/// Owned by Visual Analysis. A record names a physical colour, region, or
/// undirected relationship. It does not copy RGB, paint number, sample count,
/// spans, bounds, centroid, contours, or a pixel map, and it does not assign
/// artistic meaning.
nonisolated struct GenerationEngine3ColourAddressedEvidence: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns colour-addressed evidence.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Policy-and-feature pair. Admission is the registry entry, not this type.
    struct Feature: Hashable, Sendable {
        let measurementPolicyIdentifier: String
        let featureIdentifier: String
    }

    /// Identity of one measurement. The canonical value and assessment are not
    /// part of this key, so they cannot drift from it or split one measurement
    /// into two identities.
    struct Key: Hashable, Sendable, Comparable {
        let analysisPassIdentity: GenerationEngine3ColourAddressedAnalysisPassIdentity
        let measurementPolicyIdentifier: String
        let featureIdentifier: String
        let scope: GenerationEngine3ColourAddressedEvidenceScope

        static func < (
            lhs: GenerationEngine3ColourAddressedEvidence.Key,
            rhs: GenerationEngine3ColourAddressedEvidence.Key
        ) -> Bool {
            if lhs.analysisPassIdentity != rhs.analysisPassIdentity {
                return lhs.analysisPassIdentity < rhs.analysisPassIdentity
            }
            if lhs.measurementPolicyIdentifier != rhs.measurementPolicyIdentifier {
                return lhs.measurementPolicyIdentifier < rhs.measurementPolicyIdentifier
            }
            if lhs.featureIdentifier != rhs.featureIdentifier {
                return lhs.featureIdentifier < rhs.featureIdentifier
            }
            return lhs.scope < rhs.scope
        }
    }

    /// Analysis pass that owns this proposal.
    let analysisPassIdentity: GenerationEngine3ColourAddressedAnalysisPassIdentity

    /// Stable measurement-policy identifier. Together with `featureIdentifier`
    /// it names the future measurement and its unit. No catalogue is defined here.
    let measurementPolicyIdentifier: String

    /// Stable feature identifier within the measurement policy.
    let featureIdentifier: String

    /// Colour, region, or undirected relationship this proposal addresses.
    let scope: GenerationEngine3ColourAddressedEvidenceScope

    /// Admitted source shared with the physical passes.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Run that owns the physical passes.
    let runIdentity: GenerationEngine3RunIdentity

    /// Configuration identity shared with the physical passes.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Physical palette pass being addressed.
    let palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity

    /// Physical region pass being addressed.
    let regionPassIdentity: GenerationEngine3PhysicalRegionPassIdentity

    /// Policy-defined canonical measurement text.
    ///
    /// Participates in record equality. It is not an identity field: two
    /// values for the same key are a duplicate, not two measurements.
    let canonicalValue: String

    /// Verification class of this proposal.
    ///
    /// `.verified` names that class. It is not visual confidence, and it is
    /// not catalogue admission. A structural record may store it before
    /// validation. Only successful construction of
    /// `GenerationEngine3ColourAddressedEvidenceIndex` establishes that the
    /// registry admitted the record.
    let assessment: GenerationEngine3ColourAddressedMeasurementAssessment

    /// Key derived from the identity fields.
    var key: Key {
        Key(
            analysisPassIdentity: analysisPassIdentity,
            measurementPolicyIdentifier: measurementPolicyIdentifier,
            featureIdentifier: featureIdentifier,
            scope: scope
        )
    }

    /// Feature pair named by this proposal.
    var feature: Feature {
        Feature(
            measurementPolicyIdentifier: measurementPolicyIdentifier,
            featureIdentifier: featureIdentifier
        )
    }

    /// Creates a proposal.
    ///
    /// Fails closed on an empty policy, feature, or canonical value, and on a
    /// relationship that is not a distinct canonical pair. Does not consult
    /// the physical palette or the approved-feature set.
    init(
        analysisPassIdentity: GenerationEngine3ColourAddressedAnalysisPassIdentity,
        measurementPolicyIdentifier: String,
        featureIdentifier: String,
        scope: GenerationEngine3ColourAddressedEvidenceScope,
        sourceIdentity: GenerationEngine3SourceIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity,
        regionPassIdentity: GenerationEngine3PhysicalRegionPassIdentity,
        canonicalValue: String,
        assessment: GenerationEngine3ColourAddressedMeasurementAssessment
    ) throws {
        if measurementPolicyIdentifier.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence requires a measurement policy identifier."
            )
        }
        if featureIdentifier.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence requires a feature identifier."
            )
        }
        if canonicalValue.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed evidence requires a canonical measurement value."
            )
        }
        try Self.validateCanonicalScope(scope)

        self.analysisPassIdentity = analysisPassIdentity
        self.measurementPolicyIdentifier = measurementPolicyIdentifier
        self.featureIdentifier = featureIdentifier
        self.scope = scope
        self.sourceIdentity = sourceIdentity
        self.runIdentity = runIdentity
        self.configurationIdentity = configurationIdentity
        self.palettePassIdentity = palettePassIdentity
        self.regionPassIdentity = regionPassIdentity
        self.canonicalValue = canonicalValue
        self.assessment = assessment
    }

    /// Whether this proposal carries the collection’s shared lineage.
    func matches(_ context: GenerationEngine3ColourAddressedEvidenceContext) -> Bool {
        analysisPassIdentity == context.analysisPassIdentity
            && sourceIdentity == context.sourceIdentity
            && runIdentity == context.runIdentity
            && configurationIdentity == context.configurationIdentity
            && palettePassIdentity == context.palettePassIdentity
            && regionPassIdentity == context.regionPassIdentity
    }

    static func < (
        lhs: GenerationEngine3ColourAddressedEvidence,
        rhs: GenerationEngine3ColourAddressedEvidence
    ) -> Bool {
        if lhs.key != rhs.key {
            return lhs.key < rhs.key
        }
        return lhs.canonicalValue < rhs.canonicalValue
    }

    private static func validateCanonicalScope(
        _ scope: GenerationEngine3ColourAddressedEvidenceScope
    ) throws {
        switch scope {
        case .colour, .region:
            return
        case let .colourRelationship(first, second):
            try validateEndpoints(first, second)
        case let .regionRelationship(first, second):
            try validateEndpoints(first, second)
        }
    }

    private static func validateEndpoints<Endpoint: Comparable>(
        _ first: Endpoint,
        _ second: Endpoint
    ) throws {
        if first == second {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed relationship endpoints must be distinct."
            )
        }
        if !(first < second) {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Colour-addressed relationship endpoints are not in canonical order."
            )
        }
    }

    private enum CodingKeys: String, CodingKey {
        case analysisPassIdentity
        case measurementPolicyIdentifier
        case featureIdentifier
        case scope
        case sourceIdentity
        case runIdentity
        case configurationIdentity
        case palettePassIdentity
        case regionPassIdentity
        case canonicalValue
        case assessment
        case confidence
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let analysisPassIdentity = try container.decode(
            GenerationEngine3ColourAddressedAnalysisPassIdentity.self,
            forKey: .analysisPassIdentity
        )
        let measurementPolicyIdentifier = try container.decode(
            String.self,
            forKey: .measurementPolicyIdentifier
        )
        let featureIdentifier = try container.decode(String.self, forKey: .featureIdentifier)
        let scope = try container.decode(
            GenerationEngine3ColourAddressedEvidenceScope.self,
            forKey: .scope
        )
        let sourceIdentity = try container.decode(
            GenerationEngine3SourceIdentity.self,
            forKey: .sourceIdentity
        )
        let runIdentity = try container.decode(GenerationEngine3RunIdentity.self, forKey: .runIdentity)
        let configurationIdentity = try container.decode(
            GenerationEngine3ConfigurationIdentity.self,
            forKey: .configurationIdentity
        )
        let palettePassIdentity = try container.decode(
            GenerationEngine3PhysicalPalettePassIdentity.self,
            forKey: .palettePassIdentity
        )
        let regionPassIdentity = try container.decode(
            GenerationEngine3PhysicalRegionPassIdentity.self,
            forKey: .regionPassIdentity
        )
        let canonicalValue = try container.decode(String.self, forKey: .canonicalValue)
        if container.contains(.confidence) {
            throw DecodingError.dataCorruptedError(
                forKey: .confidence,
                in: container,
                debugDescription: "Colour-addressed evidence does not accept visual confidence. Legacy confidence is not a verified assessment."
            )
        }
        let assessment = try container.decode(
            GenerationEngine3ColourAddressedMeasurementAssessment.self,
            forKey: .assessment
        )
        try self.init(
            analysisPassIdentity: analysisPassIdentity,
            measurementPolicyIdentifier: measurementPolicyIdentifier,
            featureIdentifier: featureIdentifier,
            scope: scope,
            sourceIdentity: sourceIdentity,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            palettePassIdentity: palettePassIdentity,
            regionPassIdentity: regionPassIdentity,
            canonicalValue: canonicalValue,
            assessment: assessment
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(analysisPassIdentity, forKey: .analysisPassIdentity)
        try container.encode(measurementPolicyIdentifier, forKey: .measurementPolicyIdentifier)
        try container.encode(featureIdentifier, forKey: .featureIdentifier)
        try container.encode(scope, forKey: .scope)
        try container.encode(sourceIdentity, forKey: .sourceIdentity)
        try container.encode(runIdentity, forKey: .runIdentity)
        try container.encode(configurationIdentity, forKey: .configurationIdentity)
        try container.encode(palettePassIdentity, forKey: .palettePassIdentity)
        try container.encode(regionPassIdentity, forKey: .regionPassIdentity)
        try container.encode(canonicalValue, forKey: .canonicalValue)
        try container.encode(assessment, forKey: .assessment)
    }
}
