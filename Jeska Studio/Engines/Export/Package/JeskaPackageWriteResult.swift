//
//  JeskaPackageWriteResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Result of writing a `.jeska` package to disk.
nonisolated struct JeskaPackageWriteResult: Sendable, Equatable {
    /// Root package directory (path ends with `.jeska`).
    let packageURL: URL
    /// Absolute URLs of every required package file that was written.
    let writtenFiles: [URL]
}
