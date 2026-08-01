//
//  GenerationEngine3ValidationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Source Validation policy.
//
//  Declares structural suitability posture for admitted sources. Does not
//  decode images, analyse pixels, or judge artwork quality.
//

import Foundation

/// Categories of Source Validation findings.
///
/// Findings describe structural suitability of an admitted source provider.
/// They are not visual evidence and not artistic quality judgements.
nonisolated enum GenerationEngine3ValidationFindingKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Admitted-run / provider structural binding checks.
    case sourceStructure

    /// Provider identity, type, and ownership consistency checks.
    case providerConsistency

    /// Required metadata presence and completeness checks.
    case requiredMetadata

    /// Required capability posture checks.
    case requiredCapabilities

    /// Declared suitability characteristic checks.
    case suitability
}

/// One structured Source Validation finding.
///
/// Deterministic and value-semantic. Blocking findings fail closed.
nonisolated struct GenerationEngine3ValidationFinding: Sendable, Hashable, Codable {
    /// Architectural finding category.
    let kind: GenerationEngine3ValidationFindingKind

    /// Whether this finding alone rejects validation.
    let isBlocking: Bool

    /// Engineering detail — not Canonical Artwork Model truth.
    let detail: String

    init(
        kind: GenerationEngine3ValidationFindingKind,
        isBlocking: Bool,
        detail: String
    ) {
        self.kind = kind
        self.isBlocking = isBlocking
        self.detail = detail
    }
}

/// Deterministic validation posture for admitted Source Providers.
///
/// Same provider, run state, and configuration identity produce the same
/// validation outcome. Does not decode or analyse artwork.
nonisolated struct GenerationEngine3ValidationPolicy: Sendable, Hashable, Codable {
    /// Source types lawfully validated under this posture.
    let supportedSourceTypes: Set<GenerationEngine3SourceType>

    /// When true, the provider must declare a raster plane capability.
    let requiresRasterPlane: Bool

    /// When true, source reference metadata must be non-empty after trimming.
    let requiresNonEmptySourceReference: Bool

    /// When true, declared characteristics must remain suitable.
    let requiresSuitableCharacteristics: Bool

    /// Default policy for the primary raster admitted-source path.
    static let `default` = GenerationEngine3ValidationPolicy(
        supportedSourceTypes: [.raster],
        requiresRasterPlane: true,
        requiresNonEmptySourceReference: true,
        requiresSuitableCharacteristics: true
    )

    init(
        supportedSourceTypes: Set<GenerationEngine3SourceType>,
        requiresRasterPlane: Bool = true,
        requiresNonEmptySourceReference: Bool = true,
        requiresSuitableCharacteristics: Bool = true
    ) {
        self.supportedSourceTypes = supportedSourceTypes
        self.requiresRasterPlane = requiresRasterPlane
        self.requiresNonEmptySourceReference = requiresNonEmptySourceReference
        self.requiresSuitableCharacteristics = requiresSuitableCharacteristics
    }

    /// Evaluates structural suitability of `provider` against `run`.
    ///
    /// Reads admitted-run binding and provider declarations only.
    /// Does not mutate the run, Canonical Artwork Model, or Source Identity.
    func evaluate(
        provider: some GenerationEngine3SourceProvider,
        against run: GenerationEngine3Run
    ) -> [GenerationEngine3ValidationFinding] {
        var findings: [GenerationEngine3ValidationFinding] = []

        findings.append(contentsOf: evaluateSourceStructure(provider: provider, run: run))
        findings.append(contentsOf: evaluateProviderConsistency(provider: provider))
        findings.append(contentsOf: evaluateRequiredMetadata(provider: provider))
        findings.append(contentsOf: evaluateRequiredCapabilities(provider: provider))
        findings.append(contentsOf: evaluateSuitability(provider: provider))

        return findings
    }

    // MARK: - Private checks

    private func evaluateSourceStructure(
        provider: some GenerationEngine3SourceProvider,
        run: GenerationEngine3Run
    ) -> [GenerationEngine3ValidationFinding] {
        var findings: [GenerationEngine3ValidationFinding] = []

        if run.lifecycleStage != .admitted {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .sourceStructure,
                    isBlocking: true,
                    detail: "Source validation requires lifecycle stage admitted; found \(run.lifecycleStage.rawValue)."
                )
            )
        }

        guard let boundIdentity = run.provenance.sourceIdentity else {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .sourceStructure,
                    isBlocking: true,
                    detail: "Source validation requires bound Source Identity on the Generation Run."
                )
            )
            return findings
        }

        if !run.canonicalArtwork.identity.hasSourceIdentity {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .sourceStructure,
                    isBlocking: true,
                    detail: "Source validation requires Source Identity on the Canonical Artwork Model."
                )
            )
        }

        if run.canonicalArtwork.facetPresence(for: .sourceIdentity) != .current {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .sourceStructure,
                    isBlocking: true,
                    detail: "Source validation requires Source Identity facet presence current."
                )
            )
        }

        if provider.sourceIdentity != boundIdentity {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .sourceStructure,
                    isBlocking: true,
                    detail: "Provider Source Identity does not match Generation Run provenance Source Identity."
                )
            )
        }

        if let modelIdentity = run.canonicalArtwork.identity.sourceIdentity,
           provider.sourceIdentity != modelIdentity {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .sourceStructure,
                    isBlocking: true,
                    detail: "Provider Source Identity does not match Canonical Artwork Model Source Identity."
                )
            )
        }

        return findings
    }

    private func evaluateProviderConsistency(
        provider: some GenerationEngine3SourceProvider
    ) -> [GenerationEngine3ValidationFinding] {
        var findings: [GenerationEngine3ValidationFinding] = []

        if provider.metadata.sourceIdentity != provider.sourceIdentity {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .providerConsistency,
                    isBlocking: true,
                    detail: "Provider metadata Source Identity is inconsistent with provider identity."
                )
            )
        }

        if provider.metadata.sourceType != provider.sourceType {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .providerConsistency,
                    isBlocking: true,
                    detail: "Provider metadata source type is inconsistent with provider source type."
                )
            )
        }

        if provider.content.sourceType != provider.sourceType {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .providerConsistency,
                    isBlocking: true,
                    detail: "Provider content source type is inconsistent with provider source type."
                )
            )
        }

        if provider.metadata.owningDomain != .import {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .providerConsistency,
                    isBlocking: true,
                    detail: "Provider metadata owning domain must be import; found \(provider.metadata.owningDomain.rawValue)."
                )
            )
        }

        return findings
    }

    private func evaluateRequiredMetadata(
        provider: some GenerationEngine3SourceProvider
    ) -> [GenerationEngine3ValidationFinding] {
        var findings: [GenerationEngine3ValidationFinding] = []

        if requiresNonEmptySourceReference {
            let trimmed = provider.metadata.sourceReference
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                findings.append(
                    GenerationEngine3ValidationFinding(
                        kind: .requiredMetadata,
                        isBlocking: true,
                        detail: "Required source reference metadata is missing or empty."
                    )
                )
            }
        }

        let contentToken = provider.content.token.trimmingCharacters(in: .whitespacesAndNewlines)
        if contentToken.isEmpty {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .requiredMetadata,
                    isBlocking: true,
                    detail: "Required source content token is missing or empty."
                )
            )
        }

        return findings
    }

    private func evaluateRequiredCapabilities(
        provider: some GenerationEngine3SourceProvider
    ) -> [GenerationEngine3ValidationFinding] {
        var findings: [GenerationEngine3ValidationFinding] = []

        if !supportedSourceTypes.contains(provider.sourceType) {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .requiredCapabilities,
                    isBlocking: true,
                    detail: "Source type \(provider.sourceType.rawValue) is not supported by the validation policy."
                )
            )
        }

        if requiresRasterPlane && !provider.capabilities.declaresRasterPlane {
            findings.append(
                GenerationEngine3ValidationFinding(
                    kind: .requiredCapabilities,
                    isBlocking: true,
                    detail: "Validation policy requires a declared raster plane capability."
                )
            )
        }

        return findings
    }

    private func evaluateSuitability(
        provider: some GenerationEngine3SourceProvider
    ) -> [GenerationEngine3ValidationFinding] {
        guard requiresSuitableCharacteristics else { return [] }

        if !provider.characteristics.suitability.isSuitable {
            return [
                GenerationEngine3ValidationFinding(
                    kind: .suitability,
                    isBlocking: true,
                    detail: "Source characteristics declare the source unsuitable for generation."
                )
            ]
        }

        return []
    }
}
