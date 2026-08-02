# Generation Engine 3 – Artistic Interpretation Architecture

**Milestone:** E3.20  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Artistic Interpretation  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Artistic Interpretation Exists](#why-artistic-interpretation-exists)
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

This document is the authoritative architectural definition of **Artistic Interpretation** for Generation Engine 3.

It defines how the engine transforms objective Visual Evidence into deterministic Artistic Intent.

Artistic Interpretation is the **first creative domain**.

Everything before this domain is objective observation.  
Everything after this domain builds upon its decisions.

Artistic Interpretation answers:

> What artistic meaning should be derived from the evidence?

It does **not** answer:

- How regions are created
- How geometry is refined
- How colours are assigned
- How labels are placed
- How artwork is exported

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms, heuristics, or scoring formulas
- AI models or learning systems
- Concrete encodings for findings or intent

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md`
- `Documentation/VISUAL_EVIDENCE_MODEL.md`
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — domain that realises Artistic Intent as an executable generation blueprint
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — domain that realises Artwork Plan as Artwork Representation; Intent is preserved through plan lineage
- `Documentation/ARTWORK_QUALITY_MODEL.md` — fidelity-to-intent and preservation posture depend on this domain’s outputs

---

## Definition

**Artistic Interpretation** is the Generation Engine 3 domain that determines what matters artistically based entirely on trustworthy Visual Evidence, and records that understanding as Artistic Findings and durable Artistic Intent in the Canonical Artwork Model.

It behaves like an experienced paint-by-number artist studying structured evidence of a reference and deciding which elements deserve emphasis, which details are essential, and which visual material may later be calmed or released — without yet drafting the page plan or drawing the regions.

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Observation | What is present? | Scene Understanding |
| Structured evidence | What can we confidently observe? | Visual Analysis → Visual Evidence Model |
| Artistic interpretation | What artistic meaning should be derived from the evidence? | **Artistic Interpretation** |
| Artwork planning | How should this artwork be generated as a paint-by-number design? | Artwork Planning |
| Artwork authoring | How is the plan executed into authored artwork? | Artwork Authoring |
| Region / geometry authorship | What paintable units realise the plan? | Region Construction / Geometry Refinement |

Interpretation is where “artist first” becomes architectural, not aspirational.

### Objective before creative

| Layer | Nature | Domain family |
|-------|--------|---------------|
| Import | Objective admission | Pre-creative |
| Scene Understanding | Objective observation | Pre-creative |
| Visual Analysis / Visual Evidence | Objective structured evidence | Pre-creative |
| **Artistic Interpretation** | **First creative judgement** | **Creative** |
| Artwork Planning and beyond | Creative realisation and authorship | Post-interpretation |

Artistic Interpretation must not re-enter observation. It judges evidence; it does not recreate it.

---

## Why Artistic Interpretation Exists

If Generation Engine 3 jumps from evidence to regions or plans, it collapses into mechanical authorship:

| Failure without interpretation | Consequence |
|--------------------------------|-------------|
| Every observed mass is treated as equally important | No hierarchy; cluttered or barren pages |
| Evidence becomes an automatic segmentation mandate | Over-segmentation and hostile micro-regions |
| Simplification happens without artistic rationale | Detail lost for convenience rather than intent |
| Planning invents meaning from pixels or private taste | Competing authorship purposes across domains |
| Quality cannot judge fidelity-to-intent | No durable intent exists to be faithful to |

Artistic Interpretation exists so later domains inherit explicit artistic understanding — not raw evidence alone, and not silent algorithmic taste.

---

## Design Principles

Artistic Interpretation should:

| Principle | Meaning |
|-----------|---------|
| Evidence before opinion | Every interpretive claim must be grounded in current Visual Evidence; unsupported invention is forbidden |
| Deterministic artistic reasoning | Same Visual Evidence and configuration produce the same Artistic Findings / Intent |
| Explainable artistic decisions | Findings and intent are explicit, reviewable, and auditable — not hidden taste inside a later stage |
| Preserve artistic coherence | Interpretive outcomes form one coherent artistic reading for the run |
| Interpretation precedes planning | Artistic meaning is decided before generation blueprints, budgets, or palette strategy |
| One interpretation per Generation Run | One current Artistic Intent authority; no sanctioned competing interpretive side channels |
| Fail closed | Incomplete, incoherent, or insufficiently grounded interpretation must not pretend to be ready for planning |
| Ownership before convenience | Interpretation writes only what it owns; later domains may not invent private intent to bypass it |
| Think like an experienced paint-by-number artist | Prefer painter-facing artistic significance over pixel completeness |
| Never replace observational evidence | Build on Visual Evidence; do not rewrite it as a shortcut |
| Remain independent from the Painting Engine | Interpretation is generation authorship only |

---

## Place in the Architecture

```
Import
    ↓
Scene Understanding
    └── Visual Analysis → Visual Evidence
    ↓
Artistic Interpretation   ← this domain (first creative domain)
    ↓
Artwork Planning
    ↓
Artwork Authoring
    …
```

### Pipeline role

| Position | Meaning |
|----------|---------|
| After Visual Analysis | Requires current Visual Evidence sufficient to interpret |
| Before Artwork Planning | Supplies stable Artistic Intent that planning must respect |
| Before Artwork Authoring | Constrains lawful authorship without authoring structure |
| Before Region Construction | Constrains lawful construction without constructing regions |
| Before Geometry Refinement | Intent remains a constraint on lawful geometric change |
| Before Quality Validation | Provides the fidelity-to-intent standard later judgement uses |

Artistic Interpretation is the bridge from observational truth to authorship purpose.

---

## Responsibilities

Artistic Interpretation owns **artistic significance**.

### Core responsibilities

1. **Determine artistic significance**  
   Judge which evidenced elements matter for a paint-by-number reading of the source.

2. **Determine preservation priority**  
   Decide what must be protected against later convenience-driven loss.

3. **Determine simplification priority**  
   Decide where observed complexity may later be calmed or released — as interpretive priority, not executed change.

4. **Determine structural hierarchy**  
   Distinguish structures that carry artistic identity from incidental fragmentation.

5. **Determine detail hierarchy**  
   Separate detail that should survive authorship from detail that may later be calmed or released.

6. **Produce coherent Artistic Intent**  
   Consolidate findings into one durable interpretive truth for the run.

7. **Preserve evidence provenance**  
   Keep Artistic Findings and Intent traceable to the Visual Evidence and Source Identity that grounded them.

8. **Produce deterministic interpretation**  
   Emit explicit, reviewable interpretive outcomes for the same evidence and configuration.

9. **Record interpretation confidence**  
   Express how strongly the interpretive reading is supported by the available evidence.

10. **Enrich interpretive graph meaning**  
    Attach intent anchors and interpretive relationships to the Artwork Graph without creating authored regions.

11. **Constrain later lawful change**  
    Provide intent that Planning, Authoring, Construction, Refinement, and Validation must respect.

### Responsibility boundary in one sentence

Artistic Interpretation decides what matters artistically; Artwork Planning decides how the artwork will be generated from that understanding.

---

## Non-Responsibilities

Artistic Interpretation must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Create regions | Region Construction |
| Refine geometry / boundaries | Region Construction / Geometry Refinement |
| Merge colours | Artwork Planning / Region Construction |
| Generate palettes | Artwork Planning / Region Construction |
| Assign paint numbers | Label Planning / palette realisation rules |
| Place labels | Label Planning |
| Optimise paintability | Paintability Evaluation / Geometry Refinement |
| Validate finished artwork quality | Quality Validation |
| Publish artwork / write export packages | Publication & Export |
| Create an Artwork Plan (budgets, difficulty posture, palette strategy, region-budget contracts) | Artwork Planning |
| Rewrite Visual Evidence | Scene Understanding / Visual Analysis |
| Re-observe raw source imagery | Scene Understanding / Visual Analysis |
| Consume Observations as primary input | Scene Understanding owns observations; Interpretation judges Visual Evidence only |
| Re-admit source material | Import |
| Compensate inside the Painting Engine | Nobody — fix generation instead |

### Clarifying “simplification”

Artistic Interpretation may record **Simplification Intent** and related Artistic Findings.

It must not execute simplification by mutating regions, geometry, palettes, or evidence.

Executing structural or colour change remains owned by later domains under plan and intent constraints.

---

## Relationship to Existing Architecture

### Visual Evidence Model / Visual Analysis

| Layer | Role relative to interpretation |
|-------|----------------------------------|
| Visual Evidence Model | Vocabulary of observational facts interpretation judges |
| Visual Analysis | Produced the structured evidence body |
| Artistic Interpretation | Derives artistic meaning from that evidence |

Interpretation **reads** Visual Evidence.  
It does not become a second observational authority.

### Scene Understanding

Scene Understanding owns observation and the facet that stores structured evidence.

Artistic Interpretation consumes the **Visual Evidence** produced for that understanding.  
It does not consume Observations, re-analyse the admitted source, or act as a parallel observation domain.

### Canonical Artwork Model

Artistic Interpretation is the **primary writer** of the Artistic Intent facet.

Artistic Findings are the structured interpretive content that constitute and explain that intent.

| Model interaction | Rule |
|-------------------|------|
| Reads | Visual Evidence (via the Scene Understanding evidence body); Source Identity for provenance; authoring configuration for interpretive posture |
| Writes | Artistic Intent facet, including Artistic Findings and Interpretation Confidence |
| Enriches | Interpretive Artwork Graph anchors and relationships |
| Must never modify | Visual Evidence, Source Identity, Artwork Plan, Palette Design, Region Design, Geometry, Paintability Findings, Label Plan, Quality Record, Publication Readiness |

### Artwork Planning

| Relationship | Meaning |
|--------------|---------|
| Artistic Interpretation | Determines what matters artistically |
| Artwork Planning | Determines how that understanding will be authored |

Planning **reads** Artistic Findings / Intent and Interpretation Confidence.  
It must not replace Interpretation, invent a private competing intent, or re-consume Visual Evidence as planning authority.

### Artwork Authoring

Artwork Authoring executes the Artwork Plan while remaining faithful to Artistic Intent.

Authoring must not reinterpret meaning as a local convenience escape.

### Artwork Quality Model

Artistic Interpretation shapes later quality by defining fidelity-to-intent and detail-preservation posture.

It does not write the Quality Record or Publication Readiness.

Quality Validation later asks whether authored results remain faithful to this interpretive understanding.

### Artwork Graph

Artistic Interpretation adds:

- Intent anchors
- Emphasis / preservation / simplification-affinity relationships
- Interpretive links from analysis entities toward authorship posture

It does **not** create structural region/boundary/label graph hearts.

---

## Inputs

### Accepted inputs

Artistic Interpretation accepts only trustworthy Visual Evidence as its observational foundation:

| Input | Meaning |
|-------|---------|
| Structural Visual Evidence | Observed organisation of forms, masses, separations, and structural relationships |
| Colour Visual Evidence | Observed colour organisation, continuity, and relationships — not palette commitment |
| Spatial Visual Evidence | Observed spatial arrangement, orientation, density, and neighbourhood cues |
| Cross-domain Visual Evidence | Integrity / correlation evidence across domains that supports or qualifies interpretation |

Supporting non-observational inputs required for lawful, deterministic runs:

| Input | Source | Purpose |
|-------|--------|---------|
| Source Identity | Import | Provenance linkage |
| Authoring configuration (conceptual) | Run configuration | Deterministic interpretation posture — not a finished artwork plan |

### Forbidden inputs

Artistic Interpretation must **not** consume:

| Forbidden input | Reason |
|-----------------|--------|
| Raw source imagery | Observation is complete; re-pixel analysis would recreate Scene Understanding / Visual Analysis |
| Observations | Observations are pre-evidence Scene Understanding records; Interpretation judges Visual Evidence only |
| Scene Understanding observation internals | Interpretation is not a second observation pass |
| Region models | Regions do not exist yet and would invert the pipeline |
| Geometry | Geometry authorship is later |
| Artwork Plan | Planning consumes Interpretation; Interpretation must not require a plan |
| Palette Design / paint numbers / labels | Later authorship artefacts |
| Paintability Findings / Quality Record | Later evaluative artefacts |

Artistic Interpretation must not proceed as if successful when Cross-domain / integrity Visual Evidence says the evidence body is insufficient — unless an explicit, reviewable degraded-interpretation policy is part of configuration and still deterministic.

---

## Outputs

Artistic Interpretation produces architectural concepts — not algorithms, scores, or implementation types.

### Primary outputs

#### Artistic Findings

Structured interpretive outcomes that make artistic understanding explicit, auditable, and reusable.

Findings explain significance, hierarchy, preservation, simplification opportunity, and related artistic judgements grounded in Visual Evidence.

#### Artistic Intent

The durable Canonical Artwork Model facet that carries the run’s interpretive truth.

Artistic Findings populate and explain Artistic Intent. There is one interpretive authority for the run. Findings do not exist as a competing side channel beside Intent.

#### Preservation Intent

Interpretive posture describing what must be protected against later convenience-driven loss.

Preservation Intent is meaning, not geometry. Later domains realise protection under ownership rules; Interpretation does not lock shapes.

#### Simplification Intent

Interpretive posture describing where observed complexity may later be calmed, merged, or released.

Simplification Intent records opportunity and priority. It does not execute merges, splits, colour reduction, or region mutation.

#### Detail Intent

Interpretive posture distinguishing essential detail from releasable detail for paint-by-number authorship.

Detail Intent guides later planning and construction trade-offs without becoming a pixel-retention mandate.

#### Structural Importance

Interpretive hierarchy among evidenced structures — which forms carry identity, silhouette, or recognisable organisation that authorship should respect.

Structural Importance is artistic judgement about evidence, not a Region Model.

#### Artistic Confidence

Interpretive confidence in the artistic reading given the available Visual Evidence.

Artistic Confidence / Interpretation Confidence makes uncertainty explicit so Planning does not inherit false certainty.

### What these outputs are not

| Outputs are not… | Because… |
|------------------|----------|
| An Artwork Plan | Budgets, difficulty contracts, and palette strategy belong to Planning |
| Final regions or boundaries | Geometry authorship is later |
| Merge/split executions | Structural mutation is later |
| Palette assignments or paint numbers | Colour commitment and labelling are later |
| Paintability scores of authored regions | Those require constructed geometry |
| Replacement Visual Evidence | Evidence remains observational truth |
| Permission to skip Planning | Interpretation never replaces planning |

### Output destination

| Output | Destination | Purpose |
|--------|-------------|---------|
| Artistic Findings | Artistic Intent facet | Structured artistic understanding |
| Artistic Intent | Canonical Artwork Model | Durable authorship purpose for the run |
| Preservation / Simplification / Detail Intent | Within Artistic Intent / Findings | Explicit interpretive posture for later domains |
| Structural Importance | Within Artistic Intent / Findings | Explicit hierarchy for later domains |
| Artistic Confidence | Within Artistic Intent / Findings | Trust and sufficiency signalling for planning readiness |
| Intent anchors / interpretive relationships | Artwork Graph | Relational expression of what matters artistically |

---

## Ownership

### What Artistic Interpretation owns

- Artistic Findings
- Artistic Intent (the Artistic Intent facet of the Canonical Artwork Model)
- Interpretation Confidence / Artistic Confidence as interpretive truth
- Intent anchors and interpretive relationships it creates in the Artwork Graph
- Deterministic interpretive behaviour for the same Visual Evidence and configuration
- Local coherence validation of its interpretive outputs

### What it contributes

- Artist-first meaning for the run
- Explicit emphasis, preservation, hierarchy, and releasable-detail posture
- A stable input contract for Artwork Planning
- Constraints that protect fidelity-to-intent during later refinement and validation
- Explainable artistic rationale for Studio audit and future regression

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Source admission | Import |
| Observations | Scene Understanding |
| Visual Evidence creation | Scene Understanding / Visual Analysis |
| Evidence category definitions | Visual Evidence Model |
| Region Model | Region Model / Region Construction |
| Geometry | Region Construction / Geometry Refinement |
| Palette | Artwork Planning / Region Construction |
| Paintability | Paintability Evaluation |
| Quality Validation | Quality Validation |
| Annotation / Label Plan | Annotation & Label Planning |
| Publication | Publication & Export |
| Artwork Plan | Artwork Planning |
| Painting behaviour | Painting Engine / Jeska app |

---

## Lifecycle

### Architectural lifecycle

```
Visual Evidence
        │
        ▼
Artistic Interpretation
        │
        ▼
Artistic Findings
        │
        ▼
Artistic Intent
        │
        ▼
Artwork Planning
```

### Lifecycle ownership

| Stage | Artistic Interpretation state | Owner of stage meaning |
|-------|------------------------------|------------------------|
| Understood | Eligible once Visual Evidence is current and integrity allows interpretation | Scene Understanding / Visual Analysis supply evidence |
| Interpreted | Artistic Findings written; Artistic Intent current; Interpretation Confidence recorded | **Artistic Interpretation** |
| Planned and beyond | Intent remains durable constraint and fidelity standard | Artwork Planning and later domains consume Intent; they do not own it |

### Persistence

Artistic Findings / Intent persist throughout the remainder of the authoring run:

```
Visual Evidence (durable observational truth)
    + Artistic Intent / Findings (durable interpretive truth)
        → Artwork Plan
            → Authored Regions / Geometry / Labels / Quality / Publication
```

Later domains **build upon** intent. They do not erase it for local convenience.

### Stability for Artwork Planning

Artistic Interpretation completes when:

1. Artistic Findings are written
2. Artistic Intent is current in the Canonical Artwork Model
3. Preservation, Simplification, Detail, Structural Importance, and Artistic Confidence posture are expressed within that intent
4. Interpretive graph anchors/relationships express that intent
5. Local interpretation coherence is validated
6. Planning may treat intent as a stable input

Artwork Planning must not require Interpretation to keep mutating intent during planning, except via an intentional re-interpretation pass.

### Re-interpretation

Intentional re-interpretation:

- Produces new current Artistic Findings / Intent
- Invalidates dependent facets (plan, regions, geometry, labels, quality, readiness) under Canonical Artwork Model rules
- Does not rewrite Visual Evidence unless observation / analysis is also intentionally re-run

### Invalidation from upstream

If Scene Understanding / Visual Analysis is intentionally re-run, prior Artistic Intent becomes invalidated until Artistic Interpretation runs again against the new Visual Evidence.

---

## Determinism

Artistic Interpretation must be deterministic.

### Determinism rule

The same:

- current Visual Evidence body
- Source Identity linkage
- authoring / interpretation configuration

must always produce the same Artistic Findings and Artistic Intent.

### What determinism forbids

| Forbidden dependency | Why |
|----------------------|-----|
| Random sampling presented as authority | Non-reproducible artworks |
| Wall-clock or race-sensitive outcomes | Unstable runs |
| Hidden per-run subjective variation | Breaks audit and regression |
| Non-reviewable “model creativity” without fixed configuration identity | Intent cannot be replayed |
| Silent re-interpretation mid-pipeline | Downstream domains lose a stable contract |
| Re-deriving intent from raw pixels | Bypasses Visual Evidence authority |

### Determinism and “artist-like” judgement

Thinking like an artist does **not** mean non-deterministic taste.

It means applying a reviewable, configuration-bound interpretive policy that prefers painter-facing artistic significance over mechanical completeness.

Human Studio overrides are lawful only when written through this domain’s ownership and remaining explicit in the model — still producing a determinate intent state for the run after the override is applied.

### Determinism under configuration

Different difficulty, collection, style, abstraction, or genre postures may yield different findings for the same evidence.

That is still deterministic if posture is part of the run configuration identity.

Architecture must not vary; posture may.

---

## Guarantees

Artistic Interpretation guarantees:

1. **Determinism** — Same Visual Evidence and configuration produce the same Artistic Findings / Intent.
2. **Evidence grounding** — Findings are judgements about current Visual Evidence, not a silent second observation store.
3. **Explicit intent** — Artistic understanding is durable and reviewable in the Canonical Artwork Model.
4. **Non-execution** — Interpretation does not create regions, refine geometry, merge colours, generate palettes, assign paint numbers, place labels, optimise paintability, validate quality, or publish artwork.
5. **Artist-first posture** — Outcomes optimise for painter-facing artistic significance, not pixel reproduction.
6. **Planning readiness signalling** — Incomplete/incoherent interpretation does not pretend to be a stable planning input.
7. **Downstream constraint value** — Current intent remains the lawful constraint for planning, authoring, refinement, and fidelity judgement.
8. **No evidence destruction** — Interpretation never replaces or silently rewrites Visual Evidence.
9. **One interpretive authority** — One current Artistic Intent per Generation Run.
10. **Painting Engine independence** — No dependency on runtime painting compensation.

---

## Extension Philosophy

Future interpretation capabilities will evolve.

The architecture must allow deeper artistic understanding without changing Artistic Interpretation’s core responsibilities.

### Stable role under evolution

No matter how sophisticated interpretation becomes, Artistic Interpretation remains:

> the first creative domain that determines what artistic meaning should be derived from trustworthy Visual Evidence and records that understanding as deterministic Artistic Findings / Intent — without planning or generating the artwork.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Artistic styles | Configuration-bound interpretive posture; same domain role and ownership |
| Abstraction levels | Affect findings/intent deterministically via configuration |
| Genre-specific interpretation | Deepen finding categories / priorities inside Intent |
| Difficulty-aware interpretation | Configuration-bound bias over the same evidence body |
| Collection-wide artistic consistency | Shared posture across runs; still one Intent authority per Generation Run |
| Richer subject / focal findings | Deepen Artistic Findings categories |
| Human-in-the-loop intent overrides in Studio | Write through Intent ownership; remain explicit and determinate after apply |
| Replaceable interpretation strategies | Swap techniques behind stable Intent/Findings contracts |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Interpretation” that emits regions or boundaries | Steals construction |
| Interpretation that writes Artwork Plan budgets/palette strategy | Steals planning |
| Interpretation that rewrites Visual Evidence | Destroys observe/interpret boundary |
| Interpretation that re-reads raw pixels as authority | Bypasses Visual Evidence |
| Non-deterministic creative variation as authority | Breaks replay and quality regression |
| Runtime reinterpretation inside Painting Engine | Violates generation/painting boundary |
| Side-channel taste used by Export while Intent says otherwise | Creates competing authorship truth |
| Parallel interpretation pipelines per technique | Fragments one-run interpretive authority |

### Configuration vs architecture

Interpretation posture may vary by style, abstraction, genre, difficulty, or collection configuration.

Architecture must not vary per technique convenience. New capabilities extend findings/intent under this domain; they do not create parallel interpretation pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Algorithms or heuristics for importance, saliency-to-emphasis mapping, or detail ranking
- AI models or training regimes
- Numerical weights or scoring equations
- Swift types or storage schemas
- Thresholds for “enough interpretation”
- UI for intent visualisation or override tooling
- Artwork Planning internals beyond consumption of stable intent
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format

Those belong to later milestones after this architecture is accepted.

---

## Architectural Rules

1. **Artistic Interpretation is the first creative domain — everything before it is objective.**
2. **Artistic Interpretation determines what artistic meaning should be derived from Visual Evidence — not how the artwork will be generated.**
3. **Interpretation accepts Structural, Colour, Spatial, and Cross-domain Visual Evidence; it does not consume raw imagery, Observations, Region Models, or Geometry.**
4. **Artwork Planning, not Artistic Interpretation, owns generation planning.**
5. **Artwork Authoring, not Artistic Interpretation, owns plan execution.**
6. **Artistic Interpretation never creates regions, refines geometry, merges colours, generates palettes, assigns paint numbers, places labels, optimises paintability, validates quality, or publishes artwork.**
7. **Artistic Interpretation never replaces observational evidence.**
8. **Artistic Findings, Artistic Intent, and Interpretation Confidence are explicit, durable, and reusable by later domains.**
9. **There is one current Artistic Intent per Generation Run.**
10. **The same Visual Evidence and configuration always produce the same interpretive outcomes.**
11. **Intent constrains lawful later change; convenience may not silently discard it.**
12. **Simplification Intent may be recorded; structural or colour simplification may not be executed here.**
13. **Artistic Interpretation remains completely independent from the Painting Engine.**
14. **Extensions deepen interpretive understanding without changing the domain’s core responsibilities.**
15. **If a feature requires planning, geometry authorship, palette commitment, labelling, quality scoring, or publication, it does not belong in Artistic Interpretation.**

If a proposed change violates these rules, redesign the change — do not collapse interpretation into planning, observation, or segmentation.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Artistic Interpretation domain summary defers to this document for role definition.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Defines the Artistic Intent facet this domain writes.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Intent anchors and interpretive relationships.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Fidelity-to-intent and detail preservation depend on this domain’s outputs.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Observation domain preceding evidence production.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Observational evidence vocabulary interpretation judges.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Produces structured Visual Evidence consumed by interpretation.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Consumes Artistic Findings / Intent as the generation blueprint input.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.22); realises Artwork Plan as Artwork Representation; Intent is preserved through plan lineage.
- `Documentation/GENERATION_ENGINE_3_IMPLEMENTATION_ROADMAP.md` — Implementation sequencing; Artistic Interpretation follows Visual Analysis.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; intent is generation-internal unless a future format opts in.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for generation defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
