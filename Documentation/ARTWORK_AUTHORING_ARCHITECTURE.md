# Generation Engine 3 – Artwork Authoring Architecture

**Milestone:** E3.9  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Artwork Authoring  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Artwork Authoring Exists](#why-artwork-authoring-exists)
4. [Guiding Principles](#guiding-principles)
5. [Place in the Generation Pipeline](#place-in-the-generation-pipeline)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
9. [Inputs and Outputs](#inputs-and-outputs)
10. [Authoring Lifecycle](#authoring-lifecycle)
11. [Authoring Contract](#authoring-contract)
12. [Determinism](#determinism)
13. [Ownership](#ownership)
14. [Guarantees](#guarantees)
15. [Extension Philosophy](#extension-philosophy)
16. [Non-Goals for This Document](#non-goals-for-this-document)
17. [Architectural Rules](#architectural-rules)
18. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Artwork Authoring** for Generation Engine 3.

It defines how the engine executes an Artwork Plan to progressively author a paint-by-number artwork.

Artwork Authoring is responsible for turning generation intent into authored artwork.

It does **not** define how individual regions are generated.

It defines the architectural philosophy, responsibilities, lifecycle, and constraints that govern every later authoring subsystem.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Geometry generation techniques or algorithms
- Optimisation heuristics
- Concrete encodings for authored structure

Those belong to later subsystem milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md`
- `Documentation/VISUAL_EVIDENCE_MODEL.md`
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md`
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md`
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md`

---

## Definition

**Artwork Authoring** is the Generation Engine 3 execution domain that carries out the Artwork Plan through coordinated later authoring subsystems, progressively enriching one coherent authored artwork in the Canonical Artwork Model.

It answers:

> How does the engine execute the plan to author paintable artwork while remaining faithful to artistic intent and quality objectives?

It does **not** answer:

> What should the artwork mean artistically?
> What is the generation blueprint?
> What exact algorithm constructs a region boundary?

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Observation | What is present? | Scene Understanding |
| Structured evidence | What can we confidently observe? | Visual Analysis → Visual Evidence Model |
| Artistic interpretation | What matters artistically? | Artistic Interpretation |
| Artwork planning | How should this artwork be authored? | Artwork Planning |
| Artwork authoring | How is the plan executed into authored artwork? | **Artwork Authoring** |
| Specific structural realisation | What paintable units/geometry realise the plan? | Region Construction, Geometry Refinement, and related authoring subsystems |
| Publication | How is validated authorship projected outward? | Export (under readiness) |

Observation determines what exists.  
Interpretation determines what matters.  
Planning determines what should be created.  
Artwork Authoring is responsible for carrying out that plan.

It behaves like a professional paint-by-number artist carefully constructing an artwork while continually respecting the original artistic intent and the agreed design plan.

---

## Why Artwork Authoring Exists

A plan without disciplined execution decays into disconnected processing stages:

| Failure without Artwork Authoring | Consequence |
|-----------------------------------|-------------|
| Each post-plan domain invents private goals | Plan becomes optional advice |
| Local geometric convenience overrides intent | Artist-first authorship collapses |
| Stages enrich incompatible truths | Multiple competing artworks in one run |
| Refinement loops escape ownership | Unbounded or non-deterministic mutation |
| Quality objectives are renegotiated mid-flight | Publication readiness loses meaning |
| Painting Engine is asked to finish bad authorship | Freehand First boundary erodes |

Artwork Authoring exists so plan execution is a **controlled evolution of one authored artwork**, not a chain of independent reinterpretations.

---

## Guiding Principles

Artwork Authoring should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same Artwork Plan and authoring configuration produce the same authored artwork progression |
| Execute rather than reinterpret | Carry out the plan; do not invent a new plan or new artistic intent |
| Preserve artistic intent | Authorship remains constrained by Artistic Intent and the Artwork Plan |
| Maintain one coherent authored artwork | Progressive enrichment of one Canonical Artwork Model / Artwork Graph truth |
| Coordinate later authoring stages | Subsystems contribute under one execution philosophy and contract |
| Never replace the Artwork Plan | Execution may realise the plan; it may not silently substitute another blueprint |
| Remain independent from the Painting Engine | Authorship completes in generation; painting consumes published packages only |
| Prefer controlled evolution | Later stages refine under ownership rules; they do not restart authorship meaning |
| Fail closed toward publication | Incomplete or plan-violating authorship cannot pretend to be publication-ready |
| Keep quality objectives binding | Planned quality posture constrains execution; it is not optional polish |

---

## Place in the Generation Pipeline

```
Import
    ↓
Scene Understanding / Visual Analysis
    ↓
Artistic Interpretation
    ↓
Artwork Planning
    ↓
Artwork Authoring          ← execution domain begins
    ├── Region Construction
    ├── Paintability Evaluation
    ├── Geometry Refinement
    ├── Label Planning
    ├── Quality Validation
    └── Export Preparation / Export
```

### Architectural role

Artwork Authoring is the bridge between planning and generation.

It is **not** a replacement for Region Construction or other named domains.

It is the execution framework those domains operate under:

| Layer | Role |
|-------|------|
| Artwork Planning | Produces the authoritative Artwork Plan |
| Artwork Authoring | Governs plan execution philosophy, lifecycle, and contracts |
| Authoring subsystems | Perform owned facet writes that progressively realise the plan |
| Canonical Artwork Model / Artwork Graph | Hold the one evolving authored truth |

---

## Responsibilities

Artwork Authoring owns **plan execution discipline**.

### Core responsibilities

1. **Execute the Artwork Plan**  
   Ensure post-plan generation realises the current plan rather than improvising a new design.

2. **Preserve planning intent and artistic intent**  
   Keep execution aligned with Artistic Intent and the Artwork Plan throughout authorship.

3. **Coordinate authoring stages**  
   Define how successive subsystems contribute to one coherent progression.

4. **Maintain consistency throughout generation**  
   Prevent competing authored truths, silent plan replacement, and incoherent facet states.

5. **Produce progressively richer authored artwork**  
   Allow the Canonical Artwork Model and Artwork Graph to accumulate authored meaning under ownership rules.

6. **Enforce deterministic execution**  
   Require reproducible authorship progression for the same plan and configuration.

7. **Keep downstream authoring aligned with the Artwork Plan**  
   Make plan obedience an architectural obligation for every authoring subsystem.

8. **Govern controlled refinement loops**  
   Allow evaluation-driven refinement only under ownership, stop conditions, and intent/plan constraints.

9. **Protect publication integrity**  
   Ensure Export Preparation / Export project validated authorship rather than inventing structure during packaging.

### Responsibility boundary in one sentence

Artwork Authoring executes the plan through coordinated subsystems; it does not reinterpret the artwork’s purpose or redesign the blueprint.

---

## Non-Responsibilities

Artwork Authoring must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Observe the source image as a new observational authority | Scene Understanding / Visual Analysis |
| Perform artistic interpretation | Artistic Interpretation |
| Create a new Artwork Plan | Artwork Planning |
| Override quality objectives to force success | Nobody — re-plan or fail/review |
| Modify source / visual evidence | Scene Understanding / Visual Analysis |
| Define region-construction algorithms | Future Region Construction architecture / implementation milestones |
| Define geometry-generation techniques | Geometry Refinement (`Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md`) / implementation milestones |
| Perform Painting Engine responsibilities | Painting Engine / Jeska app |
| Weaken Freehand First to hide authorship defects | Nobody — fix generation |
| Publish without readiness | Quality Validation / Export gate |

Artwork Authoring coordinates execution. Specific algorithmic realisation remains owned by the individual authoring subsystems under this contract.

---

## Relationship to Existing Architecture

### Artwork Planning

| Relationship | Meaning |
|--------------|---------|
| Artwork Planning | Creates the authoritative generation blueprint |
| Artwork Authoring | Executes that blueprint through later subsystems |

Authoring reads the current Artwork Plan as binding.  
It must not create, replace, or casually rewrite the plan.

If the plan cannot be realised under constraints, lawful responses are:

- controlled refinement within plan/intent constraints
- intentional return to Planning / Interpretation under orchestration rules
- fail/review

Silent plan substitution is unlawful.

### Artistic Interpretation

Artistic Intent remains an active constraint during authoring.

Execution may refine geometry and lawful structure; it may not reinterpret what matters artistically unless Artistic Interpretation is intentionally re-run.

### Canonical Artwork Model

Artwork Authoring governs progressive enrichment of authored facets after planning:

- Region Design
- Geometry
- Palette Design realisation
- Paintability Findings
- Label Plan
- Quality Record
- Publication Readiness

Observation and interpretation facets remain upstream truths. Authoring builds upon them; it does not overwrite them for convenience.

### Artwork Graph

Authoring progressively deepens structural, geometric, evaluative, guidance, and publication meaning layers of one Artwork Graph.

It must not fork a parallel “execution graph” that Export prefers over the Canonical Artwork Model’s current graph.

### Artwork Quality Model

Planned quality objectives remain binding during authoring.

| Quality role during authoring | Meaning |
|-------------------------------|---------|
| Guide construction and refinement choices | Subsystems optimise toward planned quality posture |
| Inform evaluation findings | Paintability/quality evidence is first-class |
| Gate publication | Quality Validation judges finished authorship |
| Forbid objective override | Authoring may not redefine the quality bar to force publish |

---

## Inputs and Outputs

### Reads

| Input | Source | Purpose |
|-------|--------|---------|
| Artwork Plan | Artwork Planning | Binding generation blueprint |
| Artistic Intent / Findings | Artistic Interpretation | Binding artistic constraints |
| Supporting observational context | Scene Understanding / Visual Evidence | Evidence construction may consult without rewriting |
| Authoring configuration | Run configuration | Deterministic execution posture |
| Current Canonical Artwork Model / Artwork Graph | Shared authored truth | Progressive enrichment surface |
| Artwork Quality Model | Quality architecture | Binding dimensional targets and trade-off rules |

### Creates / coordinates

Artwork Authoring itself is an execution domain. Concrete facet writes are performed by owning subsystems under the Authoring Contract:

| Progressive authored outcomes | Typical owning subsystem |
|-------------------------------|--------------------------|
| Region Design + initial Geometry + palette realisation | Region Construction |
| Topology / adjacency / hierarchy currency | Region Construction; lawful updates during refinement |
| Paintability Findings | Paintability Evaluation |
| Refined Geometry (+ lawful Region Design updates) | Geometry Refinement |
| Label Plan | Label Planning |
| Quality Record + Publication Readiness | Quality Validation |
| Publication projection inputs / package projection | Export Preparation / Export |

### Validates

- That authoring stages are executing against the current plan rather than a private substitute
- That progressive model/graph state remains coherent under ownership rules
- That refinement loops remain bounded and intent/plan-constrained
- That publication preparation does not invent unvalidated structure
- Deterministic closure expectations for the authoring progression

### Deliberately does not modify

| Forbidden write target | Reason |
|------------------------|--------|
| Source Identity | Owned by Import |
| Visual Evidence / Scene Understanding observational content | Owned by observation stack |
| Artistic Intent / Findings | Owned by Artistic Interpretation |
| Artwork Plan (except via intentional re-planning orchestration) | Owned by Artwork Planning |
| Painting Engine runtime state | Outside generation |
| Consumer save / progress data | Jeska application |

---

## Authoring Lifecycle

Authoring is a controlled evolution of one artwork, not disconnected processing stages.

```
Planned
  → Constructed
  → Evaluated
  → Refined
  → Labelled
  → Validated
  → Publication-prepared / Published
```

### Progressive enrichment

Each authoring subsystem contributes owned meaning while preserving:

1. One Artwork Plan
2. One Artistic Intent
3. One Canonical Artwork Model
4. One Artwork Graph
5. One planned quality posture

New information is added or lawfully updated under ownership. Stages do not restart authorship by inventing independent goals.

### Stage contributions (conceptual)

| Lifecycle movement | Contribution |
|--------------------|--------------|
| Planned → Constructed | Region Construction realises plan as regions, topology, initial geometry, palette realisation |
| Constructed → Evaluated | Paintability Evaluation records painter-facing findings without silent mutation |
| Evaluated → Refined | Geometry Refinement improves form under intent/plan constraints; topology updates only when lawful |
| Refined → Labelled | Label Planning attaches guidance to refined structure |
| Labelled → Validated | Quality Validation judges whole authorship and readiness |
| Validated → Published | Export Preparation / Export projects validated authorship into the ecosystem contract |

### Controlled refinement loops

When evaluation or validation requests further work:

1. Findings/quality records remain explicit in the model
2. Only owning subsystems may mutate owned facets
3. Artistic Intent and Artwork Plan constrain lawful change
4. Stop conditions exist (bounded attempts; irreducible failure → reject/review)
5. Loops never escape into the Painting Engine
6. Re-entry to Planning or Interpretation is intentional orchestration, not silent local taste

### Coherence across evolution

At every authoring step:

- Current facets remain unambiguous
- Dependent stale findings are refreshed by their owners after structural change
- Diagnostic history may exist, but current authored truth is singular
- Export reads only validated current authorship

---

## Authoring Contract

Every future authoring subsystem must follow this contract.

Named participants include (and may be specialised by later milestones):

- Region Construction
- Region Topology (as structural relationship authorship within/alongside construction and lawful refinement)
- Geometry Refinement
- Paintability Evaluation (and any paintability-driven refinement coordination)
- Label Planning
- Quality Validation
- Export Preparation / Export

### Contract obligations

Each authoring subsystem must:

1. **Execute part of the Artwork Plan**  
   Contribute owned outcomes that realise plan constraints — not invent a private design brief.

2. **Preserve Artistic Intent**  
   Refuse changes that abandon interpretive purpose for local convenience.

3. **Write only owned facets**  
   Honour Canonical Artwork Model ownership. No silent cross-domain mutation.

4. **Enrich one Artwork Graph**  
   Update the shared relational truth; do not fork a competing execution graph.

5. **Remain deterministic**  
   Same relevant inputs and configuration produce the same owned outputs.

6. **Record explicit findings when judging**  
   Evaluation domains annotate; they do not secretly rebuild structure.

7. **Respect quality objectives**  
   Optimise toward the Artwork Quality Model under planned posture; do not override the bar to force completion.

8. **Support progressive coherence**  
   Leave the model in a coherent state for the next lawful stage.

9. **Fail closed when contracts cannot be met**  
   Do not emit pretended success that later stages must launder.

10. **Stay independent from the Painting Engine**  
    Never rely on runtime painting compensation.

### Contract prohibitions

Authoring subsystems must not:

- Re-observe the source as a replacement for Visual Evidence
- Re-interpret artistic meaning without intentional Interpretation re-entry
- Create or replace the Artwork Plan locally
- Treat preview/line-art images as authoritative geometry
- Publish unvalidated structure through Export Preparation shortcuts
- Maintain private “fixed” representations that Export prefers over the Canonical Artwork Model

### Subsystem role summary under the contract

| Subsystem | Executes plan by… |
|-----------|-------------------|
| Region Construction | Realising paintable units, topology, initial geometry, palette realisation |
| Region Topology | Keeping adjacency/hierarchy/grouping relationships coherent with authored structure |
| Paintability Evaluation | Judging fairness/readability risk against planned posture |
| Geometry Refinement | Improving painter-facing geometry within intent/plan constraints |
| Label Planning | Preparing guidance layout on refined structure |
| Quality Validation | Judging whole-artwork quality and publication readiness |
| Export Preparation / Export | Projecting validated authorship without reinterpretation |

Future subsystem architecture documents specialise techniques and facet details. They must not weaken this contract.

---

## Determinism

Artwork Authoring guarantees deterministic execution philosophy.

### Determinism rule

The same:

- current Artwork Plan
- current Artistic Intent
- relevant supporting model state
- authoring configuration

must always produce the same authored artwork progression and outcomes under the Authoring Contract.

### What determinism requires

| Requirement | Meaning |
|-------------|---------|
| Stable plan input | Execution does not silently mutate the blueprint |
| Owned deterministic subsystem behaviour | Each stage is reproducible for its inputs |
| Bounded refinement policy | Loops use deterministic stop/repair policy, not random score chasing |
| Singular current truth | No racey competing authored states |
| Explicit configuration identity | Posture differences are configuration-bound, not hidden variation |

### What determinism forbids

- Random structural exploration presented as authority
- Wall-clock or race-dependent authorship
- Non-reviewable “creative drift” during execution
- Unbounded improve-until-better loops
- Painting-time reinterpretation presented as generation determinism

### Determinism across subsystems

Artwork Authoring does not replace subsystem determinism guarantees.

It requires that the **composition** of subsystem executions remain a deterministic plan realisation for the run.

---

## Ownership

### What Artwork Authoring owns

- The execution philosophy for post-plan generation
- The Authoring Contract binding later authoring subsystems
- Coordination rules for progressive enrichment and controlled refinement loops
- Plan-alignment obligations during authorship
- Deterministic execution expectations across the authoring span
- Protection of singular authored truth during execution

### What it contributes

- A coherent bridge from Artwork Plan to authored artwork
- Shared rules that prevent disconnected stage behaviour
- Long-term extensibility surface for new authoring subsystems
- Architectural assurance that execution cannot quietly become reinterpretation
- A maintainable boundary between planning, authoring, validation, and painting

### What it guarantees

See [Guarantees](#guarantees).

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Source admission | Import |
| Visual evidence | Scene Understanding / Visual Analysis |
| Artistic Findings / Intent | Artistic Interpretation |
| Artwork Plan creation | Artwork Planning |
| Specific region-construction methods | Region Construction (`Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md`) |
| Specific geometry techniques | Geometry Refinement (`Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md`) |
| Final quality judgement contents | Quality Validation |
| Package format contract | `EXPORT_FORMAT.md` / Export |
| Painting behaviour | Painting Engine / Jeska app |

Individual subsystems retain facet ownership. Artwork Authoring owns the execution discipline under which those ownerships operate after planning.

---

## Guarantees

Artwork Authoring guarantees:

1. **Plan execution** — Post-plan generation is obligated to realise the current Artwork Plan.
2. **No silent reinterpretation** — Authoring does not replace Artistic Intent or the Artwork Plan.
3. **Singular authored truth** — Progressive enrichment updates one Canonical Artwork Model / Artwork Graph.
4. **Coordinated progression** — Authoring stages contribute under one lifecycle and contract.
5. **Deterministic execution philosophy** — Same plan and configuration yield the same authored progression expectations.
6. **Controlled refinement** — Evaluation-driven changes remain owned, bounded, and intent/plan-constrained.
7. **Quality posture binding** — Planned quality objectives remain constraints during execution.
8. **Publication integrity** — Export Preparation may not invent authoritative structure absent validated authorship.
9. **Painting Engine independence** — Authorship defects are not deferred to runtime compensation.
10. **Extensible stability** — New authoring subsystems can join without changing Artwork Authoring’s role.

---

## Extension Philosophy

Generation Engine 3 will continue to evolve.

Future authoring subsystems should be introducible without changing Artwork Authoring’s role.

### Stable role under evolution

No matter how many authoring subsystems exist, Artwork Authoring remains:

> the execution domain that ensures the Artwork Plan is carried out through coordinated, deterministic, intent-preserving enrichment of one authored artwork.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| New authoring subsystem | Accepts Authoring Contract; owns clear facets; consumes plan/intent |
| Richer topology policies | Under Region Construction / topology ownership, still plan-aligned |
| Additional refinement strategies | Behind Geometry Refinement contracts; bounded and deterministic |
| New evaluative findings classes | Via evaluation domains; annotate rather than secretly mutate |
| Studio-guided authoring overrides | Write through owning subsystems and model ownership; re-validate |
| Replaceable realisation techniques | Swap methods without changing execution philosophy |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| Subsystem that invents a private plan | Breaks single-blueprint execution |
| “Authoring” that re-interprets art freely | Steals Interpretation |
| Side-channel geometry preferred by Export | Forks authored truth |
| Non-deterministic creative execution | Breaks reproducibility |
| Painting Engine completion of unfinished authorship | Violates generation/painting boundary |
| Unbounded optimiser loops as architecture | Violates controlled refinement |

### Configuration vs architecture

Authoring posture may vary with difficulty/collection configuration already captured in the plan.

Architecture must not vary per technique convenience. New capabilities extend subsystems under this execution domain; they do not create parallel authoring pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Region generation algorithms or geometry techniques
- Topology extraction methods
- Paintability metric formulas
- Label placement algorithms
- Swift types or orchestration APIs
- Concrete stop-condition numbers for refinement loops
- UI for authoring inspection
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format

Those belong to later subsystem milestones after this execution architecture is accepted.

---

## Architectural Rules

1. **Artwork Authoring executes the Artwork Plan; it does not create or replace it.**
2. **Authoring is controlled evolution of one authored artwork, not disconnected stage improvisation.**
3. **Every authoring subsystem must follow the Authoring Contract.**
4. **Artistic Intent and the Artwork Plan remain binding constraints throughout execution.**
5. **Authoring never observes, re-interprets, or re-plans as a substitute for upstream domains.**
6. **Progressive enrichment updates one Canonical Artwork Model and one Artwork Graph.**
7. **Deterministic plan + configuration must yield deterministic authored progression.**
8. **Refinement loops are owned, bounded, and intent/plan-constrained.**
9. **Quality objectives may not be overridden to force publication.**
10. **Export Preparation projects validated authorship; it does not invent authoritative structure.**
11. **Artwork Authoring remains completely independent from the Painting Engine.**
12. **Future authoring subsystems extend this domain’s contract; they do not bypass it.**

If a proposed change violates these rules, redesign the change — do not let execution become reinterpretation.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; post-plan domains operate under this execution framework.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Progressive authored truth enriched during authoring.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Relational structure deepened during authoring.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality objectives binding during execution and validation.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Upstream observation; not re-entered as authoring shortcut.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Upstream evidence; supporting context only during authoring.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Upstream structured evidence production.
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Authoritative Artistic Interpretation architecture (Milestone E3.20); Artistic Intent constraints authoring must preserve.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Authoritative Artwork Planning architecture (Milestone E3.21); Artwork Plan that authoring executes.
- `Documentation/IMPORT_ARCHITECTURE.md` — Authoritative Import architecture (Milestone E3.11); Source Identity provenance authoring must not rewrite or re-admit as a shortcut.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model architecture (Milestone E3.12); shared Paintable Region definition authoring subsystems create and enrich.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Authoritative Region Construction architecture (Milestone E3.13); first structural authoring subsystem under this execution domain.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Authoritative Geometry Refinement architecture (Milestone E3.14); improves authored geometry under controlled refinement discipline.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Authoritative Paintability Evaluation architecture (Milestone E3.15); non-mutating paintability evidence under the Authoring Contract.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Authoritative Quality Validation architecture (Milestone E3.16); publication authority under the Authoring Contract.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Authoritative Annotation & Label Planning architecture (Milestone E3.17); creates the Annotation Layer / Label Plan under the Authoring Contract.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Authoritative Publication & Export architecture (Milestone E3.18); final publish step under the Authoring Contract.
- `Documentation/EXPORT_FORMAT.md` — Shared package format contract for validated authorship projection.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for authorship defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
