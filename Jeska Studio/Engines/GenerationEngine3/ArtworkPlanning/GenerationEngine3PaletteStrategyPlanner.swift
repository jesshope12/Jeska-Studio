//
//  GenerationEngine3PaletteStrategyPlanner.swift
//  Jeska Studio
//
//  Generation Engine 3 — Palette Strategy subsystem entrypoint.
//
//  Records deterministic Palette Strategy from colour Artistic Intent.
//  Reads Artistic Intent and Canonical Artwork Model identity only.
//
//  Does not enumerate a physical palette, mutate a physical raster, create
//  regions, realise palette assignments, or author geometry.
//

import Foundation

/// Artwork Planning Palette Strategy service.
///
/// Answers only: what colour-economy, harmony, and numbering posture does
/// current colour Artistic Intent support? Fail-closed on ownership or
/// contract breach.
nonisolated struct GenerationEngine3PaletteStrategyPlanner: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .artworkPlanning

    /// Records palette strategy decisions from `intent`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable `.palette` Planning Decisions into the collection
    /// - writes those decisions as the Palette Design strategy stage
    /// - preserves Artistic Intent, source, configuration, and plan lineage
    /// - leaves every other facet, lifecycle, and physical authority unchanged
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial palette strategy decisions from this attempt
    /// - does not mark the Palette Design strategy stage present
    @discardableResult
    static func plan(
        intent: GenerationEngine3ArtisticIntent,
        policy: GenerationEngine3PaletteStrategyPolicy = .default,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PaletteStrategyResult {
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
                detail: "Planning Decision collection pass identity does not match Palette Strategy pass identity."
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

        let proposals: [GenerationEngine3PaletteStrategyDecisionProposal]
        do {
            proposals = try policy.proposals(from: intent)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Palette Strategy proposal generation failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        var workingCollection = decisionCollection
        var strategyDecisions: [GenerationEngine3PaletteStrategyDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceFindingIdentifier: proposal.sourceFindingIdentifier
                )
                let strategyDecision = try GenerationEngine3PaletteStrategyDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision
                )
                strategyDecisions.append(strategyDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Palette Strategy recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        do {
            try run.writePaletteDesignStrategy(workingCollection.decisions(in: .palette))
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Palette Design strategy stage write failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        decisionCollection = workingCollection

        let strategy = GenerationEngine3PaletteStrategy(
            sourceIdentity: intent.context.sourceIdentity,
            interpretationPassIdentity: intent.context.interpretationPassIdentity,
            planningPassIdentity: planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            strategyDecisions: strategyDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Palette Strategy complete: \(strategyDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "paletteStrategyDecisionCount": String(strategyDecisions.count),
                "kinds": strategyDecisions.map(\.kind.rawValue).joined(separator: ","),
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .planned(strategy)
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
