//
//  MergeDecisionAudit.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Immutable diagnostics record for one evaluated merge candidate.
///
/// Produced after scoring completes. Never feeds back into scoring, acceptance,
/// or merge execution — observation only.
nonisolated struct MergeDecisionAudit: Sendable, Equatable {
    /// Deterministic candidate identifier (`p{pass}:{lo}-{hi}`).
    let candidateID: String
    /// Optimisation pass that evaluated this candidate (1-based).
    let passIndex: Int
    let regionA: UInt32
    let regionB: UInt32
    let colourCompatibility: Double
    /// Shared-edge / boundary contribution (`MergeScore.sharedEdgeStrength`).
    let boundaryScore: Double
    /// Size-benefit contribution (`MergeScore.sizeBenefit`).
    let sizeScore: Double
    let importancePenalty: Double
    let finalScore: Double
    /// Difficulty display name inferred from optimisation parameters.
    let difficulty: String
    let accepted: Bool
    /// Present only when `accepted` is false. Exactly one reason per rejection.
    let primaryRejectionReason: MergeDecisionReason?
    /// Elapsed scoring time in nanoseconds. Zero when timing is omitted for
    /// determinism (default for pipeline audits).
    let processingTimeNanoseconds: UInt64

    init(
        candidateID: String,
        passIndex: Int,
        regionA: UInt32,
        regionB: UInt32,
        colourCompatibility: Double,
        boundaryScore: Double,
        sizeScore: Double,
        importancePenalty: Double,
        finalScore: Double,
        difficulty: String,
        accepted: Bool,
        primaryRejectionReason: MergeDecisionReason?,
        processingTimeNanoseconds: UInt64 = 0
    ) {
        self.candidateID = candidateID
        self.passIndex = passIndex
        self.regionA = regionA
        self.regionB = regionB
        self.colourCompatibility = colourCompatibility
        self.boundaryScore = boundaryScore
        self.sizeScore = sizeScore
        self.importancePenalty = importancePenalty
        self.finalScore = finalScore
        self.difficulty = difficulty
        self.accepted = accepted
        self.primaryRejectionReason = primaryRejectionReason
        self.processingTimeNanoseconds = processingTimeNanoseconds
    }

    /// True when this audit involves the given region as either endpoint.
    func involves(regionID: UInt32) -> Bool {
        regionA == regionID || regionB == regionID
    }

    /// The neighbour region ID when this audit involves `regionID`.
    func neighbour(of regionID: UInt32) -> UInt32? {
        if regionA == regionID { return regionB }
        if regionB == regionID { return regionA }
        return nil
    }
}
