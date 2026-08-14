# Generation Engine 3 – Quality Validation Architecture

**Milestone:** E3.38  
**Version:** 2.0.0  
**Status:** Authoritative Architecture — Quality Validation  
**Last updated:** 2026-08-09

This document supersedes the Milestone E3.16 Quality Validation boundaries where they conflict — especially domain position after Paintability Evaluation and before Annotation & Label Planning, input authority limited to an explicit completed-generation boundary, non-mutating overall quality ownership, separation from Publication Readiness, and separation from Paintability Evaluation and Annotation & Label Planning.

Older Architecture v1.0 documents that still place Quality Validation after Label Planning, or treat Quality Validation as the finished-publication authority, are **non-authoritative for Quality Validation role definition** where they conflict with this document. Conflicts are recorded in [Architectural Conflicts](#architectural-conflicts).

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Quality Validation Exists](#why-quality-validation-exists)
4. [Design Principles](#design-principles)
5. [Place in the Architecture](#place-in-the-architecture)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [What Is Being Validated](#what-is-being-validated)
9. [What Constitutes Quality Validation](#what-constitutes-quality-validation)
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
20. [Architectural Questions Resolved](#architectural-questions-resolved)
21. [Implementation Sequence](#implementation-sequence)
22. [Guarantees](#guarantees)
23. [Extension Philosophy](#extension-philosophy)
24. [Architectural Conflicts](#architectural-conflicts)
25. [Non-Goals for This Document](#non-goals-for-this-document)
26. [Architectural Rules](#architectural-rules)
27. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Quality Validation** for Generation Engine 3.

It defines how the engine determines whether the completed generated artwork satisfies the overall quality requirements necessary for downstream **Annotation & Label Planning**.

Quality Validation is the **first overall-quality evaluative domain after Paintability Evaluation**.

Everything before this domain admits, observes, interprets, plans, authors, constructs, refines, and evaluates paintability.  
Everything after this domain plans annotation/labels and later publishes.

Quality Validation answers:

> Does the completed generated artwork satisfy the overall quality requirements necessary to continue to Annotation & Label Planning?

It does **not** answer:

- Can refined geometry support paint-by-number interaction? *(Paintability Evaluation)*
- How should geometry be refined? *(Geometry Refinement)*
- What paintable regions should first exist? *(Region Construction)*
- How should annotations and labels be planned? *(Annotation & Label Planning)*
- May this artwork be published as finished Jeska artwork? *(Publication)*
- What package bytes should be written? *(Publication / Export)*

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms, heuristics, or scoring formulas
- Thresholds, weights, or numerical bars
- Concrete encodings for findings, decisions, or confidence
- Framework records or strategies

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/REGION_MODEL_ARCHITECTURE.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md`
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — upstream domain that supplies `validationReady` Paintability Evaluation
- `Documentation/ARTWORK_QUALITY_MODEL.md` — quality meaning overall validation may judge against
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — next domain after this one
- `Documentation/PUBLICATION_ARCHITECTURE.md` — authoritative Publication architecture (E3.52); later domain after Annotation & Label Planning
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — historical E3.18; superseded for Publication role where conflicting
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — painting must not compensate for failed generation quality

---

## Definition

**Quality Validation** is the Generation Engine 3 domain that judges whether the completed generated artwork — after Artwork Authoring, Region Construction, Geometry Refinement, and Paintability Evaluation — is sufficiently coherent, complete, consistent, and suitable to proceed to Annotation & Label Planning — recording Quality Validation Decisions, Quality Validation Confidence, and Quality Validation State as durable evaluative truth for the Generation Run — without mutating upstream artefacts, without redoing Paintability Evaluation, without creating annotation plans, and without deciding finished publication readiness.

It behaves like an experienced quality editor examining a completed generated page and deciding whether it is fit to proceed to labelling — without redrawing the page, inventing a new design, placing numbers, or approving final release.

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Region construction | What paintable units first realise the plan? | Region Construction |
| Geometry refinement | How should authored geometry be refined? | Geometry Refinement |
| Paintability evaluation | Can the resulting refined geometry support paint-by-number interaction? | Paintability Evaluation |
| **Quality validation** | **Does the completed generated artwork satisfy overall quality requirements to continue?** | **Quality Validation** |
| Annotation | How should required paint-by-number annotations and labels be planned? | Annotation & Label Planning |
| Publication | How is validated authorship projected / may finished artwork be published? | Publication & Export |

Paintability Evaluation evaluates painter-facing suitability of refined geometry.  
Quality Validation judges overall completed-generation quality for Annotation readiness.  
Publication owns finished publication authority later.

These responsibilities must never collapse into one domain.

---

## Why Quality Validation Exists

Completed generation is not automatically valid for annotation planning.

Without a dedicated overall-quality domain:

| Failure without Quality Validation | Consequence |
|------------------------------------|-------------|
| Annotation begins because upstream stages finished | Unfit artwork receives labels and guidance |
| Paintability evidence has no overall-quality consumer | Painter-facing findings remain isolated from whole-artwork readiness |
| Geometry / region / authoring inconsistencies are discovered only at packaging | Failures surface too late |
| Domains silently “fix” while validating | Validation and mutation collapse into one unsafe step |
| Publication readiness is invented early | Annotation and publication collapse into one unsafe gate |
| Painting Engine is asked to compensate | Freehand First boundary erodes |

Quality Validation exists so overall completed-generation quality is a **first-class, deterministic, non-mutating evidence surface** grounded in an explicit authoritative input boundary — durable enough for Annotation & Label Planning to know whether planning may begin, honest enough never to pretend repair or publication approval occurred when only overall validation did.

---

## Design Principles

Quality Validation must follow established Generation Engine 3 principles:

| Principle | Meaning |
|-----------|---------|
| Single responsibility | Evaluate overall quality of the completed generated artwork for Annotation readiness; do nothing else |
| Deterministic execution | Identical authoritative inputs, provenance, and configuration produce identical validation outcomes |
| Immutable upstream ownership | Never mutate Artwork Authoring, Region Construction, Geometry Refinement, or Paintability Evaluation outputs |
| Explicit ownership | Own only Quality Validation artefacts |
| Provenance preservation | Preserve upstream provenance and add validation provenance |
| Lineage preservation | Keep every validation result traceable to originating upstream authorities |
| Diagnostic transparency | Record validation execution, decisions, confidence, readiness, rejection, and failures |
| Fail-closed execution | Invalid or incomplete upstream inputs block validation; incomplete validation blocks Annotation |
| No cross-domain responsibility leakage | Do not refine geometry, redo paintability, annotate, or publish |
| No premature downstream behaviour | Do not implement Annotation, Publication, or export behaviour |

Additional domain principles:

| Principle | Meaning |
|-----------|---------|
| Evaluate rather than modify | Write validation truth; never mutate upstream artefacts |
| Honesty over optimism | Absence of validation is not proof of quality |
| Downstream of Paintability Evaluation only | Begin only after Paintability Evaluation reaches `validationReady` |
| Annotation readiness is not publication readiness | Completing Quality Validation never means the artwork is publishable |
| Explicit input boundary | Consume only required authoritative inputs; do not reach backwards because earlier representations exist |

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
Paintability Evaluation
        ↓
Quality Validation          ← this domain
        ↓
Annotation & Label Planning
        ↓
Publication
```

Quality Validation sits **immediately after Paintability Evaluation** and **immediately before Annotation & Label Planning**.

### Architectural role

| Layer | Role relative to Quality Validation |
|-------|-------------------------------------|
| Paintability Evaluation | Supplies authoritative Paintability Evaluation in `validationReady` state |
| Geometry Refinement | Supplies authoritative Refined Geometry consumed only where Quality Validation has an explicit reason |
| Region Construction | Supplies authoritative Region Model consumed only where Quality Validation has an explicit reason |
| Artwork Authoring | Supplies authoritative Artwork Representation consumed only where Quality Validation has an explicit reason |
| Quality Validation | Judges overall completed-generation quality and Annotation readiness |
| Annotation & Label Planning | Begins only when Quality Validation publishes Annotation-ready authoritative output |
| Publication | Later projection / finished publication authority — not owned here |

### Standard ownership chain

Quality Validation sits in the **Validate** stage family of:

> Observe → Interpret → Plan → Author → **Validate** → Annotate → Publish

It is an evaluative domain. It measures completed generation results and records overall quality validation truth. Mutation remains owned by upstream authoring domains. Annotation planning remains owned by Annotation & Label Planning. Finished publication authority remains owned by Publication.

### Relation to earlier pipeline models

Earlier Architecture v1.0 drafts placed Quality Validation after Label Planning and treated it as the publication authority writing Publication Readiness for Export.

Under the completed Paintability Evaluation domain (E3.31–E3.37) and the current Engine 3 pipeline, Quality Validation is a **downstream, non-mutating consumer** of authoritative Paintability Evaluation and related completed-generation authorities, and a **gate for Annotation & Label Planning** — not for finished publication.

This document therefore establishes Quality Validation as:

- overall quality validation of the completed generated artwork
- Annotation readiness authority for the next domain
- **not** finished publication authority

Publication remains a later domain. Annotation remains a later domain. Paintability Evaluation remains the paintability authority.

---

## Responsibilities

Quality Validation owns **overall quality validation of the completed generated artwork for Annotation readiness**.

### Core responsibilities

1. **Validate overall artwork coherence**  
   Judge whether the completed generated artwork is coherent as a whole for continuation.

2. **Validate structural consistency**  
   Assess whether authored structure, regions, and refined geometry remain consistent with one another under the admitted input boundary.

3. **Validate region completeness**  
   Assess whether required region representation is complete enough for Annotation planning to begin.

4. **Validate geometry consistency**  
   Assess consistency of authoritative Refined Geometry relative to the completed generation result — without repairing geometry.

5. **Validate paintability result integrity**  
   Assess whether authoritative Paintability Evaluation is present, coherent, and valid as upstream evaluative truth — without redoing paintability evaluation or inventing new paintability decisions.

6. **Validate colour / palette consistency where represented by admitted authoritative data**  
   Where colour / palette meaning is carried by admitted authoritative downstream representations, judge consistency as overall quality evidence — without reopening Visual Analysis or Intent.

7. **Validate artwork completeness and generation integrity**  
   Confirm that required completed-generation authorities are present, identity-aligned, and coherent enough for Annotation readiness.

8. **Validate internal consistency**  
   Detect contradictions among admitted authoritative inputs that would make Annotation planning unsafe.

9. **Produce Quality Validation Decisions**  
   Emit structured, deterministic validation decisions that explain overall quality judgement.

10. **Assemble authoritative Quality Validation**  
    Consolidate validation decisions into one coherent Quality Validation product for Annotation & Label Planning.

11. **Record Quality Validation Confidence and Quality Validation State**  
    Make validation certainty and domain readiness explicit without upgrading upstream confidence.

12. **Preserve provenance and lineage**  
    Keep every validation result traceable through Paintability Evaluation, Geometry Refinement, Region Construction, Artwork Authoring, and Quality Validation execution.

13. **Record diagnostics**  
    Describe validation execution, invalid inputs, failed requirements, decisions, confidence, readiness, rejection, and successful validation.

14. **Fail closed**  
    Refuse to publish authoritative completed validation when required upstream inputs are missing, incomplete, invalid, inconsistent, non-authoritative, mismatched across execution passes, or missing required provenance / lineage.

---

## Non-Responsibilities

Quality Validation must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Change Refined Geometry | Geometry Refinement |
| Repair, merge, split, or reshape regions | Geometry Refinement / Region Construction |
| Alter topology or region identity | Geometry Refinement / Region Construction |
| Alter artwork colours / palette authorship | Artwork Authoring / Region Construction / Planning owners |
| Modify Artwork Plan | Artwork Planning |
| Rewrite Artwork Representation | Artwork Authoring |
| Rerun or rewrite Paintability Evaluation | Paintability Evaluation |
| Change Paintability Confidence | Paintability Evaluation |
| Create new paintability decisions | Paintability Evaluation |
| Create labels / annotation plans | Annotation & Label Planning |
| Place numbers or guidance | Annotation & Label Planning |
| Decide finished publication readiness | Publication |
| Write package bytes / export artefacts | Publication / Export |
| Reinterpret Artistic Intent / Findings | Artistic Interpretation |
| Re-observe imagery / rewrite Visual Evidence | Scene Understanding / Visual Analysis |
| Upgrade upstream confidence | Nobody — confidence remains owned by its domain |
| Weaken Painting Engine completion or input rules | Nobody — fix generation |
| Persist a private “fixed” artwork while reporting validation | Nobody — singular authored truth |

If overall quality is insufficient, Quality Validation records that fact.

It does not fix the artwork.

Any future correction belongs to an explicitly owned upstream or separate domain — not to Quality Validation.

---

## What Is Being Validated

### Object of validation

The authoritative subject of Quality Validation is:

**the completed generated artwork**

as represented by the admitted authoritative input boundary after:

- Artwork Authoring
- Region Construction
- Geometry Refinement
- Paintability Evaluation

has produced durable authoritative outputs, with Paintability Evaluation in:

`validationReady`

### Validation subject boundary

| Included in the subject | Excluded from the subject |
|-------------------------|---------------------------|
| Authoritative Paintability Evaluation | Raw imagery / pixels |
| Authoritative Refined Geometry | Visual Evidence |
| Authoritative Region Model | Scene observations |
| Authoritative Artwork Authoring output (Artwork Representation) | Artistic Findings |
| Generation Configuration | Artistic Intent |
| Provenance and lineage carried by admitted inputs | Artwork Plan as a parallel re-planning authority |
| | Label Plan / Annotation Layer (downstream; not yet planned) |
| | Publication artefacts |

Quality Validation evaluates the completed generation result.

It does not reopen observation, interpretation, planning, authoring, construction, refinement, or paintability to invent a different subject of validation.

---

## What Constitutes Quality Validation

### Conceptual definition

**Quality Validation** is the suitability of the completed generated artwork for continuation into Annotation & Label Planning under Jeska’s overall quality expectations for coherence, completeness, consistency, paintability-result integrity, and generation integrity.

Quality Validation is overall completed-generation suitability for annotation planning.

It is not painter-facing paintability measurement.  
It is not geometric repair.  
It is not annotation planning.  
It is not finished publication approval.  
It is not a claim that the Painting Engine will compensate for hostility.

### Dimensions of validation

Architecture establishes the following validation dimensions. They define **what** may be judged. They do not define **how** judgement is calculated.

| Dimension | Meaning |
|-----------|---------|
| Overall artwork coherence | Whether the completed result holds together as one coherent artwork |
| Structural consistency | Whether admitted structural authorities remain consistent with one another |
| Region completeness | Whether region representation is complete enough to continue |
| Geometry consistency | Whether refined geometry is consistent within the completed generation result |
| Paintability result validity | Whether Paintability Evaluation is authoritative, coherent, and intact as upstream truth |
| Colour / palette consistency | Consistency only where colour/palette meaning is carried by admitted authoritative data |
| Artwork completeness | Whether required completed-generation authorities are present and coherent |
| Internal consistency | Whether admitted authorities contradict each other unsafely |
| Generation integrity | Whether identity, provenance, lineage, and configuration remain aligned for one run |
| Downstream readiness | Whether Annotation & Label Planning may begin |

These are architectural concerns.

They are not an exhaustive metric catalogue.  
They are not scoring formulas.  
They are not thresholds.  
They are not heuristics.

### Decision categories owned by this domain

Quality Validation owns validation decisions in categories such as:

| Decision category | Meaning |
|-------------------|---------|
| Coherence | Whole-artwork coherence judgements |
| Structural consistency | Consistency judgements across admitted structural authorities |
| Completeness | Completeness judgements for required completed-generation authorities |
| Geometry consistency | Consistency judgements about admitted Refined Geometry |
| Paintability integrity | Integrity / validity judgements about admitted Paintability Evaluation |
| Colour / palette consistency | Consistency judgements where colour/palette is represented by admitted data |
| Generation integrity | Identity / provenance / lineage / configuration integrity judgements |
| Readiness | Annotation readiness signalling as decision content |
| Confidence | Quality Validation Confidence markers as decision content |

Later implementation milestones may refine category vocabulary under this ownership. They must not invent algorithms in this architecture document.

### What quality validation is not

| Misconception | Clarification |
|---------------|---------------|
| A geometry patch | Validation does not mutate Geometry |
| A paintability re-run | Paintability Evaluation remains upstream evaluative truth |
| A new Artwork Plan | Validation does not re-plan |
| Annotation planning | Annotation & Label Planning owns guidance planning |
| Publication Readiness | Publication owns finished publication authority |
| The whole Paintability Evaluation | Validation may validate paintability-result integrity; it does not own paintability |
| Upstream confidence upgrade | Quality Validation Confidence is owned here and must not rewrite Construction / Refinement / Paintability confidence |

---

## Relationship to Existing Architecture

### Paintability Evaluation

| Paintability Evaluation | Quality Validation |
|-------------------------|--------------------|
| Asks: can this refined geometry support paint-by-number interaction? | Asks: does the completed generated artwork satisfy overall quality requirements to continue? |
| Owns Paintability Evaluation artefacts | Owns Quality Validation artefacts |
| Publishes `validationReady` | Begins only when Paintability Evaluation is `validationReady` |
| Contributes painter-facing evaluative truth | May validate integrity/validity of that truth; does not rewrite it |
| Does not decide Annotation readiness | Owns Annotation readiness signalling for the next domain |
| Does not decide publication readiness | Also does not decide publication readiness |

Quality Validation may consume authoritative Paintability Evaluation.

It must not redo Paintability Evaluation.  
It must not alter paintability decisions.  
It must not change Paintability Confidence.  
It must not repair geometry based on paintability findings.

### Physical Quality Validation

Physical Quality Validation (`Documentation/ENGINE3_PHYSICAL_QUALITY.md`, policy `ge3.physical-quality.v1`) is an observational admission layer over the physical raster/palette/region/geometry/annotation chain.

It extends this domain as the architectural owner of validation admission. It does not replace this document's semantic Quality Validation Decisions, confidence, or `validationReady` Annotation-readiness signalling.

Physical Quality Validation answers whether the physical artwork is internally consistent and fail-closed-valid. Semantic Quality Validation answers whether completed generated authorship is ready for Annotation & Label Planning. Publication still owns finished publication readiness.

### Geometry Refinement

| Geometry Refinement | Quality Validation |
|---------------------|--------------------|
| Improves authored geometry | Validates geometry consistency within completed generation |
| Owns Refined Geometry | Reads Refined Geometry; never owns or mutates it |
| Publishes `evaluationReady` for Paintability Evaluation | Consumes Refined Geometry only as an admitted Quality Validation input |

Quality Validation must never answer Geometry Refinement’s question.

### Region Construction / Region Model

Quality Validation may confirm region completeness and structural consistency using the authoritative Region Model.

It preserves Region Model lineage through the admitted provenance chain. It does not reconstruct regions or redefine what a Paintable Region is.

### Artwork Authoring

Quality Validation may confirm artwork completeness and generation integrity using authoritative Artwork Authoring output.

It does not rewrite Artwork Representation and does not become a second authoring authority.

### Artwork Quality Model

Quality Validation may judge overall completed-generation quality against the meaning established by the Artwork Quality Model — as far as that meaning applies to Annotation readiness under this domain’s ownership.

| Artwork Quality Model | Quality Validation |
|-----------------------|--------------------|
| Defines what quality means | Supplies structured overall validation against that meaning for Annotation readiness |
| Owns dimensional trade-off philosophy | Interprets overall suitability without inventing private publication bars |
| Earlier docs associate final publication assessment with this domain | E3.38 restricts this domain to Annotation readiness; finished publication remains later |

### Annotation & Label Planning

| Quality Validation | Annotation & Label Planning |
|--------------------|-----------------------------|
| Asks: is the generated artwork valid and sufficiently high quality to proceed? | Asks: how should required annotations and labels be planned? |
| Owns Quality Validation and Annotation readiness signalling | Owns Label Plan / Annotation Layer |
| Must not create label plans | Begins only from authoritative Quality Validation readiness |
| Does not place numbers | Plans guidance against current authored truth after readiness |

Quality Validation must not perform annotation planning.

### Publication & Export

| Quality Validation | Publication & Export |
|--------------------|----------------------|
| Establishes Annotation readiness after overall quality validation | Owns finished publication / package projection |
| Does not decide whether artwork is publishable | Owns publication authority later |
| Must not write package bytes | Projects only under its own publication contracts |

Quality Validation must never claim that validation completion equals publishability.

### Canonical Artwork Model

Quality Validation may enrich the Canonical Artwork Model with owned evaluative artefacts under later implementation milestones.

It must not write Geometry, Region Design, Artistic Intent, Artwork Plan, Label Plan, or Publication Readiness as if those were owned here.

### Artwork Graph

Validation evidence may hang on the same authored graph it judges.

Validation must not invent a shadow topology of “what we wish existed,” and must not rewrite region identity or relationships.

### Painting Engine

Quality Validation remains completely independent from the Painting Engine.

Validation never relies on runtime compensation, clipping, snapping, auto-fill, or weakened completion rules to rescue hostile authorship.

---

## Inputs

### Authoritative input boundary

Quality Validation defines its **own** authoritative input boundary.

It does not automatically consume every previous-domain representation merely because it exists.

Only upstream representations with an explicit Quality Validation ownership reason are admitted.

### Accepted inputs

| Input | Architectural reason |
|-------|----------------------|
| Paintability Evaluation | Required upstream evaluative authority; overall quality includes paintability-result integrity/validity; must be `validationReady` |
| Refined Geometry | Required for geometry consistency and structural consistency of the completed generation result |
| Region Model | Required for region completeness and structural consistency |
| Artwork Authoring output (Artwork Representation) | Required for artwork completeness and generation integrity of the authored result |
| Generation Configuration | Required deterministic validation posture — difficulty, collection, style, size class, and related configuration identity |
| Provenance | Required admission evidence and unbroken upstream chain |
| Lineage | Required identity agreement and additive traceability |

### Admission boundary

Quality Validation must fail closed unless all of the following are true:

| Admission requirement | Meaning |
|-----------------------|---------|
| Paintability Evaluation is `validationReady` | Upstream paintability domain has published authoritative evaluation ready for Quality Validation |
| Required upstream identities agree | Artwork / run / region / geometry / evaluation identities refer to the same generation pass |
| Provenance is present | Required provenance chain is present and intact |
| Lineage is present | Required lineage chain is present and intact |
| Generation Configuration is valid | Configuration identity/posture required for deterministic validation is valid |
| Required artwork / geometry / region representations are authoritative | Artwork Representation, Region Model, and Refined Geometry are present as authoritative completed-generation truth |
| No mismatched execution passes | Admitted inputs must not mix artefacts from conflicting runs or invalidated upstream states |

If any admission requirement fails, Quality Validation must not produce an authoritative completed result.

### Forbidden inputs

Quality Validation must **not** directly consume:

| Forbidden input | Reason |
|-----------------|--------|
| Raw source imagery / pixel data | Observation is complete; re-pixel analysis would recreate upstream domains |
| Scene observations | Observations are pre-evidence Scene Understanding records |
| Visual Evidence | Evidence grounded Intent; Intent grounded Plan; Plan grounded Representation; Construction, Refinement, and Paintability already realised those domains |
| Artistic Findings | Findings belong to Interpretation; they are not a parallel overall-quality authority |
| Artistic Intent | Intent remains upstream interpretive truth; Quality Validation judges completed generation, not reinterpretation |
| Artwork Plan | Plan remains upstream executable blueprint; Quality Validation does not re-plan or reopen planning as a substitute for completed-generation authorities |
| Label Plan / Annotation Layer | Annotation is downstream; Quality Validation must not wait for or invent labels |
| Publication artefacts / package bytes | Publication is later; Quality Validation must not consume packaging outputs |
| Paintability data invented outside Paintability Evaluation | Paintability Evaluation owns painter-facing evaluation artefacts |
| Quality validation data invented outside this domain | This domain owns overall quality validation artefacts |

Quality Validation must not proceed when required inputs are absent, incomplete, inconsistent, non-authoritative, identity-mismatched, or not admitted by the boundary above.

---

## Outputs

Quality Validation produces architectural concepts — not algorithms, scores, or implementation types.

### Primary outputs

#### Quality Validation

The durable authoritative overall-quality validation product for the Generation Run.

Quality Validation Decisions populate and explain the Quality Validation. There is one Quality Validation authority for the run. Decisions do not exist as a competing side channel beside the Quality Validation.

The Quality Validation is overall evaluative truth about the completed generated artwork. It is not Refined Geometry, not Paintability Evaluation, not Label Plan, and not Publication Readiness.

#### Quality Validation Decisions

Structured validation outcomes that make overall quality judgement explicit, auditable, and reusable.

Decisions explain how the completed generated artwork was judged for Annotation readiness — without absorbing Paintability Evaluation, Annotation, or Publication.

#### Quality Validation Confidence

Validation confidence in the Quality Validation given available admitted authoritative inputs and configuration.

Quality Validation Confidence is owned exclusively by Quality Validation.

It must remain separate from:

- Region Construction Confidence
- Geometry Refinement Confidence
- Paintability Evaluation Confidence

Quality Validation must never upgrade upstream confidence.

Confidence relates conceptually to validation truth as a trust and sufficiency signal for the next domain. It does not invent numerical thresholds in this architecture. Absence of sufficient confidence is not permission to publish a partial authoritative result.

#### Quality Validation State

Explicit evaluative state for the run — whether Quality Validation is incomplete, coherent, validation-ready, or invalidated.

Quality Validation State makes progression reviewable. It is not Geometry ownership, not Paintability Evaluation, not Annotation planning, and not Publication Readiness.

#### Quality Validation Diagnostics

Diagnostics describing validation execution, invalid inputs, failed requirements, decisions, confidence, readiness, rejection, successful validation, and failures.

Diagnostics never become a hidden input to later decisions.

### Downstream readiness expression

The authoritative Quality Validation output must be capable of expressing whether the artwork is ready for:

**Annotation & Label Planning**

It must **not** express finished publication readiness as an owned product of this domain.

### What these outputs are not

| Outputs are not… | Because… |
|------------------|----------|
| Refined Geometry | Geometry Refinement remains upstream geometric truth |
| Region Construction Decisions | Construction remains upstream structural authorship |
| Paintability Evaluation rewritten | Validation may judge paintability-result integrity; it does not own paintability |
| Label Plan / Annotation Layer | Annotation & Label Planning remain later |
| Publication Readiness | Publication owns finished publication authority |
| Permission to mutate upstream artefacts | Validation never repairs |
| Permission to skip Annotation | Validation readiness is for Annotation; it does not replace Annotation |
| Proof that artwork is publishable | Completing Quality Validation is not publishability |

### Output destination

| Output | Destination | Purpose |
|--------|-------------|---------|
| Quality Validation Decisions | Quality Validation | Structured overall quality judgement |
| Quality Validation | Canonical Artwork Model / owned evaluative facet | Durable validation truth for the run |
| Quality Validation State | Within Quality Validation | Explicit readiness and progression signalling |
| Quality Validation Confidence | Within Quality Validation | Trust and sufficiency signalling for Annotation |
| Quality Validation Diagnostics | Generation Run diagnostics | Transparent validation audit trail |

---

## Ownership

### What Quality Validation owns

- Quality Validation as authoritative overall evaluative truth
- Quality Validation Decisions
- Quality Validation Confidence
- Quality Validation State
- Quality Validation Diagnostics concerning this domain
- Quality Validation provenance / lineage extensions
- Deterministic validation behaviour for the same admitted inputs, provenance, and configuration
- Local coherence validation of its validation outputs
- The guarantee that validation does not mutate upstream artefacts
- Annotation readiness signalling for the next domain

### What it contributes

- Trustworthy evidence of whether the completed generated artwork may proceed to Annotation & Label Planning
- Overall quality closure after Paintability Evaluation
- Studio-inspectable explanation of validation success or rejection
- Protection against beginning annotation on incomplete, inconsistent, or non-authoritative generation results
- A stable downstream contract that does not force Annotation to inspect Paintability Evaluation or Geometry Refinement internals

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
| Paintability Evaluation | Paintability Evaluation |
| Label placement / Annotation Layer | Annotation & Label Planning |
| Publication Readiness / package projection | Publication & Export |
| Painting behaviour | Painting Engine / Jeska app |
| Artwork Quality Model definition | `ARTWORK_QUALITY_MODEL.md` |

---

## Lifecycle

### Domain readiness contract from Paintability Evaluation

Quality Validation begins only after Paintability Evaluation has successfully reached:

```text
validationReady
```

That state means:

> Paintability Evaluation has completed and its output is ready for Quality Validation.

It does **not** mean overall artwork quality is validated, annotation may begin, or artwork is publishable.

### Architectural lifecycle

```text
Paintability Evaluation → validationReady
        ↓
Quality Validation admitted / eligible
        ↓
Quality Validation executed
        ↓
Quality Validation assembled
        ↓
validationReady
        ↓
Annotation & Label Planning
```

### Quality Validation State (conceptual)

Architecture requires Quality Validation State to distinguish at least:

| State concept | Meaning |
|---------------|---------|
| Incomplete | Validation has not produced a coherent authoritative result |
| Coherent | Validation exists but is not yet signalling Annotation readiness |
| Validation-ready | Authoritative Quality Validation is ready for Annotation & Label Planning consumption |
| Invalidated | Prior validation voided by intentional upstream re-authoring / re-refinement / re-evaluation until rewritten |

Exact implementation vocabulary belongs to later Representation Framework milestones. Architecture requires these meanings; it does not freeze Swift enums in this document.

### Critical distinction

| Statement | Meaning |
|-----------|---------|
| Quality Validation has completed (`validationReady`) | Overall quality validation is authoritative and Annotation & Label Planning may begin |
| The artwork is publishable | **Not** established by this domain |

These are not the same thing.

Quality Validation State must never be interpreted as finished Publication Readiness.

### Lifecycle ownership

| Transition | Owner |
|------------|-------|
| Paintability Evaluation → `validationReady` | Paintability Evaluation Assembly only |
| Quality Validation → validation-ready | Quality Validation Assembly only |
| Validation-ready → annotation planning | Annotation & Label Planning begins from this contract |
| Finished publication readiness | Publication — not Quality Validation |

Strategy, Primary, and Secondary Quality Validation subsystems must not publish authoritative validation-ready state.

Assembly owns authoritative consolidation and readiness transition after successful validation.

### Persistence

Quality Validation persists as durable evaluative truth for the remainder of the run until invalidated by intentional upstream re-authorship / re-refinement / re-evaluation.

```text
Completed generation authorities
    + Paintability Evaluation (durable evaluative truth)
    + Quality Validation (durable overall validation truth)
        → Annotation & Label Planning
            → Publication (later)
```

Later domains build upon Quality Validation. They do not erase it for local convenience.

### Invalidation from upstream

If Paintability Evaluation, Geometry Refinement, Region Construction, or Artwork Authoring is intentionally re-run such that admitted authorities change, prior Quality Validation becomes invalidated until Quality Validation runs again against the new admitted authoritative inputs.

---

## Provenance and Lineage

### Provenance chain

Quality Validation must preserve the complete upstream provenance chain and extend it with validation provenance:

```text
Region Construction Provenance
        ↓
Geometry Refinement Provenance
        ↓
Paintability Evaluation Provenance
        ↓
Quality Validation Provenance
```

Where Artwork Authoring / other admitted authoritative inputs participate, their provenance must also remain traceable.

No provenance may disappear.  
No upstream provenance may be rewritten.

Quality Validation adds its own validation provenance only.

### Lineage chain

Every authoritative Quality Validation result must remain traceable through:

```text
Imported Artwork
        ↓
Canonical Artwork
        ↓
Artwork Authoring
        ↓
Region Construction
        ↓
Geometry Refinement
        ↓
Paintability Evaluation
        ↓
Quality Validation
```

Every final Quality Validation result must be traceable to:

- the authoritative Paintability Evaluation
- the authoritative Refined Geometry
- the relevant Region Model
- the relevant Artwork Authoring input
- the Quality Validation execution

Lineage is additive. It is never rewritten. No upstream lineage may disappear.

---

## Diagnostics

Quality Validation owns diagnostics concerning its own validation.

Diagnostics should describe:

- validation execution
- invalid inputs
- failed requirements
- validation decisions
- confidence
- readiness
- rejection
- successful validation
- failures

Diagnostics must never become a hidden input to later decisions.

Diagnostics must never influence validation execution as a silent secondary channel.

---

## Failure Model

Quality Validation is fail-closed.

### Invalid admission boundary

If required upstream inputs are missing, incomplete, invalid, inconsistent, non-authoritative, from mismatched execution passes, missing required provenance, or missing required lineage:

```text
Invalid / incomplete admission boundary
        ↓
Quality Validation blocked
```

Consequences:

- validation must not proceed to authoritative completion
- no partial authoritative Quality Validation may be published
- no authoritative Decision Collection may be published
- no authoritative Quality Validation Confidence may be published
- Quality Validation State remains unchanged / non-validation-ready
- diagnostics are recorded
- Annotation & Label Planning remains blocked

### Failed quality requirements

If admission succeeds but overall quality validation rejects the completed generated artwork:

```text
Quality Validation executed
        ↓
Requirements failed / rejection recorded
        ↓
No Annotation-ready authoritative completion
        ↓
Annotation & Label Planning blocked
```

Rejection is recorded as validation truth. Upstream artefacts are not repaired.

### Incomplete Quality Validation

```text
Incomplete Quality Validation
        ↓
Annotation & Label Planning blocked
```

No downstream domain may consume incomplete authoritative Quality Validation results.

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

No partial authoritative output may be published.

---

## Determinism

Quality Validation must be deterministic.

Identical:

- Paintability Evaluation (`validationReady`)
- Refined Geometry
- Region Model
- Artwork Authoring output
- provenance / lineage
- Generation Configuration

must result in identical:

- validation decisions
- decision ordering
- assembled Quality Validation
- Quality Validation Confidence
- Quality Validation State
- diagnostics where deterministic

Non-reviewable exploratory judgement is unlawful as authority.

This document defines the architectural requirement only. Deterministic algorithms belong to later milestones.

---

## Downstream Boundary

Quality Validation feeds:

**Annotation & Label Planning**

It must expose only its authoritative outputs.

Annotation & Label Planning must not need to inspect Paintability Evaluation or Geometry Refinement internals in order to know whether annotation planning may begin.

### Publication contract to the next domain

```text
Paintability Evaluation
        ↓
Authoritative Paintability Evaluation (validationReady)
        ↓
Quality Validation
        ↓
Authoritative Quality Validation (validationReady)
        ↓
Annotation & Label Planning
```

### Authoritative surface for Annotation & Label Planning

| Exposed | Meaning |
|---------|---------|
| Quality Validation | Authoritative overall quality validation product |
| Quality Validation Decisions | Structured validation explanation |
| Quality Validation Confidence | Validation certainty owned by this domain |
| Quality Validation State | Explicit Annotation readiness signalling |
| Provenance / lineage | Traceability through admitted upstream authorities |
| Diagnostics | Transparent validation audit trail |

### Not exposed as Quality Validation ownership

| Not exposed as this domain’s product | Reason |
|--------------------------------------|--------|
| Raw Paintability Evaluation internals as substitute for overall validation | Annotation consumes Quality Validation readiness, not paintability machinery |
| Geometry mutation instructions | Validation does not repair |
| Label Plan / number placements | Annotation owns guidance planning |
| Publication Readiness | Publication owns finished publication authority |

This is the publication contract **to the next domain only**.

It is **not** artwork publication.

### Separation from Annotation

Quality Validation asks:

> Is the generated artwork valid and sufficiently high quality to proceed?

Annotation & Label Planning asks:

> How should the required paint-by-number annotations and labels be planned?

Do not merge them.

Quality Validation must not create label plans.

### Separation from Publication

Quality Validation does **not** determine final publication readiness.

A later Publication domain owns publication.

Quality Validation only establishes whether the generated artwork is sufficiently validated to proceed to Annotation & Label Planning.

### Separation from Paintability Evaluation

Paintability Evaluation remains authoritative for paintability.

Quality Validation may validate the integrity and validity of the Paintability Evaluation result.

It must not:

- rerun paintability evaluation
- alter paintability decisions
- change paintability confidence
- repair geometry based on paintability findings

---

## Architectural Questions Resolved

| # | Question | Authoritative answer |
|---|----------|----------------------|
| 1 | What exactly is Quality Validation validating? | Overall quality of the completed generated artwork after Authoring, Region Construction, Geometry Refinement, and Paintability Evaluation — for Annotation readiness |
| 2 | What are its authoritative inputs? | Paintability Evaluation (`validationReady`), Refined Geometry, Region Model, Artwork Authoring output, Generation Configuration, provenance, lineage |
| 3 | Which upstream representations are necessary? | Only those listed in the accepted input boundary, each for an explicit Quality Validation reason |
| 4 | Which upstream representations are explicitly forbidden? | Raw imagery/pixels, Scene observations, Visual Evidence, Artistic Findings, Artistic Intent, Artwork Plan as parallel authority, Label Plan/Annotation Layer, publication artefacts, foreign paintability/quality inventions |
| 5 | What does Quality Validation own? | Quality Validation, Decisions, Confidence, State, Diagnostics, validation provenance/lineage, Annotation readiness signalling |
| 6 | What does it not own? | Refined Geometry, Region Construction, Paintability Evaluation, Artwork Planning/Authoring, Annotation, Publication Readiness/export |
| 7 | What constitutes validation completeness? | Authoritative Quality Validation assembled from deterministic decisions with coherent confidence, state, provenance, lineage, and diagnostics for the admitted inputs |
| 8 | What constitutes validation readiness? | Quality Validation State `validationReady`: authoritative overall validation is ready for Annotation & Label Planning — not publishability |
| 9 | What confidence does Quality Validation own? | Quality Validation Confidence only; never upgrades Construction, Refinement, or Paintability confidence |
| 10 | How is provenance preserved? | Upstream provenance chain is preserved intact; Quality Validation adds its own provenance and never rewrites upstream provenance |
| 11 | How is lineage preserved? | Lineage is additive through Authoring → Construction → Refinement → Paintability → Quality Validation; no upstream lineage may disappear |
| 12 | What happens when validation fails? | Fail closed: record diagnostics/rejection; publish no partial authoritative result; leave Annotation blocked; do not repair upstream artefacts |
| 13 | What is the downstream contract? | Authoritative Quality Validation (`validationReady`) sufficient for Annotation & Label Planning to know whether annotation planning may begin |
| 14 | What is the boundary with Annotation? | Quality Validation decides whether to proceed; Annotation decides how to plan labels/guidance |
| 15 | What is the boundary with Publication? | Quality Validation never decides finished publication readiness; Publication owns publication later |
| 16 | What is the boundary with Paintability Evaluation? | Paintability owns painter-facing evaluation; Quality Validation may validate that result’s integrity/validity but must not redo, alter, or repair from it |

---

## Implementation Sequence

Quality Validation follows the established Generation Engine 3 domain sequence:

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

| Milestone | Responsibility |
|-----------|----------------|
| **E3.38 Architecture** (this document) | Define purpose, ownership, inputs, outputs, lifecycle, boundaries |
| **E3.39 Representation Framework** | Define durable Quality Validation records, decisions, confidence, and state |
| **E3.40 Strategy** | Decide how validation should be sequenced / prioritised under admitted lineage |
| **E3.41 Primary Quality Validation** | Perform primary quality validation commitments |
| **E3.42 Secondary Quality Validation** | Perform complementary validation around primary commitments |
| **E3.43 Quality Validation Assembly** | Consolidate authoritative Quality Validation and advance domain readiness |
| **E3.44 Quality Validation Domain Validation** | Prove the complete domain against this architecture |

This document is Architecture only. Later milestones must not begin until this architecture is accepted.

---

## Guarantees

Quality Validation guarantees:

1. **Non-mutation** — Validation records judgement; it does not modify geometry, topology, region identity, colours, plan, authoring, or paintability results.
2. **Downstream-only consumption of Paintability Evaluation** — Validation begins only from authoritative Paintability Evaluation in `validationReady` state, plus the admitted completed-generation boundary.
3. **Explicit input boundary** — Only architecturally required authoritative inputs are consumed; forbidden upstream representations are not admitted.
4. **Structured validation** — Overall quality evidence is structured and explainable, not only an opaque pass/fail bit.
5. **Determinism** — Same admitted inputs, provenance, and configuration produce the same validation outcomes.
6. **Confidence ownership** — Quality Validation Confidence remains owned here and never upgrades upstream confidence.
7. **Provenance and lineage preservation** — Upstream provenance/lineage is preserved and extended, never rewritten.
8. **Fail-closed honesty** — Invalid admission blocks validation; incomplete or rejected validation blocks Annotation.
9. **Annotation support** — Authoritative Quality Validation is consumable by Annotation & Label Planning without Paintability/Geometry internals.
10. **No publication pretence** — Completing Quality Validation is not Publication Readiness and does not invent publishability.
11. **No annotation pretence** — Quality Validation does not create label plans or place numbers.
12. **No paintability absorption** — Quality Validation does not rerun or rewrite Paintability Evaluation.
13. **Painting Engine independence** — Validation never weakens or depends on Painting Engine compensation.
14. **Extensible stability** — New validation decision classes may be added without changing this evaluative role.

---

## Extension Philosophy

Future overall-quality assessments will evolve.

The subsystem should support additional validation capabilities without changing its architectural role.

### Stable role under evolution

No matter how assessment methods change, Quality Validation remains:

> the non-mutating domain that produces deterministic overall quality validation of the completed generated artwork and Annotation readiness signalling for Annotation & Label Planning.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| New overall-quality decision categories | Extend Quality Validation Decisions; keep structured and deterministic |
| Richer integrity / completeness evidence | Attach to owned validation records / graph annotations without creating shadow topology |
| Configuration-conditioned validation posture | Via Generation Configuration; same ownership |
| Studio visualisation of validation | Inspect model evidence; do not bypass ownership |
| Additional complementary validation stages | Remain Primary / Secondary / Assembly under this domain sequence |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Validation” that mutates geometry or regions | Steals Geometry Refinement / Region Construction |
| Validation that decides finished publication readiness | Steals Publication |
| Validation that creates label plans | Steals Annotation & Label Planning |
| Validation that reruns or rewrites paintability | Steals Paintability Evaluation |
| Direct consumption of raw imagery / Intent / Plan / Visual Evidence as substitute for completed-generation authorities | Breaks explicit input boundary |
| Private score-only pipelines with no durable validation product | Breaks first-class evidence |
| Non-deterministic exploratory judgement as authority | Breaks reproducibility |
| Painting Engine runtime rescue as generation substitute | Violates generation/painting boundary |
| Using validation to justify silent plan/intent rewrite | Steals planning/interpretation |

---

## Architectural Conflicts

E3.38 is authoritative for Quality Validation. The following conflicts with older Architecture v1.0 materials are recorded rather than silently ignored.

### Conflict A — Domain position

| Source | Older claim | E3.38 authority |
|--------|-------------|-----------------|
| E3.16 Quality Validation Architecture | Quality Validation after Label Planning | Quality Validation after Paintability Evaluation and before Annotation & Label Planning |
| Master Architecture v1.0 pipeline diagrams | Label Planning → Quality Validation → Export | Paintability Evaluation → Quality Validation → Annotation → Publication |
| Implementation Roadmap Phase 14/15 ordering | Annotation before Quality Validation | Quality Validation before Annotation |

### Conflict B — Publication authority

| Source | Older claim | E3.38 authority |
|--------|-------------|-----------------|
| E3.16 Quality Validation Architecture | Quality Validation owns Publication Readiness / finished publication authority | Quality Validation owns Annotation readiness only; Publication owns finished publication later |
| Annotation Architecture (E3.17) | Quality Validation judges annotated authorship and owns Publication Readiness | Annotation is downstream of Quality Validation; Quality Validation does not judge labels that do not yet exist |
| Publication Architecture (E3.18) | Quality Validation supplies accepted Publication Readiness | Publication remains later; E3.38 does not assign Publication Readiness ownership to Quality Validation |
| Artwork Quality Model | Quality Validation owns final publication assessment / Publication Readiness | Quality Validation may judge overall quality meaning for Annotation readiness; finished publication assessment is not owned here |

### Conflict C — Input reach

| Source | Older claim | E3.38 authority |
|--------|-------------|-----------------|
| E3.16 inputs | Consume Artistic Intent, Artwork Plan, Label Plan, broad Canonical Artwork Model facets | Consume only the explicit admitted completed-generation boundary; Intent / Plan / Labels / Visual Evidence are forbidden unless a future architecture revision establishes genuine ownership |

### Conflict D — Paintability architecture commentary

| Source | Older claim | E3.38 authority |
|--------|-------------|-----------------|
| Paintability Evaluation Architecture (E3.31) commentary that Quality Validation owns publication readiness | Useful historical linkage from Architecture v1.0 language | For Quality Validation role definition, E3.38 supersedes: Quality Validation consumes Paintability Evaluation and owns Annotation readiness, not Publication Readiness |

These conflicts do **not** redesign completed domains in this milestone. They establish that E3.38 is the authoritative Quality Validation architecture going forward. Downstream Annotation and Publication architectures may require later reconciliation milestones; they must not silently override E3.38 for Quality Validation ownership.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Numerical scoring formulas or weights
- Threshold tables or pass/fail equations
- Validation heuristics or algorithms
- Geometric repair techniques
- Region merge/split/selection methods
- Colour correction methods
- Annotation placement methods
- Publication readiness algorithms
- Swift types, classes, actors, protocols, or orchestration APIs
- Framework records or strategies
- Tests or fixtures for implementation behaviour
- UI for validation visualisation beyond ownership expectations
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format
- Redesign of Paintability Evaluation, Geometry Refinement, Annotation, or Publication documents
- Roadmap reordering implementation

Those belong to later measurement, reconciliation, and implementation milestones after this architecture is accepted.

---

## Architectural Rules

1. **Quality Validation validates the completed generated artwork; it does not modify it.**
2. **Quality Validation begins only after Paintability Evaluation reaches `validationReady`.**
3. **Quality Validation consumes only its explicit admitted input boundary — not raw imagery, Intent, Plan, Visual Evidence, Scene observations, or Annotation outputs.**
4. **Quality Validation owns Quality Validation, Decisions, Confidence, State, Diagnostics, and validation provenance/lineage only.**
5. **Quality Validation Confidence must never upgrade Region Construction Confidence, Geometry Refinement Confidence, or Paintability Evaluation Confidence.**
6. **Quality Validation establishes Annotation readiness; it does not decide Publication Readiness.**
7. **Quality Validation must never perform Geometry Refinement, Region Construction, Paintability Evaluation, Annotation, or Publication.**
8. **Quality Validation may validate Paintability Evaluation integrity/validity; it must not redo or rewrite paintability.**
9. **Deterministic admitted inputs + provenance + configuration must yield deterministic validation outcomes.**
10. **Invalid admission blocks Quality Validation; incomplete or rejected Quality Validation blocks Annotation & Label Planning.**
11. **Provenance and lineage are preserved and extended; they are never rewritten.**
12. **Assembly owns authoritative consolidation and validation-ready publication within this domain.**
13. **Completing Quality Validation is not proof that artwork is publishable.**
14. **Quality Validation remains completely independent from the Painting Engine.**
15. **Future assessments extend this role; they do not bypass it or collapse validation into mutation, annotation, or publication authority.**
16. **Implementation follows Architecture → Framework → Strategy → Primary → Secondary → Assembly → Domain Validation with nothing skipped, combined, or reordered.**

If a proposed change violates these rules, redesign the change — do not let measurement become repair, annotation, or publication authority.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle; enjoyable, fair paint-by-number authorship.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Quality Validation domain summary defers to this document for role definition where they conflict.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Supplies authoritative Artwork Representation admitted for completeness / generation integrity.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model entities whose completeness/consistency may be validated.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Creates the structural foundation refined and later validated.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Supplies authoritative Refined Geometry admitted for geometry consistency.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Upstream domain that publishes `validationReady` Paintability Evaluation.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Hosts owned evaluative artefacts under later implementation.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Relational structure on which validation evidence may hang.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality meaning overall validation may judge against for Annotation readiness.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Next domain; begins from authoritative Quality Validation readiness.
- `Documentation/PUBLICATION_ARCHITECTURE.md` — Authoritative Publication architecture (E3.52); finished publication readiness not owned by Quality Validation under E3.38.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Historical E3.18; superseded for Publication role where conflicting.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for failed generation quality.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
- `Documentation/ENGINE3_PHYSICAL_QUALITY.md` — Observational physical invariant validation of raster/palette/regions/geometry/annotations; not a replacement for this semantic Quality Validation owner.
- `Documentation/ENGINE3_PHYSICAL_PUBLICATION.md` — Publication assembly of a valid physical quality result; not this semantic owner and not Export.
- `Documentation/GENERATION_ENGINE_3_IMPLEMENTATION_ROADMAP.md` — Older implementation ordering; E3.38 conflicts with Phase 14/15 sequencing are documented above.
