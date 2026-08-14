# Generation Engine 3 – Region Construction Architecture

**Milestone:** E3.23  
**Version:** 2.0.0  
**Status:** Authoritative Architecture — Region Construction  
**Last updated:** 2026-08-02

This document supersedes the Milestone E3.13 Region Construction boundaries where they conflict — especially input authority, ownership of Geometry, and separation from Artwork Authoring.

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Region Construction Exists](#why-region-construction-exists)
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

This document is the authoritative architectural definition of **Region Construction** for Generation Engine 3.

It defines how the engine transforms an Artwork Representation into a deterministic Region Model ready for Geometry Refinement and later evaluative domains.

Region Construction is the **first structural authorship domain**.

Everything before this domain decides meaning, planning, and authored execution posture.  
Everything after this domain refines geometry, evaluates fairness, annotates, validates, and publishes.

Region Construction answers:

> How should the authored Artwork Representation become paintable regions?

It does **not** answer:

- What matters artistically
- What should be preserved
- How artwork should be authored
- Geometry optimisation
- Paintability optimisation
- Quality validation
- Annotation
- Publication

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms, heuristics, or scoring formulas
- AI models or learning systems
- Concrete encodings for regions, boundaries, or construction decisions

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — shared Paintable Region definition Region Construction creates under
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — next structural domain that consumes the Region Model

---

## Definition

**Region Construction** is the Generation Engine 3 domain that executes an Artwork Representation into one coherent Region Model — recording Region Construction Decisions, Region Construction State, and Region Construction Confidence as durable structural authorship truth for the Generation Run.

It behaves like an experienced paint-by-number designer receiving a finished authored representation and deciding how that representation becomes the first set of Paintable Regions — without reinterpreting the artwork, inventing a new plan, reopening authoring, optimising geometry, or evaluating paintability.

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Observation | What is present? | Scene Understanding |
| Structured evidence | What can we confidently observe? | Visual Analysis → Visual Evidence Model |
| Artistic interpretation | What artistic meaning should be derived from the evidence? | Artistic Interpretation |
| Artwork planning | How should this artwork be authored from that intent? | Artwork Planning |
| Artwork authoring | How should the validated Artwork Plan be realised? | Artwork Authoring |
| **Region construction** | **How should the authored Artwork Representation become paintable regions?** | **Region Construction** |
| Geometry refinement | How is painter-facing form improved later? | Geometry Refinement |
| Paintability / quality / annotation / publication | Later specialised judgement and projection | Later domains |

Artwork Authoring decides how the Artwork Plan is realised as Artwork Representation.  
Region Construction executes that representation as the first Region Model.  
Geometry Refinement and later domains enrich and judge structural form upon that Region Model.

### Authoring before construction

| Layer | Nature | Domain family |
|-------|--------|---------------|
| Import | Objective admission | Pre-creative |
| Scene Understanding / Visual Analysis | Objective observation and evidence | Pre-creative |
| Artistic Interpretation | First creative judgement | Creative |
| Artwork Planning | Executable authorship blueprint | Planning |
| Artwork Authoring | First authored realisation of the plan | Execution |
| **Region Construction** | **First structural realisation of the representation** | **Structural authorship** |
| Geometry Refinement and beyond | Geometric enrichment, evaluation, publication | Post-construction |

Region Construction must not re-enter authoring, planning, interpretation, or observation. It executes the Artwork Representation; it does not recreate meaning, evidence, blueprint, or authored representation.

---

## Why Region Construction Exists

If Generation Engine 3 jumps from Artwork Representation to geometry optimisation or evaluation without a first structural domain, later domains invent private region sets:

| Failure without Region Construction | Consequence |
|-------------------------------------|-------------|
| Geometry Refinement invents regions locally | Representation becomes optional advice |
| Each later domain makes private region choices | Competing structural truths |
| Artwork Representation never becomes structural authorship | Representation remains aspirational |
| Construction decisions remain hidden inside refinement | Non-reviewable structural taste |
| Downstream domains lack a stable Region Model | Incoherent geometry, paintability, and labelling |
| Authoring or planning is silently reopened during construction | Pipeline authority collapses |
| Segmentation residue is promoted to Paintable Regions | Artist-first authorship collapses |

Region Construction exists so later domains inherit one coherent Region Model — not raw representation alone, and not silent algorithmic taste inside Geometry Refinement or Paintability Evaluation.

---

## Design Principles

Region Construction should:

| Principle | Meaning |
|-----------|---------|
| Construction follows the Artwork Representation | Every Region Construction Decision realises the current Artwork Representation; construction does not invent a competing representation |
| Authoring cannot be overridden | Construction may not silently discard, contradict, or rewrite the Artwork Representation for structural convenience |
| Deterministic construction | Same Artwork Representation, Authoring Confidence, provenance, and configuration produce the same Region Model |
| Explainable construction decisions | Region Construction Decisions are explicit, reviewable, and auditable — not hidden taste inside a later stage |
| One Region Model per Generation Run | One current structural region authority; no sanctioned competing region side channels |
| Fail closed | Incomplete, incoherent, or representation-violating construction must not pretend to be ready for Geometry Refinement |
| Ownership before convenience | Construction writes only what it owns; later domains may not invent private region sets to bypass it |
| Author regions rather than segment | Create intentional Paintable Regions; do not elevate image partitions to authorship |
| Prepare Geometry Refinement | Construction leaves a stable Region Model that Geometry Refinement can enrich without inventing missing region authorship |
| Remain independent from the Painting Engine | Construction is generation authorship only |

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
Artwork Authoring → Artwork Representation
    ↓
Region Construction   ← this domain
    ↓
Region Model
    ↓
Geometry Refinement
    ├── Paintability Evaluation
    …
```

### Pipeline role

| Position | Meaning |
|----------|---------|
| After Artwork Authoring | Requires current Artwork Representation and Authoring Confidence |
| Before Geometry Refinement | Supplies stable Region Model that refinement must respect |
| Before Paintability Evaluation | Provides Paintable Regions later fairness judgement evaluates |
| Before Quality Validation | Provides structural authorship later judgement uses |
| Before Publication | Does not publish; prepares only the first structural region truth |

Region Construction is the bridge from authored representation to structural realisation.

---

## Responsibilities

Region Construction owns **how the Artwork Representation becomes the first Region Model**.

### Core responsibilities

1. **Execute the Artwork Representation**  
   Convert the authored execution representation into reviewable Region Construction Decisions that realise it as Paintable Regions.

2. **Produce the first Region Model**  
   Consolidate construction into one durable Region Model for the run — Paintable Region identities, structural relationships, and realised palette assignments under the shared Region Model definition.

3. **Record Region Construction State**  
   Express the constructed structural state so downstream domains know what Region Model is current and ready.

4. **Record Region Construction Confidence**  
   Express how strongly the Region Model is supported by available Artwork Representation, Authoring Confidence, and configuration.

5. **Preserve Artwork Representation lineage**  
   Keep the Region Model traceable to the Artwork Representation and Authoring Confidence that grounded it.

6. **Preserve provenance**  
   Keep constructed regions traceable to Source Identity, run / artwork linkage, and configuration.

7. **Produce deterministic Region Construction Decisions**  
   Emit explicit, reviewable construction outcomes for the same inputs and configuration.

8. **Prepare Geometry Refinement**  
   Provide a stable Region Model contract that Geometry Refinement can consume without inventing private region identity or competing structural foundations.

9. **Enrich authored graph structure**  
   Create the structural heart of the Artwork Graph — Region nodes, adjacency, hierarchy/grouping, boundary participation, and realised palette assignment relationships — without absorbing Geometry Refinement ownership.

10. **Constrain later lawful change**  
    Provide a Region Model that Geometry Refinement, Paintability Evaluation, Annotation, Validation, and Publication must respect as the first structural authorship truth.

### Responsibility boundary in one sentence

Region Construction decides how the Artwork Representation becomes Paintable Regions; Geometry Refinement decides how painter-facing geometry is improved upon that Region Model.

---

## Non-Responsibilities

Region Construction must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Reinterpret Artistic Intent / rewrite Artistic Findings | Artistic Interpretation |
| Create or replace an Artwork Plan | Artwork Planning |
| Perform Artwork Authoring / rewrite Artwork Representation | Artwork Authoring |
| Optimise or refine geometry / boundaries as refinement policy | Geometry Refinement |
| Evaluate paintability of constructed shapes | Paintability Evaluation |
| Validate finished artwork quality | Quality Validation |
| Place labels / author annotation | Annotation & Label Planning |
| Publish artwork / write export packages | Publication & Export |
| Re-observe raw source imagery | Scene Understanding / Visual Analysis |
| Consume Observations, Visual Evidence, Artistic Findings, Artistic Intent, or Artwork Plan as construction authority | Upstream domains own those; Construction executes Artwork Representation only |
| Compensate inside the Painting Engine | Nobody — fix generation instead |

### Clarifying “construction” vs “geometry refinement”

Region Construction may establish the first Paintable Regions and their structural relationships so that Geometry Refinement has a coherent Region Model to improve.

It must not absorb Geometry Refinement by treating construction as an optimisation loop, merge/split repair engine, or final painter-facing geometry authority.

Geometry ownership belongs to Geometry Refinement.  
Region Construction prepares that domain; it does not replace it.

---

## Relationship to Existing Architecture

### Artwork Authoring

| Relationship | Meaning |
|--------------|---------|
| Artwork Authoring | Creates the authoritative Artwork Representation |
| Region Construction | Executes that representation as the first Region Model |

Region Construction **reads** the current Artwork Representation and Authoring Confidence as binding.  
It must not create, replace, or casually rewrite the representation.

If construction cannot realise the representation under configuration constraints, it fails closed or requires intentional upstream re-authoring / configuration change — it does not silently rewrite the representation, re-open planning, or invent a private construction contract.

### Region Model

`Documentation/REGION_MODEL_ARCHITECTURE.md` defines what a Paintable Region is.

Region Construction is the primary domain that **creates** entities conforming to that shared definition.

| Region Model concern | Construction role |
|----------------------|-------------------|
| Region identity | Mints and establishes stable identities for the run |
| Region contents | Writes structural region meaning required for the Constructed foundation |
| Region relationships | Initialises graph relationships among regions and boundary participation |
| Region lifecycle | Moves authored representation into the Constructed stage |

Construction must not invent a private region definition that diverges from the Region Model architecture.

### Canonical Artwork Model

Region Construction is the **primary writer** of Region Design / Region Model content, Region Construction Decisions, Region Construction State, and Region Construction Confidence as durable structural authorship truth for the run.

| Model interaction | Rule |
|-------------------|------|
| Reads | Artwork Representation (including Authoring Decisions and Authoring Confidence); Source Identity for provenance; generation / construction configuration |
| Writes | Region Model / Region Design; Region Construction Decisions; Region Construction State; Region Construction Confidence; realised palette assignments under representation lineage |
| Enriches | Structural heart of the Artwork Graph — regions, relationships, boundary participation, realised palette links |
| Must never modify | Artwork Representation, Artwork Plan, Artistic Intent, Visual Evidence, Source Identity, Geometry (owned by Geometry Refinement), Paintability Findings, Label Plan, Quality Record, Publication Readiness |

### Geometry Refinement

| Relationship | Meaning |
|--------------|---------|
| Region Construction | Produces the Region Model that refinement improves upon |
| Geometry Refinement | Owns Geometry and improves painter-facing form under representation / construction lineage |

Geometry Refinement **reads** the Region Model as the first structural foundation.  
It must not invent a private competing region set to bypass construction.

### Artwork Graph

Region Construction creates the structural heart of the Artwork Graph:

- Region nodes
- Layer membership where authored
- Parent–child hierarchy and object grouping
- Adjacency relationships
- Boundary participation meaning
- Realised palette assignment relationships
- Traceability links from Artwork Representation / construction decisions where useful

It must enrich the one current graph. It must not fork a competing construction graph.

### Artwork Quality Model

Construction does not score finished artwork.

It does construct toward planned quality posture preserved through Artwork Representation lineage:

- intentional Paintable Regions
- readable structural units
- representation-faithful density and grouping posture
- a foundation Geometry Refinement and later judgement can improve honestly

Quality Validation later judges the result. Construction’s obligation is to leave a coherent Region Model, not to emit Quality Record contents.

### Artwork Planning / Artistic Interpretation / Visual Analysis / Scene Understanding

Planning, interpretation, evidence, and observation are complete before Artwork Authoring.

Region Construction does **not** consume Artwork Plan, Artistic Intent, Artistic Findings, Observations, or Visual Evidence as construction inputs.  
Those domains grounded the Artwork Plan; Authoring realised the Plan as Artwork Representation; Construction executes the Representation.

Artistic Intent, Artwork Plan, and planned quality posture remain durable upstream truth and continue to constrain the run through Artwork Representation lineage. Construction preserves that lineage by obeying the representation — not by reopening upstream domains.

---

## Inputs

### Accepted inputs

Region Construction accepts only trustworthy structural foundations:

| Input | Meaning |
|-------|---------|
| Artwork Representation | Durable authored execution representation for the run, including Authoring Decisions |
| Authoring Confidence | Explicit certainty / sufficiency of the Artwork Representation |
| Provenance | Source Identity and run / artwork linkage from Import |
| Generation Configuration | Deterministic construction posture — difficulty, collection, style, size class, and related configuration identity |

### Forbidden inputs

Region Construction must **not** consume:

| Forbidden input | Reason |
|-----------------|--------|
| Raw source imagery | Observation, interpretation, planning, and authoring are complete; re-pixel analysis would recreate upstream domains |
| Observations | Observations are pre-evidence Scene Understanding records; Construction executes Representation only |
| Visual Evidence | Evidence grounded Intent; Intent grounded Plan; Plan grounded Representation; Construction must not re-derive meaning from evidence |
| Artistic Findings | Findings belong to Interpretation; they are not a parallel construction authority |
| Artistic Intent | Intent remains upstream interpretive truth; the Artwork Representation already realises plan-level execution of that intent |
| Artwork Plan | Plan remains upstream executable blueprint; Artwork Representation already realises it for construction |
| Geometry | Geometry authorship is owned by Geometry Refinement |
| Paintability Findings / Quality Record | Later evaluative artefacts |

Region Construction must not proceed as if successful when the Artwork Representation is absent, incomplete, or Authoring Confidence signals that the representation is insufficient for construction — unless an explicit, reviewable degraded-construction policy is part of configuration and still deterministic.

---

## Outputs

Region Construction produces architectural concepts — not algorithms, scores, or implementation types.

### Primary outputs

#### Region Model

The durable first structural authorship of Paintable Regions for the Generation Run.

Region Construction Decisions populate and explain the Region Model. There is one Region Model authority for the run. Decisions do not exist as a competing side channel beside the Region Model.

The Region Model is the first structural realisation of the Artwork Representation. It is not Artwork Representation, not Geometry ownership, and not a publication package.

Paintable Regions conform to `Documentation/REGION_MODEL_ARCHITECTURE.md`.

#### Region Construction Decisions

Structured construction outcomes that make representation execution explicit, auditable, and reusable.

Decisions explain how Artwork Representation posture is realised as Paintable Regions, structural relationships, and realised palette assignments — without absorbing Geometry Refinement, paintability evaluation, or publication.

#### Region Construction State

Explicit constructed structural state for the run — what Region Model is current, coherent, and ready for Geometry Refinement and later domains.

Region Construction State makes progression reviewable. It is not Geometry ownership, not Paintability Findings, and not Publication Readiness.

#### Region Construction Confidence

Construction confidence in the Region Model given the available Artwork Representation, Authoring Confidence, and configuration.

Region Construction Confidence makes uncertainty explicit so Geometry Refinement and later judgement do not inherit false certainty.

### What these outputs are not

| Outputs are not… | Because… |
|------------------|----------|
| Artwork Representation | Representation remains upstream authored execution truth; Region Model realises it |
| Artwork Plan | Plan remains upstream executable blueprint |
| Artistic Intent | Intent remains upstream interpretive truth |
| Geometry ownership / refined geometry | Geometry Refinement owns Geometry |
| Paintability scores of constructed regions | Those require evaluation of constructed form |
| Quality Record or Publication Readiness | Validation and publication remain later |
| Labels / annotation | Annotation & Label Planning remain later |
| Permission to skip Geometry Refinement | Construction never replaces geometry ownership |
| Permission to ignore the Artwork Representation | Region Model preserves the Representation; it does not cancel it |

### Output destination

| Output | Destination | Purpose |
|--------|-------------|---------|
| Region Construction Decisions | Region Model | Structured representation execution |
| Region Model / Region Design | Canonical Artwork Model | Durable structural authorship for the run |
| Region Construction State | Within Region Model / Construction Decisions | Explicit readiness and progression signalling |
| Region Construction Confidence | Within Region Model / Construction Decisions | Trust and sufficiency signalling for refinement readiness |
| Region / relationship / palette realisation structure | Artwork Graph | Relational expression of constructed Paintable Regions |

---

## Ownership

### What Region Construction owns

- Region Model / Region Design as constructed structural truth
- Region Construction Decisions
- Region Construction State
- Region Construction Confidence as construction truth
- Structural heart relationships it creates in the Artwork Graph
- Realised palette assignments as constructed structure under representation lineage
- Deterministic construction behaviour for the same Artwork Representation and configuration
- Local coherence validation of its construction outputs

### What it contributes

- First structural realisation of the Artwork Representation for the run
- Explicit, reviewable Region Construction Decisions grounded in representation lineage
- A stable input contract for Geometry Refinement
- Constraints that protect representation obedience during later geometric enrichment and evaluation
- Explainable construction rationale for Studio audit and future regression

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Source admission | Import |
| Observations | Scene Understanding |
| Visual Evidence creation | Scene Understanding / Visual Analysis |
| Artistic Findings / Artistic Intent | Artistic Interpretation |
| Artwork Plan / Planning Decisions / Planning Confidence | Artwork Planning |
| Artwork Representation / Authoring Decisions / Authoring Confidence | Artwork Authoring |
| Region Model definition | `REGION_MODEL_ARCHITECTURE.md` |
| Geometry | Geometry Refinement |
| Paintability | Paintability Evaluation |
| Quality Validation | Quality Validation |
| Annotation / Label Plan | Annotation & Label Planning |
| Publication | Publication & Export |
| Painting behaviour | Painting Engine / Jeska app |

---

## Lifecycle

### Architectural lifecycle

```
Artwork Representation
        │
        ▼
Region Construction
        │
        ▼
Region Model
        │
        ▼
Geometry Refinement
```

### Lifecycle ownership

| Stage | Region Construction state | Owner of stage meaning |
|-------|---------------------------|------------------------|
| Authored representation | Eligible once Artwork Representation is current and Authoring Confidence allows construction | Artwork Authoring supplies the representation |
| Constructed | Region Model written; Region Construction Decisions current; Region Construction State and Confidence recorded | **Region Construction** |
| Refined and beyond | Region Model remains durable constraint and structural lineage | Geometry Refinement and later domains consume Region Model; they do not own its creation |

### Persistence

Region Model / Region Construction Decisions persist throughout the remainder of the authoring run:

```
Artwork Representation / Authoring Decisions (durable authored realisation)
    + Region Model / Region Construction Decisions (durable structural realisation)
        → Geometry / Paintability / Labels / Quality / Publication
```

Later domains **build upon** the Region Model. They do not erase it for local convenience.

### Stability for Geometry Refinement

Region Construction completes when:

1. Region Construction Decisions are written
2. Region Model / Region Design is current in the Canonical Artwork Model
3. Region Construction State expresses refinement-ready structural authorship
4. Region Construction Confidence is recorded
5. Graph structural heart expresses constructed Paintable Regions and relationships
6. Local Region Model coherence and representation alignment are validated
7. Geometry Refinement may treat the Region Model as a stable input

Geometry Refinement must not require Construction to keep mutating the Region Model during refinement, except via an intentional re-construction pass under orchestration rules.

### Re-construction

Intentional re-construction:

- Produces new current Region Construction Decisions / Region Model
- Invalidates dependent facets (geometry, paintability findings, labels, quality, readiness; and palette realisation as needed) under Canonical Artwork Model rules
- Does not rewrite the Artwork Representation unless Artwork Authoring is also intentionally re-run

### Invalidation from upstream

If Artwork Authoring is intentionally re-run, prior Region Model becomes invalidated until Region Construction runs again against the new Artwork Representation.

---

## Determinism

Region Construction must be deterministic.

### Determinism rule

The same:

- current Artwork Representation / Authoring Decisions
- Authoring Confidence
- Source Identity provenance linkage
- generation / construction configuration

must always produce the same Region Construction Decisions and Region Model.

### What determinism forbids

| Forbidden dependency | Why |
|----------------------|-----|
| Random region exploration as authority | Non-reproducible artworks |
| Wall-clock or race-sensitive outcomes | Unstable runs |
| Hidden per-run subjective variation | Breaks audit and regression |
| Silent re-construction mid-pipeline | Downstream domains lose a stable contract |
| Re-deriving regions from raw pixels, Visual Evidence, Artistic Intent, or Artwork Plan | Bypasses Artwork Representation authority |
| Non-reviewable optimiser loops as region authority | Region Model cannot be replayed |

### Determinism under configuration

Different difficulty, collection, style, abstraction, or genre postures may yield different Region Models for the same Artwork Representation.

That is still deterministic if posture is part of the run configuration identity.

Architecture must not vary; posture may.

---

## Guarantees

Region Construction guarantees:

1. **Determinism** — Same Artwork Representation, Authoring Confidence, provenance, and configuration produce the same Region Model.
2. **Representation grounding** — Region Construction Decisions are judgements about current Artwork Representation, not a silent second authoring or planning store.
3. **Representation preservation** — The Region Model realises the Artwork Representation; it does not silently contradict or discard it.
4. **Explicit Region Model** — Constructed structural authorship is durable and reviewable in the Canonical Artwork Model.
5. **Non-geometry-ownership** — Construction does not own Geometry, absorb Geometry Refinement, evaluate paintability, validate quality, annotate, or publish artwork.
6. **Single authoritative Region Model** — One current Region Model per Generation Run.
7. **Refinement readiness signalling** — Incomplete/incoherent construction does not pretend to be a stable Geometry Refinement input.
8. **Downstream constraint value** — Current Region Model remains the lawful first structural authorship truth for geometry, evaluation, annotation, and later judgement.
9. **No representation destruction** — Construction never replaces or silently rewrites the Artwork Representation.
10. **Painting Engine independence** — No dependency on runtime painting compensation.

---

## Extension Philosophy

Future Region Construction capabilities will evolve.

The architecture must allow deeper construction strategy without changing Region Construction’s core responsibilities.

### Stable role under evolution

No matter how sophisticated construction becomes, Region Construction remains:

> the domain that determines how an authored Artwork Representation should become a deterministic Region Model — without reinterpreting the artwork, rewriting authoring, owning Geometry, or evaluating paintability.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Adaptive construction | Deepen Region Construction Decisions under configuration; still one Region Model authority |
| Difficulty-aware construction | Configuration-bound construction posture; same domain role and ownership |
| Style-aware construction | Configuration-bound bias over the same Artwork Representation |
| Collection consistency | Shared posture across runs; still one Region Model authority per Generation Run |
| Future execution strategies | Deepen Region Construction Decisions / State inside the Region Model |
| Human-in-the-loop construction overrides in Studio | Write through Region Model ownership; remain explicit and determinate after apply |
| Replaceable construction strategies | Swap techniques behind stable Region Model / Construction Decision contracts |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Construction” that is only raw segmentation | Violates author-rather-than-segment philosophy |
| Construction that owns or absorbs Geometry Refinement | Steals geometry ownership |
| Construction that evaluates paintability as authority | Steals evaluation |
| Construction that rewrites Artwork Representation or Artwork Plan | Destroys authoring / planning boundaries |
| Construction that re-reads raw pixels, Visual Evidence, Artistic Intent, or Artwork Plan as authority | Bypasses Artwork Representation |
| Non-deterministic creative variation as authority | Breaks replay and quality regression |
| Runtime re-construction inside Painting Engine | Violates generation/painting boundary |
| Side-channel region set used by Export while Region Model says otherwise | Creates competing authorship truth |
| Parallel construction pipelines per technique | Fragments one-run Region Model authority |

### Configuration vs architecture

Construction posture may vary by style, abstraction, genre, difficulty, or collection configuration.

Architecture must not vary per technique convenience. New capabilities extend Region Construction Decisions / Region Model under this domain; they do not create parallel construction pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Algorithms or heuristics for region creation, topology scoring, or construction fitness
- AI models or training regimes
- Numerical weights or scoring equations
- Swift types or storage schemas
- Thresholds for “enough construction”
- UI for region visualisation or override tooling
- Geometry Refinement internals beyond consumption of a stable Region Model
- Paintability, quality, annotation, or publication internals
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format

Those belong to later milestones after this architecture is accepted.

---

## Architectural Rules

1. **Region Construction is the bridge from Artwork Representation to structural realisation — it does not reinterpret the artwork.**
2. **Region Construction determines how the Artwork Representation becomes paintable regions — not what is artistically important, not the plan, not authoring, and not geometry ownership.**
3. **Construction accepts Artwork Representation, Authoring Confidence, Provenance, and Generation Configuration; it does not consume raw imagery, Observations, Visual Evidence, Artistic Findings, Artistic Intent, or Artwork Plan.**
4. **Geometry Refinement, not Region Construction, owns Geometry.**
5. **Artwork Authoring, not Region Construction, owns Artwork Representation.**
6. **Artwork Planning, not Region Construction, owns the Artwork Plan.**
7. **Artistic Interpretation, not Region Construction, owns Artistic Findings and Artistic Intent.**
8. **Region Construction never optimises geometry, evaluates paintability, validates quality, places labels, or publishes artwork.**
9. **Region Construction never overrides or silently rewrites the Artwork Representation.**
10. **Region Model, Region Construction Decisions, Region Construction State, and Region Construction Confidence are explicit, durable, and reusable by later domains.**
11. **There is one current Region Model per Generation Run.**
12. **The same Artwork Representation and configuration always produce the same construction outcomes.**
13. **The Region Model constrains lawful later change; convenience may not silently discard it.**
14. **Construction may establish Paintable Regions; Geometry ownership and refinement may not occur here.**
15. **Region Construction remains completely independent from the Painting Engine.**
16. **Extensions deepen construction strategy without changing the domain’s core responsibilities.**
17. **If a feature requires reinterpretation, re-planning, re-authoring, geometry ownership, paintability scoring, labelling, quality scoring, or publication, it does not belong in Region Construction.**

If a proposed change violates these rules, redesign the change — do not collapse construction into authoring, planning, interpretation, observation, or geometry refinement.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle; paintable authorship over mechanical segmentation.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Region Construction domain summary defers to this document for role definition.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Progressive authored truth; Region Model / Region Design become durable structural meaning after Artwork Representation.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Relational structure whose structural heart construction creates.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality posture construction should honour through representation lineage without emitting final quality judgement.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.22); produces Artwork Representation that construction executes.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Upstream Artwork Plan; preserved through Artwork Representation, not re-consumed by construction.
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Upstream Artistic Intent; preserved through plan and representation lineage, not re-consumed by construction.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Upstream structured evidence production; completed before interpretation, planning, authoring, and construction.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Upstream evidence vocabulary; not a Construction input.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Upstream observation domain; not a Construction input.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Shared Paintable Region definition Region Construction creates under.
- `Documentation/ENGINE3_PHYSICAL_REGIONS.md` — Physical pixel-ownership layer derived from the physical raster and physical palette; not Region Design and not a competing construction planner.
- `Documentation/ENGINE3_PHYSICAL_GEOMETRY.md` — Physical contours derived from physical region membership; not Geometry Refinement and not a competing construction planner.
- `Documentation/ENGINE3_PHYSICAL_ANNOTATION.md` — Physical numeric annotations bound to physical regions; not Region Design and not a competing construction planner.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Owns Geometry; improves constructed Region Model form without replacing construction.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Evaluates constructed authorship without modifying it.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Judges constructed authorship for publication readiness.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Annotates constructed regions without modifying them.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Projects validated authorship; construction does not publish.
- `Documentation/GENERATION_ENGINE_3_IMPLEMENTATION_ROADMAP.md` — Implementation sequencing; Region Construction follows Artwork Authoring.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; construction does not publish.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for construction defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
