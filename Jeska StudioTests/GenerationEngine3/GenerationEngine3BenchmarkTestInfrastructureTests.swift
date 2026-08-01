//
//  GenerationEngine3BenchmarkTestInfrastructureTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 benchmark & test infrastructure.
//  No generation behaviour is exercised.
//

import os
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3BenchmarkTestInfrastructureTests: XCTestCase {
    func testBenchmarkHarnessCreationAndResultRecording() throws {
        let configuration = try GenerationEngine3BenchmarkConfiguration(
            identity: GenerationEngine3FixtureIdentity("harness-overhead"),
            iterationCount: 3,
            warmupIterationCount: 1
        )

        let tick = OSAllocatedUnfairLock(initialState: UInt64(0))
        let harness = GenerationEngine3BenchmarkHarness(
            configuration: configuration,
            nowNanoseconds: {
                tick.withLock { value in
                    let current = value
                    value += 5
                    return current
                }
            }
        )

        let operationCount = OSAllocatedUnfairLock(initialState: 0)
        let result = harness.measure {
            operationCount.withLock { $0 += 1 }
        }

        // 1 warmup + 3 measured iterations
        XCTAssertEqual(operationCount.withLock { $0 }, 4)
        XCTAssertEqual(result.iterationCount, 3)
        XCTAssertEqual(result.iterationElapsedNanoseconds, [5, 5, 5])
        XCTAssertEqual(result.totalElapsedNanoseconds, 15)
        XCTAssertEqual(result.meanElapsedNanoseconds, 5)
        XCTAssertEqual(result.configuration.identity, GenerationEngine3FixtureIdentity("harness-overhead"))
    }

    func testBenchmarkConfigurationRejectsInvalidIterationCount() {
        XCTAssertThrowsError(
            try GenerationEngine3BenchmarkConfiguration(
                identity: GenerationEngine3FixtureIdentity("invalid"),
                iterationCount: 0
            )
        ) { error in
            XCTAssertEqual(
                error as? GenerationEngine3TestingError,
                .invalidConfiguration("Benchmark configuration requires iterationCount > 0.")
            )
        }
    }

    func testFixtureLoadingFromSharedCatalog() throws {
        let identity = GenerationEngine3FixtureIdentity("fixture-a")
        let catalog = GenerationEngine3TestFixtureCatalog([
            identity: 42,
            GenerationEngine3FixtureIdentity("fixture-b"): 7,
        ])

        let fixture = try catalog.fixture(for: identity)

        XCTAssertEqual(fixture.identity, identity)
        XCTAssertEqual(fixture.payload, 42)
        XCTAssertEqual(
            catalog.identities.map(\.rawValue),
            ["fixture-a", "fixture-b"]
        )
    }

    func testFixtureLoadingFailsWhenMissing() {
        let catalog = GenerationEngine3TestFixtureCatalog<Int>([:])
        let missing = GenerationEngine3FixtureIdentity("absent")

        XCTAssertThrowsError(try catalog.fixture(for: missing)) { error in
            XCTAssertEqual(error as? GenerationEngine3TestingError, .missingFixture(missing))
        }
    }

    func testBenchmarkFixtureCatalogLoading() throws {
        let identity = GenerationEngine3FixtureIdentity("bench-fixture")
        let configuration = try GenerationEngine3BenchmarkConfiguration(
            identity: identity,
            iterationCount: 2
        )
        let catalog = GenerationEngine3BenchmarkFixtureCatalog([identity: configuration])

        let fixture = try catalog.fixture(for: identity)
        let harness = GenerationEngine3BenchmarkHarness(fixture: fixture)

        XCTAssertEqual(fixture.identity, identity)
        XCTAssertEqual(harness.configuration.iterationCount, 2)
    }

    func testRepeatabilityFrameworkDetectsDeterministicAndDivergentSamples() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 4)

        let deterministic = GenerationEngine3RepeatabilityTestSupport.evaluate(
            configuration: configuration
        ) {
            "same"
        }
        XCTAssertTrue(deterministic.isDeterministic)
        XCTAssertEqual(deterministic.representativeValue, "same")
        XCTAssertEqual(deterministic.samples.count, 4)

        var counter = 0
        let divergent = GenerationEngine3RepeatabilityTestSupport.evaluate(
            configuration: configuration
        ) {
            counter += 1
            return counter
        }
        XCTAssertFalse(divergent.isDeterministic)
    }

    func testGoldenComparisonAndDeterministicEncoding() throws {
        let reference = GenerationEngine3GoldenReference(
            identity: GenerationEngine3FixtureIdentity("golden-a"),
            expected: ["b": 2, "a": 1]
        )

        let matching = GenerationEngine3GoldenTestSupport.compare(
            actual: ["a": 1, "b": 2],
            against: reference
        )
        let mismatching = GenerationEngine3GoldenTestSupport.compare(
            actual: ["a": 1, "b": 9],
            against: reference
        )

        XCTAssertTrue(matching.matches)
        XCTAssertFalse(mismatching.matches)

        let first = try GenerationEngine3GoldenTestSupport.encodeDeterministic(["b": 2, "a": 1])
        let second = try GenerationEngine3GoldenTestSupport.encodeDeterministic(["a": 1, "b": 2])
        XCTAssertEqual(first, second)

        let decoded = try GenerationEngine3GoldenTestSupport.decode([String: Int].self, from: first)
        XCTAssertEqual(decoded, ["a": 1, "b": 2])
    }
}
