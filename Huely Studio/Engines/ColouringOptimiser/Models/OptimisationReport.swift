//
//  OptimisationReport.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Records a single region merge applied during optimisation.
nonisolated struct MergeDecision: Sendable, Equatable {
    let absorbedRegionID: UInt32
    let survivingRegionID: UInt32
    let mergeScore: Double
}

/// Summary of optimisation actions performed by Engine 3.
nonisolated struct OptimisationReport: Sendable, Equatable {
    let mergesApplied: [MergeDecision]
    let passesCompleted: Int
    let regionsBefore: Int
    let regionsAfter: Int

    var numberOfMergesApplied: Int {
        mergesApplied.count
    }
}
