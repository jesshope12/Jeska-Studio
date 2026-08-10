//
//  GenerationEngine3AnnotationPublicationCompactEvidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation → Publication compact evidence aggregates
//  (E3.59 R5-T Phase 1). Data surface only. Does not scan Annotation Assemblies
//  or compute flags (Phase 2).
//

import Foundation

/// Immutable Annotation → Publication finding-presence and planning integrity aggregates.
///
/// Values are supplied by a later projection builder. Phase 1 only represents and
/// structurally validates internal boolean consistency.
nonisolated struct GenerationEngine3AnnotationPublicationCompactEvidence: Sendable, Hashable, Codable {
    let hasAnnotationEvidence: Bool
    let hasLabelAssociationPresence: Bool
    let hasLabelPlacementPresence: Bool
    let hasLabelEvidence: Bool
    let hasLabelAssociationOrPlacement: Bool
    let planningLineageOK: Bool
    let allDescriptorsNonEmpty: Bool
    let structurePresent: Bool

    /// Creates Annotation → Publication evidence aggregates.
    ///
    /// - Throws: when `hasLabelAssociationOrPlacement` is inconsistent with the
    ///   association/placement presence flags.
    init(
        hasAnnotationEvidence: Bool,
        hasLabelAssociationPresence: Bool,
        hasLabelPlacementPresence: Bool,
        hasLabelEvidence: Bool,
        hasLabelAssociationOrPlacement: Bool,
        planningLineageOK: Bool,
        allDescriptorsNonEmpty: Bool,
        structurePresent: Bool
    ) throws {
        let derivedAssociationOrPlacement =
            hasLabelAssociationPresence || hasLabelPlacementPresence
        guard hasLabelAssociationOrPlacement == derivedAssociationOrPlacement else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation → Publication compact evidence requires hasLabelAssociationOrPlacement == (hasLabelAssociationPresence || hasLabelPlacementPresence)."
            )
        }
        self.hasAnnotationEvidence = hasAnnotationEvidence
        self.hasLabelAssociationPresence = hasLabelAssociationPresence
        self.hasLabelPlacementPresence = hasLabelPlacementPresence
        self.hasLabelEvidence = hasLabelEvidence
        self.hasLabelAssociationOrPlacement = hasLabelAssociationOrPlacement
        self.planningLineageOK = planningLineageOK
        self.allDescriptorsNonEmpty = allDescriptorsNonEmpty
        self.structurePresent = structurePresent
    }
}
