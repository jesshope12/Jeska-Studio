//
//  GenerationEngine3SpatialInterpreter.swift
//  Jeska Studio
//
//  Generation Engine 3 — Spatial Interpretation subsystem entrypoint.
//
//  Transforms deterministic Spatial Visual Evidence into deterministic
//  Spatial Artistic Findings. Reads VisualEvidenceCollection and Canonical
//  Artwork Model identity. A supplied colour-addressed evidence index is
//  lineage-checked only; measurement values are not copied into findings.
//
//  Does not create Artistic Intent, create Artwork Plans, create regions,
//  modify geometry, recommend simplification algorithms, assign paint
//  numbers, write non-owned facets, advance lifecycle, or perform
//  generation behaviour.
//

import Foundation

/// Artistic Interpretation Spatial Interpretation service.
///
/// Answers only: what artistic significance is supported by the spatial
/// evidence under the active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3SpatialInterpreter: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .artisticInterpretation

    /// Interprets spatial Visual Evidence from `evidence` into `findingCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable spatial Artistic Findings into the collection
    /// - preserves Visual Evidence lineage on each finding record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial spatial findings from this attempt
    /// - does not mutate facets outside Artistic Interpretation ownership
    /// - does not write Artistic Intent
    @discardableResult
    static func interpret(
        evidence: GenerationEngine3VisualEvidenceCollection,
        colourAddressedEvidence: GenerationEngine3ColourAddressedEvidenceIndex? = nil,
        policy: GenerationEngine3SpatialInterpretationPolicy = .default,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        into run: inout GenerationEngine3Run,
        findingCollection: inout GenerationEngine3ArtisticFindingCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3SpatialInterpretationResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .artisticInterpretation,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard findingCollection.context.interpretationPassIdentity == interpretationPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Artistic Finding collection pass identity does not match Spatial Interpretation pass identity."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        if let colourAddressedEvidence,
           let lineageError = GenerationEngine3ColourAddressedEvidenceRunLineage.mismatch(
               index: colourAddressedEvidence,
               run: run
           ) {
            try recordRejection(
                lineageError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(lineageError)
        }

        if let eligibilityError = policy.evaluateEligibility(
            evidence: evidence,
            findingContext: findingCollection.context,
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

        let proposals: [GenerationEngine3SpatialFindingProposal]
        do {
            proposals = try policy.proposals(from: evidence)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Spatial interpretation proposal generation failed closed: \(error.localizedDescription)"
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
        var workingCollection = findingCollection
        var spatialFindings: [GenerationEngine3SpatialFinding] = []

        do {
            for proposal in proposals {
                let frameworkFinding = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceEvidenceIdentifier: proposal.sourceEvidenceIdentifier
                )
                let spatial = try GenerationEngine3SpatialFinding(
                    kind: proposal.kind,
                    finding: frameworkFinding
                )
                spatialFindings.append(spatial)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Spatial finding recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Spatial Interpretation must not
        // mutate model identity, lifecycle, facets (including Artistic Intent),
        // or provenance. Artistic Intent assembly is a later sprint.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .illegalMutation,
                detail: "Spatial interpretation must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        findingCollection = workingCollection

        let interpretation = GenerationEngine3SpatialInterpretation(
            sourceIdentity: evidence.context.sourceIdentity,
            evidencePassIdentity: evidence.context.evidencePassIdentity,
            interpretationPassIdentity: interpretationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            spatialFindings: spatialFindings
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Spatial interpretation complete: \(spatialFindings.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "spatialFindingCount": String(spatialFindings.count),
                "kinds": spatialFindings.map(\.kind.rawValue).joined(separator: ","),
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .interpreted(interpretation)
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
