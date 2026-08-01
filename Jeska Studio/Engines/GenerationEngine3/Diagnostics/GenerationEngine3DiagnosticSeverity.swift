//
//  GenerationEngine3DiagnosticSeverity.swift
//  Jeska Studio
//
//  Generation Engine 3 — diagnostic severity (structured record field).
//

import Foundation

/// Severity of a Generation Engine 3 diagnostic event.
///
/// Severity is structured meaning for tooling and future export. It is not a
/// presentation style and does not affect authored artwork truth.
nonisolated enum GenerationEngine3DiagnosticSeverity: String, Sendable, Hashable, Codable, CaseIterable {
    case debug
    case info
    case warning
    case error
}
