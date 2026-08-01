//
//  GenerationEngine3ProtocolConformanceChecks.swift
//  Jeska Studio
//
//  Compile-time validation that Generation Engine 3 protocol contracts are
//  conformable. No generation behaviour.
//

import Foundation

/// Private fixtures that must compile against Engine 3 protocols.
///
/// Nested conformances exist only to validate contract shapes at compile time.
/// They are not used by Studio generation paths and perform no authorship work.
enum GenerationEngine3ProtocolConformanceChecks {
    struct SampleConfiguration: GenerationEngine3Configuration {
        let identity: GenerationEngine3ConfigurationIdentity
    }

    struct SampleContext: GenerationEngine3Context {
        let runIdentity: GenerationEngine3RunIdentity
        let configuration: SampleConfiguration
    }

    struct SampleSubsystem: GenerationEngine3Subsystem {
        static let domain: GenerationEngine3Domain = .import
    }

    struct SampleStage: GenerationEngine3Stage {
        static let lifecycleStage: GenerationEngine3LifecycleStage = .admitted
        static let owningDomain: GenerationEngine3Domain = .import
    }

    struct SamplePipeline: GenerationEngine3Pipeline {
        static let domainProgression: [GenerationEngine3Domain] = GenerationEngine3DomainProgression.primary
    }

    struct SampleEngine: GenerationEngine3 {
        typealias Configuration = SampleConfiguration
        typealias Pipeline = SamplePipeline
        typealias Context = SampleContext
    }

    struct SampleDiagnostics: GenerationEngine3Diagnostics {
        let domain: GenerationEngine3Domain
        let runIdentity: GenerationEngine3RunIdentity
        let detail: String
    }

    /// Compile-time check that alternate source families can conform without
    /// changing the Source Provider contract (no decoding behaviour).
    struct SampleVectorSourceProvider: GenerationEngine3SourceProvider {
        let sourceIdentity: GenerationEngine3SourceIdentity
        let sourceType: GenerationEngine3SourceType
        let metadata: GenerationEngine3SourceMetadata
        let characteristics: GenerationEngine3SourceCharacteristics
        let capabilities: GenerationEngine3SourceCapabilities
        let content: GenerationEngine3SourceContent
    }

    typealias SampleResult = GenerationEngine3Result<Bool, GenerationEngine3ContractError>
    typealias SampleProgress = GenerationEngine3ProgressSnapshot
}
