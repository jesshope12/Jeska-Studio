//
//  GenerationEngine3ColourAddressedEvidenceKeyRecord.swift
//  Jeska Studio
//
//  Generation Engine 3 — Codable projection of one colour-addressed
//  evidence key. Decoding this record does not admit a measurement.
//

import Foundation

/// Structural encoding of `GenerationEngine3ColourAddressedEvidence.Key`.
///
/// Owned by Artistic Interpretation. Stores the analysis pass, measurement
/// policy, feature, and scope only. It does not store a canonical value,
/// an assessment, or visual confidence, and it is not a validated association.
nonisolated struct GenerationEngine3ColourAddressedEvidenceKeyRecord: Sendable, Hashable, Codable {
    /// Domain that owns finding-to-evidence association.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Analysis pass named by the key.
    let analysisPassIdentity: GenerationEngine3ColourAddressedAnalysisPassIdentity

    /// Measurement policy named by the key.
    let measurementPolicyIdentifier: String

    /// Feature named by the key.
    let featureIdentifier: String

    /// Colour, region, or relationship named by the key.
    let scope: GenerationEngine3ColourAddressedEvidenceScope

    /// Projects `key` into a structural record.
    ///
    /// Fails closed when the policy or feature identifier is empty.
    /// Does not consult an evidence index.
    init(_ key: GenerationEngine3ColourAddressedEvidence.Key) throws {
        try Self.validateIdentifiers(
            measurementPolicyIdentifier: key.measurementPolicyIdentifier,
            featureIdentifier: key.featureIdentifier
        )
        self.analysisPassIdentity = key.analysisPassIdentity
        self.measurementPolicyIdentifier = key.measurementPolicyIdentifier
        self.featureIdentifier = key.featureIdentifier
        self.scope = key.scope
    }

    /// The evidence key these fields name.
    ///
    /// Equality is the existing key equality. This projection does not
    /// admit the key.
    var key: GenerationEngine3ColourAddressedEvidence.Key {
        GenerationEngine3ColourAddressedEvidence.Key(
            analysisPassIdentity: analysisPassIdentity,
            measurementPolicyIdentifier: measurementPolicyIdentifier,
            featureIdentifier: featureIdentifier,
            scope: scope
        )
    }

    private static func validateIdentifiers(
        measurementPolicyIdentifier: String,
        featureIdentifier: String
    ) throws {
        if measurementPolicyIdentifier.isEmpty || featureIdentifier.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Artistic finding evidence association evidence key requires a measurement policy and feature identifier."
            )
        }
    }

    private enum CodingKeys: String, CodingKey {
        case analysisPassIdentity
        case measurementPolicyIdentifier
        case featureIdentifier
        case scope
        case canonicalValue
        case assessment
        case confidence
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if container.contains(.canonicalValue) {
            throw DecodingError.dataCorruptedError(
                forKey: .canonicalValue,
                in: container,
                debugDescription: "Colour-addressed evidence key record does not accept a canonical measurement value."
            )
        }
        if container.contains(.assessment) {
            throw DecodingError.dataCorruptedError(
                forKey: .assessment,
                in: container,
                debugDescription: "Colour-addressed evidence key record does not accept a measurement assessment."
            )
        }
        if container.contains(.confidence) {
            throw DecodingError.dataCorruptedError(
                forKey: .confidence,
                in: container,
                debugDescription: "Colour-addressed evidence key record does not accept visual confidence."
            )
        }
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
        try Self.validateIdentifiers(
            measurementPolicyIdentifier: measurementPolicyIdentifier,
            featureIdentifier: featureIdentifier
        )
        self.analysisPassIdentity = analysisPassIdentity
        self.measurementPolicyIdentifier = measurementPolicyIdentifier
        self.featureIdentifier = featureIdentifier
        self.scope = scope
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(analysisPassIdentity, forKey: .analysisPassIdentity)
        try container.encode(measurementPolicyIdentifier, forKey: .measurementPolicyIdentifier)
        try container.encode(featureIdentifier, forKey: .featureIdentifier)
        try container.encode(scope, forKey: .scope)
    }
}
