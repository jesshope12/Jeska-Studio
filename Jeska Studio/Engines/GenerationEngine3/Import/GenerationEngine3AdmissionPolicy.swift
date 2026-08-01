//
//  GenerationEngine3AdmissionPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — fail-closed source admission policy.
//
//  Determines whether a candidate source may become the trusted source for a
//  Generation Run. Does not decode, analyse, or interpret artwork.
//

import Foundation

/// Deterministic admission posture for Import.
///
/// Same descriptor and configuration identity produce the same decision.
nonisolated struct GenerationEngine3AdmissionPolicy: Sendable, Hashable, Codable {
    /// Source kinds lawfully admitted under this posture.
    let supportedSourceKinds: Set<GenerationEngine3SourceKind>

    /// Default policy admitting the primary raster-image source kind.
    static let `default` = GenerationEngine3AdmissionPolicy(
        supportedSourceKinds: [.rasterImage]
    )

    init(supportedSourceKinds: Set<GenerationEngine3SourceKind>) {
        self.supportedSourceKinds = supportedSourceKinds
    }

    /// Evaluates whether `descriptor` may be admitted under `configuration`.
    ///
    /// Configuration identity is captured in accepted decisions so the same
    /// source and configuration posture remain a reproducible admission surface.
    func evaluate(
        descriptor: GenerationEngine3SourceDescriptor,
        configuration: GenerationEngine3RunConfiguration
    ) -> GenerationEngine3AdmissionDecision {
        let trimmedReference = descriptor.sourceReference.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedReference.isEmpty else {
            return .rejected(
                GenerationEngine3ContractError(
                    domain: .import,
                    kind: .admissionRejected,
                    detail: "Source reference is empty; admission requires stable source identity material."
                )
            )
        }

        guard supportedSourceKinds.contains(descriptor.sourceKind) else {
            return .rejected(
                GenerationEngine3ContractError(
                    domain: .import,
                    kind: .admissionRejected,
                    detail: "Source kind \(descriptor.sourceKind.rawValue) is not supported by the admission policy."
                )
            )
        }

        guard descriptor.suitability.isSuitable else {
            return .rejected(
                GenerationEngine3ContractError(
                    domain: .import,
                    kind: .admissionRejected,
                    detail: "Source is declared unsuitable for generation admission."
                )
            )
        }

        return .accepted(
            sourceIdentity: descriptor.derivedSourceIdentity,
            descriptor: descriptor,
            configurationIdentity: configuration.identity
        )
    }
}

/// Policy-level admission decision before run mutation.
nonisolated enum GenerationEngine3AdmissionDecision: Sendable, Hashable {
    /// Descriptor meets admission requirements.
    case accepted(
        sourceIdentity: GenerationEngine3SourceIdentity,
        descriptor: GenerationEngine3SourceDescriptor,
        configurationIdentity: GenerationEngine3ConfigurationIdentity
    )

    /// Descriptor fails admission requirements.
    case rejected(GenerationEngine3ContractError)

    var isAccepted: Bool {
        if case .accepted = self { return true }
        return false
    }
}
