//
//  GenerationEngine3ColourAddressedEvidenceRunLineage.swift
//  Jeska Studio
//
//  Generation Engine 3 — lineage gate for a validated colour-addressed
//  evidence index presented to Artistic Interpretation.
//
//  Compares run, configuration, and admitted source identity. Does not
//  recheck palette or region passes, read canonical measurement values,
//  or write findings.
//

import Foundation

/// Shared predicate for one validated colour-addressed evidence index.
///
/// Nil means the index belongs to this Generation Run. A returned error uses
/// the existing Artistic Interpretation rejection kinds.
nonisolated enum GenerationEngine3ColourAddressedEvidenceRunLineage {
    /// Domain that applies this predicate.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Returns a contract error when `index` does not belong to `run`.
    ///
    /// Checks run identity, configuration identity, and admitted source
    /// identity on both run provenance and the canonical artwork model.
    /// Does not consult palette passes, region passes, or measurement values.
    static func mismatch(
        index: GenerationEngine3ColourAddressedEvidenceIndex,
        run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if index.context.runIdentity != run.runIdentity {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Colour-addressed evidence run identity does not match Generation Run identity."
            )
        }

        if index.context.configurationIdentity != run.configuration.identity {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Colour-addressed evidence configuration identity does not match Generation Run configuration."
            )
        }

        guard let runSource = run.provenance.sourceIdentity,
              let modelSource = run.canonicalArtwork.identity.sourceIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .missingRequiredFacet,
                detail: "Artistic interpretation of colour-addressed evidence requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
            )
        }

        if index.context.sourceIdentity != runSource
            || index.context.sourceIdentity != modelSource {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Colour-addressed evidence Source Identity does not match the Generation Run or Canonical Artwork Model."
            )
        }

        return nil
    }
}
