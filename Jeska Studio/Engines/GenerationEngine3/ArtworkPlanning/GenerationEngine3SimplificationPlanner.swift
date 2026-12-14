//
//  GenerationEngine3SimplificationPlanner.swift
//  Jeska Studio
//
//  Generation Engine 3 — Simplification Planning subsystem entrypoint.
//
//  Transforms deterministic Artistic Intent into deterministic Simplification
//  Planning Decisions while respecting Preservation Planning. Optional
//  association and evidence indexes are validated read-only and do not
//  change proposals.
//
//  Does not allocate detail, determine region density, build regions, modify
//  geometry, assemble a full Artwork Plan, write non-owned facets, advance
//  lifecycle, or perform generation behaviour.
//

import Foundation

/// Artwork Planning Simplification Planning service.
///
/// Answers only: what artistic elements may be simplified without violating
/// the preservation strategy under the active policy? Fail-closed on ownership
/// or contract breach.
nonisolated struct GenerationEngine3SimplificationPlanner: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .artworkPlanning

    /// Plans simplification decisions from `intent` into `decisionCollection`,
    /// respecting `preservationPlanning`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Preservation Planning lineage and non-contradiction
    /// - records immutable Simplification Planning Decisions into the collection
    /// - preserves Artistic Intent lineage on each decision record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial simplification decisions from this attempt
    /// - does not mutate facets outside Artwork Planning ownership
    /// - does not write detail / density decisions
    /// - does not contradict Preservation Planning Decisions
    @discardableResult
    static func plan(
        intent: GenerationEngine3ArtisticIntent,
        preservationPlanning: GenerationEngine3PreservationPlanning,
        associations: GenerationEngine3ArtisticFindingEvidenceAssociationIndex? = nil,
        colourAddressedEvidence: GenerationEngine3ColourAddressedEvidenceIndex? = nil,
        policy: GenerationEngine3SimplificationPlanningPolicy = .default,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3SimplificationPlanningResult {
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
                detail: "Planning Decision collection pass identity does not match Simplification Planning pass identity."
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
            preservationPlanning: preservationPlanning,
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
                detail: "Simplification Planning evidence consumption failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let proposals: [GenerationEngine3SimplificationPlanningDecisionProposal]
        do {
            proposals = try policy.proposals(
                from: intent,
                respecting: preservationPlanning
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Simplification Planning proposal generation failed closed: \(error.localizedDescription)"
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
        let preservationDecisionCountBefore = decisionCollection.decisions(in: .preservation).count

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var simplificationDecisions: [GenerationEngine3SimplificationPlanningDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceFindingIdentifier: proposal.sourceFindingIdentifier
                )
                let simplification = try GenerationEngine3SimplificationPlanningDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision
                )
                simplificationDecisions.append(simplification)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Simplification Planning Decision recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Simplification Planning must not mutate
        // model identity, lifecycle, facets (including Artwork Plan facet),
        // or provenance. Existing Preservation Decisions must remain intact.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore,
              workingCollection.decisions(in: .preservation).count == preservationDecisionCountBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .illegalMutation,
                detail: "Simplification Planning must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, or existing Preservation Planning Decisions."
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

        let planning = GenerationEngine3SimplificationPlanning(
            sourceIdentity: intent.context.sourceIdentity,
            interpretationPassIdentity: intent.context.interpretationPassIdentity,
            planningPassIdentity: planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            simplificationDecisions: simplificationDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Simplification Planning complete: \(simplificationDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "simplificationDecisionCount": String(simplificationDecisions.count),
                "kinds": simplificationDecisions.map(\.kind.rawValue).joined(separator: ","),
                "hardProtectedFindingCount": String(
                    GenerationEngine3SimplificationPlanningPolicy
                        .hardProtectedFindingIdentifiers(from: preservationPlanning)
                        .count
                ),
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
