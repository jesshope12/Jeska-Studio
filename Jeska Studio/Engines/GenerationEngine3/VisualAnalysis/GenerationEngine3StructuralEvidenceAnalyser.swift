//
//  GenerationEngine3StructuralEvidenceAnalyser.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Evidence Analysis subsystem entrypoint.
//
//  Transforms deterministic structural observations into deterministic
//  Structural Visual Evidence. Reads ObservationCollection and Canonical
//  Artwork Model identity only.
//
//  Does not analyse colour or spatial domains, create Artistic Findings,
//  identify subjects, recommend simplification, write non-owned facets,
//  advance lifecycle, or perform generation behaviour.
//

import Foundation

/// Visual Analysis Structural Evidence Analysis service.
///
/// Answers only: what structural evidence is supported by the observed facts
/// under the active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3StructuralEvidenceAnalyser: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .visualAnalysis

    /// Analyses structural observations from `observations` into `evidenceCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable structural Visual Evidence into the collection
    /// - preserves observation lineage on each evidence record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial structural evidence from this attempt
    /// - does not mutate facets outside Visual Analysis ownership
    @discardableResult
    static func analyse(
        observations: GenerationEngine3ObservationCollection,
        policy: GenerationEngine3StructuralEvidenceAnalysisPolicy = .default,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        into run: inout GenerationEngine3Run,
        evidenceCollection: inout GenerationEngine3VisualEvidenceCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3StructuralEvidenceAnalysisResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .visualAnalysis,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard evidenceCollection.context.evidencePassIdentity == evidencePassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Visual Evidence collection pass identity does not match Structural Evidence Analysis pass identity."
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
            observations: observations,
            evidenceContext: evidenceCollection.context,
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

        let proposals: [GenerationEngine3StructuralEvidenceProposal]
        do {
            proposals = try policy.proposals(from: observations)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Structural evidence analysis proposal generation failed closed: \(error.localizedDescription)"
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
        var workingCollection = evidenceCollection
        var structuralEvidence: [GenerationEngine3StructuralEvidence] = []

        do {
            for proposal in proposals {
                let frameworkEvidence = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: .structural,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceObservationIdentifier: proposal.sourceObservationIdentifier
                )
                let structural = try GenerationEngine3StructuralEvidence(
                    kind: proposal.kind,
                    evidence: frameworkEvidence
                )
                structuralEvidence.append(structural)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Structural evidence recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Structural Evidence Analysis must not
        // mutate model identity, lifecycle, facets, or provenance.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .illegalMutation,
                detail: "Structural evidence analysis must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        evidenceCollection = workingCollection

        let analysis = GenerationEngine3StructuralEvidenceAnalysis(
            sourceIdentity: observations.context.sourceIdentity,
            observationPassIdentity: observations.context.observationPassIdentity,
            evidencePassIdentity: evidencePassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            structuralEvidence: structuralEvidence
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Structural evidence analysed: \(structuralEvidence.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "structuralEvidenceCount": String(structuralEvidence.count),
                "kinds": structuralEvidence.map(\.kind.rawValue).joined(separator: ","),
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .analysed(analysis)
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
