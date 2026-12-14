//
//  GenerationEngine3PreservationPlanner.swift
//  Jeska Studio
//
//  Generation Engine 3 — Preservation Planning subsystem entrypoint.
//
//  Transforms deterministic Artistic Intent into deterministic Preservation
//  Planning Decisions. Optional association and evidence indexes are
//  validated read-only and do not change proposals.
//
//  Does not simplify artwork, determine detail density, build regions,
//  modify geometry, assemble a full Artwork Plan, write non-owned facets,
//  advance lifecycle, or perform generation behaviour.
//

import Foundation

/// Artwork Planning Preservation Planning service.
///
/// Answers only: what artistic elements must be preserved during authoring
/// under the active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3PreservationPlanner: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .artworkPlanning

    /// Plans preservation decisions from `intent` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable Preservation Planning Decisions into the collection
    /// - preserves Artistic Intent lineage on each decision record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial preservation decisions from this attempt
    /// - does not mutate facets outside Artwork Planning ownership
    /// - does not write simplification / detail / density decisions
    @discardableResult
    static func plan(
        intent: GenerationEngine3ArtisticIntent,
        associations: GenerationEngine3ArtisticFindingEvidenceAssociationIndex? = nil,
        colourAddressedEvidence: GenerationEngine3ColourAddressedEvidenceIndex? = nil,
        policy: GenerationEngine3PreservationPlanningPolicy = .default,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PreservationPlanningResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .artworkPlanning,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard decisionCollection.context.planningPassIdentity == planningPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Planning Decision collection pass identity does not match Preservation Planning pass identity."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        if let eligibilityError = policy.evaluateEligibility(
            intent: intent,
            planningContext: decisionCollection.context,
            against: run
        ) {
            try recordRejection(
                eligibilityError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(eligibilityError)
        }

        // Evidence consumption is validated and discarded. Proposal generation
        // remains Artistic Intent only.
        do {
            _ = try GenerationEngine3ArtworkPlanningEvidenceConsumption.admit(
                associations: associations,
                colourAddressedEvidence: colourAddressedEvidence,
                intent: intent,
                planningContext: decisionCollection.context,
                run: run
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Preservation Planning evidence consumption failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let proposals: [GenerationEngine3PreservationPlanningDecisionProposal]
        do {
            proposals = try policy.proposals(from: intent)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Preservation Planning proposal generation failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let identityBefore = run.canonicalArtwork.identity
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var preservationDecisions: [GenerationEngine3PreservationPlanningDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceFindingIdentifier: proposal.sourceFindingIdentifier
                )
                let preservation = try GenerationEngine3PreservationPlanningDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision
                )
                preservationDecisions.append(preservation)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Preservation Planning Decision recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Preservation Planning must not mutate
        // model identity, lifecycle, facets (including Artwork Plan facet),
        // or provenance. Artwork Plan Assembly is a later sprint.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .illegalMutation,
                detail: "Preservation Planning must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        decisionCollection = workingCollection

        let planning = GenerationEngine3PreservationPlanning(
            sourceIdentity: intent.context.sourceIdentity,
            interpretationPassIdentity: intent.context.interpretationPassIdentity,
            planningPassIdentity: planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            preservationDecisions: preservationDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Preservation Planning complete: \(preservationDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "preservationDecisionCount": String(preservationDecisions.count),
                "kinds": preservationDecisions.map(\.kind.rawValue).joined(separator: ","),
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .planned(planning)
    }

    // MARK: - Private

    private static func recordRejection(
        _ error: GenerationEngine3ContractError,
        using recorder: GenerationEngine3DiagnosticRecorder,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        into run: inout GenerationEngine3Run
    ) throws {
        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: error.detail,
            severity: .error,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "failureKind": error.kind.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)
    }
}
