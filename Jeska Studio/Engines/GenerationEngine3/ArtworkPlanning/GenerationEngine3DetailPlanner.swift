//
//  GenerationEngine3DetailPlanner.swift
//  Jeska Studio
//
//  Generation Engine 3 — Detail Planning subsystem entrypoint.
//
//  Transforms deterministic Artistic Intent into deterministic Detail Planning
//  Decisions while respecting Preservation and Simplification Planning.
//  Optional association and evidence indexes are validated read-only and
//  do not change proposals.
//
//  Does not determine region density, build regions, modify geometry,
//  assemble a full Artwork Plan, write non-owned facets, advance lifecycle,
//  or perform generation behaviour.
//

import Foundation

/// Artwork Planning Detail Planning service.
///
/// Answers only: where should artistic detail be concentrated under the
/// active policy, without violating Preservation or Simplification Planning?
/// Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3DetailPlanner: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .artworkPlanning

    /// Plans detail decisions from `intent` into `decisionCollection`,
    /// respecting `preservationPlanning` and `simplificationPlanning`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates upstream planning lineage and non-contradiction
    /// - records immutable Detail Planning Decisions into the collection
    /// - preserves Artistic Intent lineage on each decision record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial detail decisions from this attempt
    /// - does not mutate facets outside Artwork Planning ownership
    /// - does not write region-density decisions
    /// - does not contradict Preservation or Simplification Planning
    @discardableResult
    static func plan(
        intent: GenerationEngine3ArtisticIntent,
        preservationPlanning: GenerationEngine3PreservationPlanning,
        simplificationPlanning: GenerationEngine3SimplificationPlanning,
        associations: GenerationEngine3ArtisticFindingEvidenceAssociationIndex? = nil,
        colourAddressedEvidence: GenerationEngine3ColourAddressedEvidenceIndex? = nil,
        policy: GenerationEngine3DetailPlanningPolicy = .default,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3DetailPlanningResult {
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
                detail: "Planning Decision collection pass identity does not match Detail Planning pass identity."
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
            simplificationPlanning: simplificationPlanning,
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
                detail: "Detail Planning evidence consumption failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let proposals: [GenerationEngine3DetailPlanningDecisionProposal]
        do {
            proposals = try policy.proposals(
                from: intent,
                respectingPreservation: preservationPlanning,
                respectingSimplification: simplificationPlanning
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Detail Planning proposal generation failed closed: \(error.localizedDescription)"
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
        let simplificationDecisionCountBefore = decisionCollection.decisions(in: .simplification).count

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var detailDecisions: [GenerationEngine3DetailPlanningDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceFindingIdentifier: proposal.sourceFindingIdentifier
                )
                let detail = try GenerationEngine3DetailPlanningDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision
                )
                detailDecisions.append(detail)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Detail Planning Decision recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Detail Planning must not mutate model
        // identity, lifecycle, facets, provenance, or upstream planning decisions.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore,
              workingCollection.decisions(in: .preservation).count == preservationDecisionCountBefore,
              workingCollection.decisions(in: .simplification).count == simplificationDecisionCountBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .illegalMutation,
                detail: "Detail Planning must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, or existing Preservation / Simplification Planning Decisions."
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

        let planning = GenerationEngine3DetailPlanning(
            sourceIdentity: intent.context.sourceIdentity,
            interpretationPassIdentity: intent.context.interpretationPassIdentity,
            planningPassIdentity: planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            detailDecisions: detailDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Detail Planning complete: \(detailDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "detailDecisionCount": String(detailDecisions.count),
                "kinds": detailDecisions.map(\.kind.rawValue).joined(separator: ","),
                "hardProtectedFindingCount": String(
                    GenerationEngine3SimplificationPlanningPolicy
                        .hardProtectedFindingIdentifiers(from: preservationPlanning)
                        .count
                ),
                "simplificationActionFindingCount": String(
                    GenerationEngine3DetailPlanningPolicy
                        .simplificationActionFindingIdentifiers(from: simplificationPlanning)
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
