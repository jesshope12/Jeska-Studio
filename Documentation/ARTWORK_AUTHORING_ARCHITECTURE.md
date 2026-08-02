# Generation Engine 3 – Artwork Authoring Architecture

**Milestone:** E3.22  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Artwork Authoring  
**Last updated:** 2026-08-02

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Artwork Authoring Exists](#why-artwork-authoring-exists)
4. [Design Principles](#design-principles)
5. [Place in the Architecture](#place-in-the-architecture)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
9. [Inputs](#inputs)
10. [Outputs](#outputs)
11. [Ownership](#ownership)
12. [Lifecycle](#lifecycle)
13. [Determinism](#determinism)
14. [Guarantees](#guarantees)
15. [Extension Philosophy](#extension-philosophy)
16. [Non-Goals for This Document](#non-goals-for-this-document)
17. [Architectural Rules](#architectural-rules)
18. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Artwork Authoring** for Generation Engine 3.

It defines how the engine transforms a validated Artwork Plan into a deterministic Artwork Representation ready for downstream execution domains.

Artwork Authoring is the **first execution domain**.

Everything before this domain decides meaning and executable authorship strategy.  
Everything after this domain realises structure, evaluates fairness, refines geometry, annotates, validates, and publishes.

Artwork Authoring answers:

> How should the validated Artwork Plan be realised?

It does **not** answer:

- What matters artistically
- What should be preserved
- What may be simplified
- Where detail belongs
- Region optimisation
- Geometry optimisation
- Paintability optimisation
- Quality validation
- Annotation
- Publication

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms, heuristics, or scoring formulas
- AI models or learning systems
- Concrete encodings for representations or authoring decisions

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — first structural domain that consumes Artwork Representation

---

## Definition

**Artwork Authoring** is the Generation Engine 3 domain that executes a validated Artwork Plan into one coherent Artwork Representation — recording Authoring Decisions, Authoring State, and Authoring Confidence as durable authored execution truth for the Generation Run.

It behaves like an experienced paint-by-number designer receiving a finished authorship blueprint and deciding how that blueprint will be realised as the first authored representation — without reinterpreting the artwork, inventing a new plan, drawing regions, or refining geometry.

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Observation | What is present? | Scene Understanding |
| Structured evidence | What can we confidently observe? | Visual Analysis → Visual Evidence Model |
| Artistic interpretation | What artistic meaning should be derived from the evidence? | Artistic Interpretation |
| Artwork planning | How should this artwork be authored from that intent? | Artwork Planning |
| **Artwork authoring** | **How should the validated Artwork Plan be realised?** | **Artwork Authoring** |
| Region construction | What paintable units first realise that representation? | Region Construction |
| Geometry / paintability / quality / annotation / publication | Later specialised realisation and judgement | Later domains |

Planning decides how authorship should proceed.  
Authoring realises that plan as an authored representation.  
Region Construction and later domains build structural and evaluative truth upon that representation.

### Planning before execution

| Layer | Nature | Domain family |
|-------|--------|---------------|
| Import | Objective admission | Pre-creative |
| Scene Understanding / Visual Analysis | Objective observation and evidence | Pre-creative |
| Artistic Interpretation | First creative judgement | Creative |
| Artwork Planning | Executable authorship blueprint | Planning |
| **Artwork Authoring** | **First authored realisation of the plan** | **Execution** |
| Region Construction and beyond | Structural realisation, evaluation, publication | Post-authoring structural / evaluative |

Artwork Authoring must not re-enter planning, interpretation, or observation. It executes the Artwork Plan; it does not recreate meaning, evidence, or blueprint.

---

## Why Artwork Authoring Exists

If Generation Engine 3 jumps from Artwork Plan to regions without a first execution domain, construction invents private realisation choices:

| Failure without Artwork Authoring | Consequence |
|-----------------------------------|-------------|
| Region Construction invents execution posture locally | Plan becomes optional advice |
| Each later domain makes private realisation choices | Competing authored representations |
| Artwork Plan never becomes an authored execution contract | Plan remains aspirational |
| Authoring decisions remain hidden inside construction | Non-reviewable execution taste |
| Downstream domains lack a stable representation input | Incoherent structural authorship |
| Planning is silently reopened during construction | Pipeline authority collapses |

Artwork Authoring exists so later domains inherit one coherent Artwork Representation — not raw plan alone, and not silent algorithmic taste inside Region Construction.

---

## Design Principles

Artwork Authoring should:

| Principle | Meaning |
|-----------|---------|
| Authoring follows the Artwork Plan | Every Authoring Decision realises the current Artwork Plan; authoring does not invent a competing blueprint |
| Planning cannot be overridden | Authoring may not silently discard, contradict, or rewrite the Artwork Plan for construction convenience |
| Deterministic authoring | Same Artwork Plan, Planning Confidence, provenance, and configuration produce the same Artwork Representation |
| Explainable authoring decisions | Authoring Decisions are explicit, reviewable, and auditable — not hidden taste inside a later stage |
| One Artwork Representation per Generation Run | One current authored representation authority; no sanctioned competing representation side channels |
| Fail closed | Incomplete, incoherent, or plan-violating authoring must not pretend to be ready for Region Construction |
| Ownership before convenience | Authoring writes only what it owns; later domains may not invent private representations to bypass it |
| Prepare downstream execution | Authoring leaves a stable representation contract that Region Construction and later domains can execute against |
| Remain independent from the Painting Engine | Authoring is generation authorship only |

---

## Place in the Architecture

```
Import
    ↓
Scene Understanding
    └── Visual Analysis → Visual Evidence
    ↓
Artistic Interpretation → Artistic Intent / Findings
    ↓
Artwork Planning → Artwork Plan
    ↓
Artwork Authoring   ← this domain
    ↓
Artwork Representation
    ↓
Region Construction
    ├── Paintability Evaluation
    ├── Geometry Refinement
    …
```

### Pipeline role

| Position | Meaning |
|----------|---------|
| After Artwork Planning | Requires current Artwork Plan and Planning Confidence |
| Before Region Construction | Supplies stable Artwork Representation that construction must realise as Paintable Regions |
| Before Geometry Refinement | Representation remains an execution constraint on lawful structural change |
| Before Quality Validation | Provides authored representation posture later judgement uses |
| Before Publication | Does not publish; prepares only the first authored execution truth |

Artwork Authoring is the bridge from executable planning to structural realisation.

---

## Responsibilities

Artwork Authoring owns **how the Artwork Plan is realised as authored representation**.

### Core responsibilities

1. **Execute the Artwork Plan**  
   Convert the validated generation blueprint into reviewable Authoring Decisions that realise the plan.

2. **Produce one coherent Artwork Representation**  
   Consolidate Authoring Decisions into one durable authored representation for the run.

3. **Record Authoring State**  
   Express the authored execution state so downstream domains know what representation is current and ready.

4. **Record Authoring Confidence**  
   Express how strongly the Artwork Representation is supported by available Artwork Plan, Planning Confidence, and configuration.

5. **Preserve Artwork Plan lineage**  
   Keep the Artwork Representation traceable to the Artwork Plan and Planning Confidence that grounded it.

6. **Preserve provenance**  
   Keep authored representation traceable to Source Identity, run / artwork linkage, and configuration.

7. **Prepare downstream execution domains**  
   Provide a stable representation contract that Region Construction and later domains can consume without inventing private execution posture.

8. **Produce deterministic authoring decisions**  
   Emit explicit, reviewable authoring outcomes for the same inputs and configuration.

9. **Enrich authored graph meaning**  
   Attach representation anchors and realisation relationships to the Artwork Graph without creating Paintable Regions or refining geometry.

10. **Constrain later lawful change**  
    Provide a representation that Region Construction, Refinement, Evaluation, and Validation must respect as the first authored execution truth.

### Responsibility boundary in one sentence

Artwork Authoring decides how the Artwork Plan is realised as Artwork Representation; Region Construction decides what Paintable Regions first embody that representation.

---

## Non-Responsibilities

Artwork Authoring must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Reinterpret the artwork / rewrite Artistic Intent | Artistic Interpretation |
| Create or replace an Artwork Plan | Artwork Planning |
| Create Paintable Regions / Region Models | Region Construction |
| Optimise or refine geometry / boundaries | Geometry Refinement |
| Merge or split regions | Region Construction / Geometry Refinement |
| Evaluate paintability of authored shapes | Paintability Evaluation |
| Validate finished artwork quality | Quality Validation |
| Place labels / author annotation | Annotation & Label Planning |
| Publish artwork / write export packages | Publication & Export |
| Re-observe raw source imagery | Scene Understanding / Visual Analysis |
| Consume Observations, Visual Evidence, Artistic Findings, or Artistic Intent as authoring authority | Upstream domains own those; Authoring executes Plan only |
| Compensate inside the Painting Engine | Nobody — fix generation instead |

### Clarifying “realisation” vs “construction”

Artwork Authoring may record Authoring Decisions that realise preservation, simplification, detail, density, and execution posture from the Artwork Plan into an Artwork Representation.

It must not execute those decisions by mutating regions, geometry, realised palette assignments, labels, paintability findings, quality records, or publication readiness.

Creating Paintable Regions remains owned by Region Construction under representation constraints. Geometry ownership remains with Geometry Refinement.

---

## Relationship to Existing Architecture

### Artwork Planning

| Relationship | Meaning |
|--------------|---------|
| Artwork Planning | Creates the authoritative generation blueprint |
| Artwork Authoring | Realises that blueprint as Artwork Representation |

Authoring **reads** the current Artwork Plan and Planning Confidence as binding.  
It must not create, replace, or casually rewrite the plan.

If authoring cannot realise the plan under configuration constraints, it fails closed or requires intentional upstream re-planning / configuration change — it does not silently rewrite the plan.

### Canonical Artwork Model

Artwork Authoring is the **primary writer** of Artwork Representation, Authoring Decisions, Authoring State, and Authoring Confidence as durable authored execution truth for the run.

| Model interaction | Rule |
|-------------------|------|
| Reads | Artwork Plan (including Planning Decisions and Planning Confidence); Source Identity for provenance; generation / authoring configuration |
| Writes | Artwork Representation; Authoring Decisions; Authoring State; Authoring Confidence |
| Enriches | Representation anchors and realisation relationships in the Artwork Graph |
| Must never modify | Artistic Intent, Artwork Plan, Visual Evidence, Source Identity, Region Design, Geometry, Paintability Findings, Label Plan, Quality Record, Publication Readiness |

### Region Construction

| Relationship | Meaning |
|--------------|---------|
| Artwork Authoring | Produces the Artwork Representation that construction realises |
| Region Construction | Creates the first Paintable Regions that embody that representation |

Region Construction **reads** Artwork Representation and Authoring Confidence as the first authored execution inputs.  
Artwork Plan lineage remains binding through the Artwork Representation — Construction does not re-consume the Artwork Plan, Artistic Intent, or evidence as construction authority.  
It must not invent a private competing representation.

### Artwork Quality Model

Planned quality objectives remain binding through authoring as plan lineage.

| Quality interaction | Meaning |
|---------------------|---------|
| Reads planned quality posture through the Artwork Plan | Realises planned fairness / density / fidelity posture into representation |
| Does not write Quality Record or Publication Readiness | Validation remains later |
| Does not renegotiate the quality bar | Authoring may not redefine objectives to force construction readiness |

### Artistic Interpretation / Visual Analysis / Scene Understanding

Interpretation, evidence, and observation are complete before Artwork Planning.

Artwork Authoring does **not** consume Artistic Intent, Artistic Findings, Observations, or Visual Evidence as authoring inputs.  
Those domains grounded the Artwork Plan; Authoring executes the Plan, not upstream meaning or evidence.

Artistic Intent remains durable upstream truth and continues to constrain the run through the Artwork Plan. Authoring preserves that lineage by obeying the plan — not by reopening interpretation.

### Artwork Graph

Artwork Authoring adds:

- Representation anchors
- Realisation relationships expressing how the plan is being authored
- Constraint relationships later structural domains must respect

It does **not** create authored regions, boundaries, or labels.

---

## Inputs

### Accepted inputs

Artwork Authoring accepts only trustworthy execution foundations:

| Input | Meaning |
|-------|---------|
| Artwork Plan | Durable executable generation blueprint for the run, including Planning Decisions |
| Planning Confidence | Explicit certainty / sufficiency of the Artwork Plan |
| Provenance | Source Identity and run / artwork linkage from Import |
| Generation Configuration | Deterministic authoring posture — difficulty, collection, style, size class, and related configuration identity |

### Forbidden inputs

Artwork Authoring must **not** consume:

| Forbidden input | Reason |
|-----------------|--------|
| Raw source imagery | Observation, interpretation, and planning are complete; re-pixel analysis would recreate upstream domains |
| Observations | Observations are pre-evidence Scene Understanding records; Authoring executes Plan only |
| Visual Evidence | Evidence grounded Intent; Intent grounded Plan; Authoring must not re-derive meaning from evidence |
| Artistic Findings | Findings belong to Interpretation; they are not a parallel authoring authority |
| Artistic Intent | Intent remains upstream interpretive truth; the Artwork Plan already realises it for execution |
| Region Models | Regions do not exist yet and would invert the pipeline |
| Geometry | Geometry authorship is later |
| Paintability Findings / Quality Record | Later evaluative artefacts |

Artwork Authoring must not proceed as if successful when the Artwork Plan is absent, incomplete, or Planning Confidence signals that the plan is insufficient for authoring — unless an explicit, reviewable degraded-authoring policy is part of configuration and still deterministic.

---

## Outputs

Artwork Authoring produces architectural concepts — not algorithms, scores, or implementation types.

### Primary outputs

#### Artwork Representation

The durable authored execution representation for the Generation Run.

Authoring Decisions populate and explain the Artwork Representation. There is one representation authority for the run. Decisions do not exist as a competing side channel beside the Representation.

Artwork Representation is the first authored realisation of the Artwork Plan. It is not a Region Model, not geometry, and not a publication package.

#### Authoring Decisions

Structured authoring outcomes that make plan realisation explicit, auditable, and reusable.

Decisions explain how preservation, simplification, detail, density, execution priority, and related plan posture are realised as authored representation — without constructing regions or refining geometry.

#### Authoring State

Explicit authored execution state for the run — what representation is current, coherent, and ready for downstream structural domains.

Authoring State makes progression reviewable. It is not Region Construction lifecycle ownership and not Publication Readiness.

#### Authoring Confidence

Authoring confidence in the Artwork Representation given the available Artwork Plan, Planning Confidence, and configuration.

Authoring Confidence makes uncertainty explicit so Region Construction does not inherit false certainty.

### What these outputs are not

| Outputs are not… | Because… |
|------------------|----------|
| Artwork Plan | Plan remains upstream executable blueprint; Representation realises it |
| Artistic Intent | Intent remains upstream interpretive truth |
| Final regions or boundaries | Region Construction / Geometry Refinement own structural authorship |
| Merge/split executions | Structural mutation is later |
| Realised paint-number assignments on regions | Colour commitment and labelling are later |
| Paintability scores of authored regions | Those require constructed geometry |
| Quality Record or Publication Readiness | Validation and publication remain later |
| Permission to skip Region Construction | Authoring never replaces structural authorship |
| Permission to ignore the Artwork Plan | Representation preserves the Plan; it does not cancel it |

### Output destination

| Output | Destination | Purpose |
|--------|-------------|---------|
| Authoring Decisions | Artwork Representation | Structured plan realisation |
| Artwork Representation | Canonical Artwork Model | Durable authored execution truth for the run |
| Authoring State | Within Artwork Representation / Authoring Decisions | Explicit readiness and progression signalling |
| Authoring Confidence | Within Artwork Representation / Authoring Decisions | Trust and sufficiency signalling for construction readiness |
| Representation anchors / realisation relationships | Artwork Graph | Relational expression of how the plan is being realised |

---

## Ownership

### What Artwork Authoring owns

- Artwork Representation
- Authoring Decisions
- Authoring State
- Authoring Confidence as authoring truth
- Representation anchors and realisation relationships it creates in the Artwork Graph
- Deterministic authoring behaviour for the same Artwork Plan and configuration
- Local coherence validation of its authoring outputs

### What it contributes

- First authored realisation of the Artwork Plan for the run
- Explicit, reviewable Authoring Decisions grounded in plan lineage
- A stable input contract for Region Construction
- Constraints that protect plan obedience during later structural realisation and evaluation
- Explainable authoring rationale for Studio audit and future regression

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Source admission | Import |
| Observations | Scene Understanding |
| Visual Evidence creation | Scene Understanding / Visual Analysis |
| Artistic Findings / Artistic Intent | Artistic Interpretation |
| Artwork Plan / Planning Decisions / Planning Confidence | Artwork Planning |
| Region Model / Region Design | Region Construction |
| Geometry | Geometry Refinement |
| Realised palette assignments as constructed structure | Region Construction |
| Paintability | Paintability Evaluation |
| Quality Validation | Quality Validation |
| Annotation / Label Plan | Annotation & Label Planning |
| Publication | Publication & Export |
| Painting behaviour | Painting Engine / Jeska app |

---

## Lifecycle

### Architectural lifecycle

```
Artwork Plan
        │
        ▼
Artwork Authoring
        │
        ▼
Artwork Representation
        │
        ▼
Region Construction
```

### Lifecycle ownership

| Stage | Artwork Authoring state | Owner of stage meaning |
|-------|-------------------------|------------------------|
| Planned | Eligible once Artwork Plan is current and Planning Confidence allows authoring | Artwork Planning supplies the plan |
| Authored representation | Artwork Representation written; Authoring Decisions current; Authoring State and Authoring Confidence recorded | **Artwork Authoring** |
| Constructed and beyond | Representation remains durable constraint and execution lineage | Region Construction and later domains consume Representation; they do not own it |

### Persistence

Artwork Representation / Authoring Decisions persist throughout the remainder of the authoring run:

```
Artwork Plan / Planning Decisions (durable executable blueprint)
    + Artwork Representation / Authoring Decisions (durable authored realisation)
        → Authored Regions / Geometry / Labels / Quality / Publication
```

Later domains **build upon** the representation. They do not erase it for local convenience.

### Stability for Region Construction

Artwork Authoring completes when:

1. Authoring Decisions are written
2. Artwork Representation is current in the Canonical Artwork Model
3. Authoring State expresses construction-ready representation
4. Authoring Confidence is recorded
5. Representation graph anchors/relationships express that realisation
6. Local representation coherence and plan alignment are validated
7. Region Construction may treat the representation as a stable input

Region Construction must not require Authoring to keep mutating the representation during construction, except via an intentional re-authoring pass.

### Re-authoring

Intentional re-authoring:

- Produces new current Authoring Decisions / Artwork Representation
- Invalidates dependent facets (regions, geometry, labels, quality, readiness; and palette realisation as needed) under Canonical Artwork Model rules
- Does not rewrite the Artwork Plan unless Planning is also intentionally re-run

### Invalidation from upstream

If Artwork Planning is intentionally re-run, prior Artwork Representation becomes invalidated until Artwork Authoring runs again against the new Artwork Plan.

---

## Determinism

Artwork Authoring must be deterministic.

### Determinism rule

The same:

- current Artwork Plan / Planning Decisions
- Planning Confidence
- Source Identity provenance linkage
- generation / authoring configuration

must always produce the same Authoring Decisions and Artwork Representation.

### What determinism forbids

| Forbidden dependency | Why |
|----------------------|-----|
| Random representation exploration as authority | Non-reproducible artworks |
| Wall-clock or race-sensitive outcomes | Unstable runs |
| Hidden per-run subjective variation | Breaks audit and regression |
| Silent re-authoring mid-pipeline | Downstream domains lose a stable contract |
| Re-deriving representation from raw pixels, Visual Evidence, or Artistic Intent | Bypasses Artwork Plan authority |
| Non-reviewable optimiser loops as representation authority | Representation cannot be replayed |

### Determinism under configuration

Different difficulty, collection, style, abstraction, or genre postures may yield different representations for the same Artwork Plan.

That is still deterministic if posture is part of the run configuration identity.

Architecture must not vary; posture may.

---

## Guarantees

Artwork Authoring guarantees:

1. **Determinism** — Same Artwork Plan, Planning Confidence, provenance, and configuration produce the same Artwork Representation.
2. **Plan grounding** — Authoring Decisions are judgements about current Artwork Plan, not a silent second planning store.
3. **Plan preservation** — The representation realises the Artwork Plan; it does not silently contradict or discard it.
4. **Explicit representation** — Authored realisation is durable and reviewable in the Canonical Artwork Model.
5. **Non-construction** — Authoring does not create regions, refine geometry, assign realised paint numbers, evaluate paintability, validate quality, annotate, or publish artwork.
6. **Single authoritative representation** — One current Artwork Representation per Generation Run.
7. **Construction readiness signalling** — Incomplete/incoherent authoring does not pretend to be a stable Region Construction input.
8. **Downstream constraint value** — Current representation remains the lawful first authored execution truth for construction, refinement, and later judgement.
9. **No plan destruction** — Authoring never replaces or silently rewrites the Artwork Plan.
10. **Painting Engine independence** — No dependency on runtime painting compensation.

---

## Extension Philosophy

Future authoring capabilities will evolve.

The architecture must allow deeper realisation strategy without changing Artwork Authoring’s core responsibilities.

### Stable role under evolution

No matter how sophisticated authoring becomes, Artwork Authoring remains:

> the domain that determines how a validated Artwork Plan should be realised as a deterministic Artwork Representation — without reinterpreting the artwork, creating regions, or generating geometry.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Difficulty-aware authoring | Configuration-bound realisation posture; same domain role and ownership |
| Style-aware authoring | Configuration-bound bias over the same Artwork Plan |
| Adaptive authoring | Deepen Authoring Decisions under configuration; still one Representation authority |
| Collection consistency | Shared posture across runs; still one Representation authority per Generation Run |
| Future execution strategies | Deepen Authoring Decisions / Authoring State inside the Representation |
| Human-in-the-loop authoring overrides in Studio | Write through Representation ownership; remain explicit and determinate after apply |
| Replaceable authoring strategies | Swap techniques behind stable Representation / Authoring Decision contracts |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Authoring” that emits regions or boundaries | Steals construction |
| Authoring that executes merges/splits | Steals structural authorship |
| Authoring that rewrites the Artwork Plan | Destroys plan/author boundary |
| Authoring that re-reads raw pixels, Visual Evidence, or Artistic Intent as authority | Bypasses Artwork Plan |
| Non-deterministic creative variation as authority | Breaks replay and quality regression |
| Runtime re-authoring inside Painting Engine | Violates generation/painting boundary |
| Side-channel representation used by Export while Representation says otherwise | Creates competing authorship truth |
| Parallel authoring pipelines per technique | Fragments one-run representation authority |

### Configuration vs architecture

Authoring posture may vary by style, abstraction, genre, difficulty, or collection configuration.

Architecture must not vary per technique convenience. New capabilities extend Authoring Decisions / Representation under this domain; they do not create parallel authoring pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Algorithms or heuristics for realisation, density execution, or representation scoring
- AI models or training regimes
- Numerical weights or scoring equations
- Swift types or storage schemas
- Thresholds for “enough authoring”
- UI for representation visualisation or override tooling
- Region Construction internals beyond consumption of stable representation
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format

Those belong to later milestones after this architecture is accepted.

---

## Architectural Rules

1. **Artwork Authoring is the bridge from Artwork Plan to authored realisation — it does not reinterpret the artwork.**
2. **Artwork Authoring determines how the Artwork Plan will be realised — not what is artistically important, not the plan itself, and not the final geometry of what is created.**
3. **Authoring accepts Artwork Plan, Planning Confidence, Provenance, and Generation Configuration; it does not consume raw imagery, Observations, Visual Evidence, Artistic Findings, or Artistic Intent.**
4. **Region Construction, not Artwork Authoring, owns Paintable Region creation.**
5. **Artwork Planning, not Artwork Authoring, owns the Artwork Plan.**
6. **Artistic Interpretation, not Artwork Authoring, owns Artistic Findings and Artistic Intent.**
7. **Artwork Authoring never creates regions, refines geometry, evaluates paintability, validates quality, places labels, or publishes artwork.**
8. **Artwork Authoring never overrides or silently rewrites the Artwork Plan.**
9. **Artwork Representation, Authoring Decisions, Authoring State, and Authoring Confidence are explicit, durable, and reusable by later domains.**
10. **There is one current Artwork Representation per Generation Run.**
11. **The same Artwork Plan and configuration always produce the same authoring outcomes.**
12. **The representation constrains lawful later change; convenience may not silently discard it.**
13. **Realisation may be recorded; structural or colour execution may not occur here.**
14. **Artwork Authoring remains completely independent from the Painting Engine.**
15. **Extensions deepen realisation strategy without changing the domain’s core responsibilities.**
16. **If a feature requires reinterpretation, re-planning, geometry authorship, realised palette commitment, labelling, quality scoring, or publication, it does not belong in Artwork Authoring.**

If a proposed change violates these rules, redesign the change — do not collapse authoring into planning, interpretation, observation, or construction.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Artwork Authoring domain summary defers to this document for role definition.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Progressive authored truth; Artwork Representation / Authoring Decisions become durable execution meaning after planning.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Representation anchors and realisation relationships.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Planned quality posture that remains binding through plan lineage during authoring.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Authoritative Artwork Planning architecture (Milestone E3.21); produces Artwork Plan that authoring realises.
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Upstream Artistic Intent; preserved through the Artwork Plan, not re-consumed by authoring.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Upstream structured evidence production; completed before interpretation, planning, and authoring.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Upstream evidence vocabulary; not an Authoring input.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Upstream observation domain; not an Authoring input.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Authoritative Region Construction architecture (Milestone E3.23); consumes Artwork Representation as the first structural realisation domain.
- `Documentation/GENERATION_ENGINE_3_IMPLEMENTATION_ROADMAP.md` — Implementation sequencing; Artwork Authoring follows Artwork Planning.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; representation is generation-internal unless a future format opts in.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for generation defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
