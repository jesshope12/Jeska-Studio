//
//  GenerationEngine3AnnotationAndLabelPlanningAssemblyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Assembly outcome.
//

import Foundation

nonisolated enum GenerationEngine3AnnotationAndLabelPlanningAssemblyResult: Sendable, Hashable {
    case assembled(GenerationEngine3AnnotationAndLabelPlanningAssembly)
    case rejected(GenerationEngine3ContractError)

    var isAssembled: Bool {
        if case .assembled = self { return true }
        return false
    }

    var assembly: GenerationEngine3AnnotationAndLabelPlanningAssembly? {
        if case let .assembled(assembly) = self { return assembly }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
