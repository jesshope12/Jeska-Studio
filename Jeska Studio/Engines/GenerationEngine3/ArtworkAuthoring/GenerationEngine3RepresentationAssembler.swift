//
//  GenerationEngine3RepresentationAssembler.swift
//  Jeska Studio
//
//  Generation Engine 3 — Representation Assembly subsystem entrypoint.
//
//  Organises deterministic Authoring Decision Collection records into one
//  coherent Artwork Representation ready for Region Construction. Reads
//  AuthoringDecisionCollection and Canonical Artwork Model identity only.
//
//  Does not create Authoring Decisions, build regions, modify geometry,
//  perform Paintability Evaluation, write non-owned facets, advance lifecycle,
//  or perform generation behaviour.
//

import Foundation

/// Artwork Authoring Representation Assembly service.
///
/// Answers only: how should all Authoring Decisions be organised into one
/// Artwork Representation under the active policy? Fail-closed on ownership
/// or contract breach.
nonisolated struct GenerationEngine3RepresentationAssembler: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .artworkAuthoring

    /// Organises `collection` into an Artwork Representation for Region Construction.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - groups related decisions by Authoring Strategy / Structural Authoring /
    ///   Detail Authoring descriptor lineage
    /// - preserves Authoring Decision lineage and deterministic ordering
    /// - aggregates Authoring Confidence as the weakest decision confidence
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not emit partial assembly as success
    /// - does not mutate facets outside Artwork Authoring ownership
    /// - does not advance lifecycle
    @discardableResult
    static func assemble(
        collection: GenerationEngine3AuthoringDecisionCollection,
        policy: GenerationEngine3RepresentationAssemblyPolicy = .default,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3RepresentationAssemblyResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .artworkAuthoring,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard collection.context.authoringPassIdentity == authoringPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Authoring Decision collection pass identity does not match Representation Assembly pass identity."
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

        let representation: GenerationEngine3ArtworkRepresentation
        do {
            representation = try policy.organise(collection: collection)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Representation assembly failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Representation Assembly must not mutate
        // model identity, lifecycle, facets, or provenance. Facet currency /
        // lifecycle advancement are later sprints.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .illegalMutation,
                detail: "Representation assembly must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let assembly = GenerationEngine3RepresentationAssembly(
            sourceIdentity: collection.context.sourceIdentity,
            planningPassIdentity: collection.context.planningPassIdentity,
            authoringPassIdentity: authoringPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            context: collection.context,
            representation: representation
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Artwork representation assembled: \(assembly.decisionCount) decisions in \(assembly.groupCount) groups.",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "decisionCount": String(assembly.decisionCount),
                "groupCount": String(assembly.groupCount),
                "kinds": assembly.kinds.map(\.rawValue).joined(separator: ","),
                "authoringConfidence": assembly.authoringConfidence.rawValue,
                "authoringState": assembly.authoringState.rawValue,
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
