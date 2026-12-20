//
//  harness_contract_error_stub.swift
//  Test-only compile stub so the production PhysicalRasterMath source can be
//  linked into the standalone decode harness. decodeTransfer itself is the
//  unmodified production implementation.
//

import Foundation

nonisolated enum GenerationEngine3ImportFailureReason: String, Sendable {
    case invalidAlpha
    case invalidColourData
}

nonisolated struct GenerationEngine3ContractError: Error {
    let reason: GenerationEngine3ImportFailureReason
    let detail: String

    static func importFailure(
        _ reason: GenerationEngine3ImportFailureReason,
        detail: String
    ) -> GenerationEngine3ContractError {
        GenerationEngine3ContractError(reason: reason, detail: detail)
    }
}
