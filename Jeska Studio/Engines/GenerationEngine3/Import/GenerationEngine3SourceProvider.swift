//
//  GenerationEngine3SourceProvider.swift
//  Jeska Studio
//
//  Generation Engine 3 — Source Provider abstraction (normalised source access).
//
//  Represents admitted sources for Scene Understanding and later subsystems.
//  Does not decode images, read pixels, perform colour conversion, validate,
//  analyse artwork, or mutate the Canonical Artwork Model.
//

import Foundation

/// Common contract for admitted artwork source access.
///
/// Generation Engine 3 subsystems consume this abstraction rather than depending
/// on concrete codecs or file formats. Import owns provider construction;
/// observation domains read declared surfaces only.
///
/// Providers expose identity, type, metadata, characteristics, capabilities,
/// and opaque content. They do not perform decoding or analysis.
nonisolated protocol GenerationEngine3SourceProvider: Sendable {
    /// Admitted Source Identity represented by this provider.
    var sourceIdentity: GenerationEngine3SourceIdentity { get }

    /// Format-family classification for this provider.
    var sourceType: GenerationEngine3SourceType { get }

    /// Import-owned metadata snapshot.
    var metadata: GenerationEngine3SourceMetadata { get }

    /// Declared, non-decoded source characteristics.
    var characteristics: GenerationEngine3SourceCharacteristics { get }

    /// Declared capabilities for lawful future access surfaces.
    var capabilities: GenerationEngine3SourceCapabilities { get }

    /// Opaque admitted content token (no pixels or file bytes).
    var content: GenerationEngine3SourceContent { get }
}
