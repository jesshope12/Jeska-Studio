//
//  GenerationEngine3RasterMeasurementHarness.swift
//  Jeska Studio
//
//  Generation Engine 3 — E3.64 physical-raster measurement infrastructure.
//

import Darwin
import Foundation

nonisolated struct GenerationEngine3MeasurementDistribution: Sendable, Hashable, Codable {
    let rawSamples: [UInt64]
    let minimum: UInt64
    let median: UInt64
    let percentile95: UInt64
    let maximum: UInt64

    init(samples: [UInt64]) throws {
        guard !samples.isEmpty else {
            throw GenerationEngine3TestingError.invalidConfiguration(
                "Measurement distributions require at least one raw sample."
            )
        }
        let sorted = samples.sorted()
        let medianIndex = (sorted.count - 1) / 2
        let percentileIndex = Int(
            ceil(0.95 * Double(sorted.count))
        ) - 1

        self.rawSamples = samples
        self.minimum = sorted[0]
        self.median = sorted[medianIndex]
        self.percentile95 = sorted[max(0, min(percentileIndex, sorted.count - 1))]
        self.maximum = sorted[sorted.count - 1]
    }
}

nonisolated struct GenerationEngine3RasterMeasurementResult: Sendable, Hashable, Codable {
    static let requiredColdProcessRunCount = 5
    static let requiredWarmupIterationCount = 2
    static let requiredWarmIterationCount = 20

    let fixtureIdentity: String
    let encodedSourceBytes: Int
    let width: Int
    let height: Int
    let pixelCount: Int
    let canonicalRasterBytes: Int
    let totalNanoseconds: GenerationEngine3MeasurementDistribution
    let decodeNanoseconds: GenerationEngine3MeasurementDistribution
    let conversionNanoseconds: GenerationEngine3MeasurementDistribution
    let compositingNanoseconds: GenerationEngine3MeasurementDistribution
    let peakWorkingMemoryBytes: GenerationEngine3MeasurementDistribution?
}

/// Runs the warm portion of the E3.64 protocol. Five cold runs require five process launches.
/// Warm-iteration measurement harness for E3.64.
///
/// Production corpus status: the seven real artworks named by
/// `Documentation/TEST_ARTWORK.md` are not present in-repo or at the documented
/// local path. Numeric production limits therefore remain pending.
///
/// Engineering measurements may use genuine non-production fixtures
/// (`TestAssets/*`) but must never be reported as production-limit evidence.
/// Required production protocol once real artworks exist:
/// 5 cold-process runs, 2 unrecorded warmups, 20 measured warm runs with
/// min/median/p95/max and raw samples.
nonisolated struct GenerationEngine3RasterMeasurementHarness: Sendable {
    let warmupIterationCount: Int
    let measuredIterationCount: Int

    init(
        warmupIterationCount: Int = GenerationEngine3RasterMeasurementResult.requiredWarmupIterationCount,
        measuredIterationCount: Int = GenerationEngine3RasterMeasurementResult.requiredWarmIterationCount
    ) throws {
        guard warmupIterationCount >= 0, measuredIterationCount > 0 else {
            throw GenerationEngine3TestingError.invalidConfiguration(
                "Raster measurement requires nonnegative warmups and positive measured iterations."
            )
        }
        self.warmupIterationCount = warmupIterationCount
        self.measuredIterationCount = measuredIterationCount
    }

    func measure(
        fixtureIdentity: String,
        operation: () throws -> GenerationEngine3DecodedSourceAuthority
    ) throws -> GenerationEngine3RasterMeasurementResult {
        guard !fixtureIdentity.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw GenerationEngine3TestingError.invalidConfiguration(
                "Raster measurement requires a stable fixture identity."
            )
        }

        for _ in 0..<warmupIterationCount {
            _ = try operation()
        }

        var authorities: [GenerationEngine3DecodedSourceAuthority] = []
        authorities.reserveCapacity(measuredIterationCount)
        var totalSamples: [UInt64] = []
        var decodeSamples: [UInt64] = []
        var conversionSamples: [UInt64] = []
        var compositingSamples: [UInt64] = []
        var memorySamples: [UInt64] = []

        for _ in 0..<measuredIterationCount {
            let sampler = PhysicalFootprintSampler()
            sampler.start()
            let authority = try operation()
            if let peakDelta = sampler.stop() {
                memorySamples.append(peakDelta)
            }
            authorities.append(authority)
            totalSamples.append(authority.metrics.totalNanoseconds)
            decodeSamples.append(authority.metrics.decodeNanoseconds)
            conversionSamples.append(authority.metrics.conversionNanoseconds)
            compositingSamples.append(authority.metrics.compositingNanoseconds)
        }

        guard let first = authorities.first,
              authorities.allSatisfy({
                  $0.sourceIdentity == first.sourceIdentity
                      && $0.interpretationPolicy == first.interpretationPolicy
                      && $0.raster == first.raster
              })
        else {
            throw GenerationEngine3TestingError.nonDeterministicResult(
                "Repeated raster measurement produced different physical authority."
            )
        }

        return GenerationEngine3RasterMeasurementResult(
            fixtureIdentity: fixtureIdentity,
            encodedSourceBytes: first.metrics.encodedSourceBytes,
            width: first.raster.width,
            height: first.raster.height,
            pixelCount: first.raster.pixelCount,
            canonicalRasterBytes: first.metrics.canonicalRasterBytes,
            totalNanoseconds: try GenerationEngine3MeasurementDistribution(samples: totalSamples),
            decodeNanoseconds: try GenerationEngine3MeasurementDistribution(samples: decodeSamples),
            conversionNanoseconds: try GenerationEngine3MeasurementDistribution(samples: conversionSamples),
            compositingNanoseconds: try GenerationEngine3MeasurementDistribution(samples: compositingSamples),
            peakWorkingMemoryBytes: memorySamples.count == measuredIterationCount
                ? try GenerationEngine3MeasurementDistribution(samples: memorySamples)
                : nil
        )
    }
}

/// Process `phys_footprint` sampler used by the E3.64 measurement harness.
/// Peak delta is process footprint, not object storage or package size.
nonisolated final class PhysicalFootprintSampler: @unchecked Sendable {
    private let lock = NSLock()
    private let group = DispatchGroup()
    private var shouldStop = false
    private var baseline: UInt64?
    private var maximum: UInt64?

    nonisolated init() {}

    nonisolated func start() {
        baseline = Self.currentPhysicalFootprint()
        maximum = baseline
        group.enter()
        DispatchQueue.global(qos: .utility).async { [self] in
            defer { group.leave() }
            while true {
                lock.lock()
                let stop = shouldStop
                lock.unlock()
                if stop { return }
                if let sample = Self.currentPhysicalFootprint() {
                    lock.lock()
                    maximum = max(maximum ?? sample, sample)
                    lock.unlock()
                }
                usleep(10_000)
            }
        }
    }

    nonisolated func stop() -> UInt64? {
        lock.lock()
        shouldStop = true
        lock.unlock()
        group.wait()
        guard let baseline, let maximum else { return nil }
        return maximum >= baseline ? maximum - baseline : 0
    }

    private nonisolated static func currentPhysicalFootprint() -> UInt64? {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size
        )
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(
                    mach_task_self_,
                    task_flavor_t(TASK_VM_INFO),
                    $0,
                    &count
                )
            }
        }
        return result == KERN_SUCCESS ? info.phys_footprint : nil
    }
}
