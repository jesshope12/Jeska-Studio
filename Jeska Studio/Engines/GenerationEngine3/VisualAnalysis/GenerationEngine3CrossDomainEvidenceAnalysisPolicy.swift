//
//  GenerationEngine3CrossDomainEvidenceAnalysisPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Cross-domain Evidence Analysis policy.
//
//  Declares how existing Visual Evidence domains are correlated into
//  Cross-domain Visual Evidence. Does not identify subjects, infer artistic
//  importance, create Artistic Findings, or author regions.
//

import Foundation

/// Deterministic proposal for one cross-domain evidence item before recording.
///
/// Proposal material only — not an authorship decision.
nonisolated struct GenerationEngine3CrossDomainEvidenceProposal: Sendable, Hashable, Codable {
    let kind: GenerationEngine3CrossDomainEvidenceKind
    let identifier: GenerationEngine3VisualEvidenceIdentifier
    let confidence: GenerationEngine3VisualEvidenceConfidence
    let descriptor: String
    let sourceEvidenceIdentifiers: [GenerationEngine3VisualEvidenceIdentifier]

    init(
        kind: GenerationEngine3CrossDomainEvidenceKind,
        identifier: GenerationEngine3VisualEvidenceIdentifier,
        confidence: GenerationEngine3VisualEvidenceConfidence,
        descriptor: String,
        sourceEvidenceIdentifiers: [GenerationEngine3VisualEvidenceIdentifier]
    ) {
        self.kind = kind
        self.identifier = identifier
        self.confidence = confidence
        self.descriptor = descriptor
        self.sourceEvidenceIdentifiers = sourceEvidenceIdentifiers.sorted()
    }
}

/// Deterministic Cross-domain Evidence Analysis posture for Visual Analysis.
///
/// Same Visual Evidence Collection, run binding, configuration, and policy
/// produce the same cross-domain proposals. Reads existing Visual Evidence
/// only — does not re-observe pixels or invent artistic conclusions.
nonisolated struct GenerationEngine3CrossDomainEvidenceAnalysisPolicy: Sendable, Hashable, Codable {
    /// Cross-domain evidence kinds produced under this posture, in deterministic order.
    let kinds: [GenerationEngine3CrossDomainEvidenceKind]

    /// Evidence-domain categories that may contribute to correlation.
    let contributingDomains: [GenerationEngine3VisualEvidenceCategory]

    /// Minimum number of contributing domains that must contain evidence.
    let minimumDomainCount: Int

    /// When true, every listed contributing domain must contain evidence.
    let requiresAllContributingDomains: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Domain categories produced by the three implemented evidence analysers.
    static let evidenceDomainCategories: [GenerationEngine3VisualEvidenceCategory] = [
        .structural,
        .colour,
        .spatial,
    ]

    /// Default policy correlating structural, colour, and spatial evidence.
    static let `default` = GenerationEngine3CrossDomainEvidenceAnalysisPolicy(
        kinds: GenerationEngine3CrossDomainEvidenceKind.allCases,
        contributingDomains: evidenceDomainCategories,
        minimumDomainCount: 2,
        requiresAllContributingDomains: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        kinds: [GenerationEngine3CrossDomainEvidenceKind],
        contributingDomains: [GenerationEngine3VisualEvidenceCategory] = evidenceDomainCategories,
        minimumDomainCount: Int = 2,
        requiresAllContributingDomains: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.kinds = kinds
        self.contributingDomains = contributingDomains
        self.minimumDomainCount = minimumDomainCount
        self.requiresAllContributingDomains = requiresAllContributingDomains
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether cross-domain evidence analysis may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collection, or Canonical Artwork Model.
    func evaluateEligibility(
        evidenceCollection: GenerationEngine3VisualEvidenceCollection,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if kinds.isEmpty {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Cross-domain evidence analysis policy declares no cross-domain evidence kinds to produce."
            )
        }

        let uniqueKinds = Set(kinds)
        if uniqueKinds.count != kinds.count {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Cross-domain evidence analysis policy declares duplicate cross-domain evidence kinds."
            )
        }

        if contributingDomains.isEmpty {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Cross-domain evidence analysis policy declares no contributing evidence domains."
            )
        }

        let uniqueDomains = Set(contributingDomains)
        if uniqueDomains.count != contributingDomains.count {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Cross-domain evidence analysis policy declares duplicate contributing evidence domains."
            )
        }

        if minimumDomainCount < 2 {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Cross-domain evidence analysis requires minimumDomainCount of at least 2."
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
                    domain: .visualAnalysis,
                    kind: .missingRequiredFacet,
                    detail: "Cross-domain evidence analysis requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let context = evidenceCollection.context

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Cross-domain evidence analysis evidence context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Cross-domain evidence analysis evidence context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Cross-domain evidence analysis evidence context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .missingRequiredFacet,
                    detail: "Cross-domain evidence analysis requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard context.sourceIdentity == runSource,
                  context.sourceIdentity == modelSource
            else {
                return GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .ownershipViolation,
                    detail: "Cross-domain evidence analysis Source Identity does not match run or Canonical Artwork Model."
                )
            }
        }

        let presentDomains = Self.presentDomains(
            in: evidenceCollection,
            from: contributingDomains
        )

        if requiresAllContributingDomains {
            for domain in contributingDomains {
                if evidenceCollection.evidence(in: domain).isEmpty {
                    return GenerationEngine3ContractError(
                        domain: .visualAnalysis,
                        kind: .contractUnmet,
                        detail: "Cross-domain evidence analysis requires Visual Evidence in category \(domain.rawValue)."
                    )
                }
            }
        }

        if presentDomains.count < minimumDomainCount {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Cross-domain evidence analysis requires at least \(minimumDomainCount) contributing evidence domains; found \(presentDomains.count)."
            )
        }

        return nil
    }

    /// Produces deterministic cross-domain evidence proposals from `evidenceCollection`.
    ///
    /// Uses existing Visual Evidence only. Does not invent subjects, importance,
    /// or artistic conclusions.
    func proposals(
        from evidenceCollection: GenerationEngine3VisualEvidenceCollection
    ) -> [GenerationEngine3CrossDomainEvidenceProposal] {
        let presentDomains = Self.presentDomains(
            in: evidenceCollection,
            from: contributingDomains
        )
        guard presentDomains.count >= minimumDomainCount else { return [] }

        let representatives = Self.representativeEvidence(
            in: evidenceCollection,
            domains: presentDomains
        )
        let sourceIdentifiers = representatives.map(\.identifier).sorted()
        let domainToken = presentDomains.map(\.rawValue).joined(separator: "+")
        let confidence = Self.correlatedConfidence(from: representatives)
        let confidencesAgree = Set(representatives.map(\.confidence)).count == 1

        var proposals: [GenerationEngine3CrossDomainEvidenceProposal] = []
        let enabledKinds = Set(kinds)

        for kind in kinds {
            guard enabledKinds.contains(kind) else { continue }

            switch kind {
            case .domainAgreement,
                 .reinforcingEvidence,
                 .complementaryEvidence,
                 .evidenceCorrelation,
                 .crossDomainSupport:
                proposals.append(
                    Self.makeProposal(
                        kind: kind,
                        domainToken: domainToken,
                        confidence: confidence,
                        sourceIdentifiers: sourceIdentifiers,
                        domainCount: presentDomains.count
                    )
                )

            case .evidenceConsistency:
                guard confidencesAgree else { continue }
                proposals.append(
                    Self.makeProposal(
                        kind: kind,
                        domainToken: domainToken,
                        confidence: confidence,
                        sourceIdentifiers: sourceIdentifiers,
                        domainCount: presentDomains.count
                    )
                )

            case .confidenceReinforcement:
                guard confidencesAgree,
                      confidence == .strong || confidence == .moderate
                else { continue }
                proposals.append(
                    Self.makeProposal(
                        kind: kind,
                        domainToken: domainToken,
                        confidence: confidence,
                        sourceIdentifiers: sourceIdentifiers,
                        domainCount: presentDomains.count
                    )
                )
            }
        }

        return proposals
    }

    // MARK: - Helpers

    /// Contributing domains that currently contain evidence, in policy order.
    static func presentDomains(
        in evidenceCollection: GenerationEngine3VisualEvidenceCollection,
        from contributingDomains: [GenerationEngine3VisualEvidenceCategory]
    ) -> [GenerationEngine3VisualEvidenceCategory] {
        contributingDomains.filter { !evidenceCollection.evidence(in: $0).isEmpty }
    }

    /// One representative evidence item per present domain (first in ordered collection).
    static func representativeEvidence(
        in evidenceCollection: GenerationEngine3VisualEvidenceCollection,
        domains: [GenerationEngine3VisualEvidenceCategory]
    ) -> [GenerationEngine3VisualEvidence] {
        domains.compactMap { domain in
            evidenceCollection.evidence(in: domain).first
        }
    }

    /// Correlated confidence without upgrading disagreement into false certainty.
    static func correlatedConfidence(
        from representatives: [GenerationEngine3VisualEvidence]
    ) -> GenerationEngine3VisualEvidenceConfidence {
        let confidences = Set(representatives.map(\.confidence))
        if confidences.count == 1, let shared = confidences.first {
            return shared
        }
        return .ambiguous
    }

    private static func makeProposal(
        kind: GenerationEngine3CrossDomainEvidenceKind,
        domainToken: String,
        confidence: GenerationEngine3VisualEvidenceConfidence,
        sourceIdentifiers: [GenerationEngine3VisualEvidenceIdentifier],
        domainCount: Int
    ) -> GenerationEngine3CrossDomainEvidenceProposal {
        GenerationEngine3CrossDomainEvidenceProposal(
            kind: kind,
            identifier: GenerationEngine3VisualEvidenceIdentifier(
                "crossDomainEvidence.\(kind.rawValue).\(domainToken).\(domainCount).\(confidence.rawValue)"
            ),
            confidence: confidence,
            descriptor: "crossDomainEvidence.\(kind.rawValue):domains=\(domainToken)",
            sourceEvidenceIdentifiers: sourceIdentifiers
        )
    }
}
