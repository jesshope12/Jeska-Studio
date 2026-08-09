//
//  GenerationEngine3PublicationAssemblyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Assembly outcome.
//

import Foundation

nonisolated enum GenerationEngine3PublicationAssemblyResult: Sendable, Hashable {
    case assembled(GenerationEngine3PublicationAssembly)
    case rejected(GenerationEngine3ContractError)

    var isAssembled: Bool {
        if case .assembled = self { return true }
        return false
    }

    var assembly: GenerationEngine3PublicationAssembly? {
        if case let .assembled(assembly) = self { return assembly }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
