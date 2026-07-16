//
//  DifficultyVerification.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// DEBUG verification for the Difficulty Engine (Phase 3.5).
nonisolated enum DifficultyVerification {
    enum VerificationError: Error, CustomStringConvertible {
        case profileIdentityMismatch
        case optimisationAuthorityMismatch
        case placementAuthorityMismatch
        case strategySummaryEmpty
        case mergeOrdering
        case paintableOrdering
        case passOrdering
        case detailWeightOrdering
        case placementReadabilityOrdering
        case placementFallbackOrdering
        case qualityStopOrdering
        case weightSum(difficulty: Difficulty, total: Double)
        case processMismatch
        case deterministicMismatch

        var description: String {
            switch self {
            case .profileIdentityMismatch:
                "Difficulty profile.difficulty must match the requested mode."
            case .optimisationAuthorityMismatch:
                "ColouringOptimisationParameters.preset must match DifficultyEngine."
            case .placementAuthorityMismatch:
                "NumberPlacementParameters.preset must match DifficultyEngine."
            case .strategySummaryEmpty:
                "Each difficulty profile must publish a non-empty strategy summary."
            case .mergeOrdering:
                "Relax merge score threshold should be lower than Classic, and Classic lower than Masterpiece."
            case .paintableOrdering:
                "Relax minimum paintable pixels should be higher than Classic, and Classic higher than Masterpiece."
            case .passOrdering:
                "Relax should allow more optimisation passes than Classic, and Classic more than Masterpiece."
            case .detailWeightOrdering:
                "Masterpiece should weight detail preservation more heavily than Relax."
            case .placementReadabilityOrdering:
                "Relax should weight number readability more heavily than Classic."
            case .placementFallbackOrdering:
                "Relax should fall back on larger regions than Classic; Masterpiece should try primary placement on smaller regions."
            case .qualityStopOrdering:
                "Relax quality-stop target should be higher than Masterpiece; Classic quality-stop should remain disabled (> 1)."
            case let .weightSum(difficulty, total):
                "\(difficulty.displayName) merge weights must sum to 1.0 (got \(total))."
            case .processMismatch:
                "DifficultyEngine.process must return the same profile as profile(for:)."
            case .deterministicMismatch:
                "Identical difficulty must always resolve to an identical profile."
            }
        }
    }

    static func run() throws {
        try verifyProfilesMatchRequestedDifficulty()
        try verifyEngineIsSingleSourceOfTruth()
        try verifyStrategySummariesPresent()
        try verifyBehaviouralOrdering()
        try verifyPlacementBehaviour()
        try verifyQualityStopBehaviour()
        try verifyWeightSums()
        try verifyProcessMatchesStaticProfiles()
        try verifyDeterminism()
    }

    private static func verifyProfilesMatchRequestedDifficulty() throws {
        for difficulty in Difficulty.allCases {
            let profile = DifficultyEngine.profile(for: difficulty)
            guard profile.difficulty == difficulty else {
                throw VerificationError.profileIdentityMismatch
            }
        }
    }

    private static func verifyEngineIsSingleSourceOfTruth() throws {
        for difficulty in Difficulty.allCases {
            let profile = DifficultyEngine.profile(for: difficulty)
            guard ColouringOptimisationParameters.preset(for: difficulty)
                    == profile.optimisationParameters
            else {
                throw VerificationError.optimisationAuthorityMismatch
            }
            guard NumberPlacementParameters.preset(for: difficulty)
                    == profile.placementParameters
            else {
                throw VerificationError.placementAuthorityMismatch
            }
        }
    }

    private static func verifyStrategySummariesPresent() throws {
        for difficulty in Difficulty.allCases {
            let profile = DifficultyEngine.profile(for: difficulty)
            guard !profile.primaryObjective.isEmpty,
                  !profile.strategySummary.isEmpty,
                  !profile.diagnosticsLines.isEmpty
            else {
                throw VerificationError.strategySummaryEmpty
            }
        }
    }

    private static func verifyBehaviouralOrdering() throws {
        let relax = DifficultyEngine.relax
        let classic = DifficultyEngine.classic
        let masterpiece = DifficultyEngine.masterpiece

        guard relax.optimisationParameters.minimumMergeScore
                < classic.optimisationParameters.minimumMergeScore,
              classic.optimisationParameters.minimumMergeScore
                < masterpiece.optimisationParameters.minimumMergeScore
        else {
            throw VerificationError.mergeOrdering
        }

        guard relax.optimisationParameters.minimumPaintablePixels
                > classic.optimisationParameters.minimumPaintablePixels,
              classic.optimisationParameters.minimumPaintablePixels
                > masterpiece.optimisationParameters.minimumPaintablePixels
        else {
            throw VerificationError.paintableOrdering
        }

        guard relax.optimisationParameters.maximumPasses
                > classic.optimisationParameters.maximumPasses,
              classic.optimisationParameters.maximumPasses
                > masterpiece.optimisationParameters.maximumPasses
        else {
            throw VerificationError.passOrdering
        }

        guard relax.optimisationParameters.ruleWeights.detailPreservation
                < masterpiece.optimisationParameters.ruleWeights.detailPreservation
        else {
            throw VerificationError.detailWeightOrdering
        }

        guard relax.optimisationParameters.ruleWeights.importancePenalty
                < classic.optimisationParameters.ruleWeights.importancePenalty,
              classic.optimisationParameters.ruleWeights.importancePenalty
                < masterpiece.optimisationParameters.ruleWeights.importancePenalty
        else {
            throw VerificationError.detailWeightOrdering
        }
    }

    private static func verifyPlacementBehaviour() throws {
        let relax = DifficultyEngine.relax.placementParameters
        let classic = DifficultyEngine.classic.placementParameters
        let masterpiece = DifficultyEngine.masterpiece.placementParameters

        guard relax.readabilityWeight > classic.readabilityWeight else {
            throw VerificationError.placementReadabilityOrdering
        }

        guard relax.smallRegionPixelThreshold > classic.smallRegionPixelThreshold,
              classic.smallRegionPixelThreshold > masterpiece.smallRegionPixelThreshold
        else {
            throw VerificationError.placementFallbackOrdering
        }
    }

    private static func verifyQualityStopBehaviour() throws {
        let relax = DifficultyEngine.relax.optimisationParameters.targetOptimisationQuality
        let classic = DifficultyEngine.classic.optimisationParameters.targetOptimisationQuality
        let masterpiece = DifficultyEngine.masterpiece.optimisationParameters.targetOptimisationQuality

        // Classic remains pass-limited (quality stop disabled).
        // Relax stops at a higher paintability target than Masterpiece.
        guard classic > 1.0,
              relax <= 1.0,
              masterpiece <= 1.0,
              relax > masterpiece
        else {
            throw VerificationError.qualityStopOrdering
        }
    }

    private static func verifyWeightSums() throws {
        for difficulty in Difficulty.allCases {
            let total = DifficultyEngine.profile(for: difficulty)
                .optimisationParameters.ruleWeights.total
            guard abs(total - 1.0) < 0.000_1 else {
                throw VerificationError.weightSum(difficulty: difficulty, total: total)
            }
        }
    }

    private static func verifyProcessMatchesStaticProfiles() throws {
        let engine = DifficultyEngine()
        for difficulty in Difficulty.allCases {
            let processed = try engine.process(difficulty)
            guard processed == DifficultyEngine.profile(for: difficulty) else {
                throw VerificationError.processMismatch
            }
        }
    }

    private static func verifyDeterminism() throws {
        for difficulty in Difficulty.allCases {
            let first = DifficultyEngine.profile(for: difficulty)
            let second = DifficultyEngine.profile(for: difficulty)
            guard first == second else {
                throw VerificationError.deterministicMismatch
            }
        }
    }
}
