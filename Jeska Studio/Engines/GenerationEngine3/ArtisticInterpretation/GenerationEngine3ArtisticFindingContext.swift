//
//  GenerationEngine3ArtisticFindingContext.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artistic Findings Framework lineage context.
//
//  Binds Artistic Findings to Canonical Artwork Model identity relationships
//  and Visual Evidence lineage. Does not write facets, perform interpretation,
//  or produce Artistic Intent.
//

import Foundation

/// Lineage context shared by Artistic Findings within one interpretation pass.
///
/// Integrates with the Canonical Artwork Model through existing identity
/// values (artwork, run, source, configuration). Preserves Visual Evidence
/// pass lineage so findings remain traceable to the evidence body they judge.
nonisolated struct GenerationEngine3ArtisticFindingContext: Sendable, Hashable, Codable {
    /// Domain that owns Artistic Findings.
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    /// Artwork being authored.
    let artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Generation Run that owns the Canonical Artwork Model evolution.
    let runIdentity: GenerationEngine3RunIdentity

    /// Admitted Source Identity the findings interpret.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Configuration posture participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Visual Evidence pass whose evidence grounds these findings.
    let evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity

    /// Interpretation pass that owns this Artistic Findings body.
    let interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity

    /// Creates an Artistic Finding context from explicit identity linkage.
    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity
    ) {
        self.artworkIdentity = artworkIdentity
        self.runIdentity = runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.evidencePassIdentity = evidencePassIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
    }

    /// Creates an Artistic Finding context from Canonical Artwork Model core identity.
    ///
    /// Requires admitted Source Identity. Does not mutate the model.
    init(
        coreIdentity: GenerationEngine3CoreArtworkIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity
    ) throws {
        guard let sourceIdentity = coreIdentity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .missingRequiredFacet,
                detail: "Artistic Finding context requires admitted Source Identity."
            )
        }

        self.artworkIdentity = coreIdentity.artworkIdentity
        self.runIdentity = coreIdentity.runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.evidencePassIdentity = evidencePassIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
    }

    /// Creates an Artistic Finding context from a Visual Evidence Framework context.
    ///
    /// Reuses CAM identity and evidence-pass lineage. Does not copy Visual
    /// Evidence records or perform interpretation.
    init(
        evidenceContext: GenerationEngine3VisualEvidenceContext,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity
    ) {
        self.artworkIdentity = evidenceContext.artworkIdentity
        self.runIdentity = evidenceContext.runIdentity
        self.sourceIdentity = evidenceContext.sourceIdentity
        self.configurationIdentity = evidenceContext.configurationIdentity
        self.evidencePassIdentity = evidenceContext.evidencePassIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
    }

    /// Whether this context is owned by the given Generation Run.
    func isOwnedBy(runIdentity candidate: GenerationEngine3RunIdentity) -> Bool {
        runIdentity == candidate
    }

    /// Whether this context is linked to the given admitted source.
    func isLinked(to candidate: GenerationEngine3SourceIdentity) -> Bool {
        sourceIdentity == candidate
    }

    /// Whether this context preserves lineage to the given Visual Evidence pass.
    func preservesEvidenceLineage(
        of candidate: GenerationEngine3VisualEvidencePassIdentity
    ) -> Bool {
        evidencePassIdentity == candidate
    }

    /// Whether this context belongs to the given interpretation pass.
    func belongs(to candidate: GenerationEngine3ArtisticInterpretationPassIdentity) -> Bool {
        interpretationPassIdentity == candidate
    }
}
