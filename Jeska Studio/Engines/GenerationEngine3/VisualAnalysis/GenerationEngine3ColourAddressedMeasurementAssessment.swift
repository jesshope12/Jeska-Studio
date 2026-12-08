//
//  GenerationEngine3ColourAddressedMeasurementAssessment.swift
//  Jeska Studio
//
//  Generation Engine 3 — verified assessment of one colour-addressed measurement.
//
//  Names the verification class of a measurement. This is not catalogue
//  admission and it is not `GenerationEngine3VisualEvidenceConfidence`.
//  The five visual-confidence cases stay on the descriptive evidence pipeline.
//  Registry admission is established only when
//  `GenerationEngine3ColourAddressedEvidenceIndex` is successfully constructed.
//

import Foundation

/// Assessment stored on one colour-addressed measurement.
///
/// Owned by Visual Analysis. The only case names the verified measurement
/// class. A structural record may carry this case before the registry has
/// validated it. The case does not prove that a feature verifier accepted
/// the value, and it does not prove that the registry would admit it.
/// Catalogue admission exists only on a successfully constructed
/// `GenerationEngine3ColourAddressedEvidenceIndex`.
///
/// The case does not carry strong, moderate, weak, ambiguous, or
/// conflicting visual confidence.
///
/// Decoding requires the explicit kind `verified`. A missing kind, an
/// unknown kind, or a visual-confidence name fails closed. Nothing in this
/// type reads a legacy confidence value.
nonisolated enum GenerationEngine3ColourAddressedMeasurementAssessment: Sendable, Hashable, Codable {
    /// Verification class for a measurement whose canonical value is subject
    /// to recomputation by a feature verifier.
    ///
    /// Storing this case does not admit the record. Admission is the
    /// successful construction of `GenerationEngine3ColourAddressedEvidenceIndex`.
    case verified

    private enum CodingKeys: String, CodingKey {
        case kind
    }

    private static let verifiedKind = "verified"

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decode(String.self, forKey: .kind)
        guard kind == Self.verifiedKind else {
            throw DecodingError.dataCorruptedError(
                forKey: .kind,
                in: container,
                debugDescription: "Colour-addressed measurement assessment must be verified. Visual confidence is not a measurement assessment."
            )
        }
        self = .verified
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(Self.verifiedKind, forKey: .kind)
    }
}
