# Generation Engine 3 – Artistic Interpretation Architecture

**Milestone:** E3.7  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Artistic Interpretation  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Artistic Interpretation Exists](#why-artistic-interpretation-exists)
4. [Guiding Principles](#guiding-principles)
5. [Place in the Generation Pipeline](#place-in-the-generation-pipeline)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
9. [Inputs and Outputs](#inputs-and-outputs)
10. [Artistic Findings](#artistic-findings)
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

This document is the authoritative architectural definition of **Artistic Interpretation** for Generation Engine 3.

It defines how the engine moves from trustworthy visual evidence into deterministic artistic understanding.

Artistic Interpretation answers:

> What matters artistically?

It is **not** responsible for deciding how the artwork will be generated.

That belongs to Artwork Planning.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms, heuristics, or scoring formulas
- AI models or learning systems
- Concrete encodings for findings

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
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — domain that realises Artistic Findings as an executable generation blueprint

---

## Definition

**Artistic Interpretation** is the Generation Engine 3 domain that transforms structured visual evidence into deterministic artistic understanding — recorded as Artistic Findings and durable Artistic Intent in the Canonical Artwork Model.

It behaves like an experienced paint-by-number artist studying a reference and deciding which elements deserve emphasis, which details are essential, and which visual material may later be calmed or released — without yet drafting the page plan or drawing the regions.

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Observation | What is present? | Scene Understanding |
| Structured evidence | What can we confidently observe? | Visual Analysis → Visual Evidence Model |
| Artistic interpretation | What matters artistically? | **Artistic Interpretation** |
| Artwork planning | How should this artwork be generated as a paint-by-number design? | Artwork Planning |
| Region / geometry authorship | What paintable units realise the plan? | Region Construction / Geometry Refinement |

Interpretation is where “artist first” becomes architectural, not aspirational.

---

## Why Artistic Interpretation Exists

If Generation Engine 3 jumps from evidence to regions or plans, it collapses into mechanical authorship:

| Failure without interpretation | Consequence |
|--------------------------------|-------------|
| Every observed mass is treated as equally important | No hierarchy; cluttered or barren pages |
| Evidence becomes an automatic segmentation mandate | Over-segmentation and hostile micro-regions |
| Simplification happens without artistic rationale | Detail lost for convenience rather than intent |
| Planning invents meaning from pixels | Competing private “intent” across domains |
| Quality cannot judge fidelity-to-intent | No durable intent exists to be faithful to |

Artistic Interpretation exists so later domains inherit explicit artistic understanding — not raw evidence alone, and not silent algorithmic taste.

---

## Guiding Principles

Artistic Interpretation should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same evidence and configuration produce the same Artistic Findings / Intent |
| Think like an experienced paint-by-number artist | Prefer painter-facing artistic significance over pixel completeness |
| Preserve artistic intent | Make emphasis, preservation, and releasable material explicit and durable |
| Separate interpretation from planning | Decide what matters; do not author the generation plan |
| Never generate geometry | No regions, boundaries, or paintable shapes |
| Never replace observational evidence | Build on evidence; do not rewrite Visual Evidence as a shortcut |
| Produce reusable artistic understanding | One shared intent/findings body for Planning and later domains |
| Remain independent from the Painting Engine | Interpretation is generation authorship only |
| Optimise for painter experience | Significance serves enjoyable, fair, beautiful paint-by-number outcomes |
| Fail clearly | Incomplete or incoherent interpretation must not pretend to be ready for planning |

---

## Place in the Generation Pipeline

```
Import
    ↓
Scene Understanding
    └── Visual Analysis → Visual Evidence
    ↓
Artistic Interpretation   ← this domain
    ↓
Artwork Planning
    ↓
Region Construction
    …
```

### Pipeline role

| Position | Meaning |
|----------|---------|
| After Scene Understanding / Visual Analysis | Requires current structured visual evidence and observational integrity sufficient to interpret |
| Before Artwork Planning | Supplies stable artistic understanding that planning must respect |
| Before Region Construction | Constrains lawful construction without constructing regions |
| Before Geometry Refinement | Intent remains a constraint on lawful geometric change |
| Before Quality Validation | Provides the fidelity-to-intent standard later judgement uses |

Artistic Interpretation is the bridge from observational truth to authorship purpose.

---

## Responsibilities

Artistic Interpretation owns **artistic significance**.

### Core responsibilities

1. **Determine artistic significance**  
   Judge which observed elements matter for a paint-by-number reading of the source.

2. **Identify visually important subjects**  
   Recognise subject matter and focal material that deserve emphasis or protection.

3. **Recognise meaningful structures**  
   Distinguish structures that carry artistic identity from incidental fragmentation.

4. **Distinguish essential and non-essential detail**  
   Separate detail that should survive authorship from detail that may later be calmed or released.

5. **Understand composition**  
   Form an artistic reading of hierarchy, balance of attention, and compositional posture.

6. **Preserve artistic intent as durable model meaning**  
   Write Artistic Intent / Artistic Findings that later domains can trust and audit.

7. **Produce deterministic artistic findings**  
   Emit explicit, reviewable interpretive outcomes — not hidden taste inside a later stage.

8. **Enrich interpretive graph meaning**  
   Attach intent anchors and interpretive relationships to the Artwork Graph without creating authored regions.

9. **Constrain later lawful change**  
   Provide intent that Planning, Construction, Refinement, and Validation must respect.

### Responsibility boundary in one sentence

Artistic Interpretation decides what matters artistically; Artwork Planning decides how the artwork will be generated from that understanding.

---

## Non-Responsibilities

Artistic Interpretation must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Generate regions | Region Construction |
| Construct geometry / boundaries | Region Construction / Geometry Refinement |
| Simplify artwork as an executed rewrite of structure | Artwork Planning guidance + later owning domains that lawfully change structure |
| Merge regions | Region Construction / Geometry Refinement |
| Optimise paintability of authored regions | Paintability Evaluation / Geometry Refinement |
| Assign colours / commit palette | Artwork Planning / Region Construction |
| Place labels | Label Planning |
| Create an artwork plan (budgets, difficulty posture, palette strategy, region-budget contracts) | Artwork Planning |
| Rewrite visual evidence | Scene Understanding / Visual Analysis |
| Re-admit source material | Import |
| Judge final publication quality | Quality Validation |
| Write export packages | Export |
| Compensate inside the Painting Engine | Nobody — fix generation instead |

### Clarifying “simplification”

Artistic Interpretation may record **simplification opportunities** and **de-emphasis priorities** as Artistic Findings.

It must not execute simplification by mutating regions, geometry, or evidence.

Executing structural change remains owned by later domains under plan and intent constraints.

---

## Relationship to Existing Architecture

### Scene Understanding / Visual Analysis / Visual Evidence Model

| Layer | Role relative to interpretation |
|-------|----------------------------------|
| Scene Understanding | Provides the observation domain and current understanding facet |
| Visual Analysis | Produced the structured evidence body |
| Visual Evidence Model | Vocabulary of observational facts interpretation judges |
| Artistic Interpretation | Judges artistic significance of that evidence |

Interpretation **reads** evidence. It does not become a second observational authority.

### Canonical Artwork Model

Artistic Interpretation is the **primary writer** of the Artistic Intent facet.

Artistic Findings are the structured interpretive content that constitute and explain that intent.

| Model interaction | Rule |
|-------------------|------|
| Reads | Source Identity (for provenance), Scene Understanding / Visual Evidence |
| Writes | Artistic Intent facet, including Artistic Findings |
| Enriches | Interpretive Artwork Graph anchors and relationships |
| Must never modify | Visual Evidence, Source Identity, Artwork Plan, Palette Design, Region Design, Geometry, Paintability Findings, Label Plan, Quality Record, Publication Readiness |

### Artwork Graph

Artistic Interpretation adds:

- Intent anchors
- Emphasis / preservation / simplification-affinity relationships
- Interpretive links from analysis entities toward authorship posture

It does **not** create structural region/boundary/label graph hearts.

### Artwork Quality Model

Artistic Interpretation shapes later quality by defining fidelity-to-intent and detail-preservation posture.

It does not write the Quality Record or Publication Readiness.

Quality Validation later asks whether authored results remain faithful to this interpretive understanding.

---

## Inputs and Outputs

### Reads

| Input | Source | Purpose |
|-------|--------|---------|
| Structured visual evidence | Scene Understanding facet / Visual Evidence Model content | Observational foundation |
| Observational integrity | Visual Analysis / integrity evidence | Whether interpretation may lawfully proceed |
| Descriptive analysis graph meaning | Artwork Graph | Addressable evidence entities to judge |
| Authoring configuration (conceptual) | Run configuration | Deterministic interpretation posture (style/collection/difficulty bias) — not a finished artwork plan |
| Source Identity | Import | Provenance linkage |

Artistic Interpretation must not proceed as if successful when observational integrity says evidence is insufficient — unless an explicit, reviewable degraded-interpretation policy is part of configuration and still deterministic.

### Creates

| Output | Destination | Purpose |
|--------|-------------|---------|
| Artistic Findings | Artistic Intent facet | Structured artistic understanding |
| Artistic Intent | Canonical Artwork Model | Durable authorship purpose for the run |
| Intent anchors / interpretive relationships | Artwork Graph | Relational expression of what matters artistically |

### Enriches

- Interpretive links from observational analysis entities to intent anchors
- Composition and hierarchy readings as durable meaning
- Preservation / emphasis / releasable-detail posture

### Validates

- Local coherence of Artistic Findings / Intent
- That findings remain grounded in current evidence rather than inventing unseen subjects
- That interpretation is complete enough for Artwork Planning to begin
- Deterministic closure of the interpretation pass

### Deliberately does not modify

| Forbidden write target | Reason |
|------------------------|--------|
| Visual Evidence / Scene Understanding observational content | Owned by Scene Understanding / Visual Analysis |
| Source Identity | Owned by Import |
| Artwork Plan / Palette Design | Owned by Artwork Planning / realisation rules |
| Region Design / Geometry | Owned by construction/refinement |
| Paintability Findings | Owned by Paintability Evaluation |
| Label Plan | Owned by Label Planning |
| Quality Record / Publication Readiness | Owned by Quality Validation / export gate |
| Published package contents | Owned by Export |

---

## Artistic Findings

**Artistic Findings** are the structured interpretive outcomes of Artistic Interpretation.

They are architectural concepts — not algorithms, scores, or implementation types.

Findings make artistic understanding explicit, auditable, and reusable. Together they populate and explain the Artistic Intent facet.

### Finding categories (conceptual)

#### Subject importance

Which subjects or subject-like masses matter most to the artistic reading of the source.

#### Structural significance

Which structures carry identity, silhouette, or recognisable form that authorship should respect.

#### Detail importance

Which details are essential to recognisability or character, and which are non-essential for paint-by-number authorship.

#### Visual hierarchy

How attention should be ordered among observed parts for a calm, readable painting page.

#### Focal areas

Where the artwork’s artistic focus should live.

#### Simplification opportunities

Where observed complexity may later be calmed, merged, or released **as a planning/construction decision** — recorded as interpretive opportunity, not executed change.

#### Preservation priorities

What must be protected against later convenience-driven loss.

#### Composition observations

Artistic reading of balance, grouping of attention, calm fields vs active areas, and compositional posture suitable for paint-by-number design.

#### Emphasis and de-emphasis posture

What should be strengthened in the painter’s experience, and what should recede.

#### Fidelity posture

How strictly later authorship should remain tied to source appearance versus artistic readability — still as intent, not as a geometry algorithm.

#### Mood / readability posture

Interpretive posture toward calmness, clarity, and painter-facing readability appropriate to the configured authoring goals.

### What Artistic Findings are not

| Findings are not… | Because… |
|-------------------|----------|
| An artwork plan | Budgets, difficulty contracts, and palette strategy belong to Planning |
| Final regions or boundaries | Geometry authorship is later |
| Merge/split executions | Structural mutation is later |
| Palette assignments | Colour commitment is later |
| Paintability scores of authored regions | Those require constructed geometry |
| Replacement visual evidence | Evidence remains observational truth |
| Permission to skip Planning | Interpretation never replaces planning |

### Findings ↔ Intent

| Concept | Role |
|---------|------|
| Artistic Findings | Structured explanations of artistic significance |
| Artistic Intent | Durable facet that carries those findings as the run’s interpretive truth |

There is one interpretive authority for the run. Findings do not exist as a competing side channel beside Intent.

---

## Determinism

Artistic Interpretation must be deterministic.

### Determinism rule

The same:

- current visual evidence body
- source identity linkage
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

### Determinism and “artist-like” judgement

Thinking like an artist does **not** mean non-deterministic taste.

It means applying a reviewable, configuration-bound interpretive policy that prefers painter-facing artistic significance over mechanical completeness.

Human Studio overrides are lawful only when written through this domain’s ownership and remaining explicit in the model — still producing a determinate intent state for the run after the override is applied.

### Determinism under configuration

Different difficulty, collection, or style postures may yield different findings for the same evidence.

That is still deterministic if posture is part of the run configuration identity.

Architecture must not vary; posture may.

---

## Lifecycle

### Lifecycle position

| Stage | Artistic Interpretation state |
|-------|-------------------------------|
| Admitted / Understood | Eligible once evidence is current and integrity allows interpretation |
| Interpreted | Artistic Intent / Findings current |
| Planned and beyond | Intent remains durable constraint and fidelity standard |

### Persistence

Artistic Findings / Intent persist throughout the remainder of the authoring run:

```
Visual Evidence (durable observational truth)
    + Artistic Intent / Findings (durable interpretive truth)
        → Artwork Plan
            → Regions / Geometry / Labels / Quality / Publication
```

Later domains **build upon** intent. They do not erase it for local convenience.

### Stability for Artwork Planning

Artistic Interpretation completes when:

1. Artistic Findings are written
2. Artistic Intent is current in the Canonical Artwork Model
3. Interpretive graph anchors/relationships express that intent
4. Local interpretation coherence is validated
5. Planning may treat intent as a stable input

Artwork Planning must not require Interpretation to keep mutating intent during planning, except via an intentional re-interpretation pass.

### Re-interpretation

Intentional re-interpretation:

- Produces new current Artistic Findings / Intent
- Invalidates dependent facets (plan, regions, geometry, labels, quality, readiness) under Canonical Artwork Model rules
- Does not rewrite Visual Evidence unless observation is also intentionally re-run

### Invalidation from upstream

If Scene Understanding / Visual Analysis is intentionally re-run, prior Artistic Intent becomes invalidated until Artistic Interpretation runs again against the new evidence.

---

## Ownership

### What Artistic Interpretation owns

- The Artistic Intent facet of the Canonical Artwork Model
- Artistic Findings that constitute/explain that intent
- Intent anchors and interpretive relationships it creates in the Artwork Graph
- Deterministic interpretive behaviour for the same evidence and configuration
- Local coherence validation of its interpretive outputs

### What it contributes

- Artist-first meaning for the run
- Explicit emphasis, preservation, hierarchy, and releasable-detail posture
- A stable input contract for Artwork Planning
- Constraints that protect fidelity-to-intent during later refinement and validation
- Explainable artistic rationale for Studio audit and future regression

### What it guarantees

See [Guarantees](#guarantees).

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Source admission | Import |
| Visual evidence creation | Scene Understanding / Visual Analysis |
| Evidence category definitions | Visual Evidence Model |
| Artwork plan / palette strategy / region budgets | Artwork Planning |
| Region construction and topology | Region Construction |
| Geometry refinement | Geometry Refinement |
| Paintability evaluation | Paintability Evaluation |
| Label placement | Label Planning |
| Final quality assessment / readiness | Quality Validation |
| Package publication | Export |
| Painting behaviour | Painting Engine / Jeska app |

---

## Guarantees

Artistic Interpretation guarantees:

1. **Determinism** — Same evidence and configuration produce the same Artistic Findings / Intent.
2. **Explicit intent** — Artistic understanding is durable and reviewable in the Canonical Artwork Model.
3. **Evidence grounding** — Findings are judgements about current visual evidence, not a silent second observation store.
4. **Non-execution** — Interpretation does not generate regions, geometry, palettes, labels, or plans.
5. **Artist-first posture** — Outcomes optimise for painter-facing artistic significance, not pixel reproduction.
6. **Planning readiness signalling** — Incomplete/incoherent interpretation does not pretend to be a stable planning input.
7. **Downstream constraint value** — Current intent remains the lawful constraint for planning, construction, refinement, and fidelity judgement.
8. **No evidence destruction** — Interpretation never replaces or silently rewrites Visual Evidence.
9. **Painting Engine independence** — No dependency on runtime painting compensation.

---

## Extension Philosophy

Future interpretation techniques will evolve.

The architecture must allow deeper artistic understanding without changing Artistic Interpretation’s role.

### Stable role under evolution

No matter how sophisticated interpretation becomes, Artistic Interpretation remains:

> the domain that determines what matters artistically and records that understanding as deterministic Artistic Findings / Intent — without planning or generating the artwork.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Richer subject / focal findings | Deepen Artistic Findings categories |
| Collection or style interpretation postures | Configuration-bound posture; same domain role |
| Difficulty-oriented interpretive bias | Affects findings deterministically via configuration |
| Subject-preserving policies (portraits, icons, typography-like shapes) | Findings/priorities inside Intent |
| Human-in-the-loop intent overrides in Studio | Write through Intent ownership; remain explicit and determinate after apply |
| Stronger composition readings | Enrich findings; do not emit plans or geometry |
| Replaceable interpretation strategies | Swap techniques behind stable Intent/Findings contracts |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Interpretation” that emits regions or boundaries | Steals construction |
| Interpretation that writes Artwork Plan budgets/palette strategy | Steals planning |
| Interpretation that rewrites Visual Evidence | Destroys observe/interpret boundary |
| Non-deterministic creative variation as authority | Breaks replay and quality regression |
| Runtime reinterpretation inside Painting Engine | Violates generation/painting boundary |
| Side-channel taste used by Export while Intent says otherwise | Creates competing authorship truth |

### Configuration vs architecture

Interpretation posture may vary by collection, difficulty, or style configuration.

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

1. **Artistic Interpretation determines what matters artistically — not how the artwork will be generated.**
2. **Interpretation transforms visual evidence into deterministic Artistic Findings / Intent.**
3. **Artwork Planning, not Artistic Interpretation, owns generation planning.**
4. **Artistic Interpretation never generates regions, geometry, palettes, or labels.**
5. **Artistic Interpretation never replaces observational evidence.**
6. **Artistic Findings are explicit, durable, and reusable by later domains.**
7. **The same evidence and configuration always produce the same interpretive outcomes.**
8. **Intent constrains lawful later change; convenience may not silently discard it.**
9. **Simplification opportunities may be recorded; structural simplification may not be executed here.**
10. **Artistic Interpretation remains completely independent from the Painting Engine.**
11. **Extensions deepen interpretive understanding without changing the domain’s role.**
12. **If a feature requires planning or geometry authorship, it does not belong in Artistic Interpretation.**

If a proposed change violates these rules, redesign the change — do not collapse interpretation into planning or segmentation.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Artistic Interpretation domain summary defers to this document for role definition.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Defines the Artistic Intent facet this domain writes.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Intent anchors and interpretive relationships.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Fidelity-to-intent and detail preservation depend on this domain’s outputs.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Observation domain preceding interpretation.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Observational evidence vocabulary interpretation judges.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Produces structured evidence consumed by interpretation.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Authoritative Artwork Planning architecture (Milestone E3.8); consumes Artistic Findings / Intent as the generation blueprint input.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.9); must preserve Artistic Intent while executing the plan.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; intent is generation-internal unless a future format opts in.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for generation defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
