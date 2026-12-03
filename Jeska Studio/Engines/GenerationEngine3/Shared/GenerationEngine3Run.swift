//
//  GenerationEngine3Run.swift
//  Jeska Studio
//
//  Generation Engine 3 — Generation Run execution state.
//
//  One deterministic authorship attempt for one Artwork under an explicit
//  configuration posture. Owns execution state only; performs no generation.
//

import Foundation

/// One complete Generation Engine 3 authorship attempt.
///
/// Authoritative owner of run identity, configuration, lifecycle state, timing,
/// diagnostics ownership, provenance, cancellation state, and progress ownership.
///
/// Does not perform Import, observation, planning, construction, validation,
/// publication, or pipeline execution.
nonisolated struct GenerationEngine3Run: GenerationEngine3Context, Sendable, Hashable {
    /// Identity of this authorship attempt / revision.
    let runIdentity: GenerationEngine3RunIdentity

    /// Explicit authoring/admission configuration posture for the run.
    let configuration: GenerationEngine3RunConfiguration

    /// Architecture lifecycle stage currently recorded for the run.
    private(set) var lifecycleStage: GenerationEngine3LifecycleStage

    /// Diagnostic timing for the run.
    private(set) var timing: GenerationEngine3RunTiming

    /// Diagnostics contributed by subsystems; owned, not interpreted, by the run.
    private(set) var diagnostics: [GenerationEngine3DiagnosticRecord]

    /// Provenance linking artwork, engine posture, and optional source identity.
    private(set) var provenance: GenerationEngine3Provenance

    /// Canonical Artwork Model owned by this run (one model per run).
    ///
    /// Authored-truth container. Does not perform generation behaviour.
    private(set) var canonicalArtwork: GenerationEngine3CanonicalArtworkModel

    /// Cancellation execution state.
    private(set) var cancellation: GenerationEngine3CancellationState

    /// Progress reports contributed by subsystems; owned by the run.
    private(set) var progressReports: [GenerationEngine3ProgressSnapshot]

    /// Creates a Generation Run in the architectural `sourced` lifecycle stage.
    ///
    /// Initialises one Canonical Artwork Model for this run. Import admission
    /// binds Source Identity and advances the run to `admitted`.
    /// This initialiser performs no admission or generation work.
    init(
        runIdentity: GenerationEngine3RunIdentity,
        configuration: GenerationEngine3RunConfiguration,
        provenance: GenerationEngine3Provenance
    ) {
        self.runIdentity = runIdentity
        self.configuration = configuration
        self.lifecycleStage = .sourced
        self.timing = GenerationEngine3RunTiming()
        self.diagnostics = []
        self.provenance = provenance
        self.canonicalArtwork = GenerationEngine3CanonicalArtworkModel(
            identity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: provenance.artworkIdentity,
                runIdentity: runIdentity,
                enginePostureIdentity: provenance.enginePostureIdentity,
                sourceIdentity: provenance.sourceIdentity
            )
        )
        self.cancellation = .notCancelled
        self.progressReports = []
    }

    /// Latest progress report owned by the run, if any.
    var currentProgress: GenerationEngine3ProgressSnapshot? {
        progressReports.last
    }

    /// Whether the run has been marked cancelled.
    var isCancelled: Bool {
        cancellation.isCancelled
    }

    /// Core Artwork Identity composed from this run’s ownership relationships.
    ///
    /// Expresses Canonical Artwork Model identity without carrying facet content.
    var coreArtworkIdentity: GenerationEngine3CoreArtworkIdentity {
        GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: provenance.artworkIdentity,
            runIdentity: runIdentity,
            enginePostureIdentity: provenance.enginePostureIdentity,
            sourceIdentity: provenance.sourceIdentity
        )
    }

    /// Applies a policy-validated lifecycle transition to this run and its model.
    ///
    /// Fails closed on illegal transitions. Does not execute domain work.
    mutating func transitionLifecycle(to stage: GenerationEngine3LifecycleStage) throws {
        try canonicalArtwork.transitionLifecycle(to: stage)
        lifecycleStage = canonicalArtwork.lifecycleStage
    }

    /// Applies a policy-validated facet presence transition on the owned model.
    ///
    /// Ownership and presence rules are enforced by Canonical Artwork Model
    /// mutation policy. Does not populate facet content or perform generation.
    mutating func transitionFacetPresence(
        _ slot: GenerationEngine3FacetSlot,
        to presence: GenerationEngine3FacetPresence,
        by domain: GenerationEngine3Domain
    ) throws {
        try canonicalArtwork.transitionFacetPresence(slot, to: presence, by: domain)
    }

    /// Writes Palette Design strategy decisions onto the owned model.
    ///
    /// Artwork Planning only. Requires each decision’s configuration identity
    /// to match this run. Does not populate physical palette, regions, or geometry.
    mutating func writePaletteDesignStrategy(
        _ decisions: [GenerationEngine3PlanningDecision]
    ) throws {
        for decision in decisions {
            guard decision.context.configurationIdentity == configuration.identity else {
                throw GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .ownershipViolation,
                    detail: "Palette Design strategy configuration identity does not match Generation Run configuration."
                )
            }
        }
        try canonicalArtwork.writePaletteDesignStrategy(decisions, by: .artworkPlanning)
    }

    /// Writes a physical colour citation index onto the owned model.
    ///
    /// Scene Understanding only. Does not change Palette Design, lifecycle, or
    /// observational presence. Fail-closed when lineage does not match this run.
    mutating func writePhysicalColourCitationIndex(
        _ index: GenerationEngine3PhysicalColourCitationIndex
    ) throws {
        for citation in index.citations {
            guard citation.configurationIdentity == configuration.identity else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .ownershipViolation,
                    detail: "Physical colour citation configuration identity does not match Generation Run configuration."
                )
            }
        }
        try canonicalArtwork.writePhysicalColourCitationIndex(
            index,
            configurationIdentity: configuration.identity,
            by: .sceneUnderstanding
        )
    }

    /// Revalidates restored citation records against rematerialised physical evidence.
    ///
    /// Scene Understanding only. Passes this run’s configuration identity.
    /// Does not store configuration on the model. Fail-closed when the saved
    /// records are not exactly the builder output.
    mutating func revalidatePhysicalColourCitations(
        _ restoredCitations: [GenerationEngine3PhysicalColourCitation],
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions
    ) throws {
        try canonicalArtwork.revalidatePhysicalColourCitations(
            restoredCitations,
            palette: palette,
            regions: regions,
            configurationIdentity: configuration.identity,
            by: .sceneUnderstanding
        )
    }

    /// Records a subsystem progress contribution.
    mutating func recordProgress(_ progress: GenerationEngine3ProgressSnapshot) {
        progressReports.append(progress)
    }

    /// Accepts a subsystem diagnostic contribution into run-owned storage.
    ///
    /// Rejects contributions that do not match this run’s identity.
    /// Append-only: historical diagnostic records are never modified.
    mutating func appendDiagnostic(_ diagnostic: GenerationEngine3DiagnosticRecord) throws {
        guard diagnostic.runIdentity == runIdentity else {
            throw GenerationEngine3ContractError(
                domain: diagnostic.domain,
                kind: .ownershipViolation,
                detail: "Diagnostic run identity does not match Generation Run identity."
            )
        }
        diagnostics.append(diagnostic)
    }

    /// Accepts a structured diagnostic event into run-owned storage.
    mutating func appendDiagnostic(_ event: GenerationEngine3DiagnosticEvent) throws {
        try appendDiagnostic(GenerationEngine3DiagnosticRecord(event: event))
    }

    /// Binds admitted source-identity linkage into run provenance and model.
    ///
    /// Execution-state and model provenance only. Fails closed if source identity
    /// would be replaced. Does not write Source Identity facet content.
    mutating func bindSourceIdentityLinkage(_ linkage: GenerationEngine3SourceIdentityLinkage) throws {
        try canonicalArtwork.bindSourceIdentityLinkage(linkage)
        provenance.sourceIdentityLinkage = linkage
    }

    /// Binds admitted Source Identity into run provenance and model via linkage.
    ///
    /// Execution-state and model provenance only. Fails closed if source identity
    /// would be replaced. Does not write Source Identity facet content.
    mutating func bindSourceIdentity(_ sourceIdentity: GenerationEngine3SourceIdentity) throws {
        try bindSourceIdentityLinkage(GenerationEngine3SourceIdentityLinkage(sourceIdentity))
    }

    /// Marks the run cancelled. No cancellation behaviour is performed.
    mutating func markCancelled() {
        cancellation = .cancelled
    }

    /// Records a start instant for diagnostic timing.
    mutating func recordTimingStart(at instant: Date) {
        timing.startedAt = instant
    }

    /// Records an end instant for diagnostic timing.
    mutating func recordTimingEnd(at instant: Date) {
        timing.endedAt = instant
    }
}
