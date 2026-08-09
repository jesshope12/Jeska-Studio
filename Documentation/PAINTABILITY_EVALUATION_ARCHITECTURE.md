# Generation Engine 3 – Paintability Evaluation Architecture

**Milestone:** E3.31  
**Version:** 2.0.0  
**Status:** Authoritative Architecture — Paintability Evaluation  
**Last updated:** 2026-08-09

This document supersedes the Milestone E3.15 Paintability Evaluation boundaries where they conflict — especially domain position after Geometry Refinement, input authority limited to authoritative Refined Geometry outputs, non-mutating evaluation ownership, and separation from Quality Validation.

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Paintability Evaluation Exists](#why-paintability-evaluation-exists)
4. [Design Principles](#design-principles)
5. [Place in the Architecture](#place-in-the-architecture)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [What Is Being Evaluated](#what-is-being-evaluated)
9. [What Constitutes Paintability](#what-constitutes-paintability)
10. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
11. [Inputs](#inputs)
12. [Outputs](#outputs)
13. [Ownership](#ownership)
14. [Lifecycle](#lifecycle)
15. [Provenance and Lineage](#provenance-and-lineage)
16. [Diagnostics](#diagnostics)
17. [Failure Model](#failure-model)
18. [Determinism](#determinism)
19. [Downstream Boundary](#downstream-boundary)
20. [Implementation Sequence](#implementation-sequence)
21. [Guarantees](#guarantees)
22. [Extension Philosophy](#extension-philosophy)
23. [Non-Goals for This Document](#non-goals-for-this-document)
24. [Architectural Rules](#architectural-rules)
25. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Paintability Evaluation** for Generation Engine 3.

It defines how the engine evaluates whether completed Refined Geometry can support a usable, coherent, and deterministic paint-by-number experience.

Paintability Evaluation is the **first evaluative domain after Geometry Refinement**.

Everything before this domain admits, observes, interprets, plans, authors, constructs, and refines.  
Everything after this domain validates overall quality, annotates, and publishes.

Paintability Evaluation answers:

> Can this refined geometry support the intended paint-by-number interaction?

It does **not** answer:

- How should geometry be refined?
- What paintable regions should first exist?
- What should the artwork mean artistically?
- What is the generation blueprint?
- Does the completed artwork satisfy overall Generation Engine 3 quality requirements?
- May this artwork be published?

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms, heuristics, or scoring formulas
- Thresholds, weights, or numerical bars
- Geometric repair techniques
- Concrete encodings for findings, decisions, or confidence

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/REGION_MODEL_ARCHITECTURE.md`
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — upstream domain that supplies `evaluationReady` Refined Geometry
- `Documentation/ARTWORK_QUALITY_MODEL.md` — quality meaning paintability evidence contributes toward
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — next evaluative authority after this domain
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — painting must not compensate for hostile generation

---

## Definition

**Paintability Evaluation** is the Generation Engine 3 domain that judges whether authoritative Refined Geometry is suitable for Jeska paint-by-number interaction — recording Paintability Evaluation Decisions, Paintability Confidence, and Paintability State as durable evaluative truth for the Generation Run — without mutating Refined Geometry, reconstructing regions, or deciding publication readiness.

It behaves like an experienced paint-by-number reviewer examining a finished refined page and deciding whether a freehand-first painter can use it fairly — without redrawing the page, inventing a new design, or approving it for release.

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Region construction | What paintable units first realise the plan? | Region Construction |
| Geometry refinement | How should authored geometry be refined? | Geometry Refinement |
| **Paintability evaluation** | **Can the resulting refined geometry support paint-by-number interaction?** | **Paintability Evaluation** |
| Quality validation | Does the completed generated artwork satisfy overall quality requirements? | Quality Validation |
| Annotation | Where should guidance be placed? | Annotation & Label Planning |
| Publication | How is validated authorship projected? | Publication & Export |

Geometry Refinement improves.  
Paintability Evaluation evaluates.  
Quality Validation judges publication fitness.

These responsibilities must never collapse into one domain.

---

## Why Paintability Evaluation Exists

Refined geometry is not automatically paintable.

Without a dedicated paintability domain:

| Failure without Paintability Evaluation | Consequence |
|-----------------------------------------|-------------|
| Paintability is informal opinion | Downstream domains guess what is hostile |
| Quality Validation lacks painter-facing evidence | Publication gates become opaque or incomplete |
| Geometry Refinement is asked to evaluate its own success | Mutation and judgement collapse into one unsafe step |
| Hostile regions reach painters undiscovered | Freehand First boundary erodes |
| Domains silently “fix” while evaluating | Evaluation pretends to be repair |

Paintability Evaluation exists so painter-facing suitability is a **first-class, deterministic, non-mutating evidence surface** grounded in authoritative Refined Geometry — durable enough for Quality Validation, honest enough never to pretend repair occurred when only measurement did.

---

## Design Principles

Paintability Evaluation must follow established Generation Engine 3 principles:

| Principle | Meaning |
|-----------|---------|
| Single responsibility | Evaluate paintability of Refined Geometry; do nothing else |
| Deterministic execution | Identical refined inputs, provenance, and configuration produce identical evaluation outcomes |
| Immutable upstream ownership | Never mutate Refined Geometry, Region Construction, or Geometry Refinement outputs |
| Explicit ownership | Own only Paintability Evaluation artefacts |
| Provenance preservation | Preserve Geometry Refinement provenance and add evaluation provenance |
| Lineage preservation | Keep every evaluation result traceable to originating refined geometry |
| Diagnostic transparency | Record evaluation execution, decisions, confidence, readiness, and failures |
| Fail-closed execution | Invalid or incomplete Geometry Refinement blocks evaluation; incomplete evaluation blocks Quality Validation |
| No cross-domain responsibility leakage | Do not refine geometry, validate overall quality, annotate, or publish |
| No premature downstream behaviour | Do not implement Quality Validation, Annotation, or Publication |

Additional domain principles:

| Principle | Meaning |
|-----------|---------|
| Evaluate rather than modify | Write evaluation truth; never mutate geometry or region structure |
| Freehand-first judgement | Judge for a painter who paints freely by hand; never assume Painting Engine compensation |
| Honesty over optimism | Absence of evaluation is not proof of paintability |
| Downstream of Geometry Refinement only | Begin only after Geometry Refinement reaches `evaluationReady` |

---

## Place in the Architecture

### Generation Engine 3 pipeline

```text
Infrastructure
        ↓
Canonical Artwork Model
        ↓
Import
        ↓
Scene Understanding
        ↓
Visual Analysis
        ↓
Artistic Interpretation
        ↓
Artwork Planning
        ↓
Artwork Authoring
        ↓
Region Construction
        ↓
Geometry Refinement
        ↓
Paintability Evaluation     ← this domain
        ↓
Quality Validation
        ↓
Annotation & Label Planning
        ↓
Publication
```

Paintability Evaluation sits **immediately after Geometry Refinement** and **immediately before Quality Validation**.

### Architectural role

| Layer | Role relative to Paintability Evaluation |
|-------|------------------------------------------|
| Geometry Refinement | Supplies authoritative Refined Geometry in `evaluationReady` state |
| Paintability Evaluation | Judges whether that refined geometry supports paint-by-number interaction |
| Quality Validation | Consumes authoritative Paintability Evaluation as contributing evidence; owns publication readiness |
| Annotation & Label Planning | Later guidance planning against current authored truth |
| Publication | Projects only after Quality Validation accepts readiness |

### Standard ownership chain

Paintability Evaluation sits in the **Validate** stage family of:

> Observe → Interpret → Plan → Author → **Validate** → Publish

It is an evaluative domain. It measures authored refined geometry and records evidence. Mutation remains owned by Region Construction / Geometry Refinement. Whole-artwork publication gating remains owned by Quality Validation.

### Relation to earlier pipeline models

Earlier architecture drafts placed Paintability Evaluation before Geometry Refinement so findings could drive refinement loops.

Under the completed Geometry Refinement domain (E3.24–E3.30), Geometry Refinement publishes `evaluationReady` Refined Geometry as the authoritative input boundary for evaluation.

This document therefore establishes Paintability Evaluation as a **downstream, non-mutating consumer** of that boundary. Geometry Refinement remains the owner of geometric improvement. Paintability Evaluation does not become a second refinement authority, and unsuitable geometry is recorded — not repaired — by this domain.

---

## Responsibilities

Paintability Evaluation owns **painter-facing paintability evaluation of authoritative Refined Geometry**.

### Core responsibilities

1. **Evaluate Refined Geometry for paintability**  
   Judge whether completed refined geometry can support usable paint-by-number interaction.

2. **Evaluate region usability**  
   Assess whether paintable units are practical as interactive painting units.

3. **Evaluate region accessibility**  
   Identify regions or parts of regions that are impractical to reach or fill fairly by hand.

4. **Evaluate region readability**  
   Identify where region extent, separation, or neighbourhood clarity harms understanding while painting.

5. **Evaluate region interaction suitability**  
   Assess whether region form and neighbourhood relationships support coherent freehand interaction.

6. **Evaluate geometric paintability**  
   Surface painter-facing risk arising from refined form and boundary geometry.

7. **Evaluate region-level and structural paintability**  
   Judge local region risk and broader structural / neighbourhood painting risk.

8. **Produce Paintability Evaluation Decisions**  
   Emit structured, deterministic evaluation decisions that explain paintability judgement.

9. **Assemble authoritative Paintability Evaluation**  
   Consolidate evaluation decisions into one coherent Paintability Evaluation product for Quality Validation.

10. **Record Paintability Confidence and Paintability State**  
    Make evaluation certainty and domain readiness explicit without upgrading upstream confidence.

11. **Preserve provenance and lineage**  
    Keep every evaluation result traceable to Geometry Refinement and originating Region Construction lineage.

12. **Record diagnostics**  
    Describe evaluation execution, validation, consolidation, confidence, readiness, and failures.

13. **Fail closed**  
    Refuse to publish authoritative evaluation when Geometry Refinement inputs are invalid, incomplete, inconsistent, or not `evaluationReady`.

---

## Non-Responsibilities

Paintability Evaluation must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Change Refined Geometry | Geometry Refinement |
| Repair, merge, split, or reshape regions | Geometry Refinement / Region Construction |
| Alter topology or region identity | Geometry Refinement / Region Construction |
| Rewrite geometry provenance | Geometry Refinement / Region Construction |
| Perform Geometry Refinement | Geometry Refinement |
| Reconstruct regions | Region Construction |
| Reinterpret artistic meaning | Artistic Interpretation |
| Re-plan artwork | Artwork Planning |
| Re-author Artwork Representation | Artwork Authoring |
| Re-observe imagery / rewrite Visual Evidence | Scene Understanding / Visual Analysis |
| Decide publication readiness | Quality Validation |
| Write Quality Record | Quality Validation |
| Place labels / annotation | Annotation & Label Planning |
| Publish packages | Publication & Export |
| Weaken Painting Engine completion or input rules | Nobody — fix generation |
| Persist a private “fixed” artwork while reporting evaluation | Nobody — singular authored truth |

If geometry is unsuitable for painting, Paintability Evaluation records that fact.

It does not fix the geometry.

Any future correction belongs to an explicitly owned upstream or separate domain — not to Paintability Evaluation.

---

## What Is Being Evaluated

### Object of evaluation

The authoritative subject of Paintability Evaluation is:

**completed Refined Geometry**

produced by Geometry Refinement and published in the Geometry Refinement domain state:

`evaluationReady`

### Evaluation subject boundary

| Included in the subject | Excluded from the subject |
|-------------------------|---------------------------|
| Authoritative Refined Geometry | Raw imagery / pixels |
| Geometry Refinement Decisions (as lineage / explanation of refined form) | Artwork Representation |
| Geometry Refinement Confidence (as upstream certainty context) | Artwork Plan |
| Provenance and lineage carried by Geometry Refinement | Artistic Intent / Artistic Findings |
| Generation Configuration posture for deterministic evaluation | Visual Evidence / Scene observations |
| | Paintability data invented outside this domain |

Paintability Evaluation evaluates the geometry as a paintable structure.

It does not re-open authorship, planning, or interpretation to invent a different subject of evaluation.

---

## What Constitutes Paintability

### Conceptual definition

**Paintability** is the suitability of refined geometry for a usable, coherent, and deterministic Jeska paint-by-number experience for a freehand-first painter.

Paintability is painter-facing suitability.

It is not geometric elegance for its own sake.  
It is not artistic reinterpretation.  
It is not overall publication quality.  
It is not a claim that the Painting Engine will compensate for hostility.

### Dimensions of evaluation

Architecture establishes the following evaluation dimensions. They define **what** may be judged. They do not define **how** judgement is calculated.

| Dimension | Meaning |
|-----------|---------|
| Region usability | Whether a region functions as a practical painting unit |
| Region accessibility | Whether a region (or part of it) can be reached and filled fairly by hand |
| Region readability | Whether painters can understand where regions begin and end |
| Region interaction suitability | Whether region form and neighbourhood support coherent freehand interaction |
| Geometric paintability | Whether refined form and boundary geometry are fair to paint against |
| Region-level paintability | Local painter-facing suitability of individual regions |
| Structural paintability | Broader structural / neighbourhood / page-level painting suitability |

These are architectural concerns.

They are not an exhaustive metric catalogue.  
They are not scoring formulas.  
They are not thresholds.  
They are not heuristics.

### Decision categories owned by this domain

Paintability Evaluation owns evaluation decisions in categories such as:

| Decision category | Meaning |
|-------------------|---------|
| Region usability | Usability judgements about paintable units |
| Region accessibility | Accessibility judgements for freehand reach and fill |
| Region readability | Readability judgements about extent and separation |
| Interaction suitability | Interaction / neighbourhood suitability judgements |
| Geometric paintability | Form and boundary paintability judgements |
| Structural paintability | Structural / page-level paintability judgements |
| Evaluation priority | Deterministic evaluation sequencing / priority posture |
| Confidence | Paintability Confidence markers as decision content |

Later implementation milestones may refine category vocabulary under this ownership. They must not invent algorithms in this architecture document.

### What paintability is not

| Misconception | Clarification |
|---------------|---------------|
| A geometry patch | Evaluation does not mutate Geometry |
| A refinement proposal authority | Geometry Refinement owns geometric improvement |
| A new Artwork Plan | Evaluation does not re-plan |
| Publication Readiness | Quality Validation owns readiness |
| The whole Quality Record | Evaluation contributes paintability evidence; Quality Validation owns whole-artwork judgement |
| Painting Engine rules | Evaluation never redefines Freehand First behaviour |
| Upstream confidence upgrade | Paintability Confidence is owned here and must not rewrite Construction / Refinement confidence |

---

## Relationship to Existing Architecture

### Geometry Refinement

| Geometry Refinement | Paintability Evaluation |
|---------------------|-------------------------|
| Improves authored geometry | Evaluates resulting refined geometry |
| Owns Refined Geometry | Reads Refined Geometry; never owns or mutates it |
| Publishes `evaluationReady` | Begins only when `evaluationReady` is present |
| Answers “How should geometry be refined?” | Answers “Is the resulting geometry suitable for painting?” |

Paintability Evaluation must never answer Geometry Refinement’s question.

### Region Construction / Region Model

Paintability Evaluation judges entities whose structural foundation was created by Region Construction and whose painter-facing form was refined by Geometry Refinement.

It preserves Region Model lineage through Geometry Refinement provenance. It does not reconstruct regions or redefine what a Paintable Region is.

### Artwork Quality Model

Paintability Evaluation is a contributing evaluator for painter-facing quality dimensions — especially paintability and related fairness / readability / accessibility concerns.

| Artwork Quality Model | Paintability Evaluation |
|-----------------------|-------------------------|
| Defines what quality means | Supplies structured paintability evidence toward that meaning |
| Owns dimensional trade-off philosophy | Interprets painter-facing suitability without inventing private publication bars |
| Quality Validation owns final assessment | Evaluation does not overwrite the Quality Record or readiness |

### Quality Validation

| Paintability Evaluation | Quality Validation |
|-------------------------|--------------------|
| Asks: can this geometry support paint-by-number interaction? | Asks: does the completed artwork satisfy overall quality requirements? |
| Owns Paintability Evaluation artefacts | Owns Quality Record and Publication Readiness |
| Contributes painter-facing evidence | Weighs paintability with other quality dimensions |
| Does not decide readiness | Owns publication authority |

Findings / evaluation results inform readiness. They are not readiness.

### Canonical Artwork Model

Paintability Evaluation may enrich the Canonical Artwork Model with owned evaluative artefacts (for example Paintability Findings / Paintability Evaluation records) under later implementation milestones.

It must not write Geometry, Region Design, Artistic Intent, Artwork Plan, Label Plan, Quality Record, or Publication Readiness.

### Artwork Graph

Evaluation evidence may hang on the same authored graph it judges.

Evaluation must not invent a shadow topology of “what we wish existed,” and must not rewrite region identity or relationships.

### Painting Engine

Paintability Evaluation remains completely independent from the Painting Engine.

Evaluation never relies on runtime compensation, clipping, snapping, auto-fill, or weakened completion rules to rescue hostile authorship.

---

## Inputs

### Accepted inputs

Paintability Evaluation consumes only the authoritative Geometry Refinement boundary required to evaluate paintability:

| Input | Meaning |
|-------|---------|
| Refined Geometry | Authoritative refined geometric truth in Geometry Refinement `evaluationReady` state |
| Geometry Refinement Decisions | Structured refinement decisions that populate and explain Refined Geometry |
| Geometry Refinement Confidence | Upstream refinement certainty context; never upgraded by this domain |
| Provenance | Source Identity and run / artwork linkage preserved through Geometry Refinement |
| Lineage | Region Construction → Geometry Refinement lineage carried by the refined domain |
| Generation Configuration | Deterministic evaluation posture — difficulty, collection, style, size class, and related configuration identity |

### Forbidden inputs

Paintability Evaluation must **not** directly consume:

| Forbidden input | Reason |
|-----------------|--------|
| Raw source imagery / pixel data | Observation is complete; re-pixel analysis would recreate upstream domains |
| Scene observations | Observations are pre-evidence Scene Understanding records |
| Visual Evidence | Evidence grounded Intent; Intent grounded Plan; Plan grounded Representation; Construction and Refinement already realised those domains |
| Artistic Findings | Findings belong to Interpretation; they are not a parallel paintability authority |
| Artistic Intent | Intent remains upstream interpretive truth; evaluation judges refined geometry, not reinterpretation |
| Artwork Plan | Plan remains upstream executable blueprint; evaluation does not re-plan |
| Artwork Representation | Representation remains authored execution truth; evaluation does not re-author |
| Paintability data invented outside this domain | This domain owns paintability evaluation artefacts |

Paintability Evaluation must not proceed when Geometry Refinement outputs are absent, incomplete, inconsistent, or not `evaluationReady`.

---

## Outputs

Paintability Evaluation produces architectural concepts — not algorithms, scores, or implementation types.

### Primary outputs

#### Paintability Evaluation

The durable authoritative evaluation product for the Generation Run.

Paintability Evaluation Decisions populate and explain the Paintability Evaluation. There is one Paintability Evaluation authority for the run. Decisions do not exist as a competing side channel beside the Paintability Evaluation.

The Paintability Evaluation is painter-facing evaluative truth about Refined Geometry. It is not Refined Geometry, not Quality Record, and not Publication Readiness.

#### Paintability Evaluation Decisions

Structured evaluation outcomes that make paintability judgement explicit, auditable, and reusable.

Decisions explain how Refined Geometry was judged for paintability — without absorbing Geometry Refinement, Quality Validation, annotation, or publication.

#### Paintability Confidence

Evaluation confidence in the Paintability Evaluation given available Refined Geometry, Geometry Refinement Confidence, and configuration.

Paintability Confidence is owned by Paintability Evaluation.

It must remain separate from:

- Region Construction Confidence
- Geometry Refinement Confidence
- Quality Validation Confidence / publication judgement

Paintability Evaluation must never upgrade upstream confidence.

#### Paintability State

Explicit evaluative state for the run — what Paintability Evaluation is incomplete, coherent, validation-ready, or invalidated.

Paintability State makes progression reviewable. It is not Geometry ownership, not Quality Record, and not Publication Readiness.

#### Paintability Diagnostics

Diagnostics describing evaluation execution, validation, consolidation, confidence assembly, readiness transition, and failures.

Diagnostics never become a hidden input to later decisions.

### What these outputs are not

| Outputs are not… | Because… |
|------------------|----------|
| Refined Geometry | Geometry Refinement remains upstream geometric truth |
| Region Construction Decisions | Construction remains upstream structural authorship |
| Geometry Refinement Decisions rewritten | Evaluation preserves refinement lineage; it does not reinterpret refinement |
| Quality Record | Quality Validation owns whole-artwork judgement |
| Publication Readiness | Quality Validation / Export gate own readiness |
| Labels / annotation | Annotation & Label Planning remain later |
| Permission to mutate geometry | Evaluation never repairs |
| Permission to skip Quality Validation | Paintability never replaces publication authority |

### Output destination

| Output | Destination | Purpose |
|--------|-------------|---------|
| Paintability Evaluation Decisions | Paintability Evaluation | Structured painter-facing judgement |
| Paintability Evaluation | Canonical Artwork Model / owned evaluative facet | Durable evaluation truth for the run |
| Paintability State | Within Paintability Evaluation | Explicit readiness and progression signalling |
| Paintability Confidence | Within Paintability Evaluation | Trust and sufficiency signalling for Quality Validation |
| Paintability Diagnostics | Generation Run diagnostics | Transparent evaluation audit trail |

---

## Ownership

### What Paintability Evaluation owns

- Paintability Evaluation as authoritative evaluative truth
- Paintability Evaluation Decisions
- Paintability Confidence
- Paintability State
- Paintability Diagnostics concerning this domain
- Deterministic evaluation behaviour for the same Refined Geometry, provenance, and configuration
- Local coherence validation of its evaluation outputs
- The guarantee that evaluation does not mutate authored refined geometry

### What it contributes

- Trustworthy evidence of whether refined geometry supports paint-by-number interaction
- Painter-facing evidence for Quality Validation
- Studio-inspectable explanation of painting risk
- Protection against discovering hostility only after publication/consumption
- A stable downstream contract that does not force Quality Validation to inspect Geometry Refinement internals

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Source admission | Import |
| Observations / Visual Evidence | Scene Understanding / Visual Analysis |
| Artistic Findings / Artistic Intent | Artistic Interpretation |
| Artwork Plan | Artwork Planning |
| Artwork Representation | Artwork Authoring |
| Region Model creation | Region Construction |
| Refined Geometry / Geometry mutation | Geometry Refinement |
| Whole-artwork Quality Record | Quality Validation |
| Publication Readiness | Quality Validation / Export gate |
| Label placement | Annotation & Label Planning |
| Package projection | Publication & Export |
| Painting behaviour | Painting Engine / Jeska app |
| Artwork Quality Model definition | `ARTWORK_QUALITY_MODEL.md` |

---

## Lifecycle

### Domain readiness contract from Geometry Refinement

Paintability Evaluation begins only after Geometry Refinement has successfully reached:

```text
evaluationReady
```

That state means:

> Geometry Refinement has completed and its output is ready for Paintability Evaluation.

It does **not** mean paintability is validated, artwork quality is validated, or artwork is publishable.

### Architectural lifecycle

```text
Geometry Refinement → evaluationReady
        ↓
Paintability Evaluation admitted / eligible
        ↓
Paintability Evaluation executed
        ↓
Paintability Evaluation assembled
        ↓
validationReady
        ↓
Quality Validation
```

### Paintability State (conceptual)

Architecture requires Paintability State to distinguish at least:

| State concept | Meaning |
|---------------|---------|
| Incomplete | Evaluation has not produced a coherent authoritative result |
| Coherent | Evaluation exists but is not yet signalling validation readiness |
| Validation-ready | Authoritative Paintability Evaluation is ready for Quality Validation consumption |
| Invalidated | Prior evaluation voided by intentional upstream re-refinement / re-construction until rewritten |

Exact implementation vocabulary belongs to later Representation Framework milestones. Architecture requires these meanings; it does not freeze Swift enums in this document.

### Lifecycle ownership

| Transition | Owner |
|------------|-------|
| Geometry Refinement → `evaluationReady` | Geometry Refinement Assembly only |
| Paintability Evaluation → validation-ready | Paintability Evaluation Assembly only |
| Validation-ready → publication readiness | Quality Validation |

Strategy, Primary, and Secondary Paintability Evaluation subsystems must not publish authoritative validation-ready state.

Assembly owns authoritative consolidation and readiness transition after successful validation.

### Persistence

Paintability Evaluation persists as durable evaluative truth for the remainder of the run until invalidated by intentional upstream geometric/structural re-authorship.

```text
Refined Geometry (durable geometric truth)
    + Paintability Evaluation (durable evaluative truth)
        → Quality Validation / Annotation / Publication
```

Later domains build upon Paintability Evaluation. They do not erase it for local convenience.

### Invalidation from upstream

If Geometry Refinement is intentionally re-run, prior Paintability Evaluation becomes invalidated until Paintability Evaluation runs again against the new `evaluationReady` Refined Geometry.

---

## Provenance and Lineage

### Provenance chain

Paintability Evaluation must preserve provenance from Geometry Refinement and extend it with evaluation provenance:

```text
Construction Provenance
        ↓
Geometry Refinement Provenance
        ↓
Paintability Evaluation Provenance
```

No provenance may disappear.  
No upstream provenance may be rewritten.

### Lineage chain

Every Paintability Evaluation result must remain traceable through:

```text
Imported Artwork
        ↓
Canonical Artwork
        ↓
Region Construction
        ↓
Geometry Refinement
        ↓
Paintability Evaluation
```

Every final Paintability Evaluation result must be traceable to:

- the originating Refined Geometry
- the Geometry Refinement execution
- the Paintability Evaluation execution

Lineage is additive. It is never rewritten.

---

## Diagnostics

Paintability Evaluation owns diagnostics concerning its own evaluation.

Diagnostics should describe:

- evaluation execution
- evaluation decisions
- confidence assembly
- readiness / lifecycle transition
- invalid inputs
- incomplete Geometry Refinement boundary
- failures
- evaluation results

Diagnostics must never become a hidden input to later decisions.

Diagnostics must never influence evaluation execution as a silent secondary channel.

---

## Failure Model

Paintability Evaluation is fail-closed.

### Invalid Geometry Refinement boundary

If required Geometry Refinement inputs are invalid, incomplete, inconsistent, or not `evaluationReady`:

```text
Invalid / incomplete Geometry Refinement
        ↓
Paintability Evaluation blocked
```

Consequences:

- evaluation must not proceed
- no partial authoritative Paintability Evaluation may be published
- no authoritative Decision Collection may be published
- no authoritative Paintability Confidence may be published
- Paintability State remains unchanged / non-validation-ready
- diagnostics are recorded
- Quality Validation is blocked

### Incomplete Paintability Evaluation

```text
Incomplete Paintability Evaluation
        ↓
Quality Validation blocked
```

No downstream domain may consume incomplete authoritative Paintability Evaluation results.

### Working collection / commit discipline

Architecture requires transactional behaviour:

```text
Working Collection
        ↓
Validation
        ↓
Commit
```

Failure must leave durable authoritative state unchanged.

---

## Determinism

Paintability Evaluation must be deterministic.

Identical:

- Refined Geometry
- Geometry Refinement state (`evaluationReady`)
- Geometry Refinement Decisions
- Geometry Refinement Confidence
- provenance / lineage
- Generation Configuration

must result in identical:

- evaluation decisions
- decision ordering
- assembled Paintability Evaluation
- Paintability Confidence
- Paintability State
- diagnostics where deterministic

Non-reviewable exploratory judgement is unlawful as authority.

This document defines the architectural requirement only. Deterministic algorithms belong to later milestones.

---

## Downstream Boundary

Paintability Evaluation feeds:

**Quality Validation**

It must expose only its authoritative outputs.

Quality Validation must not need to inspect Geometry Refinement internals.

### Publication contract to the next domain

```text
Geometry Refinement
        ↓
Authoritative Refined Geometry (evaluationReady)
        ↓
Paintability Evaluation
        ↓
Authoritative Paintability Evaluation (validation-ready)
        ↓
Quality Validation
```

### Authoritative surface for Quality Validation

| Exposed | Meaning |
|---------|---------|
| Paintability Evaluation | Authoritative painter-facing evaluation product |
| Paintability Evaluation Decisions | Structured evaluation explanation |
| Paintability Confidence | Evaluation certainty owned by this domain |
| Provenance / lineage | Traceability through Geometry Refinement and Region Construction |
| Diagnostics | Transparent evaluation audit trail |

### Not exposed as Paintability Evaluation ownership

| Not exposed as this domain’s product | Reason |
|--------------------------------------|--------|
| Raw Geometry Refinement internals as substitute for evaluation | Quality Validation consumes evaluation, not refinement machinery |
| Geometry mutation instructions | Evaluation does not repair |
| Publication Readiness | Quality Validation owns readiness |
| Labels | Annotation owns guidance |

This is the publication contract **to the next domain only**.

It is **not** artwork publication.

---

## Implementation Sequence

Paintability Evaluation follows the established Generation Engine 3 domain sequence:

```text
Architecture
        ↓
Representation Framework
        ↓
Strategy
        ↓
Primary subsystem
        ↓
Secondary subsystem
        ↓
Assembly
        ↓
Domain Validation
```

Nothing is skipped.  
Nothing is combined.  
Nothing is reordered.

| Milestone role | Responsibility |
|----------------|----------------|
| Architecture (this document) | Define purpose, ownership, inputs, outputs, lifecycle, boundaries |
| Representation Framework | Define durable Paintability Evaluation records, decisions, confidence, and state |
| Strategy | Decide how evaluation should be sequenced / prioritised under Refined Geometry lineage |
| Primary subsystem | Perform primary paintability evaluation commitments |
| Secondary subsystem | Perform complementary evaluation around primary commitments |
| Assembly | Consolidate authoritative Paintability Evaluation and advance domain readiness |
| Domain Validation | Prove the complete domain against this architecture |

This document is Architecture only. Later milestones must not begin until this architecture is accepted.

---

## Guarantees

Paintability Evaluation guarantees:

1. **Non-mutation** — Evaluation records evidence; it does not modify geometry, topology, region identity, intent, or plan.
2. **Downstream-only consumption of Geometry Refinement** — Evaluation begins only from authoritative `evaluationReady` Refined Geometry.
3. **Structured evaluation** — Paintability evidence is structured and explainable, not only an opaque pass/fail bit.
4. **Determinism** — Same refined inputs, provenance, and configuration produce the same evaluation outcomes.
5. **Freehand-first judgement** — Risks are judged for a freehand painter, not rescued by assumed runtime compensation.
6. **Confidence ownership** — Paintability Confidence remains owned here and never upgrades upstream confidence.
7. **Provenance and lineage preservation** — Upstream provenance/lineage is preserved and extended, never rewritten.
8. **Fail-closed honesty** — Invalid Geometry Refinement blocks evaluation; incomplete evaluation blocks Quality Validation.
9. **Validation support** — Authoritative Paintability Evaluation is consumable by Quality Validation without Geometry Refinement internals.
10. **No readiness pretence** — Paintability Evaluation is not Publication Readiness and does not invent readiness.
11. **Painting Engine independence** — Evaluation never weakens or depends on Painting Engine compensation.
12. **Extensible stability** — New evaluation decision classes may be added without changing this evaluative role.

---

## Extension Philosophy

Future paintability assessments will evolve.

The subsystem should support additional evaluation capabilities without changing its architectural role.

### Stable role under evolution

No matter how assessment methods change, Paintability Evaluation remains:

> the non-mutating domain that produces deterministic painter-facing paintability evaluation of authoritative Refined Geometry for Quality Validation.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| New paintability decision categories | Extend Paintability Evaluation Decisions; keep structured and deterministic |
| Richer locality / neighbourhood evidence | Attach to owned evaluation records / graph annotations without creating shadow topology |
| Configuration-conditioned evaluation posture | Via Generation Configuration; same ownership |
| Studio visualisation of evaluation | Inspect model evidence; do not bypass ownership |
| Additional complementary evaluation stages | Remain Primary / Secondary / Assembly under this domain sequence |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Evaluation” that mutates geometry | Steals Geometry Refinement |
| Evaluation that decides publication readiness | Steals Quality Validation |
| Direct consumption of raw imagery / Intent / Plan as substitute for Refined Geometry | Breaks downstream boundary |
| Private score-only pipelines with no durable evaluation product | Breaks first-class evidence |
| Non-deterministic exploratory judgement as authority | Breaks reproducibility |
| Painting Engine runtime paintability rescue as generation substitute | Violates generation/painting boundary |
| Using evaluation to justify silent plan/intent rewrite | Steals planning/interpretation |

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Numerical scoring formulas or weights
- Threshold tables or pass/fail equations
- Evaluation heuristics or algorithms
- Geometric repair techniques
- Region merge/split/selection methods
- Geometry encodings
- Swift types, classes, actors, protocols, or orchestration APIs
- Tests or fixtures
- UI for evaluation visualisation beyond ownership expectations
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format
- Replacement of Quality Validation
- Redesign of Geometry Refinement
- Roadmap reordering

Those belong to later measurement and implementation milestones after this architecture is accepted.

---

## Architectural Rules

1. **Paintability Evaluation evaluates authoritative Refined Geometry; it does not modify it.**
2. **Paintability Evaluation begins only after Geometry Refinement reaches `evaluationReady`.**
3. **Paintability Evaluation consumes Geometry Refinement outputs, provenance, lineage, and configuration — not raw imagery, Intent, Plan, Representation, or Visual Evidence.**
4. **Paintability Evaluation owns Paintability Evaluation, Decisions, Confidence, State, and Diagnostics only.**
5. **Paintability Confidence must never upgrade Region Construction Confidence or Geometry Refinement Confidence.**
6. **Paintability Evaluation informs Quality Validation; it does not decide Publication Readiness.**
7. **Paintability Evaluation must never perform Geometry Refinement, Region Construction, Annotation, or Publication.**
8. **Deterministic refined inputs + provenance + configuration must yield deterministic evaluation outcomes.**
9. **Invalid Geometry Refinement blocks Paintability Evaluation; incomplete Paintability Evaluation blocks Quality Validation.**
10. **Provenance and lineage are preserved and extended; they are never rewritten.**
11. **Assembly owns authoritative consolidation and validation-ready publication within this domain.**
12. **Paintability Evaluation remains completely independent from the Painting Engine.**
13. **Future assessments extend this role; they do not bypass it or collapse evaluation into mutation or publication authority.**
14. **Implementation follows Architecture → Framework → Strategy → Primary → Secondary → Assembly → Domain Validation with nothing skipped, combined, or reordered.**

If a proposed change violates these rules, redesign the change — do not let measurement become repair or publication authority.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle; enjoyable, fair paint-by-number authorship.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Paintability Evaluation domain summary defers to this document for role definition.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model; defines Paintable Region entities whose refined form is evaluated.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Creates the structural foundation refined geometry improves.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Upstream domain that publishes `evaluationReady` Refined Geometry.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Hosts owned evaluative artefacts under later implementation.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Relational structure on which evaluation evidence may hang.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality meaning paintability evidence contributes toward.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Next domain; consumes Paintability Evaluation as evidence for publication readiness.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Later guidance planning; does not evaluate paintability.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Publication projection after Quality Validation.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for hostile generation.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
