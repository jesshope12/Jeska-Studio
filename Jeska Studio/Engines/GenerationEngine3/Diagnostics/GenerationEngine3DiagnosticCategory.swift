//
//  GenerationEngine3DiagnosticCategory.swift
//  Jeska Studio
//
//  Generation Engine 3 — diagnostic category (structured record field).
//

import Foundation

/// Category of a Generation Engine 3 diagnostic event.
///
/// Categories organise engineering diagnostics. They do not invent authorship
/// facets and must not be treated as Canonical Artwork Model truth.
nonisolated enum GenerationEngine3DiagnosticCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Lifecycle / progression notes for a Generation Run.
    case lifecycle

    /// Ownership / identity boundary notes.
    case ownership

    /// Contract / fail-closed notes.
    case contract

    /// Timing notes (diagnostic only).
    case timing

    /// Uncategorised engineering detail.
    case general
}
