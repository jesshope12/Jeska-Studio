//
//  GenerationEngine3CrossDomainEvidenceAnalyser.swift
//  Jeska Studio
//
//  Generation Engine 3 — Cross-domain Evidence Analysis subsystem entrypoint.
//
//  Derives deterministic Cross-domain Visual Evidence by correlating existing
//  Visual Evidence. Reads VisualEvidenceCollection and Canonical Artwork Model
//  identity only.
//
//  Does not identify subjects, infer artistic importance, recommend
//  simplification, create Artistic Findings, write non-owned facets, advance
//  lifecycle, or perform generation behaviour.
//

import Foundation

/// Visual Analysis Cross-domain Evidence Analysis service.
///
/// Answers only: what evidence is consistently supported across multiple
/// evidence domains under the active policy? Fail-closed on ownership or
/// contract breach.
nonisolated struct GenerationEngine3CrossDomainEvidenceAnalyser: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .visualAnalysis

    /// Analyses correlations in `evidenceCollection` and records cross-domain evidence.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable cross-domain Visual Evidence into the collection
    /// - preserves source-evidence lineage on each cross-domain record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial cross-domain evidence from this attempt
    /// - does not mutate facets outside Visual Analysis ownership
    @discardableResult
    static func analyse(
        policy: GenerationEngine3CrossDomainEvidenceAnalysisPolicy = .default,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        into run: inout GenerationEngine3Run,
        evidenceCollection: inout GenerationEngine3VisualEvidenceCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3CrossDomainEvidenceAnalysisResult {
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
                detail: "Visual Evidence collection pass identity does not match Cross-domain Evidence Analysis pass identity."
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
            evidenceCollection: evidenceCollection,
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

        let proposals = policy.proposals(from: evidenceCollection)

        let identityBefore = run.canonicalArtwork.identity
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = evidenceCollection
        var crossDomainEvidence: [GenerationEngine3CrossDomainEvidence] = []

        do {
            for proposal in proposals {
                let frameworkEvidence = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: .integrity,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor
                )
                let crossDomain = try GenerationEngine3CrossDomainEvidence(
                    kind: proposal.kind,
                    evidence: frameworkEvidence,
                    sourceEvidenceIdentifiers: proposal.sourceEvidenceIdentifiers
                )
                crossDomainEvidence.append(crossDomain)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Cross-domain evidence recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Cross-domain Evidence Analysis must not
        // mutate model identity, lifecycle, facets, or provenance.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .illegalMutation,
                detail: "Cross-domain evidence analysis must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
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

        let analysis = GenerationEngine3CrossDomainEvidenceAnalysis(
            sourceIdentity: evidenceCollection.context.sourceIdentity,
            observationPassIdentity: evidenceCollection.context.observationPassIdentity,
            evidencePassIdentity: evidencePassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            crossDomainEvidence: crossDomainEvidence
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Cross-domain evidence analysed: \(crossDomainEvidence.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "crossDomainEvidenceCount": String(crossDomainEvidence.count),
                "kinds": crossDomainEvidence.map(\.kind.rawValue).joined(separator: ","),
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
