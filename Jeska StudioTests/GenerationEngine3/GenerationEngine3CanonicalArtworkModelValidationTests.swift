//
//  GenerationEngine3CanonicalArtworkModelValidationTests.swift
//  Jeska StudioTests
//
//  I3.2.5 — Validate the Canonical Artwork Model against architecture.
//
//  Proves correctness of identity, lifecycle, provenance, facets, mutation
//  policy, persistence, equality/hashing, determinism, and ownership
//  boundaries. No generation behaviour is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3CanonicalArtworkModelValidationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeIdentity(
        artworkID: String = "artwork-validation",
        runID: String = "run-validation",
        postureID: String = "posture-validation",
        sourceID: String? = nil
    ) -> GenerationEngine3CoreArtworkIdentity {
        GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity(postureID),
            sourceIdentity: sourceID.map(GenerationEngine3SourceIdentity.init)
        )
    }

    private func makeModel(
        artworkID: String = "artwork-validation",
        runID: String = "run-validation"
    ) -> GenerationEngine3CanonicalArtworkModel {
        GenerationEngine3CanonicalArtworkModel(identity: makeIdentity(artworkID: artworkID, runID: runID))
    }

    private func makeRun(
        runID: String = "run-validation",
        artworkID: String = "artwork-validation"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("config-validation")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-validation")
            )
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    /// Advances lifecycle one lawful forward step at a time to `target`.
    private func advanceLifecycle(
        _ model: inout GenerationEngine3CanonicalArtworkModel,
        to target: GenerationEngine3LifecycleStage
    ) throws {
        let order = GenerationEngine3LifecycleTransitionPolicy.orderedStages
        guard
            let fromIndex = order.firstIndex(of: model.lifecycleStage),
            let toIndex = order.firstIndex(of: target),
            toIndex >= fromIndex
        else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .illegalMutation,
                detail: "Test helper cannot advance to earlier stage."
            )
        }
        for stage in order[(fromIndex + 1)...toIndex] {
            try model.transitionLifecycle(to: stage)
        }
    }

    /// Architectural facet catalogue — must remain eleven named slots.
    private var architecturalFacetSlots: [GenerationEngine3FacetSlot] {
        [
            .sourceIdentity,
            .sceneUnderstanding,
            .artisticIntent,
            .artworkPlan,
            .paletteDesign,
            .regionDesign,
            .geometry,
            .paintabilityFindings,
            .labelPlan,
            .qualityRecord,
            .publicationReadiness,
        ]
    }

    /// Lifecycle Presence table expected facets (CANONICAL_ARTWORK_MODEL.md).
    private func expectedCurrentFacets(
        for stage: GenerationEngine3LifecycleStage
    ) -> Set<GenerationEngine3FacetSlot> {
        switch stage {
        case .sourced:
            return []
        case .admitted:
            return [.sourceIdentity]
        case .understood:
            return [.sourceIdentity, .sceneUnderstanding]
        case .interpreted:
            return [.sourceIdentity, .sceneUnderstanding, .artisticIntent]
        case .planned:
            return [.sourceIdentity, .sceneUnderstanding, .artisticIntent, .artworkPlan, .paletteDesign]
        case .constructed:
            return [
                .sourceIdentity, .sceneUnderstanding, .artisticIntent, .artworkPlan, .paletteDesign,
                .regionDesign, .geometry,
            ]
        case .refined:
            return [
                .sourceIdentity, .sceneUnderstanding, .artisticIntent, .artworkPlan, .paletteDesign,
                .regionDesign, .geometry,
            ]
        case .evaluated:
            return [
                .sourceIdentity, .sceneUnderstanding, .artisticIntent, .artworkPlan, .paletteDesign,
                .regionDesign, .geometry, .paintabilityFindings,
            ]
        case .validated:
            return [
                .sourceIdentity, .sceneUnderstanding, .artisticIntent, .artworkPlan, .paletteDesign,
                .regionDesign, .geometry, .paintabilityFindings,
                .qualityRecord, .publicationReadiness,
            ]
        case .labelled, .published, .consumed:
            return [
                .sourceIdentity, .sceneUnderstanding, .artisticIntent, .artworkPlan, .paletteDesign,
                .regionDesign, .geometry, .paintabilityFindings, .labelPlan,
                .qualityRecord, .publicationReadiness,
            ]
        }
    }

    private func primaryWriter(for slot: GenerationEngine3FacetSlot) -> GenerationEngine3Domain {
        switch slot {
        case .sourceIdentity: return .import
        case .sceneUnderstanding: return .sceneUnderstanding
        case .artisticIntent: return .artisticInterpretation
        case .artworkPlan: return .artworkPlanning
        case .paletteDesign: return .artworkPlanning
        case .regionDesign: return .regionConstruction
        case .geometry: return .regionConstruction
        case .paintabilityFindings: return .paintabilityEvaluation
        case .labelPlan: return .labelPlanning
        case .qualityRecord: return .qualityValidation
        case .publicationReadiness: return .qualityValidation
        }
    }

    // MARK: - Model creation

    func testCanonicalModelCreationSatisfiesSourcedInvariants() {
        let model = makeModel()

        XCTAssertEqual(model.lifecycleStage, .sourced)
        XCTAssertNil(model.provenanceLinkage)
        XCTAssertFalse(model.identity.hasSourceIdentity)
        XCTAssertEqual(model.facets, GenerationEngine3CanonicalArtworkFacets())

        for slot in GenerationEngine3FacetSlot.allCases {
            XCTAssertEqual(model.facetPresence(for: slot), .absent)
        }
    }

    func testOneModelInstancePerRun() {
        let run = makeRun()

        XCTAssertEqual(run.canonicalArtwork.identity, run.coreArtworkIdentity)
        XCTAssertTrue(run.canonicalArtwork.isOwnedBy(runIdentity: run.runIdentity))
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .sourced)
    }

    func testConcurrentRunsDoNotShareModelIdentity() {
        let runA = makeRun(runID: "run-a", artworkID: "artwork-shared")
        let runB = makeRun(runID: "run-b", artworkID: "artwork-shared")

        XCTAssertNotEqual(runA.canonicalArtwork.identity, runB.canonicalArtwork.identity)
        XCTAssertFalse(runA.canonicalArtwork.isOwnedBy(runIdentity: runB.runIdentity))
        XCTAssertFalse(runB.canonicalArtwork.isOwnedBy(runIdentity: runA.runIdentity))
        XCTAssertEqual(
            runA.canonicalArtwork.identity.artworkIdentity,
            runB.canonicalArtwork.identity.artworkIdentity
        )
    }

    // MARK: - Identity invariants

    func testIdentityElementsMatchArchitecture() {
        let identity = makeIdentity(sourceID: "source-1")
        let model = GenerationEngine3CanonicalArtworkModel(identity: identity)

        XCTAssertEqual(model.identity.artworkIdentity, GenerationEngine3ArtworkIdentity("artwork-validation"))
        XCTAssertEqual(model.identity.runIdentity, GenerationEngine3RunIdentity("run-validation"))
        XCTAssertEqual(
            model.identity.enginePostureIdentity,
            GenerationEngine3EnginePostureIdentity("posture-validation")
        )
        XCTAssertEqual(model.identity.sourceIdentity, GenerationEngine3SourceIdentity("source-1"))
        XCTAssertEqual(
            model.provenanceLinkage,
            GenerationEngine3SourceIdentityLinkage(GenerationEngine3SourceIdentity("source-1"))
        )
    }

    func testIdentityPreservedAcrossLifecycleAndFacetMutation() throws {
        var model = makeModel()
        try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-stable"))
        let identity = model.identity

        try advanceLifecycle(&model, to: .planned)
        try model.transitionFacetPresence(.sourceIdentity, to: .current, by: .import)
        try model.transitionFacetPresence(.sceneUnderstanding, to: .current, by: .sceneUnderstanding)
        try model.transitionFacetPresence(.artisticIntent, to: .current, by: .artisticInterpretation)
        try model.transitionFacetPresence(.artworkPlan, to: .current, by: .artworkPlanning)

        XCTAssertEqual(model.identity, identity)
        XCTAssertEqual(model.identity.artworkIdentity, identity.artworkIdentity)
        XCTAssertEqual(model.identity.runIdentity, identity.runIdentity)
        XCTAssertEqual(model.identity.enginePostureIdentity, identity.enginePostureIdentity)
        XCTAssertEqual(model.identity.sourceIdentity, identity.sourceIdentity)
    }

    // MARK: - Provenance invariants

    func testProvenanceLinkageTracksSourceBindingOnly() throws {
        var model = makeModel()
        XCTAssertNil(model.provenanceLinkage)

        let source = GenerationEngine3SourceIdentity("source-prov")
        try model.bindSourceIdentity(source)

        XCTAssertEqual(model.provenanceLinkage?.sourceIdentity, source)
        XCTAssertEqual(model.identity.sourceIdentity, source)
        // Binding does not invent Source Identity facet content.
        XCTAssertEqual(model.facetPresence(for: .sourceIdentity), .absent)
    }

    func testProvenancePreservedUnderLifecycleReentry() throws {
        var model = makeModel()
        try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-reentry"))
        let provenance = model.provenanceLinkage

        try advanceLifecycle(&model, to: .interpreted)
        try model.transitionLifecycle(to: .admitted)

        XCTAssertEqual(model.provenanceLinkage, provenance)
        XCTAssertEqual(model.identity.sourceIdentity, GenerationEngine3SourceIdentity("source-reentry"))
    }

    // MARK: - Source binding

    func testSourceBindingIsLawfulOnce() throws {
        var model = makeModel()
        try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-once"))

        XCTAssertThrowsError(
            try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-twice"))
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .illegalMutation)
            XCTAssertEqual(contractError?.domain, .import)
        }
    }

    func testSourceBindingViaLinkageMatchesDirectBinding() throws {
        var direct = makeModel(runID: "run-direct")
        var viaLinkage = makeModel(runID: "run-linkage")
        let source = GenerationEngine3SourceIdentity("source-link")

        try direct.bindSourceIdentity(source)
        try viaLinkage.bindSourceIdentityLinkage(GenerationEngine3SourceIdentityLinkage(source))

        XCTAssertEqual(direct.identity.sourceIdentity, viaLinkage.identity.sourceIdentity)
        XCTAssertEqual(direct.provenanceLinkage, viaLinkage.provenanceLinkage)
    }

    // MARK: - Facet catalogue & ownership boundaries

    func testFacetCatalogueMatchesArchitecture() {
        XCTAssertEqual(GenerationEngine3FacetSlot.allCases, architecturalFacetSlots)
        XCTAssertEqual(GenerationEngine3FacetSlot.allCases.count, 11)

        let model = makeModel()
        XCTAssertEqual(type(of: model.sceneUnderstanding).slot, .sceneUnderstanding)
        XCTAssertEqual(type(of: model.artisticIntent).slot, .artisticIntent)
        XCTAssertEqual(type(of: model.artworkPlan).slot, .artworkPlan)
        XCTAssertEqual(type(of: model.region).slot, .regionDesign)
        XCTAssertEqual(type(of: model.annotation).slot, .labelPlan)
        XCTAssertEqual(type(of: model.quality).slot, .qualityRecord)
        XCTAssertEqual(type(of: model.publication).slot, .publicationReadiness)
    }

    func testOwnershipPolicyMatchesArchitectureTable() {
        let expected: [GenerationEngine3FacetSlot: Set<GenerationEngine3Domain>] = [
            .sourceIdentity: [.import],
            .sceneUnderstanding: [.sceneUnderstanding],
            .artisticIntent: [.artisticInterpretation],
            .artworkPlan: [.artworkPlanning],
            .paletteDesign: [.artworkPlanning, .regionConstruction],
            .regionDesign: [.regionConstruction, .geometryRefinement],
            .geometry: [.regionConstruction, .geometryRefinement],
            .paintabilityFindings: [.paintabilityEvaluation],
            .labelPlan: [.labelPlanning],
            .qualityRecord: [.qualityValidation],
            .publicationReadiness: [.qualityValidation, .publication],
        ]

        for slot in GenerationEngine3FacetSlot.allCases {
            XCTAssertEqual(
                GenerationEngine3FacetOwnershipPolicy.writers(for: slot),
                expected[slot],
                "Ownership mismatch for \(slot.rawValue)"
            )
        }
    }

    func testEveryDomainOutsideOwnershipIsRejected() {
        for slot in GenerationEngine3FacetSlot.allCases {
            let writers = GenerationEngine3FacetOwnershipPolicy.writers(for: slot)
            for domain in GenerationEngine3Domain.allCases where !writers.contains(domain) {
                var model = makeModel()
                XCTAssertThrowsError(
                    try model.transitionFacetPresence(slot, to: .current, by: domain),
                    "\(domain.rawValue) must not write \(slot.rawValue)"
                ) { error in
                    let contractError = error as? GenerationEngine3ContractError
                    XCTAssertEqual(contractError?.kind, .ownershipViolation)
                }
                XCTAssertEqual(model.facetPresence(for: slot), .absent)
            }
        }
    }

    func testEveryLawfulOwnerCanWriteCurrentPresence() throws {
        for slot in GenerationEngine3FacetSlot.allCases {
            for domain in GenerationEngine3FacetOwnershipPolicy.writers(for: slot) {
                var model = makeModel()
                try model.transitionFacetPresence(slot, to: .current, by: domain)
                XCTAssertEqual(model.facetPresence(for: slot), .current)
            }
        }
    }

    // MARK: - Facet presence rules

    func testFacetPresenceStatesMatchArchitecture() {
        XCTAssertEqual(
            GenerationEngine3FacetPresence.allCases,
            [.absent, .provisional, .current, .supersededWithinRun, .invalidatedByReentry]
        )
    }

    func testFacetsAccumulateWithoutInventingUpstreamMeaning() throws {
        var model = makeModel()

        // Later facets may lawfully receive presence, but absence remains the default
        // for untouched slots — no invented upstream meaning.
        try model.transitionFacetPresence(.artworkPlan, to: .current, by: .artworkPlanning)

        XCTAssertEqual(model.facetPresence(for: .artworkPlan), .current)
        XCTAssertEqual(model.facetPresence(for: .sourceIdentity), .absent)
        XCTAssertEqual(model.facetPresence(for: .sceneUnderstanding), .absent)
        XCTAssertEqual(model.facetPresence(for: .artisticIntent), .absent)
    }

    func testLifecyclePresenceTableCanBeRealisedThroughLawfulWrites() throws {
        var model = makeModel()
        try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-presence"))

        let progression: [(GenerationEngine3LifecycleStage, [GenerationEngine3FacetSlot])] = [
            (.admitted, [.sourceIdentity]),
            (.understood, [.sceneUnderstanding]),
            (.interpreted, [.artisticIntent]),
            (.planned, [.artworkPlan, .paletteDesign]),
            (.constructed, [.regionDesign, .geometry]),
            (.refined, []),
            (.evaluated, [.paintabilityFindings]),
            (.validated, [.qualityRecord, .publicationReadiness]),
            (.labelled, [.labelPlan]),
        ]

        for (stage, slots) in progression {
            try model.transitionLifecycle(to: stage)
            for slot in slots {
                try model.transitionFacetPresence(slot, to: .current, by: primaryWriter(for: slot))
            }

            for expected in expectedCurrentFacets(for: stage) {
                XCTAssertEqual(
                    model.facetPresence(for: expected),
                    .current,
                    "Stage \(stage.rawValue) expects \(expected.rawValue) current"
                )
            }
        }
    }

    // MARK: - Lifecycle progression & re-entry

    func testLifecycleOrderedStagesMatchArchitecture() {
        XCTAssertEqual(
            GenerationEngine3LifecycleTransitionPolicy.orderedStages,
            [
                .sourced, .admitted, .understood, .interpreted, .planned, .constructed,
                .refined, .evaluated, .validated, .labelled, .published, .consumed,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3LifecycleStage.allCases,
            GenerationEngine3LifecycleTransitionPolicy.orderedStages
        )
    }

    func testFullLifecycleProgressionPreservesIdentity() throws {
        var model = makeModel()
        try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-lifecycle"))
        let identity = model.identity

        try advanceLifecycle(&model, to: .consumed)

        XCTAssertEqual(model.lifecycleStage, .consumed)
        XCTAssertEqual(model.identity, identity)
        XCTAssertEqual(model.provenanceLinkage?.sourceIdentity, GenerationEngine3SourceIdentity("source-lifecycle"))
    }

    func testIllegalLifecycleMutationsAreRejected() {
        var model = makeModel()

        XCTAssertThrowsError(try model.transitionLifecycle(to: .interpreted))
        XCTAssertThrowsError(try model.transitionLifecycle(to: .published))
        XCTAssertEqual(model.lifecycleStage, .sourced)
    }

    func testLifecycleReentryInvalidatesDependentsAndAllowsRewrite() throws {
        var model = makeModel()
        try advanceLifecycle(&model, to: .planned)

        try model.transitionFacetPresence(.sceneUnderstanding, to: .current, by: .sceneUnderstanding)
        try model.transitionFacetPresence(.artisticIntent, to: .current, by: .artisticInterpretation)
        try model.transitionFacetPresence(.artworkPlan, to: .current, by: .artworkPlanning)
        try model.transitionFacetPresence(.paletteDesign, to: .provisional, by: .artworkPlanning)

        // Intentional re-interpretation.
        try model.transitionLifecycle(to: .interpreted)

        XCTAssertEqual(model.lifecycleStage, .interpreted)
        XCTAssertEqual(model.facetPresence(for: .sceneUnderstanding), .current)
        XCTAssertEqual(model.facetPresence(for: .artisticIntent), .current)
        XCTAssertEqual(model.facetPresence(for: .artworkPlan), .invalidatedByReentry)
        XCTAssertEqual(model.facetPresence(for: .paletteDesign), .invalidatedByReentry)

        // Dependents may be rewritten after invalidation.
        try model.transitionFacetPresence(.artworkPlan, to: .current, by: .artworkPlanning)
        try model.transitionFacetPresence(.paletteDesign, to: .provisional, by: .artworkPlanning)
        XCTAssertEqual(model.facetPresence(for: .artworkPlan), .current)
        XCTAssertEqual(model.facetPresence(for: .paletteDesign), .provisional)
    }

    func testReentryDoesNotInvalidateAbsentDependents() throws {
        var model = makeModel()
        try advanceLifecycle(&model, to: .understood)

        try model.transitionLifecycle(to: .admitted)

        XCTAssertEqual(model.facetPresence(for: .sceneUnderstanding), .absent)
        XCTAssertEqual(model.facetPresence(for: .artisticIntent), .absent)
    }

    // MARK: - Mutation policy / illegal mutation rejection

    func testIllegalFacetPresenceTransitionsFailClosed() {
        let illegal: [(GenerationEngine3FacetPresence, GenerationEngine3FacetPresence)] = [
            (.absent, .supersededWithinRun),
            (.absent, .invalidatedByReentry),
            (.current, .absent),
            (.provisional, .absent),
            (.supersededWithinRun, .absent),
            (.invalidatedByReentry, .absent),
            (.invalidatedByReentry, .supersededWithinRun),
        ]

        for (from, to) in illegal {
            XCTAssertFalse(
                GenerationEngine3FacetPresenceTransitionPolicy.isAllowed(from: from, to: to),
                "\(from.rawValue) → \(to.rawValue) must be unlawful"
            )
        }
    }

    func testPaintabilityEvaluationCannotMutateGeometry() {
        var model = makeModel()

        XCTAssertThrowsError(
            try model.transitionFacetPresence(.geometry, to: .current, by: .paintabilityEvaluation)
        ) { error in
            XCTAssertEqual((error as? GenerationEngine3ContractError)?.kind, .ownershipViolation)
        }
    }

    func testLabelPlanningCannotMutatePaletteIdentity() {
        var model = makeModel()

        XCTAssertThrowsError(
            try model.transitionFacetPresence(.paletteDesign, to: .current, by: .labelPlanning)
        ) { error in
            XCTAssertEqual((error as? GenerationEngine3ContractError)?.kind, .ownershipViolation)
        }
    }

    func testPublicationCannotInventRegionOrGeometry() {
        var model = makeModel()

        XCTAssertThrowsError(
            try model.transitionFacetPresence(.regionDesign, to: .current, by: .publication)
        )
        XCTAssertThrowsError(
            try model.transitionFacetPresence(.geometry, to: .current, by: .publication)
        )
        XCTAssertThrowsError(
            try model.transitionFacetPresence(.labelPlan, to: .current, by: .publication)
        )
    }

    // MARK: - Equality & hashing

    func testModelHashingIsConsistentWithEquality() throws {
        var left = makeModel()
        var right = makeModel()
        try left.bindSourceIdentity(GenerationEngine3SourceIdentity("source-hash"))
        try right.bindSourceIdentity(GenerationEngine3SourceIdentity("source-hash"))

        var set = Set<GenerationEngine3CanonicalArtworkModel>()
        set.insert(left)
        set.insert(right)
        XCTAssertEqual(set.count, 1)

        try left.transitionLifecycle(to: .admitted)
        set.insert(left)
        XCTAssertEqual(set.count, 2)
    }

    func testFacetCatalogueHashingIsConsistentWithEquality() {
        let left = GenerationEngine3CanonicalArtworkFacets(
            artworkPlan: GenerationEngine3ArtworkPlanFacet(presence: .current)
        )
        let right = GenerationEngine3CanonicalArtworkFacets(
            artworkPlan: GenerationEngine3ArtworkPlanFacet(presence: .current)
        )
        let different = GenerationEngine3CanonicalArtworkFacets(
            artworkPlan: GenerationEngine3ArtworkPlanFacet(presence: .provisional)
        )

        var set = Set<GenerationEngine3CanonicalArtworkFacets>()
        set.insert(left)
        set.insert(right)
        set.insert(different)
        XCTAssertEqual(set.count, 2)
    }

    // MARK: - Codable persistence

    func testCodableRoundTripPreservesFullModelIntegrity() throws {
        var model = makeModel(artworkID: "artwork-persist", runID: "run-persist")
        try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-persist"))
        try advanceLifecycle(&model, to: .validated)

        try model.transitionFacetPresence(.sourceIdentity, to: .current, by: .import)
        try model.transitionFacetPresence(.sceneUnderstanding, to: .current, by: .sceneUnderstanding)
        try model.transitionFacetPresence(.artisticIntent, to: .current, by: .artisticInterpretation)
        try model.transitionFacetPresence(.artworkPlan, to: .current, by: .artworkPlanning)
        try model.transitionFacetPresence(.paletteDesign, to: .current, by: .regionConstruction)
        try model.transitionFacetPresence(.regionDesign, to: .current, by: .regionConstruction)
        try model.transitionFacetPresence(.geometry, to: .current, by: .geometryRefinement)
        try model.transitionFacetPresence(.paintabilityFindings, to: .current, by: .paintabilityEvaluation)
        try model.transitionFacetPresence(.labelPlan, to: .current, by: .labelPlanning)
        try model.transitionFacetPresence(.qualityRecord, to: .current, by: .qualityValidation)
        try model.transitionFacetPresence(.publicationReadiness, to: .current, by: .qualityValidation)

        let decoded = try roundTrip(model)

        XCTAssertEqual(decoded, model)
        XCTAssertEqual(decoded.lifecycleStage, .validated)
        XCTAssertEqual(decoded.identity, model.identity)
        XCTAssertEqual(decoded.provenanceLinkage, model.provenanceLinkage)
        for slot in GenerationEngine3FacetSlot.allCases {
            XCTAssertEqual(decoded.facetPresence(for: slot), .current)
        }
    }

    // MARK: - Deterministic repeatability

    func testDeterministicCreationAndMutationRepeatability() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let creation = GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            GenerationEngine3CanonicalArtworkModel(identity: self.makeIdentity(sourceID: "source-det"))
        }
        XCTAssertTrue(creation.isDeterministic)

        let mutated = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var model = GenerationEngine3CanonicalArtworkModel(identity: self.makeIdentity())
            try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-det"))
            try model.transitionLifecycle(to: .admitted)
            try model.transitionLifecycle(to: .understood)
            try model.transitionFacetPresence(.sourceIdentity, to: .current, by: .import)
            try model.transitionFacetPresence(.sceneUnderstanding, to: .current, by: .sceneUnderstanding)
            return model
        }
        XCTAssertTrue(mutated.isDeterministic)

        let encoding = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var model = GenerationEngine3CanonicalArtworkModel(identity: self.makeIdentity())
            try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-det"))
            try model.transitionLifecycle(to: .admitted)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys]
            return try encoder.encode(model)
        }
        XCTAssertTrue(encoding.isDeterministic)
    }

    // MARK: - Canonical model integrity

    func testCanonicalModelIntegrityAcrossRunBoundSurface() throws {
        var run = makeRun()
        try run.bindSourceIdentity(GenerationEngine3SourceIdentity("source-integrity"))
        try run.transitionLifecycle(to: .admitted)
        try run.transitionLifecycle(to: .understood)

        XCTAssertEqual(run.lifecycleStage, run.canonicalArtwork.lifecycleStage)
        XCTAssertEqual(run.coreArtworkIdentity, run.canonicalArtwork.identity)
        XCTAssertEqual(run.provenance.sourceIdentity, run.canonicalArtwork.identity.sourceIdentity)
        XCTAssertEqual(
            run.canonicalArtwork.provenanceLinkage,
            GenerationEngine3SourceIdentityLinkage(GenerationEngine3SourceIdentity("source-integrity"))
        )
        XCTAssertTrue(run.canonicalArtwork.isOwnedBy(runIdentity: run.runIdentity))
    }

    func testModelDoesNotExposeGenerationBehaviourSurfaces() {
        // Structural integrity: model is a state container with policy-gated mutation only.
        let model = makeModel()
        XCTAssertEqual(model.lifecycleStage, .sourced)
        XCTAssertEqual(model.facets, GenerationEngine3CanonicalArtworkFacets())
        // Named facets remain presence-only containers.
        XCTAssertEqual(model.sceneUnderstanding.presence, .absent)
        XCTAssertEqual(model.region.presence, .absent)
        XCTAssertEqual(model.quality.presence, .absent)
        XCTAssertEqual(model.publication.presence, .absent)
    }

    // MARK: - Regression — prior Canonical Artwork Model sprints

    func testRegressionCoreArtworkIdentityI321() {
        let identity = makeIdentity(sourceID: "source-i321")
        XCTAssertTrue(identity.hasSourceIdentity)
        XCTAssertTrue(identity.isOwnedBy(runIdentity: GenerationEngine3RunIdentity("run-validation")))
        XCTAssertTrue(identity.authors(artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-validation")))
        XCTAssertTrue(identity.isLinked(to: GenerationEngine3SourceIdentity("source-i321")))
        XCTAssertEqual(
            identity.binding(sourceIdentity: GenerationEngine3SourceIdentity("source-i321")),
            identity
        )
    }

    func testRegressionCanonicalArtworkModelCoreI322() {
        let run = makeRun()
        let model = GenerationEngine3CanonicalArtworkModel(run: run)

        XCTAssertEqual(model.identity, run.coreArtworkIdentity)
        XCTAssertEqual(model.lifecycleStage, .sourced)
        XCTAssertNil(model.provenanceLinkage)
        XCTAssertEqual(model.facets, GenerationEngine3CanonicalArtworkFacets())
    }

    func testRegressionStronglyTypedFacetsI323() {
        XCTAssertEqual(GenerationEngine3SourceIdentityFacet.owningDomain, .import)
        XCTAssertEqual(GenerationEngine3SceneUnderstandingFacet.owningDomain, .sceneUnderstanding)
        XCTAssertEqual(GenerationEngine3ArtisticIntentFacet.owningDomain, .artisticInterpretation)
        XCTAssertEqual(GenerationEngine3ArtworkPlanFacet.owningDomain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3PaletteDesignFacet.owningDomain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3RegionFacet.owningDomain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3GeometryFacet.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3PaintabilityFindingsFacet.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3AnnotationFacet.owningDomain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3QualityFacet.owningDomain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3PublicationFacet.owningDomain, .publication)
    }

    func testRegressionMutationAndLifecyclePolicyI324() throws {
        var model = makeModel()

        try model.transitionLifecycle(to: .admitted)
        XCTAssertThrowsError(try model.transitionLifecycle(to: .planned))

        try model.transitionFacetPresence(.sourceIdentity, to: .current, by: .import)
        XCTAssertThrowsError(
            try model.transitionFacetPresence(.sourceIdentity, to: .current, by: .sceneUnderstanding)
        )

        try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-i324"))
        XCTAssertThrowsError(
            try model.bindSourceIdentity(GenerationEngine3SourceIdentity("source-other"))
        )
    }
}
