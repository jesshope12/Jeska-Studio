//
//  GenerationEngine3CanonicalArtworkMutationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — Canonical Artwork Model mutation and lifecycle policy.
//
//  Deterministic, fail-closed rules for how model state may evolve.
//  Does not perform subsystem work or populate facet content.
//

import Foundation

// MARK: - Lifecycle transition policy

/// Allowed lifecycle stage transitions for the Canonical Artwork Model.
///
/// Forward progress advances exactly one architectural stage.
/// Intentional re-entry may return to an earlier stage.
/// Skipping stages is unlawful. `consumed` is terminal.
nonisolated enum GenerationEngine3LifecycleTransitionPolicy {
    /// Architectural stage order. Do not invent or reorder stages.
    ///
    /// Late-stage order: refined → evaluated → validated → labelled → published.
    /// `.published` is the Export-projection completion marker after labelled
    /// authorship — not Publication domain `publicationReady`.
    static let orderedStages: [GenerationEngine3LifecycleStage] = [
        .sourced,
        .admitted,
        .understood,
        .interpreted,
        .planned,
        .constructed,
        .refined,
        .evaluated,
        .validated,
        .labelled,
        .published,
        .consumed,
    ]

    /// Whether transitioning from `from` to `to` is lawful.
    static func isAllowed(
        from: GenerationEngine3LifecycleStage,
        to: GenerationEngine3LifecycleStage
    ) -> Bool {
        if from == to { return true }
        if from == .consumed { return false }

        guard
            let fromIndex = orderedStages.firstIndex(of: from),
            let toIndex = orderedStages.firstIndex(of: to)
        else {
            return false
        }

        // Forward: exactly one stage.
        if toIndex == fromIndex + 1 { return true }

        // Intentional re-entry: any earlier stage.
        if toIndex < fromIndex { return true }

        return false
    }

    /// Validates a lifecycle transition. Fails closed when unlawful.
    static func validate(
        from: GenerationEngine3LifecycleStage,
        to: GenerationEngine3LifecycleStage
    ) throws {
        guard isAllowed(from: from, to: to) else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .illegalMutation,
                detail: "Illegal lifecycle transition from \(from.rawValue) to \(to.rawValue)."
            )
        }
    }

    /// Whether `to` is an intentional re-entry relative to `from`.
    static func isReentry(
        from: GenerationEngine3LifecycleStage,
        to: GenerationEngine3LifecycleStage
    ) -> Bool {
        guard
            from != to,
            let fromIndex = orderedStages.firstIndex(of: from),
            let toIndex = orderedStages.firstIndex(of: to)
        else {
            return false
        }
        return toIndex < fromIndex
    }
}

// MARK: - Facet presence transition policy

/// Allowed presence transitions for a Canonical Artwork Model facet slot.
nonisolated enum GenerationEngine3FacetPresenceTransitionPolicy {
    /// Whether transitioning facet presence from `from` to `to` is lawful.
    static func isAllowed(
        from: GenerationEngine3FacetPresence,
        to: GenerationEngine3FacetPresence
    ) -> Bool {
        if from == to { return true }

        switch (from, to) {
        case (.absent, .provisional),
             (.absent, .current):
            return true

        case (.provisional, .current),
             (.provisional, .provisional),
             (.provisional, .invalidatedByReentry):
            return true

        case (.current, .current),
             (.current, .provisional),
             (.current, .supersededWithinRun),
             (.current, .invalidatedByReentry):
            return true

        case (.supersededWithinRun, .current),
             (.supersededWithinRun, .provisional),
             (.supersededWithinRun, .invalidatedByReentry):
            return true

        case (.invalidatedByReentry, .provisional),
             (.invalidatedByReentry, .current):
            return true

        default:
            return false
        }
    }

    /// Validates a facet presence transition. Fails closed when unlawful.
    static func validate(
        from: GenerationEngine3FacetPresence,
        to: GenerationEngine3FacetPresence
    ) throws {
        guard isAllowed(from: from, to: to) else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .illegalMutation,
                detail: "Illegal facet presence transition from \(from.rawValue) to \(to.rawValue)."
            )
        }
    }
}

// MARK: - Facet ownership policy

/// Ownership boundaries for facet mutation.
///
/// Only listed domains may transition presence for a given facet slot.
nonisolated enum GenerationEngine3FacetOwnershipPolicy {
    /// Domains lawfully permitted to mutate the given facet slot.
    static func writers(for slot: GenerationEngine3FacetSlot) -> Set<GenerationEngine3Domain> {
        switch slot {
        case .sourceIdentity:
            return [.import]
        case .sceneUnderstanding:
            return [.sceneUnderstanding]
        case .artisticIntent:
            return [.artisticInterpretation]
        case .artworkPlan:
            return [.artworkPlanning]
        case .paletteDesign:
            return [.artworkPlanning, .regionConstruction]
        case .regionDesign:
            return [.regionConstruction, .geometryRefinement]
        case .geometry:
            return [.regionConstruction, .geometryRefinement]
        case .paintabilityFindings:
            return [.paintabilityEvaluation]
        case .labelPlan:
            return [.labelPlanning]
        case .qualityRecord:
            return [.qualityValidation]
        case .publicationReadiness:
            return [.publication]
        }
    }

    /// Whether `domain` may mutate `slot`.
    static func allowsWrite(
        slot: GenerationEngine3FacetSlot,
        by domain: GenerationEngine3Domain
    ) -> Bool {
        writers(for: slot).contains(domain)
    }

    /// Validates facet ownership for a mutation. Fails closed when unlawful.
    static func validateWrite(
        slot: GenerationEngine3FacetSlot,
        by domain: GenerationEngine3Domain
    ) throws {
        guard allowsWrite(slot: slot, by: domain) else {
            throw GenerationEngine3ContractError(
                domain: domain,
                kind: .ownershipViolation,
                detail: "Domain \(domain.rawValue) may not mutate facet \(slot.rawValue)."
            )
        }
    }
}

// MARK: - Identity preservation policy

/// Rules preserving immutable Core Artwork Identity under model mutation.
nonisolated enum GenerationEngine3IdentityPreservationPolicy {
    /// Validates that immutable identity elements are unchanged.
    ///
    /// Artwork, run, and engine posture identities are immutable.
    /// Source identity may be bound once; replacement fails closed.
    static func validate(
        before: GenerationEngine3CoreArtworkIdentity,
        after: GenerationEngine3CoreArtworkIdentity
    ) throws {
        guard before.artworkIdentity == after.artworkIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .illegalMutation,
                detail: "Artwork identity is immutable."
            )
        }
        guard before.runIdentity == after.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .illegalMutation,
                detail: "Run identity is immutable."
            )
        }
        guard before.enginePostureIdentity == after.enginePostureIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .illegalMutation,
                detail: "Engine posture identity is immutable."
            )
        }

        if let existing = before.sourceIdentity, existing != after.sourceIdentity {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .illegalMutation,
                detail: "Source identity cannot be replaced mid-run without intentional new admission."
            )
        }
    }
}

// MARK: - Re-entry facet invalidation map

/// Facet slots introduced at or after a lifecycle stage (for re-entry invalidation).
nonisolated enum GenerationEngine3LifecycleFacetIntroduction {
    /// Facet slots whose authored meaning is introduced after `stage`.
    static func slotsIntroducedAfter(
        _ stage: GenerationEngine3LifecycleStage
    ) -> [GenerationEngine3FacetSlot] {
        switch stage {
        case .sourced:
            return GenerationEngine3FacetSlot.allCases
        case .admitted:
            return [
                .sceneUnderstanding,
                .artisticIntent,
                .artworkPlan,
                .paletteDesign,
                .regionDesign,
                .geometry,
                .paintabilityFindings,
                .qualityRecord,
                .labelPlan,
                .publicationReadiness,
            ]
        case .understood:
            return [
                .artisticIntent,
                .artworkPlan,
                .paletteDesign,
                .regionDesign,
                .geometry,
                .paintabilityFindings,
                .qualityRecord,
                .labelPlan,
                .publicationReadiness,
            ]
        case .interpreted:
            return [
                .artworkPlan,
                .paletteDesign,
                .regionDesign,
                .geometry,
                .paintabilityFindings,
                .qualityRecord,
                .labelPlan,
                .publicationReadiness,
            ]
        case .planned:
            return [
                .regionDesign,
                .geometry,
                .paintabilityFindings,
                .qualityRecord,
                .labelPlan,
                .publicationReadiness,
            ]
        case .constructed:
            return [
                .paintabilityFindings,
                .qualityRecord,
                .labelPlan,
                .publicationReadiness,
            ]
        case .refined:
            return [
                .paintabilityFindings,
                .qualityRecord,
                .labelPlan,
                .publicationReadiness,
            ]
        case .evaluated:
            return [
                .qualityRecord,
                .labelPlan,
                .publicationReadiness,
            ]
        case .validated:
            return [
                .labelPlan,
            ]
        case .labelled, .published, .consumed:
            return []
        }
    }
}
