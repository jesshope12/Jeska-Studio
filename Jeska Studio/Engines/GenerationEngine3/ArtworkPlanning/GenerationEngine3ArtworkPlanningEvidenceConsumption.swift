//
//  GenerationEngine3ArtworkPlanningEvidenceConsumption.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Planning evidence consumption.
//
//  Validates an optional association index and an optional colour-addressed
//  evidence index before proposal recording. Resolves cited keys to records
//  for the planning call. Does not generate proposals, call measurement
//  verifiers, or store measurements on decisions.
//

import Foundation

/// Read-only resolution of association rows to colour-addressed records.
///
/// Owned by Artwork Planning. Constructible only by
/// `GenerationEngine3ArtworkPlanningEvidenceConsumption.admit`. Lookup is by
/// finding identifier. There is no enumeration of the evidence index.
nonisolated struct GenerationEngine3ArtworkPlanningEvidenceResolution: Sendable {
    private let recordsByFindingIdentifier:
        [GenerationEngine3ArtisticFindingIdentifier: [GenerationEngine3ColourAddressedEvidence]]

    /// Records cited for `findingIdentifier`, in association key order.
    ///
    /// An uncited finding returns an empty array. Lookup does not throw.
    func records(
        for findingIdentifier: GenerationEngine3ArtisticFindingIdentifier
    ) -> [GenerationEngine3ColourAddressedEvidence] {
        recordsByFindingIdentifier[findingIdentifier] ?? []
    }

    fileprivate init(
        recordsByFindingIdentifier: [GenerationEngine3ArtisticFindingIdentifier: [GenerationEngine3ColourAddressedEvidence]]
    ) {
        self.recordsByFindingIdentifier = recordsByFindingIdentifier
    }
}

/// Admission of finding-evidence associations for one planning call.
///
/// Owned by Artwork Planning. The four semantic planners call `admit` after
/// eligibility and before proposal recording. This type does not mutate the
/// run, the intent, either index, or a decision collection.
nonisolated enum GenerationEngine3ArtworkPlanningEvidenceConsumption {
    /// Domain that owns evidence consumption.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Validates `associations` and `colourAddressedEvidence` for `intent`.
    ///
    /// Both nil returns nil and performs no checks. A supplied association
    /// returns a resolution, including an empty one when no row is cited.
    /// Failure throws before any resolution is returned. Does not call
    /// `revalidate` or a measurement verifier.
    static func admit(
        associations: GenerationEngine3ArtisticFindingEvidenceAssociationIndex?,
        colourAddressedEvidence: GenerationEngine3ColourAddressedEvidenceIndex?,
        intent: GenerationEngine3ArtisticIntent,
        planningContext: GenerationEngine3PlanningDecisionContext,
        run: GenerationEngine3Run
    ) throws -> GenerationEngine3ArtworkPlanningEvidenceResolution? {
        guard let associations else {
            if colourAddressedEvidence != nil {
                throw unmet(
                    "Artwork Planning evidence consumption requires an association index when a colour-addressed evidence index is supplied."
                )
            }
            return nil
        }

        if colourAddressedEvidence == nil {
            if !associations.associations.isEmpty {
                throw unmet(
                    "Artwork Planning evidence consumption requires a colour-addressed evidence index to resolve association evidence keys."
                )
            }
            if associations.evidenceContext != nil {
                throw unmet(
                    "Artwork Planning evidence consumption requires a colour-addressed evidence index when the association evidence context is present."
                )
            }
        }

        try validateFindingContext(
            associations.findingContext,
            planningContext: planningContext,
            intent: intent
        )

        if let colourAddressedEvidence {
            guard let evidenceContext = associations.evidenceContext else {
                throw unmet(
                    "Artwork Planning association evidence context is absent for a supplied colour-addressed evidence index."
                )
            }
            guard colourAddressedEvidence.context == evidenceContext else {
                throw ownership(
                    "Artwork Planning colour-addressed evidence context does not match the association evidence context."
                )
            }
            if let lineageError = GenerationEngine3ColourAddressedEvidenceRunLineage.mismatch(
                index: colourAddressedEvidence,
                run: run
            ) {
                throw lineageError
            }
        }

        let findingsByIdentifier = try intentFindings(in: intent)
        var seenAssociationFindings = Set<GenerationEngine3ArtisticFindingIdentifier>()
        var recordsByFindingIdentifier:
            [GenerationEngine3ArtisticFindingIdentifier: [GenerationEngine3ColourAddressedEvidence]] = [:]

        for row in associations.associations {
            guard seenAssociationFindings.insert(row.findingIdentifier).inserted else {
                throw unmet(
                    "Artwork Planning association finding identifier is duplicated."
                )
            }
            guard findingsByIdentifier[row.findingIdentifier] != nil else {
                throw unmet(
                    "Artwork Planning association finding identifier is not in Artistic Intent."
                )
            }

            var resolved: [GenerationEngine3ColourAddressedEvidence] = []
            if let colourAddressedEvidence {
                for evidenceKey in row.evidenceKeys {
                    let matches = colourAddressedEvidence.records.filter { $0.key == evidenceKey }
                    if matches.isEmpty {
                        throw unmet(
                            "Artwork Planning association evidence key is not in the colour-addressed evidence index."
                        )
                    }
                    if matches.count > 1 {
                        throw unmet(
                            "Artwork Planning association evidence key matches more than one colour-addressed evidence record."
                        )
                    }
                    resolved.append(matches[0])
                }
            }
            recordsByFindingIdentifier[row.findingIdentifier] = resolved
        }

        return GenerationEngine3ArtworkPlanningEvidenceResolution(
            recordsByFindingIdentifier: recordsByFindingIdentifier
        )
    }

    // MARK: - Context

    private static func validateFindingContext(
        _ findingContext: GenerationEngine3ArtisticFindingContext,
        planningContext: GenerationEngine3PlanningDecisionContext,
        intent: GenerationEngine3ArtisticIntent
    ) throws {
        guard findingContext.runIdentity == planningContext.runIdentity else {
            throw ownership(
                "Artwork Planning association finding context run identity does not match the planning decision context."
            )
        }
        guard findingContext.configurationIdentity == planningContext.configurationIdentity else {
            throw ownership(
                "Artwork Planning association finding context configuration identity does not match the planning decision context."
            )
        }
        guard findingContext.artworkIdentity == planningContext.artworkIdentity else {
            throw ownership(
                "Artwork Planning association finding context artwork identity does not match the planning decision context."
            )
        }
        guard findingContext.sourceIdentity == planningContext.sourceIdentity else {
            throw ownership(
                "Artwork Planning association finding context source identity does not match the planning decision context."
            )
        }
        guard planningContext.preservesArtisticIntentLineage(
            of: findingContext.interpretationPassIdentity
        ) else {
            throw ownership(
                "Artwork Planning association finding context does not preserve the planning interpretation pass."
            )
        }
        guard findingContext == intent.context else {
            throw ownership(
                "Artwork Planning association finding context does not match Artistic Intent context."
            )
        }
    }

    private static func intentFindings(
        in intent: GenerationEngine3ArtisticIntent
    ) throws -> [GenerationEngine3ArtisticFindingIdentifier: GenerationEngine3ArtisticFinding] {
        var findings: [GenerationEngine3ArtisticFindingIdentifier: GenerationEngine3ArtisticFinding] = [:]
        for finding in intent.orderedFindings {
            guard findings[finding.identifier] == nil else {
                throw unmet(
                    "Artwork Planning Artistic Intent finding identifier is duplicated."
                )
            }
            guard finding.context == intent.context else {
                throw ownership(
                    "Artwork Planning Artistic Intent finding context does not match Artistic Intent context."
                )
            }
            findings[finding.identifier] = finding
        }
        return findings
    }

    private static func unmet(_ detail: String) -> GenerationEngine3ContractError {
        GenerationEngine3ContractError(
            domain: .artworkPlanning,
            kind: .contractUnmet,
            detail: detail
        )
    }

    private static func ownership(_ detail: String) -> GenerationEngine3ContractError {
        GenerationEngine3ContractError(
            domain: .artworkPlanning,
            kind: .ownershipViolation,
            detail: detail
        )
    }
}
