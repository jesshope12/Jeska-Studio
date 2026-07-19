//
//  JeskaPackageWriteError.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Errors raised while assembling or writing a `.jeska` package.
nonisolated enum JeskaPackageWriteError: LocalizedError {
    case invalidPackageURL
    case missingRequiredContent(JeskaPackageFile)
    case encodingFailed(JeskaPackageFile)
    case writeFailed(JeskaPackageFile)
    /// Package directory could not be created or replaced at `path`.
    case packageCreationFailed(path: String, underlying: String)

    var errorDescription: String? {
        switch self {
        case .invalidPackageURL:
            "The destination URL is not a valid .jeska package path."
        case .missingRequiredContent(let file):
            "Required package content is missing for \(file.fileName)."
        case .encodingFailed(let file):
            "Failed to encode \(file.fileName)."
        case .writeFailed(let file):
            "Failed to write \(file.fileName) into the package."
        case .packageCreationFailed(let path, let underlying):
            "The .jeska package directory could not be created at \(path): \(underlying)"
        }
    }
}
