//
//  GenerationEngine3ConstructionStrategyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Construction Strategy policy.
//
//  Declares how an Artwork Representation becomes Construction Strategy
//  Decisions. Does not construct primary/secondary regions, refine geometry,
//  evaluate paintability, assemble the Region Model, or perform generation.
//

import Foundation

/// Deterministic proposal for one Construction Strategy Decision before recording.
///
/// Proposal material only — not primary region construction and not Region Model Assembly.
nonisolated struct GenerationEngine3ConstructionStrategyDecisionProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3ConstructionStrategyKind
    let identifier: GenerationEngine3RegionConstructionDecisionIdentifier
    let category: GenerationEngine3RegionConstructionDecisionCategory
    let confidence: GenerationEngine3RegionConstructionConfidence
    let descriptor: String
    let sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier

    init(
        kind: GenerationEngine3ConstructionStrategyKind,
        identifier: GenerationEngine3RegionConstructionDecisionIdentifier,
        category: GenerationEngine3RegionConstructionDecisionCategory,
        confidence: GenerationEngine3RegionConstructionConfidence,
        descriptor: String,
        sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier
    ) {
        self.kind = kind
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceAuthoringDecisionIdentifier = sourceAuthoringDecisionIdentifier
    }
}

/// Deterministic Construction Strategy posture for Region Construction.
///
/// Same Artwork Representation, Authoring Confidence, run binding, configuration,
/// and policy produce the same construction strategy decision proposals. Reads
/// Artwork Representation only — not Artwork Plan, Artistic Intent, Visual Evidence,
/// or Geometry.
nonisolated struct GenerationEngine3ConstructionStrategyPolicy: Sendable, Hashable, Codable {
    /// Construction Strategy kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3ConstructionStrategyKind]

    /// When true, at least one Construction Strategy Decision must be proposed.
    let requiresNonEmptyConstructionDecisions: Bool

    /// When true, Artwork Representation must contain at least one Authoring Decision.
    let requiresNonEmptyRepresentation: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, Representation Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// When true, Authoring Confidence must be strong or moderate.
    let requiresSufficientAuthoringConfidence: Bool

    /// When true, Authoring State must be `.constructionReady`.
    let requiresConstructionReadyRepresentation: Bool

    /// Default policy producing the full Construction Strategy kind catalogue.
    static let `default` = GenerationEngine3ConstructionStrategyPolicy(
        kinds: GenerationEngine3ConstructionStrategyKind.allCases,
        requiresNonEmptyConstructionDecisions: true,
        requiresNonEmptyRepresentation: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true,
        requiresSufficientAuthoringConfidence: true,
        requiresConstructionReadyRepresentation: true
    )

    init(
        kinds: [GenerationEngine3ConstructionStrategyKind],
        requiresNonEmptyConstructionDecisions: Bool = true,
        requiresNonEmptyRepresentation: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true,
        requiresSufficientAuthoringConfidence: Bool = true,
        requiresConstructionReadyRepresentation: Bool = true
    ) {
        self.kinds = kinds
        self.requiresNonEmptyConstructionDecisions = requiresNonEmptyConstructionDecisions
        self.requiresNonEmptyRepresentation = requiresNonEmptyRepresentation
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
        self.requiresSufficientAuthoringConfidence = requiresSufficientAuthoringConfidence
        self.requiresConstructionReadyRepresentation = requiresConstructionReadyRepresentation
    }

    /// Evaluates whether Construction Strategy may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collections, or Canonical Artwork Model.
    func evaluateEligibility(
        representation: GenerationEngine3ArtworkRepresentation,
        constructionContext: GenerationEngine3RegionConstructionDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Construction Strategy policy declares no construction strategy kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Construction Strategy policy declares duplicate construction strategy kinds."
            )
        }

        if requiresAdmittedLifecycle {
            let stage = run.lifecycleStage
            let ordered = GenerationEngine3LifecycleTransitionPolicy.orderedStages
            guard
                let admittedIndex = ordered.firstIndex(of: .admitted),
                let stageIndex = ordered.firstIndex(of: stage),
                stageIndex >= admittedIndex
            else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .missingRequiredFacet,
                    detail: "Construction Strategy requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let representationContext = representation.context

        guard representationContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Construction Strategy Representation context run identity does not match Generation Run identity."
            )
        }

        guard representationContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Construction Strategy Representation context configuration identity does not match Generation Run configuration."
            )
        }

        guard representationContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Construction Strategy Representation context artwork identity does not match Generation Run provenance."
            )
        }

        guard constructionContext.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Construction Strategy decision context run identity does not match Generation Run identity."
            )
        }

        guard constructionContext.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Construction Strategy decision context configuration identity does not match Generation Run configuration."
            )
        }

        guard constructionContext.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Construction Strategy decision context artwork identity does not match Generation Run provenance."
            )
        }

        guard constructionContext.preservesArtworkRepresentationLineage(
            of: representationContext.authoringPassIdentity
        ) else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Construction Strategy decision context does not preserve Artwork Representation pass lineage."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .missingRequiredFacet,
                    detail: "Construction Strategy requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard representationContext.sourceIdentity == runSource,
                  representationContext.sourceIdentity == modelSource,
                  constructionContext.sourceIdentity == representationContext.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .ownershipViolation,
                    detail: "Construction Strategy Source Identity does not match run, Canonical Artwork Model, or decision context."
                )
            }
        }

        if requiresNonEmptyRepresentation, representation.isEmpty {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Construction Strategy requires non-empty Artwork Representation."
            )
        }

        if requiresSufficientAuthoringConfidence {
            switch representation.authoringConfidence {
            case .strong, .moderate:
                break
            case .weak, .ambiguous, .conflicting:
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .contractUnmet,
                    detail: "Construction Strategy requires sufficient Authoring Confidence; found \(representation.authoringConfidence.rawValue)."
                )
            }
        }

        if requiresConstructionReadyRepresentation {
            guard representation.authoringState == .constructionReady else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .contractUnmet,
                    detail: "Construction Strategy requires construction-ready Artwork Representation; found \(representation.authoringState.rawValue)."
                )
            }
        }

        return nil
    }

    /// Produces deterministic Construction Strategy Decision proposals from `representation`.
    ///
    /// Uses Artwork Representation decisions and groups only. Does not invent
    /// representation content, construct regions, or assemble the Region Model.
    func proposals(
        from representation: GenerationEngine3ArtworkRepresentation
    ) throws -> [GenerationEngine3ConstructionStrategyDecisionProposal] {
        let enabledKinds = Set(kinds)
        var proposals: [GenerationEngine3ConstructionStrategyDecisionProposal] = []

        // Emit kinds in policy kind order for deterministic proposal shape.
        for kind in kinds {
            guard enabledKinds.contains(kind) else { continue }

            switch kind {
            case .constructionSequencing:
                for unit in Self.sequencingUnits(from: representation) {
                    proposals.append(
                        proposal(
                            kind: .constructionSequencing,
                            token: unit.token,
                            authoringDecision: unit.anchor
                        )
                    )
                }

            case .constructionPriority:
                for decision in representation.orderedDecisions {
                    proposals.append(
                        proposal(
                            kind: .constructionPriority,
                            token: decision.category.rawValue,
                            authoringDecision: decision
                        )
                    )
                }

            case .constructionOrder:
                for unit in Self.sequencingUnits(from: representation) {
                    proposals.append(
                        proposal(
                            kind: .constructionOrder,
                            token: unit.token,
                            authoringDecision: unit.anchor
                        )
                    )
                }

            case .regionModelReadiness:
                guard let anchor = representation.orderedDecisions.first else { break }
                proposals.append(
                    proposal(
                        kind: .regionModelReadiness,
                        token: Self.readinessToken(
                            for: representation.authoringConfidence,
                            authoringState: representation.authoringState
                        ),
                        authoringDecision: anchor,
                        confidence: Self.constructionConfidence(from: representation.authoringConfidence)
                    )
                )

            case .constructionConfidence:
                guard let anchor = representation.orderedDecisions.first else { break }
                proposals.append(
                    proposal(
                        kind: .constructionConfidence,
                        token: representation.authoringConfidence.rawValue,
                        authoringDecision: anchor,
                        confidence: Self.constructionConfidence(from: representation.authoringConfidence)
                    )
                )
            }
        }

        if requiresNonEmptyConstructionDecisions, proposals.isEmpty {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Construction Strategy requires at least one representation-supported Construction Strategy Decision."
            )
        }

        return proposals
    }

    // MARK: - Mapping

    /// Maps Authoring Confidence onto Region Construction Confidence without upgrade.
    static func constructionConfidence(
        from authoringConfidence: GenerationEngine3AuthoringConfidence
    ) -> GenerationEngine3RegionConstructionConfidence {
        switch authoringConfidence {
        case .strong: return .strong
        case .moderate: return .moderate
        case .weak: return .weak
        case .ambiguous: return .ambiguous
        case .conflicting: return .conflicting
        }
    }

    /// Deterministic readiness token derived from Authoring Confidence and Authoring State.
    static func readinessToken(
        for authoringConfidence: GenerationEngine3AuthoringConfidence,
        authoringState: GenerationEngine3AuthoringState
    ) -> String {
        switch authoringState {
        case .constructionReady:
            switch authoringConfidence {
            case .strong, .moderate:
                return "refinementReady"
            case .weak:
                return "coherent"
            case .ambiguous, .conflicting:
                return "incomplete"
            }
        case .coherent:
            return "coherent"
        case .incomplete, .invalidated:
            return "incomplete"
        }
    }

    // MARK: - Private

    private struct SequencingUnit {
        let token: String
        let anchor: GenerationEngine3AuthoringDecision
    }

    /// Deterministic sequencing / order units from representation groups, or
    /// ordered decisions when groups are absent (flat representation).
    private static func sequencingUnits(
        from representation: GenerationEngine3ArtworkRepresentation
    ) -> [SequencingUnit] {
        if !representation.groups.isEmpty {
            return representation.groups.compactMap { group in
                guard let anchor = group.decisions.first else { return nil }
                return SequencingUnit(token: group.kind.rawValue, anchor: anchor)
            }
        }

        return representation.orderedDecisions.map { decision in
            SequencingUnit(token: decision.category.rawValue, anchor: decision)
        }
    }

    private func proposal(
        kind: GenerationEngine3ConstructionStrategyKind,
        token: String,
        authoringDecision: GenerationEngine3AuthoringDecision,
        confidence: GenerationEngine3RegionConstructionConfidence? = nil
    ) -> GenerationEngine3ConstructionStrategyDecisionProposal {
        let resolvedConfidence = confidence
            ?? Self.constructionConfidence(from: authoringDecision.confidence)

        return GenerationEngine3ConstructionStrategyDecisionProposal(
            kind: kind,
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "constructionStrategy.\(kind.rawValue).\(token).\(authoringDecision.ordinal).\(authoringDecision.descriptor)"
            ),
            category: GenerationEngine3ConstructionStrategyDecision.category(for: kind),
            confidence: resolvedConfidence,
            descriptor: "constructionStrategy.\(kind.rawValue):\(token):\(authoringDecision.descriptor)",
            sourceAuthoringDecisionIdentifier: authoringDecision.identifier
        )
    }
}
