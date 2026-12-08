//
//  GenerationEngine3ColourAddressedEvidenceContext.swift
//  Jeska Studio
//
//  Generation Engine 3 — lineage shared by one colour-addressed analysis pass.
//
//  Binds measurement records to source, run, configuration, and the physical
//  palette and region passes they address. Does not write facets or measure
//  pixels.
//

import Foundation

/// Lineage shared by colour-addressed evidence within one analysis pass.
///
/// Owned by Visual Analysis. The physical passes are references. This context
/// does not copy palette rows, region geometry, or citation records.
nonisolated struct GenerationEngine3ColourAddressedEvidenceContext: Sendable, Hashable, Codable {
    /// Domain that owns colour-addressed evidence.
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    /// Analysis pass that owns the evidence collection.
    let analysisPassIdentity: GenerationEngine3ColourAddressedAnalysisPassIdentity

    /// Admitted source the physical passes describe.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Generation run that owns the physical passes.
    let runIdentity: GenerationEngine3RunIdentity

    /// Configuration posture participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Physical palette pass whose colour identities may be addressed.
    let palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity

    /// Physical region pass whose components may be addressed.
    let regionPassIdentity: GenerationEngine3PhysicalRegionPassIdentity

    init(
        analysisPassIdentity: GenerationEngine3ColourAddressedAnalysisPassIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity,
        regionPassIdentity: GenerationEngine3PhysicalRegionPassIdentity
    ) {
        self.analysisPassIdentity = analysisPassIdentity
        self.sourceIdentity = sourceIdentity
        self.runIdentity = runIdentity
        self.configurationIdentity = configurationIdentity
        self.palettePassIdentity = palettePassIdentity
        self.regionPassIdentity = regionPassIdentity
    }
}
