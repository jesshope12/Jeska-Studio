//
//  GenerationEngine3RegionDensityPlanner.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Density Planning subsystem entrypoint.
//
//  Transforms deterministic Artistic Intent into deterministic Region Density
//  Planning Decisions while respecting Preservation, Simplification, and
//  Detail Planning. Optional association and evidence indexes are validated
//  read-only and do not change proposals.
//
//  Does not create regions, modify geometry, evaluate paintability, assemble
//  a full Artwork Plan, write non-owned facets, advance lifecycle, or perform
//  generation behaviour.
//

import Foundation

/// Artwork Planning Region Density Planning service.
///
/// Answers only: how should region density vary across the artwork under the
/// active policy, without violating upstream planning? Fail-closed on
/// ownership or contract breach.
nonisolated struct GenerationEngine3RegionDensityPlanner: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .artworkPlanning

    /// Plans region-density decisions from `intent` into `decisionCollection`,
    /// respecting upstream Preservation, Simplification, and Detail Planning.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates upstream planning lineage and non-contradiction
    /// - records immutable Region Density Planning Decisions into the collection
    /// - preserves Artistic Intent lineage on each decision record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial density decisions from this attempt
    /// - does not mutate facets outside Artwork Planning ownership
    /// - does not create regions or modify geometry
    /// - does not contradict upstream Planning Decisions
    @discardableResult
    static func plan(
        intent: GenerationEngine3ArtisticIntent,
        preservationPlanning: GenerationEngine3PreservationPlanning,
        simplificationPlanning: GenerationEngine3SimplificationPlanning,
        detailPlanning: GenerationEngine3DetailPlanning,
        associations: GenerationEngine3ArtisticFindingEvidenceAssociationIndex? = nil,
        colourAddressedEvidence: GenerationEngine3ColourAddressedEvidenceIndex? = nil,
        policy: GenerationEngine3RegionDensityPlanningPolicy = .default,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3RegionDensityPlanningResult {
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
                detail: "Planning Decision collection pass identity does not match Region Density Planning pass identity."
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
            detailPlanning: detailPlanning,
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
                detail: "Region Density Planning evidence consumption failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let proposals: [GenerationEngine3RegionDensityPlanningDecisionProposal]
        do {
            proposals = try policy.proposals(
                from: intent,
                respectingPreservation: preservationPlanning,
                respectingSimplification: simplificationPlanning,
                respectingDetail: detailPlanning
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning proposal generation failed closed: \(error.localizedDescription)"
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
        let detailDecisionCountBefore = decisionCollection.decisions(in: .detail).count

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var densityDecisions: [GenerationEngine3RegionDensityPlanningDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceFindingIdentifier: proposal.sourceFindingIdentifier
                )
                let density = try GenerationEngine3RegionDensityPlanningDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision
                )
                densityDecisions.append(density)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Region Density Planning Decision recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Region Density Planning must not mutate
        // model identity, lifecycle, facets, provenance, or upstream planning.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore,
              workingCollection.decisions(in: .preservation).count == preservationDecisionCountBefore,
              workingCollection.decisions(in: .simplification).count == simplificationDecisionCountBefore,
              workingCollection.decisions(in: .detail).count == detailDecisionCountBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .illegalMutation,
                detail: "Region Density Planning must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, or existing upstream Planning Decisions."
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

        let planning = GenerationEngine3RegionDensityPlanning(
            sourceIdentity: intent.context.sourceIdentity,
            interpretationPassIdentity: intent.context.interpretationPassIdentity,
            planningPassIdentity: planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            densityDecisions: densityDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Region Density Planning complete: \(densityDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "densityDecisionCount": String(densityDecisions.count),
                "kinds": densityDecisions.map(\.kind.rawValue).joined(separator: ","),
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
                "detailConcentrationFindingCount": String(
                    GenerationEngine3RegionDensityPlanningPolicy
                        .detailConcentrationFindingIdentifiers(from: detailPlanning)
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
