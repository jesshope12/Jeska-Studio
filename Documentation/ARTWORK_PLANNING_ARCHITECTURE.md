# Generation Engine 3 – Artwork Planning Architecture

**Milestone:** E3.21  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Artwork Planning  
**Last updated:** 2026-08-02

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Artwork Planning Exists](#why-artwork-planning-exists)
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

This document is the authoritative architectural definition of **Artwork Planning** for Generation Engine 3.

It defines how the engine transforms durable Artistic Intent into a deterministic, executable Artwork Plan.

Artwork Planning is the **bridge between creative reasoning and technical execution**.

Everything before this domain decides what matters artistically.  
Everything after this domain realises that plan as authored structure.

Artwork Planning answers:

> How should this artwork be authored?

It does **not** answer:

- What is artistically important
- How regions are constructed
- How geometry is refined
- How paintability is evaluated
- How artwork is exported

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms, heuristics, or scoring formulas
- AI models or learning systems
- Concrete encodings for plans or planning decisions

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md`
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — domain that executes the Artwork Plan
- `Documentation/ARTWORK_QUALITY_MODEL.md` — quality dimensions and trade-off posture planning must balance

---

## Definition

**Artwork Planning** is the Generation Engine 3 domain that determines how Artistic Intent will be realised as an executable generation blueprint, and records that blueprint as Planning Decisions and durable Artwork Plan in the Canonical Artwork Model.

It behaves like an experienced paint-by-number designer studying a finished artistic brief and deciding how the page should be authored — detail distribution, preservation and simplification posture, region density, and execution priorities — without yet drawing regions or refining geometry.

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Observation | What is present? | Scene Understanding |
| Structured evidence | What can we confidently observe? | Visual Analysis → Visual Evidence Model |
| Artistic interpretation | What artistic meaning should be derived from the evidence? | Artistic Interpretation |
| Artwork planning | How should this artwork be authored from that intent? | **Artwork Planning** |
| Artwork authoring | How is the plan executed into authored artwork? | Artwork Authoring |
| Region / geometry authorship | What paintable units realise the plan? | Region Construction / Geometry Refinement |

Interpretation decides meaning.  
Planning decides how that meaning will be authored.  
Authoring executes the plan.

### Creative before executable

| Layer | Nature | Domain family |
|-------|--------|---------------|
| Import | Objective admission | Pre-creative |
| Scene Understanding / Visual Analysis | Objective observation and evidence | Pre-creative |
| Artistic Interpretation | First creative judgement | Creative |
| **Artwork Planning** | **Executable authorship blueprint** | **Planning** |
| Artwork Authoring and beyond | Structural realisation and validation | Post-planning |

Artwork Planning must not re-enter interpretation or observation. It plans from Intent; it does not recreate meaning or evidence.

---

## Why Artwork Planning Exists

If Generation Engine 3 jumps from Artistic Intent to regions, it collapses into improvisational authorship:

| Failure without planning | Consequence |
|--------------------------|-------------|
| Construction invents complexity locally | Unbalanced region density and chaotic pages |
| Each later domain makes private design choices | Competing generation intents |
| Artistic Intent never becomes executable constraints | Intent remains aspirational |
| Preservation and simplification conflict without resolved posture | Accidental trade-offs |
| Difficulty settings arrive too late | Unfair or inconsistent painter experience |
| Detail and density are improvised during construction | Incoherent page authorship |

Artwork Planning exists so later domains inherit one coherent executable blueprint — not raw intent alone, and not silent algorithmic taste inside construction.

---

## Design Principles

Artwork Planning should:

| Principle | Meaning |
|-----------|---------|
| Planning follows intent | Every planning decision realises current Artistic Intent; planning does not invent a competing artistic purpose |
| Intent cannot be overridden | Planning may not silently discard, contradict, or rewrite Artistic Intent for construction convenience |
| Deterministic planning | Same Artistic Intent, Interpretation Confidence, provenance, and configuration produce the same Artwork Plan |
| Explainable planning decisions | Planning Decisions are explicit, reviewable, and auditable — not hidden taste inside a later stage |
| One Artwork Plan per Generation Run | One current plan authority; no sanctioned competing planning side channels |
| Fail closed | Incomplete, incoherent, or intent-violating planning must not pretend to be ready for authoring |
| Ownership before convenience | Planning writes only what it owns; later domains may not invent private plans to bypass it |
| Balance preservation and simplification | Planned trade-offs between protecting essential structure and calming releasable complexity are explicit |
| Remain independent from the Painting Engine | Planning is generation authorship only |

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
Artwork Planning   ← this domain
    ↓
Artwork Authoring
    ├── Region Construction
    ├── Paintability Evaluation
    ├── Geometry Refinement
    …
```

### Pipeline role

| Position | Meaning |
|----------|---------|
| After Artistic Interpretation | Requires current Artistic Intent and Interpretation Confidence |
| Before Artwork Authoring | Supplies stable Artwork Plan that authoring must execute |
| Before Region Construction | Constrains lawful construction without constructing regions |
| Before Geometry Refinement | Plan remains a constraint on lawful geometric change |
| Before Quality Validation | Provides planned quality / difficulty posture later judgement uses |

Artwork Planning is the bridge from creative understanding to technical execution.

---

## Responsibilities

Artwork Planning owns **how Artistic Intent will be authored**.

### Core responsibilities

1. **Translate Artistic Intent into executable planning decisions**  
   Convert interpretive understanding into reviewable Planning Decisions for authorship.

2. **Balance preservation and simplification**  
   Resolve planned Preservation Strategy and Simplification Strategy under intent and configuration.

3. **Determine intended detail distribution**  
   Establish Detail Strategy — where essential detail should be retained and where releasable detail may yield.

4. **Determine intended region density**  
   Establish Region Density Strategy / region-budget posture that constrains construction.

5. **Determine execution priorities**  
   Record what later authoring must protect, calm, emphasise, or economise when realising the plan.

6. **Establish plan-level palette strategy**  
   Define colour economy / harmony / numbering posture without realising region–colour assignments as constructed structure.

7. **Produce one coherent Artwork Plan**  
   Consolidate Planning Decisions into one durable generation blueprint for the run.

8. **Record Planning Confidence**  
   Express how strongly the plan is supported by available intent and configuration.

9. **Preserve provenance**  
   Keep the Artwork Plan traceable to the Artistic Intent, Interpretation Confidence, Source Identity, and configuration that grounded it.

10. **Produce deterministic planning**  
    Emit explicit, reviewable planning outcomes for the same inputs and configuration.

11. **Enrich planning graph meaning**  
    Attach plan anchors, grouping targets, and constraint relationships to the Artwork Graph without creating authored regions.

12. **Constrain later lawful change**  
    Provide a plan that Artwork Authoring, Construction, Refinement, and Validation must respect.

### Responsibility boundary in one sentence

Artwork Planning decides how the artwork will be authored from Artistic Intent; Artwork Authoring decides how that plan is realised as Artwork Representation.

---

## Non-Responsibilities

Artwork Planning must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Reinterpret the artwork / rewrite Artistic Intent | Artistic Interpretation |
| Create regions | Region Construction |
| Refine geometry / boundaries | Region Construction / Geometry Refinement |
| Merge or split regions | Region Construction / Geometry Refinement |
| Assign paint numbers as realised region assignments | Label Planning / palette realisation rules |
| Evaluate paintability of authored shapes | Paintability Evaluation |
| Validate finished artwork quality | Quality Validation |
| Place labels | Label Planning |
| Publish artwork / write export packages | Publication & Export |
| Re-observe raw source imagery | Scene Understanding / Visual Analysis |
| Consume Observations or Visual Evidence as planning authority | Observation stack owns those; Planning judges Intent only |
| Compensate inside the Painting Engine | Nobody — fix generation instead |

### Clarifying “strategy” vs “execution”

Artwork Planning may record Detail Strategy, Simplification Strategy, Preservation Strategy, Region Density Strategy, and plan-level palette strategy.

It must not execute those strategies by mutating regions, geometry, palettes as realised assignments, labels, or evidence.

Executing structural or colour change remains owned by later domains under plan and intent constraints.

---

## Relationship to Existing Architecture

### Artistic Interpretation

| Relationship | Meaning |
|--------------|---------|
| Artistic Interpretation | Determines what matters artistically |
| Artwork Planning | Determines how that understanding will be authored |

Planning **reads** Artistic Intent / Findings and Interpretation Confidence.  
It must not replace Interpretation or invent a private competing intent.

If planning cannot realise intent under configuration constraints, it fails closed or requires intentional upstream re-interpretation / configuration change — it does not silently rewrite intent.

### Canonical Artwork Model

Artwork Planning is the **primary writer** of the Artwork Plan facet and of plan-level Palette Design strategy.

| Model interaction | Rule |
|-------------------|------|
| Reads | Artistic Intent (including Artistic Findings and Interpretation Confidence); Source Identity for provenance; authoring / generation configuration |
| Writes | Artwork Plan facet, including Planning Decisions and Planning Confidence; Palette Design strategy |
| Enriches | Plan anchors, grouping targets, and constraint relationships in the Artwork Graph |
| Must never modify | Artistic Intent, Visual Evidence, Source Identity, Region Design, Geometry, Paintability Findings, Label Plan, Quality Record, Publication Readiness |

### Artwork Authoring

| Relationship | Meaning |
|--------------|---------|
| Artwork Planning | Creates the authoritative generation blueprint |
| Artwork Authoring | Realises that blueprint as Artwork Representation |

Authoring **reads** the Artwork Plan as binding.  
It must not create, replace, or casually rewrite the plan.

### Artwork Quality Model

Artwork Planning is where quality-dimension trade-offs become an explicit planned posture.

| Quality interaction | Meaning |
|---------------------|---------|
| Reads Quality Model dimensions as architectural targets | Plans toward painter-facing quality |
| Records quality objectives / trade-off balance in the plan | Makes compromises reviewable |
| Does not write Quality Record or Publication Readiness | Validation remains later |
| Sets expected fairness / difficulty / density posture | Later domains judge against planned posture |

### Visual Analysis / Visual Evidence Model / Scene Understanding

Observation and evidence are complete before Artistic Interpretation.

Artwork Planning does **not** consume Observations or Visual Evidence as planning inputs.  
Those domains grounded Artistic Intent; Planning judges Intent, not evidence.

### Artwork Graph

Artwork Planning adds:

- Plan anchors
- Grouping / region-budget / difficulty posture as relational targets
- Palette strategy anchors
- Constraint relationships later domains must respect

It does **not** create authored regions, boundaries, or labels.

---

## Inputs

### Accepted inputs

Artwork Planning accepts only trustworthy planning foundations:

| Input | Meaning |
|-------|---------|
| Artistic Intent | Durable interpretive truth for the run, including Artistic Findings |
| Interpretation Confidence | Explicit certainty / sufficiency of the artistic reading |
| Provenance | Source Identity and run / artwork linkage from Import |
| Generation Configuration | Deterministic planning posture — difficulty, collection, style, size class, and related configuration identity |

### Forbidden inputs

Artwork Planning must **not** consume:

| Forbidden input | Reason |
|-----------------|--------|
| Raw source imagery | Observation and interpretation are complete; re-pixel analysis would recreate upstream domains |
| Observations | Observations are pre-evidence Scene Understanding records; Planning judges Intent only |
| Visual Evidence | Evidence grounded Intent; Planning must not re-derive meaning from evidence as a parallel authority |
| Region Models | Regions do not exist yet and would invert the pipeline |
| Geometry | Geometry authorship is later |
| Artwork Authoring outputs | Authoring consumes Planning; Planning must not require authored structure |
| Paintability Findings / Quality Record | Later evaluative artefacts |

Artwork Planning must not proceed as if successful when Artistic Intent is absent, incomplete, or Interpretation Confidence signals that intent is insufficient for planning — unless an explicit, reviewable degraded-planning policy is part of configuration and still deterministic.

---

## Outputs

Artwork Planning produces architectural concepts — not algorithms, scores, or implementation types.

### Primary outputs

#### Artwork Plan

The durable Canonical Artwork Model facet that carries the run’s executable generation blueprint.

Planning Decisions populate and explain the Artwork Plan. There is one planning authority for the run. Decisions do not exist as a competing side channel beside the Plan.

#### Planning Decisions

Structured planning outcomes that make authorship strategy explicit, auditable, and reusable.

Decisions explain detail distribution, preservation/simplification posture, region density, execution priorities, and related planning judgements grounded in Artistic Intent.

#### Detail Strategy

Planning posture describing where essential detail should survive authorship and where releasable detail may later yield.

Detail Strategy is plan posture, not geometry retention mandate.

#### Simplification Strategy

Planning posture describing where observed complexity may later be calmed, merged, or released under intent.

Simplification Strategy records planned opportunity and priority. It does not execute merges, splits, colour reduction, or region mutation.

#### Preservation Strategy

Planning posture describing what must be protected against later convenience-driven loss when realising the plan.

Preservation Strategy is authorship protection posture, not locked shapes.

#### Region Density Strategy

Planning posture describing intended region density / region-budget thinking that constrains construction.

Region Density Strategy guides later construction trade-offs without becoming a region model.

#### Planning Confidence

Planning confidence in the executable blueprint given the available Artistic Intent, Interpretation Confidence, and configuration.

Planning Confidence makes uncertainty explicit so Artwork Authoring does not inherit false certainty.

#### Plan-level Palette Strategy

Colour economy / harmony / numbering posture at plan level.

Realised region–colour assignments remain later under Region Construction, still one Palette Design facet with staged completeness.

### What these outputs are not

| Outputs are not… | Because… |
|------------------|----------|
| Artistic Intent | Intent remains upstream interpretive truth; the plan realises it |
| Final regions or boundaries | Geometry authorship is later |
| Merge/split executions | Structural mutation is later |
| Realised paint-number assignments on regions | Colour commitment and labelling are later |
| Paintability scores of authored regions | Those require constructed geometry |
| Permission to skip Authoring | Planning never replaces authoring |
| Permission to ignore Intent | Plan preserves Intent; it does not cancel it |

### Output destination

| Output | Destination | Purpose |
|--------|-------------|---------|
| Planning Decisions | Artwork Plan facet | Structured authorship strategy |
| Artwork Plan | Canonical Artwork Model | Durable generation blueprint for the run |
| Detail / Simplification / Preservation / Region Density Strategy | Within Artwork Plan / Planning Decisions | Explicit planning posture for later domains |
| Planning Confidence | Within Artwork Plan / Planning Decisions | Trust and sufficiency signalling for authoring readiness |
| Plan-level Palette Strategy | Palette Design facet (plan stage) | Colour economy posture before realisation |
| Plan anchors / constraint relationships | Artwork Graph | Relational expression of how authorship should proceed |

---

## Ownership

### What Artwork Planning owns

- Artwork Plan (the Artwork Plan facet of the Canonical Artwork Model)
- Planning Decisions
- Planning Confidence as planning truth
- Plan-level Palette Design strategy
- Plan anchors and planning constraint relationships it creates in the Artwork Graph
- Deterministic planning behaviour for the same Artistic Intent and configuration
- Local coherence validation of its planning outputs

### What it contributes

- Executable authorship purpose for the run
- Explicit detail, preservation, simplification, density, and execution posture
- A stable input contract for Artwork Authoring
- Constraints that protect fidelity-to-intent and planned quality during later refinement and validation
- Explainable planning rationale for Studio audit and future regression

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Source admission | Import |
| Observations | Scene Understanding |
| Visual Evidence creation | Scene Understanding / Visual Analysis |
| Artistic Findings / Artistic Intent | Artistic Interpretation |
| Interpretation Confidence as interpretive truth | Artistic Interpretation |
| Region Model | Region Model / Region Construction |
| Geometry | Region Construction / Geometry Refinement |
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
Artistic Intent
        │
        ▼
Artwork Planning
        │
        ▼
Artwork Plan
        │
        ▼
Artwork Authoring
```

### Lifecycle ownership

| Stage | Artwork Planning state | Owner of stage meaning |
|-------|------------------------|------------------------|
| Interpreted | Eligible once Artistic Intent is current and Interpretation Confidence allows planning | Artistic Interpretation supplies intent |
| Planned | Artwork Plan written; Planning Decisions current; Planning Confidence recorded; palette strategy present at plan level | **Artwork Planning** |
| Authoring and beyond | Plan remains durable constraint and execution contract | Artwork Authoring and later domains consume Plan; they do not own it |

### Persistence

Artwork Plan / Planning Decisions persist throughout the remainder of the authoring run:

```
Artistic Intent / Findings (durable interpretive truth)
    + Artwork Plan / Planning Decisions (durable executable blueprint)
        → Authored Regions / Geometry / Labels / Quality / Publication
```

Later domains **build upon** the plan. They do not erase it for local convenience.

### Stability for Artwork Authoring

Artwork Planning completes when:

1. Planning Decisions are written
2. Artwork Plan is current in the Canonical Artwork Model
3. Detail, Simplification, Preservation, Region Density, and Planning Confidence posture are expressed within that plan
4. Plan-level palette strategy is present
5. Planning graph anchors/relationships express that plan
6. Local plan coherence and intent alignment are validated
7. Artwork Authoring may treat the plan as a stable input

Artwork Authoring must not require Planning to keep mutating the plan during authoring, except via an intentional re-planning pass.

### Re-planning

Intentional re-planning:

- Produces new current Planning Decisions / Artwork Plan
- Invalidates dependent facets (regions, geometry, labels, quality, readiness; and palette realisation as needed) under Canonical Artwork Model rules
- Does not rewrite Artistic Intent unless Interpretation is also intentionally re-run

### Invalidation from upstream

If Artistic Interpretation is intentionally re-run, prior Artwork Plan becomes invalidated until Artwork Planning runs again against the new Artistic Intent.

---

## Determinism

Artwork Planning must be deterministic.

### Determinism rule

The same:

- current Artistic Intent / Findings
- Interpretation Confidence
- Source Identity provenance linkage
- generation / planning configuration

must always produce the same Planning Decisions and Artwork Plan.

### What determinism forbids

| Forbidden dependency | Why |
|----------------------|-----|
| Random plan exploration as authority | Non-reproducible artworks |
| Wall-clock or race-sensitive outcomes | Unstable runs |
| Hidden per-run subjective variation | Breaks audit and regression |
| Silent re-planning mid-pipeline | Downstream domains lose a stable contract |
| Re-deriving the plan from raw pixels or Visual Evidence | Bypasses Artistic Intent authority |
| Non-reviewable optimiser loops as plan authority | Plan cannot be replayed |

### Determinism under configuration

Different difficulty, collection, style, abstraction, or genre postures may yield different plans for the same Artistic Intent.

That is still deterministic if posture is part of the run configuration identity.

Architecture must not vary; posture may.

---

## Guarantees

Artwork Planning guarantees:

1. **Determinism** — Same Artistic Intent, Interpretation Confidence, provenance, and configuration produce the same Artwork Plan.
2. **Intent grounding** — Planning Decisions are judgements about current Artistic Intent, not a silent second interpretation store.
3. **Intent preservation** — The plan realises Artistic Intent; it does not silently contradict or discard it.
4. **Explicit plan** — Authorship strategy is durable and reviewable in the Canonical Artwork Model.
5. **Non-execution** — Planning does not create regions, refine geometry, assign realised paint numbers, evaluate paintability, validate quality, or publish artwork.
6. **Single authoritative plan** — One current Artwork Plan per Generation Run.
7. **Authoring readiness signalling** — Incomplete/incoherent planning does not pretend to be a stable authoring input.
8. **Downstream constraint value** — Current plan remains the lawful constraint for authoring, refinement, and planned-quality judgement.
9. **No intent destruction** — Planning never replaces or silently rewrites Artistic Intent.
10. **Painting Engine independence** — No dependency on runtime painting compensation.

---

## Extension Philosophy

Future planning capabilities will evolve.

The architecture must allow deeper planning strategy without changing Artwork Planning’s core responsibilities.

### Stable role under evolution

No matter how sophisticated planning becomes, Artwork Planning remains:

> the domain that determines how Artistic Intent should be authored as a deterministic Artwork Plan — without reinterpreting the artwork, constructing regions, or generating geometry.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Difficulty presets | Configuration-bound planning posture; same domain role and ownership |
| Genre-specific planning | Deepen Planning Decisions / strategies inside the Plan |
| Style-aware planning | Configuration-bound bias over the same Artistic Intent |
| Adaptive detail planning | Deepen Detail Strategy under configuration; still one Plan authority |
| Collection-wide consistency | Shared posture across runs; still one Plan authority per Generation Run |
| Richer palette size / harmony policies | Plan-level palette strategy |
| Human-in-the-loop plan overrides in Studio | Write through Plan ownership; remain explicit and determinate after apply |
| Replaceable planning strategies | Swap techniques behind stable Plan / Planning Decision contracts |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Planning” that emits regions or boundaries | Steals construction |
| Planning that executes merges/splits | Steals structural authorship |
| Planning that rewrites Artistic Intent | Destroys interpret/plan boundary |
| Planning that re-reads raw pixels or Visual Evidence as authority | Bypasses Artistic Intent |
| Non-deterministic creative variation as authority | Breaks replay and quality regression |
| Runtime re-planning inside Painting Engine | Violates generation/painting boundary |
| Side-channel plan used by Export while Plan says otherwise | Creates competing authorship truth |
| Parallel planning pipelines per technique | Fragments one-run planning authority |

### Configuration vs architecture

Planning posture may vary by style, abstraction, genre, difficulty, or collection configuration.

Architecture must not vary per technique convenience. New capabilities extend Planning Decisions / Plan under this domain; they do not create parallel planning pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Algorithms or heuristics for density, detail allocation, or palette sizing
- AI models or training regimes
- Numerical weights or scoring equations
- Swift types or storage schemas
- Thresholds for “enough planning”
- UI for plan visualisation or override tooling
- Artwork Authoring internals beyond consumption of stable plan
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format

Those belong to later milestones after this architecture is accepted.

---

## Architectural Rules

1. **Artwork Planning is the bridge from Artistic Intent to executable authorship — it does not reinterpret the artwork.**
2. **Artwork Planning determines how Artistic Intent will be authored — not what is artistically important, and not the final geometry of what is created.**
3. **Planning accepts Artistic Intent, Interpretation Confidence, Provenance, and Generation Configuration; it does not consume raw imagery, Observations, Visual Evidence, Region Models, or Geometry.**
4. **Artwork Authoring, not Artwork Planning, owns plan execution.**
5. **Artistic Interpretation, not Artwork Planning, owns Artistic Findings and Artistic Intent.**
6. **Artwork Planning never creates regions, refines geometry, assigns realised paint numbers, evaluates paintability, validates quality, or publishes artwork.**
7. **Artwork Planning never overrides or silently rewrites Artistic Intent.**
8. **Artwork Plan, Planning Decisions, and Planning Confidence are explicit, durable, and reusable by later domains.**
9. **There is one current Artwork Plan per Generation Run.**
10. **The same Artistic Intent and configuration always produce the same planning outcomes.**
11. **The plan constrains lawful later change; convenience may not silently discard it.**
12. **Strategies may be recorded; structural or colour execution may not occur here.**
13. **Artwork Planning remains completely independent from the Painting Engine.**
14. **Extensions deepen planning strategy without changing the domain’s core responsibilities.**
15. **If a feature requires reinterpretation, geometry authorship, realised palette commitment, labelling, quality scoring, or publication, it does not belong in Artwork Planning.**

If a proposed change violates these rules, redesign the change — do not collapse planning into interpretation, observation, or construction.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Artwork Planning domain summary defers to this document for role definition.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Defines the Artwork Plan and Palette Design facets this domain writes.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Plan anchors, grouping targets, and constraint relationships.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality dimensions and trade-off reasoning planning must balance.
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Authoritative Artistic Interpretation architecture (Milestone E3.20); produces Artistic Intent that planning realises.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Upstream structured evidence production; completed before interpretation and planning.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Upstream evidence vocabulary; grounded Intent, not a Planning input.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Upstream observation domain; not a Planning input.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.22); realises Artwork Plan as Artwork Representation.
- `Documentation/GENERATION_ENGINE_3_IMPLEMENTATION_ROADMAP.md` — Implementation sequencing; Artwork Planning follows Artistic Interpretation.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; plan is generation-internal unless a future format opts in.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for generation defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
