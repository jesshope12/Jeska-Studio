# Generation Engine 3 – Implementation Roadmap

**Milestone:** E3.19  
**Version:** 1.0.0  
**Status:** Master Engineering Plan — Implementation Roadmap  
**Architecture status:** Frozen at Architecture v1.0  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Architecture Freeze](#architecture-freeze)
3. [Roadmap Principles](#roadmap-principles)
4. [Engineering Principles](#engineering-principles)
5. [Implementation Rules](#implementation-rules)
6. [Authoritative Architecture Index](#authoritative-architecture-index)
7. [Recommended Implementation Sequence](#recommended-implementation-sequence)
8. [Phase Definitions](#phase-definitions)
9. [Testing Strategy](#testing-strategy)
10. [Quality Gates and Progress Measurement](#quality-gates-and-progress-measurement)
11. [Continuous Integration Expectations](#continuous-integration-expectations)
12. [Risk Management](#risk-management)
13. [Out of Scope for This Roadmap](#out-of-scope-for-this-roadmap)
14. [Related Documents](#related-documents)

---

## Purpose

Generation Engine 3 Architecture v1.0 is complete and frozen.

This document is the **master engineering plan** for implementing that architecture.

It converts the architectural specification into a practical implementation roadmap:

- what gets built first
- what depends on what
- how progress is measured
- how implementation quality is maintained

This is **not** an architecture redesign.

It does **not** introduce new architectural concepts unless a genuine implementation blocker is discovered and formally escalated.

Governing architecture:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE_REVIEW.md`

---

## Architecture Freeze

Architecture v1.0 is considered frozen for implementation.

| Rule | Meaning |
|------|---------|
| Architecture remains authoritative | Specs win over local coding convenience |
| Implementation must not redefine architecture | No silent ownership, lifecycle, or facet changes in code |
| Subsystems implement documented responsibilities only | No stolen roles between domains |
| Genuine blockers escalate | If code cannot proceed without a contract gap, open an architecture revision — do not invent one in Swift |
| Painting Engine boundary remains consume-only | No runtime compensation paths |

Specialised architecture documents already exist for the implementation-facing domains listed in this roadmap. Implementation proceeds against those documents.

---

## Roadmap Principles

The roadmap prioritises:

| Principle | Meaning |
|-----------|---------|
| Architecture-first implementation | Code realises frozen contracts; it does not invent parallel designs |
| Small, testable milestones | Each phase ships a bounded, verifiable increment |
| Deterministic behaviour | Same inputs and configuration produce the same outputs |
| Continuous integration | Every phase stays green in CI before the next phase begins |
| Measurable progress | Acceptance criteria, tests, and checkpoints are explicit |
| Low implementation risk | Foundations before authoring; evidence before mutation; validation before publication |
| Independent subsystem testing | Domains are testable behind their contracts |
| Performance verification | Measure early enough to catch regressions; optimise only after correctness |
| Quality gates before progressing | No “finish later” for ownership, determinism, or fail-closed publication |

---

## Engineering Principles

Implementation should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | No racey authorship, random exploration, or unreproducible packaging |
| Prefer correctness over optimisation | Wrong-fast is failure |
| Measure before optimising | Benchmarks precede performance redesign |
| Maintain subsystem ownership | Facet writers remain as documented |
| Avoid architectural drift | Refactors must preserve contracts |
| Fail safely | Admission, validation, and publication fail closed |
| Remain compatible with the Painting Engine | Publish packages the engine can consume; never ask painting to repair generation |

---

## Implementation Rules

1. **Architecture remains authoritative.**
2. **Implementation must never redefine architecture.**
3. **Subsystems should only implement their documented responsibilities.**
4. **Every implementation sprint should include:**
   - Tests
   - Benchmarks (at least smoke/regression timing where relevant)
   - Documentation updates where required (implementation notes, not architecture redesign)
   - Review
   - Git commit
5. **No phase is complete without its acceptance criteria and quality gate.**
6. **Downstream phases must not invent missing upstream facets.**
7. **Export must never publish without accepted Publication Readiness.**
8. **Studio overrides, if added later, must write through owning domains and re-validate.**

---

## Authoritative Architecture Index

Implementation maps to these frozen documents:

| Concern | Authoritative document |
|---------|------------------------|
| Design principle | `DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` |
| Master architecture | `GENERATION_ENGINE_3_ARCHITECTURE.md` |
| Architecture review | `GENERATION_ENGINE_3_ARCHITECTURE_REVIEW.md` |
| Canonical Artwork Model | `CANONICAL_ARTWORK_MODEL.md` |
| Artwork Graph | `ARTWORK_GRAPH_ARCHITECTURE.md` |
| Artwork Quality Model | `ARTWORK_QUALITY_MODEL.md` |
| Import | `IMPORT_ARCHITECTURE.md` |
| Scene Understanding | `SCENE_UNDERSTANDING_ARCHITECTURE.md` |
| Visual Evidence Model | `VISUAL_EVIDENCE_MODEL.md` |
| Visual Analysis | `VISUAL_ANALYSIS_ARCHITECTURE.md` |
| Artistic Interpretation | `ARTISTIC_INTERPRETATION_ARCHITECTURE.md` |
| Artwork Planning | `ARTWORK_PLANNING_ARCHITECTURE.md` |
| Artwork Authoring | `ARTWORK_AUTHORING_ARCHITECTURE.md` |
| Region Model | `REGION_MODEL_ARCHITECTURE.md` |
| Region Construction | `REGION_CONSTRUCTION_ARCHITECTURE.md` |
| Geometry Refinement | `GEOMETRY_REFINEMENT_ARCHITECTURE.md` |
| Paintability Evaluation | `PAINTABILITY_EVALUATION_ARCHITECTURE.md` |
| Annotation & Label Planning | `ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` |
| Quality Validation | `QUALITY_VALIDATION_ARCHITECTURE.md` |
| Publication & Export | `PUBLICATION_AND_EXPORT_ARCHITECTURE.md` |
| Package format contract | `EXPORT_FORMAT.md` |

---

## Recommended Implementation Sequence

The sequence below follows architectural dependency order and the authoring lifecycle:

> Observe → Interpret → Plan → Author → Validate → Publish

It intentionally places:

- foundations before observation
- observation before interpretation/planning
- construction before evaluation/refinement
- annotation before final quality gating
- publication last

```
Phase  1  Core Infrastructure
Phase  2  Canonical Artwork Model
Phase  3  Artwork Graph
Phase  4  Region Model
Phase  5  Import
Phase  6  Scene Understanding
Phase  7  Visual Analysis
Phase  8  Artistic Interpretation
Phase  9  Artwork Planning
Phase 10  Artwork Authoring
Phase 11  Region Construction
Phase 12  Paintability Evaluation
Phase 13  Geometry Refinement
Phase 14  Annotation & Label Planning
Phase 15  Quality Validation
Phase 16  Publication & Export
```

### Why this order (not redesign)

| Choice | Reason |
|--------|--------|
| Model/Graph/Region Model before Import | Admission needs a place to write Source Identity and run state |
| Visual Analysis after Scene Understanding contracts | Evidence production fills the Scene Understanding facet |
| Authoring framework before construction | Orchestration and ownership guards exist before mutation-heavy domains |
| Paintability before Geometry Refinement | Refinement consumes findings; evaluation must exist first |
| Annotation before Quality Validation | Validation judges labelled authorship, including guidance quality |
| Publication last | Fail-closed packaging depends on readiness and complete artefacts |

Supporting models (`ARTWORK_QUALITY_MODEL.md`, `VISUAL_EVIDENCE_MODEL.md`) are implemented as contracts/types/fixtures inside the phases that own or consume them — not as separate redesign phases.

---

## Phase Definitions

Each phase below defines purpose, dependencies, deliverables, acceptance criteria, tests, benchmarks, integration checkpoints, and risks.

---

### Phase 1 — Core Infrastructure

#### Purpose

Establish the shared engineering substrate for Generation Engine 3 without implementing authorship domains.

#### Dependencies

- Frozen architecture docs available
- Studio/project build and test tooling

#### Primary deliverables

- Generation Engine 3 module/target skeleton
- Shared result/error types for fail-closed outcomes
- Determinism helpers (seeded config identity, stable ordering utilities as needed)
- Logging/diagnostics hooks that do not become authorship truth
- CI job wiring for the Engine 3 target
- Fixture/golden-test harness skeleton

#### Acceptance criteria

- Engine 3 target builds in CI
- Basic unit-test and benchmark harnesses run
- No domain authorship logic yet (no regions, no export packages)
- Coding standards and ownership boundaries documented for contributors

#### Suggested tests

- Build/smoke tests
- Determinism helper tests
- Error/result type tests

#### Suggested benchmarks

- Harness overhead baseline
- Empty-run scaffolding cost

#### Integration checkpoints

- CI green for Engine 3 skeleton
- Review confirms no premature domain logic

#### Risks

| Risk | Mitigation |
|------|------------|
| Premature algorithm work | Gate phase to infrastructure only |
| Hidden coupling to Painting Engine | Explicit consume-only boundary in module layout |

---

### Phase 2 — Canonical Artwork Model

#### Purpose

Implement the Canonical Artwork Model as the single authored truth container for a Generation Run.

#### Dependencies

- Phase 1
- `CANONICAL_ARTWORK_MODEL.md`

#### Primary deliverables

- Model/run identity types
- Facet presence/state machinery (absent, provisional, current, stale/invalidated as architecturally required)
- Ownership-aware write surfaces (compile-time or runtime guards where practical)
- Lifecycle completeness queries
- In-memory persistence of current facets for a run

#### Acceptance criteria

- One model instance per run
- Facets can accumulate without inventing missing upstream meaning
- Unlawful cross-domain writes are prevented or clearly rejected in tests
- Deterministic model state transitions for the same fixture inputs

#### Suggested tests

- Facet accumulation tests
- Invalidation/dependency tests
- Ownership violation tests
- Lifecycle completeness tests

#### Suggested benchmarks

- Model create/read/update cost for large facet sets
- Memory footprint for representative run sizes

#### Integration checkpoints

- Model usable by a fake Import writer in tests
- Review against facet catalogue ownership table

#### Risks

| Risk | Mitigation |
|------|------------|
| Model becomes a grab-bag | Enforce facet ownership in API design |
| Encoding debates delay progress | Keep encodings minimal; defer package schemas |

---

### Phase 3 — Artwork Graph

#### Purpose

Implement the Artwork Graph as the relational organisation of the Canonical Artwork Model.

#### Dependencies

- Phase 2
- `ARTWORK_GRAPH_ARCHITECTURE.md`

#### Primary deliverables

- Graph root / Artwork node
- Node and relationship containers for architectural entity kinds
- Current-graph vs diagnostic-history separation
- Coherence helpers for identity and relationship integrity
- Query surfaces for adjacency/hierarchy/label/finding attachment (as needed by later phases)

#### Acceptance criteria

- One current graph per run, living inside model truth
- Relationships refer to stable identities
- No second competing graph API for “export truth”
- Deterministic graph evolution for fixture operations

#### Suggested tests

- Graph create/enrich tests
- Integrity/coherence tests
- Stale relationship handling tests

#### Suggested benchmarks

- Graph mutation and query cost at low/medium/high region counts (synthetic)

#### Integration checkpoints

- Model + Graph round-trip in fixtures
- Review confirms graph is not a parallel pipeline

#### Risks

| Risk | Mitigation |
|------|------------|
| Overbuilt graph framework | Implement only contracts required by later phases |
| Adjacency recomputed ad hoc later | Provide shared graph as sole relationship store |

---

### Phase 4 — Region Model

#### Purpose

Implement the shared Paintable Region contracts used by all later authoring subsystems.

#### Dependencies

- Phases 2–3
- `REGION_MODEL_ARCHITECTURE.md`

#### Primary deliverables

- Region identity model
- Region content category surfaces (geometry, topology links, palette assignment, findings hooks, etc.) without construction algorithms
- Lifecycle state markers for Constructed/Refined/etc. as needed
- Validation helpers for region-model integrity

#### Acceptance criteria

- All later region-touching APIs share one Region Model definition
- Region identity stability rules are testable
- No construction/refinement algorithms in this phase

#### Suggested tests

- Identity stability tests
- Content accumulation tests
- Integrity tests for missing/invalid associations

#### Suggested benchmarks

- Region record create/update cost at scale (synthetic)

#### Integration checkpoints

- Graph Region nodes bind to Region Model identities
- Review confirms no segmentation algorithm leakage

#### Risks

| Risk | Mitigation |
|------|------------|
| Region Model becomes an algorithm sandbox | Keep phase contract-only |
| Divergent region structs per subsystem | Single shared model types |

---

### Phase 5 — Import

#### Purpose

Implement admission of external sources and Generation Run start-state initialisation.

#### Dependencies

- Phases 1–3
- `IMPORT_ARCHITECTURE.md`

#### Primary deliverables

- Source admission pipeline
- Source Identity facet writer
- Artwork root / run initialisation
- Fail-closed admission outcomes
- Deterministic admission for same source + configuration

#### Acceptance criteria

- Successful import initialises one run, one model, one graph root
- Failed admission does not leave falsely “Admitted” authorship
- Later domains can read Source Identity and admitted source access
- No analysis, interpretation, planning, or region creation

#### Suggested tests

- Valid/invalid source admission tests
- Deterministic admission replay tests
- Fail-closed partial-load tests

#### Suggested benchmarks

- Admission latency for representative image sizes
- Memory during admission

#### Integration checkpoints

- End-to-end: source → Admitted model state
- CI fixture corpus for admission

#### Risks

| Risk | Mitigation |
|------|------------|
| Silent normalisation changing artistic meaning | Keep admission provenance-focused |
| Format explosion | Extend under same Import role only |

---

### Phase 6 — Scene Understanding

#### Purpose

Implement descriptive scene understanding that writes the Scene Understanding facet.

#### Dependencies

- Phase 5
- `SCENE_UNDERSTANDING_ARCHITECTURE.md`
- `VISUAL_EVIDENCE_MODEL.md` (evidence vocabulary)

#### Primary deliverables

- Scene Understanding domain entrypoint
- Visual Evidence category storage in the Scene Understanding facet
- Descriptive analysis entities/relationships on the graph
- Deterministic understanding for same admitted source + configuration

#### Acceptance criteria

- Understanding is descriptive, not a paint-by-number design
- No regions, palette commitment, or labels created
- Evidence categories conform to Visual Evidence Model meaning
- Failures do not pretend the scene is understood

#### Suggested tests

- Fixture image → evidence presence tests
- Determinism replay tests
- Non-ownership tests (no region emission)

#### Suggested benchmarks

- Understanding runtime vs image size
- Evidence volume / memory

#### Integration checkpoints

- Admitted → Understood model state
- Review against observation ownership chain

#### Risks

| Risk | Mitigation |
|------|------------|
| Understanding becomes segmentation | Enforce non-construction acceptance tests |
| Unstable descriptors | Prefer deterministic, reviewable evidence |

---

### Phase 7 — Visual Analysis

#### Purpose

Implement structured evidence production that fills Scene Understanding under Visual Analysis architecture.

#### Dependencies

- Phase 6
- `VISUAL_ANALYSIS_ARCHITECTURE.md`
- `VISUAL_EVIDENCE_MODEL.md`

#### Primary deliverables

- Visual Analysis producers for required evidence categories
- Trustworthy structured evidence written into the Scene Understanding facet
- Deterministic analysis passes
- Clear separation from interpretation/planning

#### Acceptance criteria

- Analysis produces evidence, not intent/plan/regions
- Evidence is consumable by Artistic Interpretation
- Deterministic for same admitted source + configuration
- Invalid/incomplete analysis fail-closes appropriately

#### Suggested tests

- Per-evidence-category producer tests
- Replay determinism tests
- Boundary tests (no interpretation writes)

#### Suggested benchmarks

- Per-producer timing
- Full analysis pass timing on golden set

#### Integration checkpoints

- Understood state quality sufficient for interpretation fixtures
- CI golden evidence snapshots (stable fields only)

#### Risks

| Risk | Mitigation |
|------|------------|
| Producer sprawl without contracts | Map each producer to evidence categories |
| Flaky floating outputs | Quantise/stabilise outputs for determinism tests |

---

### Phase 8 — Artistic Interpretation

#### Purpose

Implement Artistic Intent / Findings as durable interpretation without planning or construction.

#### Dependencies

- Phases 6–7
- `ARTISTIC_INTERPRETATION_ARCHITECTURE.md`

#### Primary deliverables

- Artistic Interpretation domain
- Artistic Intent facet writer
- Intent anchors / interpretive relationships on the graph
- Deterministic interpretation for same understanding + configuration

#### Acceptance criteria

- Interpretation does not create plans, regions, geometry, or labels
- Intent is explicit and durable in the model
- Dependent invalidation behaviour is defined for intentional re-interpretation
- Artist-first posture is testable via fixtures

#### Suggested tests

- Intent write/read tests
- Non-ownership tests
- Re-interpretation invalidation tests

#### Suggested benchmarks

- Interpretation runtime on golden set

#### Integration checkpoints

- Understood → Interpreted model state
- Planning fixtures can consume intent

#### Risks

| Risk | Mitigation |
|------|------------|
| Interpretation emits structure | Hard acceptance ban on region/plan writes |
| Vague intent useless downstream | Require consumable intent fields per architecture |

---

### Phase 9 — Artwork Planning

#### Purpose

Implement the Artwork Plan as the binding generation blueprint before regions exist.

#### Dependencies

- Phase 8
- `ARTWORK_PLANNING_ARCHITECTURE.md`
- `ARTWORK_QUALITY_MODEL.md` (planned quality posture)

#### Primary deliverables

- Artwork Planning domain
- Artwork Plan facet writer
- Palette strategy (not realised assignments)
- Plan anchors / budget / grouping targets on the graph
- Construction-readiness fail-closed behaviour

#### Acceptance criteria

- Plan exists before regions/geometry
- Plan is coherent enough to constrain construction
- No region/boundary creation
- Planning consumes Artistic Intent / Interpretation Confidence / provenance / configuration only — not Observations, Visual Evidence, regions, or geometry
- Deterministic for same Artistic Intent + Interpretation Confidence + provenance + configuration

#### Suggested tests

- Plan completeness/coherence tests
- Non-construction tests
- Determinism replay tests

#### Suggested benchmarks

- Planning runtime on golden set

#### Integration checkpoints

- Interpreted → Planned model state
- Construction contract fixtures validated

#### Risks

| Risk | Mitigation |
|------|------------|
| Plan too vague | Acceptance requires construction-constraining fields |
| Planning steals construction | Ban geometry writes in tests |

---

### Phase 10 — Artwork Authoring

#### Purpose

Implement the execution framework and Authoring Contract that coordinates post-plan subsystems.

#### Dependencies

- Phase 9
- `ARTWORK_AUTHORING_ARCHITECTURE.md`

#### Primary deliverables

- Authoring orchestrator / stage progression machinery
- Authoring Contract enforcement hooks
- Controlled refinement-loop skeleton (bounded, owned, deterministic)
- Stage completeness checks against model/graph

#### Acceptance criteria

- Post-plan stages run under one execution philosophy
- Orchestrator does not reinterpret intent or replace the plan
- Loop bounds and stop conditions exist (even if later stages are stubs)
- Fail-closed progression when contracts unmet

#### Suggested tests

- Stage order tests
- Contract violation tests
- Loop bound tests with stub domains

#### Suggested benchmarks

- Orchestration overhead with stub stages

#### Integration checkpoints

- Planned → authoring framework ready for real construction
- Review confirms orchestrator is not a mega-algorithm

#### Risks

| Risk | Mitigation |
|------|------------|
| God-object orchestrator | Keep ownership in subsystems; orchestrator coordinates |
| Unbounded loops | Enforce stop conditions from day one |

---

### Phase 11 — Region Construction

#### Purpose

Implement creation of the first Paintable Region foundation from the Artwork Plan.

#### Dependencies

- Phases 4, 9, 10
- `REGION_CONSTRUCTION_ARCHITECTURE.md`
- `REGION_MODEL_ARCHITECTURE.md`

#### Primary deliverables

- Region Construction domain
- Region Design + initial Geometry writers
- Topology/boundary initialisation
- Palette realisation under plan strategy
- Deterministic construction outputs

#### Acceptance criteria

- Regions are authored paintable units, not raw segmentation leftovers elevated to truth
- Constructed stage completeness met
- No paintability mutation, label creation, or publication
- Deterministic for same plan/intent/configuration
- Topology treated as construction concern (not a separate top-level domain)

#### Suggested tests

- Construction fixture tests
- Plan-obedience tests
- Non-refinement/non-evaluation ownership tests
- Determinism replay tests

#### Suggested benchmarks

- Construction time vs region count
- Memory for constructed model/graph

#### Integration checkpoints

- Planned → Constructed end-to-end on golden artworks
- Graph structural heart present

#### Risks

| Risk | Mitigation |
|------|------------|
| Segmentation-first drift | Acceptance judges painter-facing foundation quality |
| Downstream repair dependence | Prefer strong construction; track refinement burden metrics |

---

### Phase 12 — Paintability Evaluation

#### Purpose

Implement non-mutating painter-facing evaluation that writes Paintability Findings.

#### Dependencies

- Phase 11
- `PAINTABILITY_EVALUATION_ARCHITECTURE.md`
- `ARTWORK_QUALITY_MODEL.md`

#### Primary deliverables

- Paintability Evaluation domain
- Paintability Findings facet writer
- Advisory candidate markers on the graph
- Deterministic findings for same authored state + plan posture
- Stale/current findings discipline

#### Acceptance criteria

- Evaluation does not mutate geometry/topology
- Findings are structured and localisable
- Freehand-first judgement posture respected
- Deterministic replay passes

#### Suggested tests

- Finding generation tests on constructed fixtures
- Non-mutation tests
- Stale-after-mutation tests (with stub refinement)
- Determinism tests

#### Suggested benchmarks

- Evaluation time vs region/boundary count

#### Integration checkpoints

- Constructed → Evaluated model state
- Findings consumable by refinement stubs

#### Risks

| Risk | Mitigation |
|------|------------|
| Evaluation secretly repairs | Ownership tests forbid geometry writes |
| Opaque single score | Require structured finding classes |

---

### Phase 13 — Geometry Refinement

#### Purpose

Implement owned geometric improvement under intent/plan constraints, consuming paintability findings.

#### Dependencies

- Phases 11–12
- `GEOMETRY_REFINEMENT_ARCHITECTURE.md`

#### Primary deliverables

- Geometry Refinement domain
- Current Geometry writer after construction
- Lawful topology update path
- Controlled loop integration with evaluation refresh
- Deterministic refinement outcomes

#### Acceptance criteria

- Refines rather than redesigns
- Preserves region identity except explicit lawful succession
- Does not rewrite intent/plan
- Findings refreshed or marked stale correctly after mutation
- Deterministic replay passes

#### Suggested tests

- Refinement fixture tests
- Identity continuity tests
- Intent/plan constraint tests
- Loop bound tests

#### Suggested benchmarks

- Refinement time vs finding count / geometry complexity
- Quality-improvement deltas on golden set (non-vanity metrics)

#### Integration checkpoints

- Evaluated → Refined → findings refresh
- Authoring loop green with real domains

#### Risks

| Risk | Mitigation |
|------|------------|
| Refinement becomes second construction | Architecture acceptance: strengthen construction if burden is high |
| Unbounded score chasing | Hard loop bounds |

---

### Phase 14 — Annotation & Label Planning

#### Purpose

Implement the Annotation Layer with Label Planning as the primary responsibility.

#### Dependencies

- Phase 13 (current refined geometry)
- `ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md`

#### Primary deliverables

- Annotation & Label Planning domain
- Label Plan facet / Annotation Layer
- Label–region associations and graph guidance relationships
- Deterministic annotation plans
- Non-destructive guarantees (no geometry/palette rewrites)

#### Acceptance criteria

- Labels associate only with existing region/colour identities
- Planned against current refined geometry
- No region invention or palette-identity shortcuts
- Deterministic replay passes

#### Suggested tests

- Label association tests
- Non-mutation tests
- Crowding/readability fixture tests (contract-level)
- Stale-after-geometry-change tests

#### Suggested benchmarks

- Label planning time vs region count
- Dense-artwork annotation cost

#### Integration checkpoints

- Refined → Labelled model state
- Validation fixtures can consume Label Plan

#### Risks

| Risk | Mitigation |
|------|------------|
| Geometry mutated for placement | Ownership tests |
| Consumer-side label invention later | Keep Label Plan authoritative for export projection |

---

### Phase 15 — Quality Validation

#### Purpose

Implement whole-artwork judgement and Publication Readiness as the publication authority.

#### Dependencies

- Phases 11–14
- `QUALITY_VALIDATION_ARCHITECTURE.md`
- `ARTWORK_QUALITY_MODEL.md`

#### Primary deliverables

- Quality Validation domain
- Quality Record writer
- Publication Readiness decision writer
- Fail-closed gate behaviour
- Deterministic validation outcomes

#### Acceptance criteria

- Does not mutate authored artwork
- Consumes Paintability Findings and Label Plan among required evidence
- Accept / refine / reject-review outcomes are explicit
- Absence of accepted readiness blocks publication
- Deterministic replay passes

#### Suggested tests

- Accept/refine/reject fixture suites
- Non-mutation tests
- Missing-facet fail-closed tests
- Multi-dimension judgement presence tests (no vanity single-score hide)

#### Suggested benchmarks

- Validation time on golden set
- Gate decision stability across replays

#### Integration checkpoints

- Labelled → Validated model state
- Export blocked without accept

#### Risks

| Risk | Mitigation |
|------|------------|
| Soft-pass to unblock packaging | Hard gate tests with Export stub |
| Collapsing into paintability-only | Require multi-dimension Quality Record |

---

### Phase 16 — Publication & Export

#### Purpose

Implement publication of approved artwork via Export into the shared Jeska package contract.

#### Dependencies

- Phase 15
- `PUBLICATION_AND_EXPORT_ARCHITECTURE.md`
- `EXPORT_FORMAT.md`

#### Primary deliverables

- Publication & Export domain
- Publication Contract verification
- Deterministic package projection
- Provenance/metadata assembly
- One authoritative published package per publication path

#### Acceptance criteria

- Publishes only with accepted Publication Readiness
- Does not invent regions/geometry/labels
- Package conforms to `EXPORT_FORMAT.md`
- Deterministic package contents for same validated model + format version
- Painting Engine can consume packages without reinterpretation helpers

#### Suggested tests

- Ready vs not-ready export tests
- No-invention tests
- Package contract conformance tests
- Deterministic package hash/replay tests
- Consumer load smoke tests (Jeska package reader)

#### Suggested benchmarks

- Export time vs artwork complexity
- Package size characteristics
- Load time in consumer harness

#### Integration checkpoints

- Validated → Published → Exported end-to-end on golden artworks
- Full pipeline CI path green
- Architecture freeze still intact (no packaging-time redesign)

#### Risks

| Risk | Mitigation |
|------|------------|
| Packaging invents missing meaning | Contract tests + readiness gate |
| Format drift | Treat `EXPORT_FORMAT.md` as shared authority |
| Preview-as-geometry temptation | Explicit authority tests |

---

## Testing Strategy

### Unit testing

- Test each domain behind its ownership boundary
- Prefer fixture-based deterministic inputs
- Include explicit non-ownership tests (forbidden writes)

### Integration testing

- Phase-to-phase handoffs (Admitted → … → Exported)
- Authoring loop integration (evaluation ↔ refinement ↔ refresh)
- Model/graph coherence after each major stage

### Regression testing

- Maintain a growing golden artwork corpus
- Fail CI on determinism or quality-gate regressions
- Keep Quality Records / findings comparable across versions where practical

### Golden artwork tests

- Curated sources covering simple and complex scenes
- Expected stage completeness snapshots
- Expected publication accept/reject classes where stable
- Store only stable, reviewable expectations

### Performance benchmarks

- Per-phase timing and memory benchmarks
- Track trends; do not optimise away correctness
- Separate microbenchmarks from full-pipeline benchmarks

### Quality verification

- Paintability findings present and structured before refinement completion claims
- Quality Record multi-dimension presence before publication
- Freehand-first posture checks in evaluation/validation tests
- No Painting Engine compensation hooks in generation code

### Deterministic repeatability tests

- Replay same source + configuration N times
- Require identical model-significant outputs and package digests
- Ban wall-clock/race-dependent authorship paths

---

## Quality Gates and Progress Measurement

A phase may proceed to the next only when:

| Gate | Requirement |
|------|-------------|
| Architecture conformance | Implements documented responsibilities only |
| Tests | Unit + relevant integration tests green |
| Determinism | Replay tests green where applicable |
| Benchmarks | Baseline captured; no unexplained catastrophic regressions |
| Review | Ownership and boundary review complete |
| Commit | Changes committed with clear intent |
| Docs | Implementation notes updated if needed (no architecture rewrite) |

### Progress measures

- Phases completed / 16
- Golden artworks passing each completed stage
- Determinism replay pass rate
- Publication fail-closed tests remaining green
- Refinement-loop bound violations = 0
- Open architecture-blocker issues = 0 (or formally escalated)

---

## Continuous Integration Expectations

CI for Generation Engine 3 should eventually include:

1. Build + unit tests for all completed phases
2. Integration tests for the farthest completed pipeline prefix
3. Determinism replay on golden fixtures
4. Benchmark smoke (catch accidental orders-of-magnitude regressions)
5. Package conformance tests once Phase 16 exists
6. Lint/format/static checks used by the repo

Incomplete future phases may be stubbed, but stubs must not fake Publication Readiness.

---

## Risk Management

### Cross-cutting risks

| Risk | Mitigation |
|------|------------|
| Architectural drift in code | Phase reviews against frozen docs; forbid silent contract changes |
| Algorithm-first shortcuts | Keep algorithms behind phase contracts; accept architecture first |
| Validation/export soft-pass | Hard fail-closed tests from Phase 15 onward |
| Painting Engine leakage | Module boundary + forbidden dependency tests |
| Performance panic | Measure, then optimise within ownership |
| Golden-test brittleness | Assert stable meaning, not incidental bytes |
| Scope explosion | One phase at a time; no broad coding across unfinished domains |

### Escalation path for genuine blockers

If implementation discovers a true contract gap:

1. Stop local invention
2. Document the blocker
3. Propose a minimal architecture amendment
4. Do not merge workaround ownership changes without that amendment

---

## Out of Scope for This Roadmap

This roadmap does **not**:

- Redesign Generation Engine 3
- Introduce new foundational domains
- Specify algorithms, heuristics, or scoring formulas
- Replace `EXPORT_FORMAT.md`
- Schedule calendar dates or staffing (engineering sequence only)
- Redefine Painting Engine behaviour

Those remain outside E3.19.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official design principle; artist-first, Painting Engine separation.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architectural specification this roadmap implements.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE_REVIEW.md` — Foundational readiness review; subsystem architecture now complete for implementation.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Phase 2 authority.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Phase 3 authority.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Phase 4 authority.
- `Documentation/IMPORT_ARCHITECTURE.md` — Phase 5 authority.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Phase 6 authority.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Evidence vocabulary for Phases 6–7.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Phase 7 authority.
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Phase 8 authority (Milestone E3.20).
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Phase 9 authority.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Phase 10 authority.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Phase 11 authority.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Phase 12 authority.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Phase 13 authority.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Phase 14 authority.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Phase 15 authority.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Phase 16 authority.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality meaning across evaluation/validation phases.
- `Documentation/EXPORT_FORMAT.md` — Shared package contract for Phase 16.
- `Documentation/ROADMAP.md` — Broader product roadmap; Engine 3 implementation follows this specialised plan.
