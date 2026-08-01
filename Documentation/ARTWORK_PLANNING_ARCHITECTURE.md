# Generation Engine 3 – Artwork Planning Architecture

**Milestone:** E3.8  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Artwork Planning  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Artwork Planning Exists](#why-artwork-planning-exists)
4. [Guiding Principles](#guiding-principles)
5. [Place in the Generation Pipeline](#place-in-the-generation-pipeline)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [The Artwork Plan](#the-artwork-plan)
9. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
10. [Inputs and Outputs](#inputs-and-outputs)
11. [Determinism](#determinism)
12. [Lifecycle](#lifecycle)
13. [Ownership](#ownership)
14. [Guarantees](#guarantees)
15. [Extension Philosophy](#extension-philosophy)
16. [Non-Goals for This Document](#non-goals-for-this-document)
17. [Architectural Rules](#architectural-rules)
18. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Artwork Planning** for Generation Engine 3.

It defines how the engine decides what artwork it intends to create **before** any geometry or regions are generated.

Artwork Planning does not create artwork.

It creates the **authoritative plan** that every later generation subsystem must follow.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms or optimisation heuristics
- Numerical budgets, thresholds, or scoring formulas
- Concrete encodings for plans

Those belong to later implementation milestones.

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
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — execution domain that carries out the Artwork Plan

---

## Definition

**Artwork Planning** is the Generation Engine 3 domain that transforms Artistic Findings / Artistic Intent into an executable **Artwork Plan** — the authoritative generation blueprint for the run.

It answers:

> What paint-by-number artwork will we create, under what quality and difficulty posture, and under what constraints must later authoring proceed?

It does **not** answer:

> What are the final paintable regions and boundaries?

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Observation | What is present? | Scene Understanding |
| Structured evidence | What can we confidently observe? | Visual Analysis → Visual Evidence Model |
| Artistic interpretation | What matters artistically? | Artistic Interpretation |
| Artwork planning | What will be created, and under what generation blueprint? | **Artwork Planning** |
| Artwork authoring | How is the plan executed into authored artwork? | Artwork Authoring |
| Region / geometry authorship | What paintable units realise the plan? | Region Construction / Geometry Refinement (under Artwork Authoring) |

Observation determines what exists.  
Interpretation determines what matters.  
Artwork Planning determines what will be created.  
Artwork Authoring carries out that plan.

It behaves like an experienced paint-by-number designer deciding how a finished painting page should look before drawing the first region.

---

## Why Artwork Planning Exists

Region construction without a plan produces local shapes without global authorship.

| Failure without planning | Consequence |
|--------------------------|-------------|
| Construction invents complexity locally | Unbalanced region density and chaotic pages |
| Each later domain makes private design choices | Competing generation intents |
| Artistic Findings never become executable constraints | Intent remains aspirational |
| Quality dimensions conflict without a resolved posture | Accidental trade-offs |
| Difficulty settings arrive too late | Unfair or inconsistent painter experience |
| Palette economy is improvised during construction | Incoherent colour authorship |

Artwork Planning exists so Generation Engine 3 authors from one coherent blueprint — balancing artistic intent, quality objectives, user-selected difficulty, and generation constraints — before geometry begins.

---

## Guiding Principles

Artwork Planning should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same intent, evidence context, and configuration produce the same Artwork Plan |
| Preserve artistic intent | Planning realises intent; it does not silently discard it for convenience |
| Produce one authoritative generation plan | No competing private plans downstream |
| Never generate geometry directly | Plans constrain authorship; they do not draw regions |
| Guide every later authoring subsystem | Construction, evaluation, refinement, labelling, and validation consume the plan |
| Optimise for artwork quality and painting experience | Plans serve the Artwork Quality Model, not segmentation convenience |
| Remain independent from the Painting Engine | Planning is generation authorship only |
| Make trade-offs explicit | Quality-dimension balance is recorded in the plan, not hidden in later stages |
| Stay explainable | Planning decisions are authorship choices, not accidental algorithm residue |
| Fail closed for construction readiness | Incomplete/incoherent plans must not pretend to authorise region construction |

---

## Place in the Generation Pipeline

```
Import
    ↓
Scene Understanding
    └── Visual Analysis → Visual Evidence
    ↓
Artistic Interpretation → Artistic Findings / Intent
    ↓
Artwork Planning   ← this domain
    ↓
Region Construction
    ↓
Paintability Evaluation
    ↓
Geometry Refinement
    …
```

### Pipeline role

| Position | Meaning |
|----------|---------|
| After Artistic Interpretation | Requires current Artistic Intent / Findings |
| After / with supporting observational context | May read Scene Understanding / Visual Evidence as supporting context |
| Before Region Construction | Authorises and constrains structural authorship |
| Before Paintability Evaluation | Defines expected fairness / difficulty posture |
| Before Geometry Refinement | Constrains lawful geometric change |
| Before Label Planning | Establishes readability / density posture labels must respect |
| Before Quality Validation | Provides the planned quality objectives against which results are judged |

Artwork Planning is the architectural bridge between understanding an image and authoring a paint-by-number artwork.

---

## Responsibilities

Artwork Planning owns the **generation blueprint**.

### Core responsibilities

1. **Transform Artistic Findings into generation intent**  
   Convert interpretive understanding into an executable plan for authorship.

2. **Define desired artwork characteristics**  
   Establish what kind of paint-by-number page the run intends to create.

3. **Balance quality dimensions**  
   Resolve planned trade-offs among paintability, fidelity, detail, balance, composition, and related Artwork Quality Model dimensions under intent and difficulty posture.

4. **Allocate complexity across the artwork**  
   Decide where complexity may concentrate and where calm is required.

5. **Establish simplification strategy**  
   Turn interpretive simplification opportunities into planned simplification priorities and constraints for later lawful execution.

6. **Establish preservation priorities**  
   Encode what later domains must protect when realising the plan.

7. **Define generation goals and constraints**  
   Produce clear contracts later authoring stages must follow.

8. **Establish palette strategy at plan level**  
   Define authored colour intent / economy posture without realising final region–colour assignments as constructed structure.

9. **Produce a deterministic Artwork Plan**  
   Write one authoritative plan facet for the run.

10. **Enrich planning graph meaning**  
    Attach plan anchors, grouping targets, and budget/constraint relationships to the Artwork Graph without creating authored regions.

### Responsibility boundary in one sentence

Artwork Planning decides what will be created and under what constraints; later domains realise that plan as paintable structure.

---

## Non-Responsibilities

Artwork Planning must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Generate geometry / boundaries | Region Construction / Geometry Refinement |
| Create paintable regions | Region Construction |
| Merge or split regions | Region Construction / Geometry Refinement |
| Place labels | Label Planning |
| Export artwork / write packages | Export |
| Execute optimisation on authored geometry | Geometry Refinement / controlled refinement loops |
| Paint or modify source pixels as authorship truth | Nobody — pixels are source medium, not authored artwork |
| Rewrite Artistic Intent as a convenience escape | Artistic Interpretation (intentional re-interpretation only) |
| Rewrite Visual Evidence | Scene Understanding / Visual Analysis |
| Judge final publication readiness | Quality Validation |
| Compensate inside the Painting Engine | Nobody — fix generation instead |

### Clarifying “strategy” vs “execution”

Artwork Planning may define strategies and priorities (simplification strategy, density objectives, palette strategy).

It must not execute those strategies by mutating regions, geometry, labels, or evidence.

Execution belongs to later owning domains under the plan’s constraints.

---

## The Artwork Plan

The **Artwork Plan** is the authoritative generation blueprint for one authoring run.

It is stored as the Artwork Plan facet of the Canonical Artwork Model (with plan-level Palette Design strategy as staged palette meaning).

There is exactly one current Artwork Plan per run. Later domains must not invent competing generation intents.

### What the plan is

| The Artwork Plan is… | Meaning |
|----------------------|---------|
| Authoritative | Downstream authorship must follow it |
| Executable as contract | Coherent enough to constrain Region Construction and later domains |
| Deterministic | Reproducible from the same inputs and configuration |
| Explainable | Records authorship choices, not opaque residue |
| Pre-geometric | Exists before regions and boundaries are authored |

### Conceptual planning information

Exact encodings are out of scope. Architecturally, an Artwork Plan may include:

#### Overall artistic intent alignment

How the plan realises current Artistic Findings / Intent as generation goals.

#### Complexity distribution

Where complexity may live and where calm fields are required.

#### Preservation priorities

What must be protected during later authorship and refinement.

#### Simplification priorities

What may be calmed, economised, or released later — as planned priority, not executed structure.

#### Difficulty strategy

How user-selected or configured difficulty postures the fairness, density, and effort expectations of the artwork.

#### Region density objectives

Target density posture / region-budget thinking that constrains construction.

#### Detail allocation

Where essential detail should be retained and where non-essential detail should yield.

#### Composition goals

Planned compositional priorities for hierarchy, focus, and page calm.

#### Palette strategy

Plan-level colour economy / harmony / numbering posture. Realised region assignments come later under Region Construction, still one Palette Design facet with staged completeness.

#### Quality objectives

Which Artwork Quality Model dimensions are prioritised or protected for this run’s posture, and what trade-off balance is planned.

#### Constraints for later authoring stages

Explicit contracts Region Construction, Paintability Evaluation, Geometry Refinement, Label Planning, and Quality Validation must respect.

#### Grouping / object targets

Intended groupings or organisational targets that construction may realise — still not final region topology.

### What the Artwork Plan is not

| The plan is not… | Because… |
|------------------|----------|
| Final regions or boundaries | Geometry authorship is later |
| A segmentation mask | Planning is design, not extraction |
| Executed simplification | Structural mutation is later |
| Final label coordinates | Label Planning is later |
| A second Artistic Intent | Intent remains upstream interpretive truth; the plan realises it |
| A quality score of finished artwork | Quality Validation judges results against planned objectives |
| Permission for later domains to ignore intent | Plan preserves intent; it does not cancel it |

### Plan ↔ Palette Design (staged)

| Stage | Meaning |
|-------|---------|
| Plan-level palette strategy | Owned/written by Artwork Planning as strategy |
| Realised palette assignments | Completed through Region Construction consistently with the plan |
| Architectural rule | One Palette Design facet; no competing palettes |

---

## Relationship to Existing Architecture

### Artistic Interpretation

| Relationship | Meaning |
|--------------|---------|
| Artistic Interpretation | Determines what matters artistically |
| Artwork Planning | Determines what will be created from that understanding |

Planning **reads** Artistic Findings / Intent.  
It must not replace Interpretation or invent a private competing intent.

If planning cannot realise intent under constraints, it fails closed or requires intentional upstream re-interpretation / configuration change — it does not silently rewrite intent.

### Canonical Artwork Model

Artwork Planning is the **primary writer** of the Artwork Plan facet and of plan-level Palette Design strategy.

| Model interaction | Rule |
|-------------------|------|
| Reads | Artistic Intent / Findings; Scene Understanding / Visual Evidence as supporting context; Source Identity for provenance; authoring configuration |
| Writes | Artwork Plan facet; Palette Design strategy |
| Enriches | Plan anchors, grouping targets, constraint relationships in the Artwork Graph |
| Must never modify | Artistic Intent, Visual Evidence, Source Identity, Region Design, Geometry, Paintability Findings, Label Plan, Quality Record, Publication Readiness |

### Artwork Graph

Artwork Planning adds:

- Plan-level constraints on the Artwork root
- Grouping / region-budget / difficulty posture as relational targets
- Palette strategy anchors
- Constraint relationships later domains must respect

It does **not** create authored regions, boundaries, or labels.

### Artwork Quality Model

Artwork Planning is where quality-dimension trade-offs become an explicit planned posture.

| Quality interaction | Meaning |
|---------------------|---------|
| Reads Quality Model dimensions as architectural targets | Plans toward painter-facing quality |
| Records quality objectives / trade-off balance in the plan | Makes compromises reviewable |
| Does not write Quality Record or Publication Readiness | Validation remains later |
| Sets expected fairness/difficulty posture | Paintability Evaluation and Validation judge against planned posture |

### Scene Understanding / Visual Evidence Model

Planning may consult observational evidence as **supporting context** for feasible complexity allocation and composition goals.

Evidence remains observational truth. Planning must not rewrite evidence, and must not treat evidence as an automatic region mandate.

---

## Inputs and Outputs

### Reads

| Input | Source | Purpose |
|-------|--------|---------|
| Artistic Intent / Artistic Findings | Artistic Interpretation | Primary generation purpose |
| Scene Understanding / Visual Evidence | Observation stack | Supporting context for feasible allocation |
| Artwork Graph interpretive + descriptive meaning | Artwork Graph | Addressable entities/targets for plan anchors |
| Authoring configuration | Run configuration | Difficulty, collection rules, size class, style posture |
| Source Identity | Import | Provenance / run linkage |
| Artwork Quality Model (architectural) | Quality architecture | Dimensions and lawful trade-off reasoning |

### Creates

| Output | Destination | Purpose |
|--------|-------------|---------|
| Artwork Plan | Canonical Artwork Model | Authoritative generation blueprint |
| Palette Design strategy | Palette Design facet (plan stage) | Colour economy / numbering posture |
| Plan anchors and constraint relationships | Artwork Graph | Relational planning meaning |

### Enriches

- Artwork-level relational constraints
- Grouping / density / difficulty targets
- Explicit quality-objective posture for the run

### Validates

- Local coherence of the Artwork Plan
- Alignment with current Artistic Intent (no silent intent contradiction)
- Sufficiency of the plan as a construction contract
- Deterministic closure of the planning pass
- That required planning concerns for the configured posture are present

### Deliberately does not modify

| Forbidden write target | Reason |
|------------------------|--------|
| Artistic Intent / Findings | Owned by Artistic Interpretation |
| Visual Evidence / Scene Understanding content | Owned by observation stack |
| Source Identity | Owned by Import |
| Region Design / Geometry | Owned by construction/refinement |
| Paintability Findings | Owned by Paintability Evaluation |
| Label Plan | Owned by Label Planning |
| Quality Record / Publication Readiness | Owned by Quality Validation / export gate |
| Published package contents | Owned by Export |

---

## Determinism

Artwork Planning must be deterministic.

### Determinism rule

The same:

- current Artistic Intent / Findings
- supporting observational context
- authoring / planning configuration

must always produce the same Artwork Plan (including plan-level palette strategy).

### What determinism forbids

| Forbidden dependency | Why |
|----------------------|-----|
| Random plan exploration as authority | Non-reproducible artworks |
| Race-sensitive or wall-clock outcomes | Unstable runs |
| Hidden subjective variation per run | Breaks audit and regression |
| Silent mid-pipeline re-planning without intentional orchestration | Downstream domains lose stable contracts |
| Optimiser loops that chase scores non-deterministically | Incompatible with architecture |

### Determinism under configuration

Different difficulty, collection, or style configurations may yield different plans for the same intent/evidence.

That remains deterministic when configuration is part of the run identity.

Architecture must not vary; planning posture may.

### Determinism vs optimisation

Future planning strategies may be sophisticated.

They must still be deterministic, reviewable policies — not unbounded non-deterministic optimisation presented as the plan authority.

“Execute optimisation” on authored geometry remains outside this domain.

---

## Lifecycle

### Lifecycle position

| Stage | Artwork Planning state |
|-------|------------------------|
| Interpreted | Eligible once Artistic Intent / Findings are current |
| Planned | Artwork Plan current; palette strategy present at plan level |
| Constructed and beyond | Plan remains authoritative constraint for later authorship |

### Persistence

The Artwork Plan persists throughout the remainder of the authoring run:

```
Artistic Intent / Findings
    + Artwork Plan (authoritative blueprint)
        → Region Design / Geometry
            → Paintability / Refinement / Labels / Quality / Publication
```

All later authoring subsystems **consume the plan** rather than inventing independent generation decisions.

### Stability for Region Construction

Artwork Planning completes when:

1. Artwork Plan is written and current
2. Plan-level palette strategy is present
3. Plan anchors / constraint relationships express the plan in the Artwork Graph
4. Local plan coherence and intent alignment are validated
5. Region Construction may treat the plan as a stable authoritative contract

Construction must not require Planning to keep mutating the plan during construction, except via an intentional re-planning pass.

### Downstream consumption rule

| Domain | Relationship to plan |
|--------|----------------------|
| Region Construction | Realises the plan as regions / initial geometry / realised palette assignments |
| Paintability Evaluation | Judges fairness against planned difficulty / quality posture |
| Geometry Refinement | May improve geometry only within intent **and plan** constraints |
| Label Planning | Respects planned density / readability posture |
| Quality Validation | Judges results against planned quality objectives and intent |
| Export | Publishes validated realisation of the plan; does not invent a new plan |

Unlawful: a later domain discarding the plan to chase local geometric convenience.

### Re-planning

Intentional re-planning:

- Produces a new current Artwork Plan
- Invalidates dependent facets (regions, geometry, labels, quality, readiness; and palette realisation as needed) under Canonical Artwork Model rules
- Does not rewrite Artistic Intent unless Interpretation is also intentionally re-run

### Invalidation from upstream

If Artistic Interpretation is intentionally re-run, prior Artwork Plan becomes invalidated until Artwork Planning runs again.

If observation is re-run and interpretation is invalidated, planning is likewise invalidated through the dependency chain.

---

## Ownership

### What Artwork Planning owns

- The Artwork Plan facet of the Canonical Artwork Model
- Plan-level Palette Design strategy
- Plan anchors, grouping targets, and planning constraint relationships it creates in the Artwork Graph
- Deterministic planning behaviour for the same inputs and configuration
- Local coherence / construction-readiness validation of the plan

### What it contributes

- One authoritative generation blueprint for the run
- Explicit complexity, preservation, simplification, difficulty, composition, and quality postures
- Contracts that prevent later domains from inventing private design intent
- Explainable planning rationale for Studio review and future regression
- The bridge from artistic understanding to executable authorship

### What it guarantees

See [Guarantees](#guarantees).

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Source admission | Import |
| Visual evidence | Scene Understanding / Visual Analysis |
| Artistic Findings / Intent | Artistic Interpretation |
| Realised region–colour assignments as constructed structure | Region Construction (Palette Design realisation stage) |
| Region design and topology | Region Construction |
| Geometry refinement | Geometry Refinement |
| Paintability findings | Paintability Evaluation |
| Label placement | Label Planning |
| Final quality assessment / readiness | Quality Validation |
| Package publication | Export |
| Painting behaviour | Painting Engine / Jeska app |

---

## Guarantees

Artwork Planning guarantees:

1. **Determinism** — Same intent, supporting context, and configuration produce the same Artwork Plan.
2. **Single authoritative plan** — One current generation blueprint per run; no sanctioned competing plans.
3. **Intent preservation** — The plan realises Artistic Intent; it does not silently contradict or discard it.
4. **Pre-geometric purity** — Planning does not generate regions, geometry, labels, or exports.
5. **Construction contract sufficiency** — A successful plan is coherent enough to constrain Region Construction.
6. **Explainability** — Planning outcomes are reviewable authorship choices.
7. **Quality-aware posture** — Planned trade-offs reference Artwork Quality Model dimensions rather than ignoring them.
8. **Downstream obligatoriness** — Later authoring domains must consume the plan rather than invent independent generation intent.
9. **Fail-closed readiness** — Incomplete/incoherent planning does not authorise construction as if planned.
10. **Painting Engine independence** — No dependency on runtime painting compensation.

---

## Extension Philosophy

Future planning capabilities will become more sophisticated.

The architecture must allow new planning strategies while preserving Artwork Planning as the **single source of generation intent** for the run.

### Stable role under evolution

No matter how advanced planning becomes, Artwork Planning remains:

> the domain that produces one authoritative, deterministic Artwork Plan from Artistic Findings / Intent and configuration — without generating geometry or executing structural authorship.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Collection templates / brand series rules | Configuration-bound planning postures |
| Richer difficulty profiles | Difficulty strategy inside the plan |
| Palette size targets and harmony policies | Plan-level palette strategy |
| Plan previews for Studio review | Inspect/share the plan facet before expensive construction |
| Finer complexity allocation models | Deepen plan content; do not emit regions |
| Human-guided plan overrides in Studio | Write through Artwork Plan ownership; remain determinate after apply |
| Replaceable planning strategies | Swap techniques behind stable Artwork Plan contracts |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| Planning that emits regions or boundaries | Steals construction |
| Planning that executes merges/splits | Steals structural authorship |
| Parallel “quick plan” used only by Export | Creates competing generation intent |
| Non-deterministic optimiser as plan authority | Breaks reproducibility |
| Later domains inventing private plans | Destroys single-blueprint rule |
| Painting Engine re-planning at paint time | Violates generation/painting boundary |
| Planning that rewrites Artistic Intent silently | Destroys interpret/plan boundary |

### Configuration vs architecture

Planning posture may vary by difficulty, collection, or style.

Architecture must not vary per feature convenience. New capabilities extend the Artwork Plan under this domain; they do not create parallel planning pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Algorithms or optimisation heuristics for budgets, density, or palette sizing
- Numerical thresholds or scoring equations
- Swift types or storage schemas
- Concrete difficulty tables
- UI for plan preview or override tooling
- Region Construction internals beyond consumption of the plan
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format

Those belong to later milestones after this architecture is accepted.

---

## Architectural Rules

1. **Artwork Planning determines what will be created — not the final geometry of what is created.**
2. **The Artwork Plan is the single authoritative generation blueprint for the run.**
3. **Planning transforms Artistic Findings / Intent into executable generation constraints.**
4. **Later authoring subsystems consume the plan; they do not invent competing generation intent.**
5. **Artwork Planning never generates regions, geometry, labels, or exports.**
6. **Artwork Planning never executes structural optimisation; it defines strategy and constraints.**
7. **The plan preserves artistic intent and makes quality trade-offs explicit.**
8. **Identical inputs and configuration always produce the same Artwork Plan.**
9. **Plan-level palette strategy is planning; realised assignments are construction under that strategy.**
10. **Artwork Planning remains completely independent from the Painting Engine.**
11. **Extensions deepen planning capability without changing the domain’s blueprint role.**
12. **If a feature requires drawing or mutating paintable structure, it does not belong in Artwork Planning.**

If a proposed change violates these rules, redesign the change — do not collapse planning into construction or interpretation.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Artwork Planning domain summary defers to this document for role definition.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Defines the Artwork Plan and Palette Design facets.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Plan anchors, grouping targets, and constraint relationships.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality dimensions and trade-off reasoning planning must balance.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Observational domain available as supporting context.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Evidence vocabulary available as supporting context.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Produces structured evidence planning may consult.
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Authoritative Artistic Interpretation architecture (Milestone E3.20); produces Artistic Findings / Intent that planning realises.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.9); executes the Artwork Plan through coordinated authoring subsystems.
- `Documentation/IMPORT_ARCHITECTURE.md` — Authoritative Import architecture (Milestone E3.11); establishes Generation Run identity/provenance planning may read.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model architecture (Milestone E3.12); planning constrains and authorises regions without creating them.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Authoritative Region Construction architecture (Milestone E3.13); realises the Artwork Plan as Paintable Regions.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Authoritative Geometry Refinement architecture (Milestone E3.14); improves geometry while the Artwork Plan remains binding.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; the plan is generation-internal unless a future format opts in.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for generation defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
