# Generation Engine 3 – Paintability Evaluation Architecture

**Milestone:** E3.15  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Paintability Evaluation  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Paintability Evaluation Exists](#why-paintability-evaluation-exists)
4. [Guiding Principles](#guiding-principles)
5. [Place in the Generation Pipeline](#place-in-the-generation-pipeline)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Evaluation Philosophy](#evaluation-philosophy)
9. [Paintability Findings](#paintability-findings)
10. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
11. [Inputs and Outputs](#inputs-and-outputs)
12. [Lifecycle](#lifecycle)
13. [Ownership](#ownership)
14. [Guarantees](#guarantees)
15. [Extension Philosophy](#extension-philosophy)
16. [Non-Goals for This Document](#non-goals-for-this-document)
17. [Architectural Rules](#architectural-rules)
18. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Paintability Evaluation** for Generation Engine 3.

It defines how the engine evaluates authored artwork against the Artwork Quality Model from the perspective of the painter.

Generation Engine 3 exists to produce artwork that people enjoy painting.

Paintability Evaluation determines whether authored regions satisfy that goal.

Its purpose is to produce trustworthy evidence describing how paintable the authored artwork is.

It does not attempt to improve the artwork.

Improvement belongs to Geometry Refinement.  
Publication decisions belong to Quality Validation.

Paintability Evaluation measures.

It does not modify.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms or evaluation heuristics
- Numerical scoring formulas or thresholds
- Concrete encodings, memory layouts, or persistence schemas

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/REGION_MODEL_ARCHITECTURE.md`
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md`
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`

---

## Definition

**Paintability Evaluation** is the Generation Engine 3 evaluative subsystem that judges whether current authored Paintable Regions are fair, readable, accessible, and enjoyable to paint for a freehand-first painter — producing structured Paintability Findings and advisory candidate markers without mutating authored geometry or structure.

It answers:

> How paintable is the current authored artwork, and where are the painter-facing risks?

It does **not** answer:

> How should geometry be fixed?
> What should the artwork mean artistically?
> What is the generation blueprint?
> May this artwork be published?

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Region construction | What paintable units first realise the plan? | Region Construction |
| Geometry refinement | How is authored geometry improved? | Geometry Refinement |
| **Paintability evaluation** | **How paintable is the current authored artwork?** | **Paintability Evaluation** |
| Quality validation | Does whole authorship meet the publication bar? | Quality Validation |
| Publication | How is validated authorship projected? | Export |

Paintability Evaluation creates evidence.

It does not repair artwork.  
It does not redesign geometry.  
It does not decide publication readiness.

---

## Why Paintability Evaluation Exists

Paintability is too important to discover only after users struggle.

Without a dedicated evaluation domain:

| Failure without Paintability Evaluation | Consequence |
|-----------------------------------------|-------------|
| Fairness is informal opinion | Downstream domains guess what is hostile |
| Refinement has no structured targets | Cleanup becomes taste-driven or blind |
| Quality Validation lacks painter-facing evidence | Publication gates become opaque or incomplete |
| Domains silently “fix” while evaluating | Evaluation and mutation collapse into one unsafe step |
| Painting Engine is asked to compensate | Freehand First boundary erodes |

Paintability Evaluation exists so painter-facing risk is a **first-class, deterministic, non-mutating evidence surface** inside the Canonical Artwork Model — early enough to inform refinement, durable enough to inform Quality Validation, and honest enough never to pretend repair occurred when only measurement did.

---

## Guiding Principles

Paintability Evaluation should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same current authored state, plan posture, and configuration produce the same findings |
| Evaluate rather than modify | Write evidence and advisory markers; never mutate geometry or region structure |
| Preserve authored artwork | Leave Region Design, Geometry, palette identity, intent, and plan intact |
| Produce trustworthy evaluation evidence | Findings are structured, localisable, and usable without re-deriving meaning from pixels |
| Support Quality Validation | Supply painter-facing evidence that whole-artwork judgement can consume |
| Optimise for the human painting experience | Judge for a freehand-first painter, not a tap-to-fill convenience model |
| Remain independent from the Painting Engine | Evaluation never relies on runtime compensation or weakens painting rules |
| Respect planned difficulty / fairness posture | Interpret risks relative to the Artwork Plan, not against an unspoken private bar |
| Keep findings current or explicitly stale | After structural/geometry mutation, refresh or mark findings stale |
| Fail closed toward honesty | Absence of findings is not proof of paintability |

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
Artwork Authoring
    ├── Region Construction
    ├── Paintability Evaluation     ← measures current authorship
    ├── Geometry Refinement         ← may act on findings
    ├── Label Planning
    ├── Quality Validation          ← consumes findings as evidence
    └── Export
```

### Architectural role

| Layer | Role relative to Paintability Evaluation |
|-------|------------------------------------------|
| Region Construction / Geometry Refinement | Produce the authored structure being judged |
| Artwork Quality Model | Defines painter-facing quality meaning evaluation contributes evidence toward |
| Paintability Evaluation | Writes Paintability Findings and advisory candidates |
| Geometry Refinement | May lawfully act on findings; does not own evaluation |
| Quality Validation | Consumes findings as contributing evidence; owns final readiness |
| Artwork Authoring | Coordinates evaluation within progressive enrichment and controlled loops |

### Standard ownership chain

Paintability Evaluation sits across **Author** evidence production that informs both further authorship and later **Validate**:

> Observe → Interpret → Plan → Author → **Validate** → Publish

Architecturally it is an evaluative domain: it measures authored artwork and records evidence. Mutation remains owned by construction/refinement; publication gating remains owned by Quality Validation.

---

## Responsibilities

Paintability Evaluation owns **painter-facing paintability evidence**.

### Core responsibilities

1. **Evaluate authored Paintable Regions**  
   Judge current regions against painter-facing concerns under the Region Model.

2. **Evaluate painting experience**  
   Assess whether the authored page is practical and enjoyable for a freehand-first painter.

3. **Evaluate completion fairness**  
   Identify risks that would make completing regions or the whole artwork unfairly difficult.

4. **Evaluate region readability**  
   Identify where region extent, separation, or neighbourhood clarity harms understanding while painting.

5. **Evaluate region accessibility**  
   Identify regions or parts of regions that are impractical to reach or fill fairly by hand.

6. **Evaluate practical paintability**  
   Surface boundary hostility, awkward forms, and other practical painting risks in current geometry/structure.

7. **Produce deterministic paintability findings**  
   Emit structured, reproducible Paintability Findings for the same inputs and configuration.

8. **Enrich the Canonical Artwork Model with evaluation evidence**  
   Write the Paintability Findings facet and attach evaluative meaning to the Artwork Graph.

9. **Emit advisory candidate markers where useful**  
   Mark merge/split/refinement candidates as options for owning mutation domains — never as silent structural changes.

10. **Support refresh after lawful mutation**  
    Re-evaluate or mark findings stale when geometry/structure changes under controlled loops.

---

## Non-Responsibilities

Paintability Evaluation must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Modify geometry | Geometry Refinement |
| Refine regions / rewrite topology as repair | Geometry Refinement / Region Construction |
| Re-plan artwork | Artwork Planning |
| Perform artistic interpretation | Artistic Interpretation |
| Create labels | Label Planning |
| Export artwork | Export |
| Decide publication readiness | Quality Validation / Export gate |
| Rewrite Artistic Intent, evidence, or Source Identity | Upstream owning domains |
| Weaken Painting Engine completion or input rules | Nobody — fix generation |
| Persist a private “fixed” artwork while reporting findings | Nobody — singular authored truth |

Evaluation annotates. Mutation and publication decisions belong elsewhere.

---

## Evaluation Philosophy

### Evaluate rather than repair

Paintability Evaluation’s value is honesty.

If a region is hostile, the correct act is to record that hostility clearly — not to silently reshape the region while pretending only measurement occurred.

Repair is a separate owned act by Geometry Refinement (or intentional structural re-entry), constrained by intent and plan.

### Produce objective evidence

Findings should be structured enough that:

- Geometry Refinement can identify lawful targets
- Quality Validation can judge whole-artwork readiness with painter-facing evidence
- Studio can inspect and explain risks
- Deterministic replay regenerates the same evidence

“Objective” here means architectural trustworthiness and reproducibility — not a claim that a single opaque score replaces structured findings.

### Preserve authored artwork

Evaluation is a read-and-record domain against current authored truth.

It must not:

- mutate Geometry or Region Design
- invent alternate region sets for scoring
- prefer preview/line-art images over Geometry authority

### Support deterministic decision making

Findings exist to make later decisions explainable and reproducible:

- whether to refine
- where to refine
- whether unresolved risk remains after refinement
- how Quality Validation weighs painter-facing concerns

### Inform Quality Validation

Paintability Findings are contributing evidence for whole-artwork quality judgement.

They are not themselves Publication Readiness.

Quality Validation may accept, demand further work, or reject/review based on the full quality bar — of which paintability evidence is a necessary part, not the whole.

### Judge for a freehand-first painter

Paintability is judged for a painter who paints freely by hand.

Evaluation must not assume Painting Engine clipping, snapping, auto-fill, or weakened completion rules will rescue hostile authorship.

---

## Paintability Findings

**Paintability Findings** are the structured evaluative meaning produced by this subsystem and stored in the Canonical Artwork Model.

They describe painter-facing risk and experience characteristics of the current authored artwork.

Exact encodings, score formulas, and thresholds are out of scope. Architecturally, findings are evidence — not mutations and not publication decisions.

### Architectural finding concepts

Findings may address concepts such as:

| Concept | Meaning |
|---------|---------|
| Region accessibility | Whether a region (or part of it) can be reached and filled fairly by hand |
| Brush suitability | Whether region form is practical for natural freehand brush motion |
| Completion fairness | Whether finishing regions / the page demands unfair effort or frustration |
| Boundary clarity | Whether shared/owned edges are intelligible and fair to paint against |
| Region readability | Whether painters can understand where regions begin and end |
| Practical painting difficulty | Local difficulty implied by current geometry/structure relative to plan posture |
| Overall painting experience | Broader painter-facing character of the authored page as an experience |

These are architectural concerns. They are not an exhaustive metric catalogue and not a scoring system.

### Finding properties (conceptual)

A useful finding is conceptually able to express:

- **What** risk or experience concern is present
- **Where** it localises (region, boundary, neighbourhood, group, or artwork-level)
- **Severity** as structured evaluative meaning (not a mandated formula)
- **Relation to plan posture** (expected difficulty/fairness from the Artwork Plan)
- **Currency** (current vs stale after later mutation)
- **Actionability for owners** (enough for refinement/validation to act without re-deriving from pixels)

### Advisory candidate markers

Paintability Evaluation may also attach advisory markers to the Artwork Graph, such as:

- merge candidates
- split candidates
- refinement targets

These markers propose options. They do not rewrite regions.

Owning construction/refinement domains decide whether candidates become real structural or geometric changes under intent/plan constraints.

### What findings are not

| Misconception | Clarification |
|---------------|---------------|
| A geometry patch | Findings do not mutate Geometry |
| A new Artwork Plan | Findings do not re-plan |
| Publication Readiness | Quality Validation owns readiness |
| The whole Quality Record | Findings contribute paintability evidence; Quality Validation owns whole-artwork judgement |
| Painting Engine rules | Findings never redefine Freehand First behaviour |
| Optional logs | Findings are first-class model evidence |

---

## Relationship to Existing Architecture

### Region Model

Paintability Evaluation judges entities defined by the Region Model.

| Relationship | Meaning |
|--------------|---------|
| Reads region meaning | Identity, geometry, topology, palette assignment, significance, plan constraints |
| Writes paintability information | Attaches findings to regions / neighbourhoods without redefining what a region is |
| Preserves identity | Evaluation never mints, merges, or splits regions itself |

### Artwork Graph

Findings and candidates hang on the same graph they judge.

| Graph contribution | Meaning |
|--------------------|---------|
| Finding annotations | Localised painter-facing risk on Region, Boundary, Group, or Artwork |
| Candidate markers | Advisory merge/split/refinement options |
| No shadow topology | Evaluation does not invent a second relationship graph for “what we wish existed” |

### Artwork Quality Model

Paintability Evaluation is a contributing evaluator for painter-facing quality dimensions — especially Paintability, and related concerns such as region readability, boundary quality, completion fairness, and practical geometry hostility.

| Quality Model role | Paintability Evaluation role |
|--------------------|------------------------------|
| Defines what quality means | Supplies structured paintability evidence toward that meaning |
| Owns dimensional trade-off philosophy | Interprets risks relative to planned posture, not private taste |
| Quality Validation owns final assessment | Evaluation does not overwrite the Quality Record or readiness |

### Geometry Refinement

| Paintability Evaluation | Geometry Refinement |
|-------------------------|---------------------|
| Measures current geometry/structure | Mutates owned geometry/structure |
| Writes findings and candidates | May lawfully act on them |
| Does not repair | Improves under intent/plan constraints |
| Refreshes or stales findings after mutation | Causes dependent findings to need refresh when structure/geometry changes |

Evaluation and refinement are complementary. Collapsing them into one “fix while measuring” step is unlawful.

### Artwork Authoring

Paintability Evaluation operates under the Artwork Authoring execution domain and Authoring Contract.

It contributes evaluative enrichment during progressive authorship and controlled refinement loops:

1. Measure current authored state
2. Record findings/candidates
3. Allow owning mutation domains to act
4. Refresh findings after lawful change
5. Remain bounded and deterministic
6. Never escape into the Painting Engine

### Quality Validation

Paintability Findings become inputs to Quality Validation.

| Paintability Evaluation | Quality Validation |
|-------------------------|--------------------|
| Owns paintability evidence | Owns whole-artwork Quality Record |
| Does not decide readiness | Owns Publication Readiness |
| Contributes painter-facing risk meaning | Weighs paintability with other quality dimensions |
| May indicate unresolved hostility | May accept, demand refinement, or reject/review |

Findings inform readiness. They are not readiness.

### Canonical Artwork Model

Primary write target:

| Facet | Role |
|-------|------|
| Paintability Findings | Primary writer — structured painter-facing evaluation evidence |

Evaluation may also enrich Artwork Graph annotations/candidates that express the same evaluative meaning relationally.

---

## Inputs and Outputs

### Reads

| Input | Source | Purpose |
|-------|--------|---------|
| Region Design | Region Construction (+ lawful refinement updates) | Structure being judged |
| Current Geometry | Region Construction / Geometry Refinement | Painter-facing form being judged |
| Palette assignments | Palette Design realisation | Colour-identity context for neighbourhood/experience judgement |
| Artwork Plan | Artwork Planning | Expected difficulty / fairness / quality posture |
| Artwork Graph relationships | Shared authored truth | Neighbourhood, boundary, grouping context |
| Artistic Intent (as constraint context) | Artistic Interpretation | Avoid judging against abandoned interpretive purpose; do not rewrite intent |
| Authoring configuration | Run configuration | Deterministic evaluation posture |
| Artwork Quality Model | Quality architecture | Painter-facing quality meaning to evaluate against |

### Evaluates

| Target | Meaning |
|--------|---------|
| Authored Paintable Regions | Accessibility, readability, practical form |
| Boundaries / neighbourhoods | Clarity, hostility, relational painting risk |
| Region set / page experience | Completion fairness and overall painting experience |
| Current geometry vs plan posture | Whether risks are disproportionate to intended difficulty/fairness |

### Evidence it creates

| Output | Meaning |
|--------|---------|
| Paintability Findings facet | Structured current (or explicitly stale) painter-facing evidence |
| Localised finding annotations | Graph-attached risk meaning |
| Advisory candidate markers | Merge/split/refinement options for owning mutation domains |
| Deterministic evaluative closure for the Evaluated stage | Model is enriched with measurable paintability evidence |

### Deliberately does not modify

| Forbidden write target | Reason |
|------------------------|--------|
| Geometry | Owned by Construction initially; Refinement thereafter |
| Region Design / topology | Owned by Construction; lawful updates by Refinement |
| Artistic Intent / Findings | Owned by Artistic Interpretation |
| Artwork Plan | Owned by Artwork Planning |
| Visual Evidence / Source Identity | Owned by observation / Import |
| Label Plan | Owned by Label Planning |
| Quality Record / Publication Readiness | Owned by Quality Validation / Export gate |
| Painting Engine runtime behaviour | Outside generation |
| Consumer save / progress data | Jeska application |

---

## Lifecycle

Paintability Evaluation occupies the **Evaluated** movement in Artwork Authoring and may re-run after refinement.

```
Planned
    ↓
Constructed          ← Region Construction
    ↓
Evaluated            ← Paintability Evaluation (initial findings)
    ↓
Refined              ← Geometry Refinement (may act on findings)
    ↓
Evaluated (refresh)  ← Paintability Evaluation refreshes currency
    ↓
Labelled             ← Label Planning
    ↓
Validated            ← Quality Validation consumes findings as evidence
    ↓
Published            ← Export
```

### How findings become inputs for Quality Validation

1. Paintability Evaluation writes current Paintability Findings against authored structure/geometry.
2. Geometry Refinement may improve form under constraints; findings that depend on changed structure become stale until refreshed.
3. Paintability Evaluation refreshes findings so evidence refers to current authorship.
4. Quality Validation reads current findings as contributing painter-facing evidence into the Quality Record and Publication Readiness decision.
5. Unresolved hostile findings may support reject/review or demand further refinement — but readiness authority remains with Quality Validation.

### Currency rules

| Situation | Findings state |
|-----------|----------------|
| Just evaluated against current geometry/structure | Current |
| Geometry/topology lawfully changed afterward | Stale until refreshed |
| Intent/plan intentionally rewritten upstream | Invalidated with dependent facets until lawful rebuild/re-evaluation |
| Diagnostic prior findings retained | History only; never export authority |

### Lifecycle completeness

The Evaluated stage is complete only when Paintability Findings are present and coherent for the current authored state (or explicitly marked with lawful evaluative status). Skipping paintability evaluation is not an optimisation strategy.

---

## Ownership

### What Paintability Evaluation owns

- The Paintability Findings facet
- Painter-facing evaluative annotations and advisory candidate markers on the Artwork Graph
- Deterministic paintability evidence for the same inputs and configuration
- Currency discipline for findings after mutation (refresh or explicit stale marking)
- Local evaluative coherence of paintability evidence
- The guarantee that evaluation does not mutate authored artwork

### What it contributes

- Trustworthy evidence of how enjoyable, practical, and fair the authored artwork is to paint
- Actionable targets and options for Geometry Refinement
- Painter-facing evidence for Quality Validation
- Studio-inspectable explanation of painting risk
- Protection against discovering hostility only after publication/consumption

### What it guarantees

See [Guarantees](#guarantees).

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Region creation | Region Construction |
| Geometry mutation / refinement | Geometry Refinement |
| Artwork Plan | Artwork Planning |
| Artistic Intent | Artistic Interpretation |
| Whole-artwork Quality Record | Quality Validation |
| Publication Readiness | Quality Validation / Export gate |
| Label placement | Label Planning |
| Package projection | Export / `EXPORT_FORMAT.md` |
| Painting behaviour | Painting Engine / Jeska app |
| Artwork Authoring execution philosophy | Artwork Authoring |
| Artwork Quality Model definition | `ARTWORK_QUALITY_MODEL.md` |

---

## Guarantees

Paintability Evaluation guarantees:

1. **Non-mutation** — Evaluation records evidence; it does not modify geometry, topology, intent, or plan.
2. **Structured findings** — Paintability evidence is structured and localisable, not only an opaque pass/fail bit.
3. **Determinism** — Same current authored state, plan posture, and configuration produce the same findings.
4. **Freehand-first judgement** — Risks are judged for a freehand painter, not rescued by assumed runtime compensation.
5. **Plan-relative interpretation** — Difficulty/fairness posture from the Artwork Plan informs evaluation context.
6. **Model enrichment** — Findings live in the Canonical Artwork Model / Artwork Graph as first-class evidence.
7. **Refinement informativeness** — Findings/candidates are sufficient for owning mutation domains to act without re-deriving from pixels.
8. **Validation support** — Current findings are consumable by Quality Validation as contributing evidence.
9. **Currency honesty** — Findings are current or explicitly stale after dependent mutation.
10. **Painting Engine independence** — Evaluation never weakens or depends on Painting Engine compensation.
11. **No readiness pretence** — Findings are not Publication Readiness and do not invent readiness.
12. **Extensible stability** — New finding classes may be added without changing this evaluative role.

---

## Extension Philosophy

Future paintability assessments will evolve.

The subsystem should support additional evaluation capabilities without changing its architectural role.

### Stable role under evolution

No matter how assessment methods change, Paintability Evaluation remains:

> the non-mutating subsystem that produces deterministic painter-facing paintability evidence and advisory candidates about current authored artwork for refinement and Quality Validation.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| New finding / risk classes | Extend Paintability Findings; keep structured and deterministic |
| Richer locality / neighbourhood evidence | Attach to Artwork Graph entities without creating a shadow topology |
| Difficulty-conditioned evaluation posture | Via Artwork Plan / configuration; same ownership |
| Studio visualisation of findings | Inspect model evidence; do not bypass ownership |
| Targeted re-evaluation after refinement | Refresh currency without re-running unrelated upstream domains |
| Additional candidate marker kinds | Remain advisory; mutation stays with owning domains |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Evaluation” that mutates geometry | Steals refinement |
| Evaluation that decides publication readiness | Steals Quality Validation |
| Private score-only pipelines with no model findings | Breaks first-class evidence |
| Non-deterministic exploratory judgement as authority | Breaks reproducibility |
| Painting Engine runtime paintability rescue as generation substitute | Violates generation/painting boundary |
| Using findings to justify silent plan/intent rewrite | Steals planning/interpretation |

### Configuration vs architecture

Evaluation aggressiveness and posture may vary with difficulty/collection configuration already expressed in the plan and run posture.

Architecture must not vary per metric convenience. New assessments extend Paintability Evaluation under this role; they do not create parallel judgement pipelines preferred over the Canonical Artwork Model.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Numerical scoring formulas or weights
- Threshold tables or pass/fail equations
- Evaluation heuristics or algorithms
- Merge/split selection methods
- Geometry encodings
- Swift types, classes, actors, or orchestration APIs
- UI for findings visualisation beyond ownership expectations
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format
- Replacement of Quality Validation

Those belong to later measurement and implementation milestones after this architecture is accepted.

---

## Architectural Rules

1. **Paintability Evaluation measures authored artwork; it does not modify it.**
2. **Paintability Findings are first-class Canonical Artwork Model evidence.**
3. **Evaluation judges for a freehand-first painter and never assumes Painting Engine compensation.**
4. **Findings inform Geometry Refinement; they do not perform refinement.**
5. **Findings inform Quality Validation; they do not decide Publication Readiness.**
6. **Advisory candidates never silently rewrite regions or geometry.**
7. **Deterministic authored state + plan posture + configuration must yield deterministic findings.**
8. **After geometry/structure mutation, findings are refreshed or explicitly marked stale.**
9. **Evaluation does not re-plan, re-interpret, label, export, or construct.**
10. **There is no shadow evaluated artwork — evidence hangs on the one current authored truth.**
11. **Paintability Evaluation remains completely independent from the Painting Engine.**
12. **Future assessments extend this role; they do not bypass it or collapse evaluation into mutation.**

If a proposed change violates these rules, redesign the change — do not let measurement become repair or publication authority.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle; enjoyable, fair paint-by-number authorship.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Paintability Evaluation domain summary defers to this document for role definition.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model; defines Paintable Region entities evaluation judges.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Creates the authored foundation evaluation measures.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Mutates geometry in response to findings; does not own evaluation.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Hosts the Paintability Findings facet.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Relational structure on which findings and candidates hang.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality meaning paintability evidence contributes toward.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Execution domain and controlled-loop discipline under which evaluation runs.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Plan posture that frames expected difficulty/fairness.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Authoritative Quality Validation architecture (Milestone E3.16); consumes findings as evidence for publication readiness.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Authoritative Annotation & Label Planning architecture (Milestone E3.17); communicates regions; does not evaluate paintability.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; evaluation does not publish.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for hostile generation.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
