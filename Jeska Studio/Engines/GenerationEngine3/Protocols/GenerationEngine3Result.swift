//
//  GenerationEngine3Result.swift
//  Jeska Studio
//
//  Generation Engine 3 — fail-closed result contract.
//

import Foundation

/// Fail-closed outcome for Generation Engine 3 work units.
///
/// Success carries owned outputs. Failure must not be laundered into pretended
/// publication-ready authorship.
nonisolated enum GenerationEngine3Result<Success: Sendable, Failure: GenerationEngine3Error>: Sendable {
    case success(Success)
    case failure(Failure)

    var isSuccess: Bool {
        if case .success = self { return true }
        return false
    }

    var value: Success? {
        if case let .success(value) = self { return value }
        return nil
    }

    var error: Failure? {
        if case let .failure(error) = self { return error }
        return nil
    }
}
