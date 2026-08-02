//
//  GenerationEngine3ArtworkPlanAssembler.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Plan Assembly subsystem entrypoint.
//
//  Organises deterministic Planning Decision Collection records into one
//  coherent Artwork Plan ready for Artwork Authoring. Reads
//  PlanningDecisionCollection and Canonical Artwork Model identity only.
//
//  Does not create Planning Decisions, build regions, modify geometry,
//  perform Artwork Authoring, write non-owned facets, advance lifecycle,
//  or perform generation behaviour.
//

import Foundation

/// Artwork Planning Artwork Plan Assembly service.
///
/// Answers only: how should all Planning Decisions be organised into one
/// executable plan under the active policy? Fail-closed on ownership or
/// contract breach.
nonisolated struct GenerationEngine3ArtworkPlanAssembler: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .artworkPlanning

    /// Organises `collection` into an Artwork Plan for Artwork Authoring.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - groups related decisions by Preservation / Simplification / Detail /
    ///   Region Density category
    /// - preserves Planning Decision lineage and deterministic ordering
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not emit partial assembly as success
    /// - does not mutate facets outside Artwork Planning ownership
    /// - does not advance lifecycle
    @discardableResult
    static func assemble(
        collection: GenerationEngine3PlanningDecisionCollection,
        policy: GenerationEngine3ArtworkPlanAssemblyPolicy = .default,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3ArtworkPlanAssemblyResult {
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

        guard collection.context.planningPassIdentity == planningPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Planning Decision collection pass identity does not match Artwork Plan Assembly pass identity."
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
            collection: collection,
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

        let identityBefore = run.canonicalArtwork.identity
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance

        let plan: GenerationEngine3ArtworkPlan
        do {
            plan = try policy.organise(collection: collection)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Artwork plan assembly failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Artwork Plan Assembly must not mutate
        // model identity, lifecycle, facets (including Artwork Plan facet),
        // or provenance. Facet currency / Planned lifecycle advancement are
        // later sprints.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .illegalMutation,
                detail: "Artwork plan assembly must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let assembly = GenerationEngine3ArtworkPlanAssembly(
            sourceIdentity: collection.context.sourceIdentity,
            interpretationPassIdentity: collection.context.interpretationPassIdentity,
            planningPassIdentity: planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            context: collection.context,
            plan: plan
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Artwork plan assembled: \(assembly.decisionCount) decisions in \(assembly.groupCount) groups.",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "decisionCount": String(assembly.decisionCount),
                "groupCount": String(assembly.groupCount),
                "kinds": assembly.kinds.map(\.rawValue).joined(separator: ","),
                "planningConfidence": assembly.planningConfidence.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .assembled(assembly)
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
