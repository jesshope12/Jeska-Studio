//
//  GenerationEngine3AdmissionResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Import admission outcome.
//
//  Records whether a candidate source became the trusted source for a run.
//  Does not carry decoded imagery or authored facets beyond Source Identity.
//

import Foundation

/// Durable record of a successful source admission for one Generation Run.
nonisolated struct GenerationEngine3SourceAdmissionRecord: Sendable, Hashable, Codable {
    /// Established Source Identity for the run.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Descriptor that was admitted (declared metadata only).
    let descriptor: GenerationEngine3SourceDescriptor

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this admission.
    let runIdentity: GenerationEngine3RunIdentity

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        descriptor: GenerationEngine3SourceDescriptor,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity
    ) {
        self.sourceIdentity = sourceIdentity
        self.descriptor = descriptor
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
    }
}

/// Outcome of attempting to admit a candidate source into a Generation Run.
nonisolated enum GenerationEngine3AdmissionResult: Sendable, Hashable {
    /// Source Identity bound; Source Identity facet current; lifecycle Admitted.
    case admitted(GenerationEngine3SourceAdmissionRecord)

    /// Explicit rejection; run must not present a false Admitted starting state.
    case rejected(GenerationEngine3ContractError)

    var isAdmitted: Bool {
        if case .admitted = self { return true }
        return false
    }

    var record: GenerationEngine3SourceAdmissionRecord? {
        if case let .admitted(record) = self { return record }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
