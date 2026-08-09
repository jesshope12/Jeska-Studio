//
//  GenerationEngine3PublicationExportProjectionSource.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication → Export projection boundary (E3.59 R4).
//
//  Describes structured Publication authority available to Export.
//  Does not write packages, render, mutate Publication, write CAM, or
//  advance lifecycle.
//

import Foundation

/// Package projection components Export must eventually produce from
/// authoritative Generation Engine 3 / admitted structured authority.
///
/// Component names align with `EXPORT_FORMAT.md`. This catalogue does not
/// contain bytes, writers, or rendering behaviour.
nonisolated enum GenerationEngine3PublicationExportProjectionComponent: String, Sendable, Hashable, Codable, CaseIterable {
    /// Package inventory / format version (`manifest.json`).
    case manifest

    /// Collection / artwork metadata (`collection.json` / metadata surfaces).
    case metadata

    /// Colour guidance (`palette.json`) — projected from palette authority.
    case palette

    /// Authoritative consumer painting geometry (`geometry.bin`).
    case geometry

    /// Visual preview only (`preview.webp`) — never painting truth.
    case preview

    /// Visual lineart only (`lineart.webp`) — never painting truth.
    case lineart
}

/// Read-only projection boundary exposing admitted Publication authority to Export.
///
/// Implementors provide structured authority and declared projection components.
/// They must not write `.jeska` files, generate preview/lineart, mutate
/// Publication, write CAM, or mark lifecycle `.published`.
nonisolated protocol GenerationEngine3PublicationExportProjectionSource: Sendable {
    /// Admitted Publication → Export contract for this projection surface.
    var publicationExportContract: GenerationEngine3PublicationExportContract { get }

    /// Package components Export must eventually project from authority.
    var requiredProjectionComponents: [GenerationEngine3PublicationExportProjectionComponent] { get }
}
