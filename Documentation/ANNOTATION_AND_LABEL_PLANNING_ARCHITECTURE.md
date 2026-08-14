# Generation Engine 3 – Annotation & Label Planning Architecture

**Milestone:** E3.45  
**Version:** 2.0.0  
**Status:** Authoritative Architecture — Annotation & Label Planning  
**Last updated:** 2026-08-09

This document supersedes the Milestone E3.17 Annotation & Label Planning boundaries where they conflict — especially domain position after Quality Validation and before Publication, admission gated on Quality Validation `validationReady`, non-mutating planning ownership, separation from Publication Readiness / finished publication authority, separation from Quality Validation, and separation from Painting Engine interaction.

Older Architecture v1.0 documents that still place Annotation & Label Planning before Quality Validation, treat Quality Validation as a post-label publication judge, treat Annotation as an Artwork Authoring enrichment step that prepares guidance for Quality Validation, or allow Artwork Plan as an independent planning authority, are **non-authoritative for Annotation & Label Planning role definition** where they conflict with this document. Conflicts are recorded in [Architectural Conflicts](#architectural-conflicts).

E3.38–E3.44 Quality Validation architecture remains authoritative for Quality Validation. This document does not redesign completed domains.

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Annotation & Label Planning Exists](#why-annotation--label-planning-exists)
4. [Design Principles](#design-principles)
5. [Place in the Architecture](#place-in-the-architecture)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Annotation Planning vs Label Planning](#annotation-planning-vs-label-planning)
9. [Number Placement Boundary](#number-placement-boundary)
10. [Painting Interaction Boundary](#painting-interaction-boundary)
11. [What Constitutes Annotation & Label Planning](#what-constitutes-annotation--label-planning)
12. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
13. [Inputs](#inputs)
14. [Outputs](#outputs)
15. [Ownership](#ownership)
16. [Lifecycle](#lifecycle)
17. [Provenance and Lineage](#provenance-and-lineage)
18. [Confidence](#confidence)
19. [Diagnostics](#diagnostics)
20. [Failure Model](#failure-model)
21. [Determinism](#determinism)
22. [Strategy Boundary](#strategy-boundary)
23. [Primary Boundary](#primary-boundary)
24. [Secondary Boundary](#secondary-boundary)
25. [Assembly Boundary](#assembly-boundary)
26. [Downstream Boundary](#downstream-boundary)
27. [Publication Boundary](#publication-boundary)
28. [Architectural Questions Resolved](#architectural-questions-resolved)
29. [Implementation Sequence](#implementation-sequence)
30. [Guarantees](#guarantees)
31. [Extension Philosophy](#extension-philosophy)
32. [Architectural Conflicts](#architectural-conflicts)
33. [Non-Goals for This Document](#non-goals-for-this-document)
34. [Architectural Rules](#architectural-rules)
35. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Annotation & Label Planning** for Generation Engine 3.

It defines how the engine plans paint-by-number annotations and labels for an authoritative, quality-validated generated artwork so that **Publication** may later begin.

Annotation & Label Planning is the **first planning domain after Quality Validation**.

Everything before this domain admits, observes, interprets, plans, authors, constructs, refines, evaluates paintability, and validates overall quality.  
Everything after this domain publishes and exports finished Jeska artwork.

Annotation & Label Planning answers:

> Given an authoritative, quality-validated generated artwork, how should its paint-by-number annotations and labels be planned so that the artwork can proceed to Publication?

It does **not** answer:

- Does the completed generated artwork satisfy overall quality requirements to continue? *(Quality Validation)*
- Can refined geometry support paint-by-number interaction? *(Paintability Evaluation)*
- How should geometry be refined? *(Geometry Refinement)*
- What paintable regions should first exist? *(Region Construction)*
- May this artwork be published as finished Jeska artwork? *(Publication)*
- What package bytes should be written? *(Publication / Export)*
- How should the painter interact with labels while painting? *(Painting Engine / Jeska app)*

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms, heuristics, or scoring formulas
- Label placement, collision, or readability algorithms
- Number placement techniques
- Rendering, typography, or overlay behaviour
- Concrete encodings for plans, decisions, or confidence
- Framework records or strategies

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — upstream domain that supplies `validationReady` Quality Validation
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md`
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md`
- `Documentation/REGION_MODEL_ARCHITECTURE.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`
- `Documentation/PUBLICATION_ARCHITECTURE.md` — authoritative Publication architecture (E3.52); later domain after `planningReady`
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — historical E3.18; superseded for Publication role where conflicting
- `Documentation/ARTWORK_QUALITY_MODEL.md` — quality meaning that may inform planning posture without transferring ownership
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — painting must not compensate for failed generation planning

---

## Definition

**Annotation & Label Planning** is the Generation Engine 3 domain that plans how authoritative paint-by-number annotations and labels will be represented and positioned for a quality-validated generated artwork — recording Annotation Plans, Label Plans, Annotation / Label Decisions, Annotation / Label Confidence, and Annotation / Label State as durable planning truth for the Generation Run — without mutating upstream artefacts, without redoing Quality Validation, without rendering labels into published artwork, and without deciding finished publication readiness.

It behaves like an experienced studio annotation planner examining a completed, quality-validated paint-by-number page and deciding how numbers and guidance should be planned — without redrawing the page, inventing regions, repairing geometry, re-validating quality, rendering the published package, or approving commercial release.

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Region construction | What paintable units first realise the plan? | Region Construction |
| Geometry refinement | How should authored geometry be refined? | Geometry Refinement |
| Paintability evaluation | Can the resulting refined geometry support paint-by-number interaction? | Paintability Evaluation |
| Quality validation | Does the completed generated artwork satisfy overall quality requirements to continue? | Quality Validation |
| **Annotation & Label Planning** | **How should required paint-by-number annotations and labels be planned?** | **Annotation & Label Planning** |
| Publication | How is planned authorship projected / may finished artwork be published? | Publication & Export |
| Painting interaction | How does the user paint and interact with guidance? | Painting Engine / Jeska app |

Quality Validation decides whether annotation planning may begin.  
Annotation & Label Planning decides how annotations and labels are planned.  
Publication owns finished publication authority later.  
Painting interaction remains outside Generation Engine 3 generation-domain ownership.

These responsibilities must never collapse into one domain.

---

## Why Annotation & Label Planning Exists

Quality-validated generation is not automatically annotated.

Without a dedicated annotation and label planning domain:

| Failure without Annotation & Label Planning | Consequence |
|---------------------------------------------|-------------|
| Publication invents label positions ad hoc | Non-deterministic, uneven painter guidance |
| Labels are treated as export afterthoughts | Readability and calm become accidental |
| Domains mutate geometry to make labelling easier | Authorship quality is sacrificed for placement convenience |
| Multiple private annotation stores appear | Publication and consumers disagree about guidance |
| Painting Engine invents generation guidance policy | Generation / painting boundary erodes |
| Quality Validation is asked to invent labels | Validation and planning collapse into one unsafe step |

Annotation & Label Planning exists so paint-by-number communication guidance is a **first-class, deterministic, non-mutating planning surface** grounded in an explicit authoritative input boundary — durable enough for Publication to know whether packaging/projection may begin from an authoritative plan, honest enough never to pretend publication approval, rendering, or upstream repair occurred when only planning did.

---

## Design Principles

Annotation & Label Planning must follow established Generation Engine 3 principles:

| Principle | Meaning |
|-----------|---------|
| Single responsibility | Plan annotations and labels for Publication readiness of planning artefacts; do nothing else |
| Deterministic execution | Identical authoritative inputs, provenance, and configuration produce identical planning outcomes |
| Immutable upstream ownership | Never mutate Artwork Authoring, Region Construction, Geometry Refinement, Paintability Evaluation, or Quality Validation outputs |
| Explicit ownership | Own only Annotation & Label Planning artefacts |
| Provenance preservation | Preserve upstream provenance and add planning provenance |
| Lineage preservation | Keep every planning result traceable to originating upstream authorities |
| Diagnostic transparency | Record planning execution, decisions, confidence, readiness, rejection, and failures |
| Fail-closed execution | Invalid or incomplete upstream inputs block planning; incomplete planning blocks Publication |
| No cross-domain responsibility leakage | Do not refine geometry, redo paintability, re-validate quality, publish, or export |
| No premature downstream behaviour | Do not implement Publication, export, rendering, or painting interaction |

Additional domain principles:

| Principle | Meaning |
|-----------|---------|
| Plan rather than modify | Write planning truth; never mutate upstream artefacts |
| Honesty over optimism | Absence of a plan is not proof that publication may invent guidance |
| Downstream of Quality Validation only | Begin only after Quality Validation reaches `validationReady` |
| Planning readiness is not publication readiness | Completing Annotation & Label Planning never means the artwork is commercially publishable |
| Explicit input boundary | Consume only required authoritative inputs; do not reach backwards because earlier representations exist |
| Operate on authoritative generated representations | Never rediscover visual information from raw imagery |
| Communicate rather than create | Attach guidance plans to existing regions; do not invent regions for labelling convenience |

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
Quality Validation
        ↓
Annotation & Label Planning   ← this domain
        ↓
Publication
```

Annotation & Label Planning sits **immediately after Quality Validation** and **immediately before Publication**.

It begins **only** after:

```text
Quality Validation == validationReady
```

### Architectural role

| Layer | Role relative to Annotation & Label Planning |
|-------|----------------------------------------------|
| Quality Validation | gate; supplies authoritative Quality Validation in `validationReady` state |
| Paintability Evaluation | Supplies authoritative Paintability Evaluation consumed only where planning has an explicit reason |
| Geometry Refinement | Supplies authoritative Refined Geometry consumed for placement planning against current form |
| Region Construction | Supplies authoritative Region Model consumed for region/label association |
| Artwork Authoring | Supplies authoritative Artwork Representation consumed only where planning has an explicit reason |
| Annotation & Label Planning | Plans annotations and labels and Publication-eligible planning readiness |
| Publication | Later projection / finished publication authority — not owned here |

### Standard ownership chain

Annotation & Label Planning sits in the **Annotate** stage family of:

> Observe → Interpret → Plan → Author → Validate → **Annotate** → Publish

It is a planning domain. It measures nothing about overall completed-generation quality that Quality Validation already owns. Mutation remains owned by upstream authoring domains. Overall quality readiness remains owned by Quality Validation. Finished publication authority remains owned by Publication.

### Relation to earlier pipeline models

Earlier Architecture v1.0 drafts placed Annotation & Label Planning before Quality Validation, treated Annotation as an Artwork Authoring enrichment step (`Refined → Labelled`), and treated Quality Validation as the judge of annotated authorship and Publication Readiness.

Under the completed Quality Validation domain (E3.38–E3.44) and the current Engine 3 pipeline, Annotation & Label Planning is a **downstream, non-mutating consumer** of authoritative Quality Validation and related completed-generation authorities, and a **gate for Publication** — not a pre-validation authoring enrichment and not finished publication authority.

This document therefore establishes Annotation & Label Planning as:

- planning of paint-by-number annotations and labels for quality-validated artwork
- planning-readiness authority for the next domain (Publication)
- **not** finished publication authority
- **not** Quality Validation
- **not** Painting Engine interaction

Publication remains a later domain. Quality Validation remains the overall-quality authority. Painting interaction remains outside this domain.

---

## Responsibilities

Annotation & Label Planning owns **planning of paint-by-number annotations and labels for Publication-eligible planning artefacts**.

### Core responsibilities

1. **Plan annotation requirements**  
   Decide what annotation information is required for the quality-validated artwork and how those requirements are organised.

2. **Plan label associations**  
   Associate planned labels with existing region / colour / numbering identities from admitted authoritative representations.

3. **Plan label placement intent**  
   Decide where labels should be planned against authoritative Refined Geometry and Region Model — as planning intent, not published rendering.

4. **Plan label readability / collision / priority concepts**  
   Own the planning responsibility for readability, collision, ordering, and priority evidence as future implementation concerns under this domain.

5. **Produce Annotation Decisions and Label Decisions**  
   Record structured, explainable planning decisions.

6. **Own Annotation / Label Confidence and State**  
   Signal planning certainty and domain readiness without upgrading upstream confidence.

7. **Preserve provenance and lineage**  
   Extend the completed-generation chain with planning provenance and lineage.

8. **Produce deterministic Annotation Plan and Label Plan**  
   Ensure reproducible planning outcomes for the same admitted inputs and configuration.

9. **Signal planning readiness for Publication**  
   Publish domain readiness only when Assembly consolidates an authoritative plan suitable for Publication to begin.

10. **Remain non-destructive**  
    Never mutate upstream geometry, regions, paintability, or quality validation to make planning easier.

### Ownership summary

Annotation & Label Planning owns:

- Annotation Planning
- Label Planning
- Annotation Decisions
- Label Decisions
- Annotation Confidence
- Label Confidence where architecturally required
- Annotation / Label State
- Annotation / Label provenance
- Annotation / Label lineage
- annotation readiness signalling
- label readiness signalling
- deterministic planning diagnostics
- the conceptual Annotation Plan
- the conceptual Label Plan
- CAM Label Plan facet ownership as the durable label-planning surface under later implementation enrichment

Later milestones may determine:

- which regions require labels
- which annotation type applies
- where labels should be placed
- label positioning decisions
- label readability decisions
- label collision decisions
- annotation ordering
- annotation priority
- annotation readiness evidence

E3.45 defines ownership of those responsibilities. It does not implement them.

---

## Non-Responsibilities

Annotation & Label Planning does **not** own:

| Concern | Rightful owner |
|---------|----------------|
| Artwork Authoring | Artwork Authoring |
| Region Construction | Region Construction |
| Geometry Refinement | Geometry Refinement |
| Paintability Evaluation | Paintability Evaluation |
| Quality Validation | Quality Validation |
| Artwork generation / image generation | Upstream generation domains |
| Region creation / geometry repair | Region Construction / Geometry Refinement |
| Overall quality evaluation | Quality Validation |
| Finished publication readiness | Publication |
| Export / package bytes | Publication / Export |
| Final rendering of published labels | Publication / consumer projection contracts |
| Application UI | Jeska app |
| User painting interaction | Painting Engine / Jeska app |

Annotation & Label Planning must **never**:

| Prohibited action | Rightful owner / reason |
|-------------------|-------------------------|
| Modify Artwork Representation / Authoring output | Artwork Authoring |
| Modify Region Model / rewrite topology | Region Construction |
| Modify Refined Geometry | Geometry Refinement |
| Rerun or rewrite Paintability Evaluation | Paintability Evaluation |
| Rerun or rewrite Quality Validation | Quality Validation |
| Invent regions to make labelling easier | Nobody — preserve authorship quality |
| Reassign palette / colour identity as a placement shortcut | Nobody — palette identity is authored truth |
| Decide commercial publication readiness | Publication |
| Write package bytes / export artefacts | Publication / Export |
| Own tapping, filling, brush, Pencil, focus, reveal, undo/redo | Painting Engine / Jeska app |
| Rediscover regions from raw pixels | Forbidden input path |

Annotations communicate planned guidance about authored artwork. They do not become a backdoor construction, evaluation, validation, publication, or painting subsystem.

---

## Annotation Planning vs Label Planning

### Annotation Planning

**Annotation Planning** is the broader domain responsibility for deciding what annotation information is required and how annotation requirements are organised for the quality-validated artwork.

It owns the organisational planning surface for painter-facing communication requirements.

### Label Planning

**Label Planning** is the specific planning responsibility for labels associated with paintable regions.

It is the primary current concrete responsibility inside Annotation & Label Planning for Jeska paint-by-number artworks.

Label Planning may eventually include concepts such as:

- region label identity
- number association
- label placement candidate
- label readability
- label collision
- label priority
- label ordering

Those are **future implementation concerns**. E3.45 establishes ownership only.

### Relationship

```text
Annotation & Label Planning
 ├── Annotation Planning     ← broader organisation of annotation requirements
 └── Label Planning          ← region/number label planning responsibility
      └── Label Plan         ← durable label-planning product / CAM facet surface
```

| Term | Meaning |
|------|---------|
| Annotation & Label Planning | Domain name |
| Annotation Planning | Broader planning responsibility for required annotation information |
| Label Planning | Specific planning responsibility for region/number labels |
| Annotation Plan | Broader authoritative planning product |
| Label Plan | Label-specific authoritative planning product / CAM facet surface |

Where older text says “Label Planning” alone, it refers to this domain’s primary current responsibility inside Annotation & Label Planning.

Annotation Planning and Label Planning remain one domain sequence. They must not become competing private stores.

---

## Number Placement Boundary

Jeska artworks are Paint-by-Number artworks.

Annotation & Label Planning may own the **plan** for where paint-by-number labels / numbers belong.

It must not confuse:

| Planning | Not planning |
|----------|--------------|
| Planning label / number placement intent | Rendering labels into the final published artwork |
| Producing an authoritative Label Plan | Writing package bytes that project that plan |
| Deciding planned associations and placement candidates | Approving commercial publication |
| Recording readability / collision planning evidence | Owning paint-time overlay behaviour |

```text
Annotation & Label Planning
        ↓
Authoritative Label Plan / Annotation Plan
        ↓
Publication consumes the plan
        ↓
Publication / Export projects published representation
```

Publication later consumes the authoritative plan.  
Publication is responsible for final publication / export representation.  
Annotation & Label Planning remains responsible for the plan itself.

---

## Painting Interaction Boundary

Annotation & Label Planning is **not** the iPad painting interaction system.

It does not own:

- tapping
- filling
- brush interaction
- Apple Pencil behaviour
- focus mode
- colour assist
- reveal
- undo / redo
- user painting state
- live label fading / progress UX
- paint-time overlay redesign of generation truth

Those belong outside Generation Engine 3’s generation-domain architecture.

Generation plans annotations.  
Painting consumes published guidance behaviour.  
Painting must not become a substitute annotation planner.

---

## What Constitutes Annotation & Label Planning

### Domain question restated

> How should paint-by-number annotations and labels be planned for this quality-validated generated artwork?

### Planning meaning

Annotation & Label Planning is planning truth about required painter-facing communication for the quality-validated artwork. It is not Quality Validation, not Publication Readiness, and not painting interaction.

### Decision concepts (architectural, not algorithmic)

Future Representation Framework / Strategy / Primary / Secondary milestones may record decisions about:

| Concept family | Meaning |
|----------------|---------|
| Annotation requirement | What annotation information is required |
| Label eligibility | Whether a region requires a label |
| Label association | Binding of a label to existing region / colour / number identity |
| Placement intent | Planned placement against authoritative geometry |
| Readability | Planned readability evidence |
| Collision / relationship | Planned relationship evidence among labels |
| Ordering / priority | Deterministic planning order and priority |
| Readiness | Planning readiness signalling as decision content |
| Confidence | Domain-owned planning certainty markers |

Exact algorithms, thresholds, and candidate search methods are out of scope for E3.45.

### Authoritative generated representations only

Annotation & Label Planning must operate on **authoritative generated representations**.

It must not rediscover visual information from raw imagery.

Examples:

| Forbidden rediscovery | Required authority |
|-----------------------|--------------------|
| Inspect pixels to decide whether a region exists | Region Model |
| Re-derive geometry from imagery for placement | Refined Geometry |
| Re-evaluate paintability from pixels | Paintability Evaluation |
| Re-judge overall quality from imagery | Quality Validation |

---

## Relationship to Existing Architecture

### Quality Validation

Quality Validation is the primary admission gate.

| Quality Validation | Annotation & Label Planning |
|--------------------|-----------------------------|
| Owns overall completed-generation quality and Annotation readiness | Owns annotation / label planning after that readiness |
| Publishes `validationReady` | Begins only when Quality Validation is `validationReady` |
| Does not create label plans | Owns Annotation Plan / Label Plan |
| Does not place numbers | Plans label / number placement intent |
| Does not decide finished publication readiness | Also does not decide finished publication readiness |

Quality Validation asks whether planning may begin.  
Annotation & Label Planning asks how planning should proceed.

Do not merge them.

### Paintability Evaluation

| Paintability Evaluation | Annotation & Label Planning |
|-------------------------|-----------------------------|
| Owns painter-facing paintability of refined geometry | May consume paintability authority where planning has an explicit reason |
| Publishes `validationReady` for Quality Validation | Must not begin from Paintability Evaluation alone |
| Does not plan labels | Owns label planning |

Annotation & Label Planning must not rerun or rewrite Paintability Evaluation.

### Geometry Refinement / Region Construction / Artwork Authoring

| Upstream domain | Annotation & Label Planning role |
|-----------------|----------------------------------|
| Region Construction | Supplies Region Model for region/label association |
| Geometry Refinement | Supplies Refined Geometry for placement planning against current form |
| Artwork Authoring | Supplies Artwork Representation where explicitly required |

Annotation & Label Planning never repairs or rewrites those authorities.

### Artwork Quality Model

Number-placement suitability and guidance calm remain part of Jeska’s quality meaning.

| Artwork Quality Model | Annotation & Label Planning |
|-----------------------|-----------------------------|
| Defines guidance / number-placement quality meaning | Plans annotations and labels under that meaning as planning responsibility |
| Earlier docs associate final publication assessment with Quality Validation after labels | Under E3.38/E3.45, Quality Validation gates Annotation; Publication owns finished publication later |

Annotation & Label Planning constructs planning artefacts toward guidance quality. It does not write the Quality Record or Publication Readiness.

### Canonical Artwork Model

Primary conceptual write surface under later implementation enrichment:

| Facet / meaning surface | Role |
|-------------------------|------|
| Label Plan | Durable Label Planning surface owned by this domain |
| Future annotation enrichment under Label Plan / owned guidance relationships | Must remain under this domain’s ownership |

This architecture does **not** assign Publication Readiness ownership to Annotation & Label Planning.

Annotation & Label Planning must not write Geometry, Region Design, Artistic Intent, Artwork Plan, Quality Record, or Publication Readiness as if those were owned here.

### Publication & Export

| Annotation & Label Planning | Publication & Export |
|-----------------------------|----------------------|
| Prepares authoritative Annotation Plan / Label Plan | Consumes those plans for publication / export projection |
| Signals `planningReady` | Owns finished publication authority / Publication Readiness realisation |
| Does not package | Must not invent labels absent from the authoritative plan |
| Does not approve commercial release | Owns package publication |

Dependency direction remains:

```text
Annotation & Label Planning → Publication
```

never:

```text
Publication → Annotation & Label Planning
```

### Artwork Plan / Artistic Intent / Visual Evidence

These are **not** independent authorities for Annotation & Label Planning under E3.45.

If posture or identity information is required, it must arrive through an admitted authoritative representation (for example Artwork Representation, Region Model, Generation Configuration), not by bypassing domain boundaries back to Artwork Plan, Artistic Intent, Visual Evidence, or Scene observations.

---

## Inputs

### Domain readiness contract from Quality Validation

Annotation & Label Planning begins only after Quality Validation has successfully reached:

```text
validationReady
```

That state means:

> Quality Validation has completed sufficiently for Annotation & Label Planning to begin.

It does **not** mean annotation has been performed, labels have been placed, numbers have been rendered, artwork is publication-ready, or artwork is commercially publishable.

### Required authority

| Input | Why required |
|-------|--------------|
| Authoritative Quality Validation (`validationReady`) | Primary admission gate; proves overall quality readiness for planning |
| Authoritative Refined Geometry | Placement planning against current painter-facing form |
| Authoritative Region Model | Region / identity association for labels |
| Authoritative Paintability Evaluation | Painter-facing usability / accessibility context where planning has an explicit reason |
| Authoritative Artwork Representation / Artwork Authoring output | Completeness / identity continuity of authored representation where planning has an explicit reason |
| Generation Configuration | Deterministic planning posture |
| Provenance | Traceability and identity agreement |
| Lineage | Traceability through completed-generation authorities |

### Potentially required supporting authority

Supporting inputs may be admitted only when Annotation & Label Planning has a specific architectural reason.

Do **not** automatically consume every previous domain.  
Do **not** consume an input merely because it exists.

Present architecture does **not** admit Artwork Plan, Artistic Intent, Visual Evidence, Scene observations, or Publication artefacts as supporting authorities.

### Forbidden inputs

Annotation & Label Planning must **not** directly consume:

| Forbidden input | Reason |
|-----------------|--------|
| Raw imagery / raw pixels | Must not rediscover visual information outside authoritative representations |
| Scene observations | Upstream observation domain; not planning authority |
| Visual Evidence | Visual Analysis authority; not planning authority |
| Artistic Findings / Artistic Intent | Interpretation authority; not independent planning authority |
| Artwork Plan as an independent authority | Planning/authorship authority already realised upstream; must not bypass completed-generation boundary |
| Unpublished intermediate generation artefacts | Non-authoritative intermediates are not planning authority |
| Publication artefacts / package bytes | Publication is later; must not consume packaging outputs |
| User painting state | Outside generation-domain ownership |
| Application UI state | Outside generation-domain ownership |

If information from an earlier domain is needed, it must arrive through an authoritative representation admitted by this architecture.

Do not bypass domain boundaries.

### Admission requirements

Annotation & Label Planning cannot be admitted unless:

- Quality Validation exists
- Quality Validation is authoritative
- Quality Validation == `validationReady`
- required authoritative representations exist
- identities agree
- run identity agrees
- configuration identity agrees
- provenance is complete
- lineage is complete

---

## Outputs

### Intermediate outputs

Produced by later Strategy / Primary / Secondary milestones:

| Intermediate output | Meaning |
|---------------------|---------|
| Strategy decisions | Orchestration / admission / sequencing / priority / readiness requirements |
| Primary planning decisions | Core / direct annotation and label planning evidence |
| Secondary planning decisions | Complementary relationship planning evidence |
| Intermediate confidence / state | Non-final planning certainty and intermediate state |

Intermediate outputs are not authoritative final Annotation / Label Plans.

### Authoritative final outputs

Produced by later Assembly only:

| Output | Meaning |
|--------|---------|
| Annotation Plan | Authoritative broader annotation planning product |
| Label Plan | Authoritative label planning product / CAM Label Plan surface |
| Annotation Decisions | Structured annotation planning explanation |
| Label Decisions | Structured label planning explanation |
| Annotation / Label Confidence | Domain-owned planning certainty |
| Annotation / Label State | Domain readiness, including `planningReady` when earned |
| Annotation / Label Provenance | Planning provenance extension |
| Annotation / Label Lineage | Additive planning lineage |
| Diagnostics | Transparent planning audit trail |

### What outputs are not

| Misconception | Clarification |
|---------------|---------------|
| Publication Readiness | Owned by Publication, not this domain |
| Rendered label images | Rendering / projection is later |
| Package bytes | Export is later |
| Quality Validation replacement | Quality Validation remains upstream and authoritative for overall quality |
| Painting interaction state | Outside generation-domain ownership |

### Intermediate vs authoritative readiness

Strategy, Primary, and Secondary may produce intermediate evidence.  
Only Assembly may publish the authoritative final Annotation / Label Plan readiness state.

---

## Ownership

### What Annotation & Label Planning owns

- Annotation Planning
- Label Planning
- Annotation Plan
- Label Plan
- Annotation Decisions / Label Decisions
- Annotation / Label Confidence
- Annotation / Label State
- Annotation / Label provenance and lineage
- planning diagnostics
- planning readiness signalling (`planningReady`)
- CAM Label Plan facet ownership under later implementation enrichment

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Quality Validation / Quality Record | Quality Validation |
| Publication Readiness / finished publication | Publication |
| Refined Geometry | Geometry Refinement |
| Region Model | Region Construction |
| Paintability Evaluation | Paintability Evaluation |
| Artwork Representation | Artwork Authoring |
| Package projection | Publication / Export |
| Live painting interaction | Painting Engine / Jeska app |

### Facet ownership expectation

Under later implementation enrichment:

| Surface | Expected writer |
|---------|-----------------|
| Label Plan | Annotation & Label Planning |
| Quality Record | Quality Validation |
| Publication Readiness | Publication (shared historical writers must not transfer finished publication authority into this domain) |

E3.45 does not redesign CAM facet tables in this milestone. It establishes domain ownership for Annotation & Label Planning going forward.

---

## Lifecycle

### Domain readiness contract from Quality Validation

Annotation & Label Planning begins only after Quality Validation has successfully reached:

```text
validationReady
```

### Architectural lifecycle

```text
Quality Validation → validationReady
        ↓
Annotation & Label Planning admitted / eligible
        ↓
Annotation & Label Planning Strategy
        ↓
Primary Annotation / Label Planning
        ↓
Secondary Annotation / Label Planning
        ↓
Annotation & Label Planning Assembly
        ↓
planningReady
        ↓
Publication
```

### Annotation / Label State (conceptual)

Architecture requires Annotation / Label State to distinguish at least:

| State concept | Meaning |
|---------------|---------|
| Incomplete | Planning has not produced a coherent authoritative result |
| Coherent | Planning evidence exists but is not yet signalling Publication-eligible planning readiness |
| Planning-ready (`planningReady`) | Authoritative Annotation Plan / Label Plan is complete and suitable for Publication to begin |
| Invalidated | Prior planning voided by intentional upstream re-authoring / re-refinement / re-evaluation / re-validation until rewritten |

Exact implementation vocabulary belongs to later Representation Framework milestones. Architecture requires these meanings; it does not freeze Swift enums in this document.

### Critical distinction

| Statement | Meaning |
|-----------|---------|
| Quality Validation has completed (`validationReady`) | Overall quality validation is authoritative and Annotation & Label Planning may begin |
| Annotation & Label Planning has completed (`planningReady`) | Authoritative Annotation Plan / Label Plan is suitable for Publication to begin |
| The artwork is publishable / Publication Readiness accepted | **Not** established by this domain |

These are not the same thing.

### Why not `validationReady` or `publicationReady`

| Forbidden / avoided name | Reason |
|--------------------------|--------|
| `validationReady` | Belongs to Quality Validation; must not be reused by this domain |
| `publicationReady` | Would imply this domain owns Publication Readiness / finished publication authority |

`planningReady` means:

> Annotation and Label Planning has produced a complete authoritative plan suitable for Publication to begin.

It does **not** mean:

- commercial publishability
- Publication Readiness acceptance
- export completion
- rendered labels
- package bytes written

### Lifecycle ownership

| Transition | Owner |
|------------|-------|
| Quality Validation → `validationReady` | Quality Validation Assembly only |
| Annotation & Label Planning → `planningReady` | Annotation & Label Planning Assembly only |
| `planningReady` → Publication begins | Publication begins from this contract |
| Finished publication readiness | Publication — not Annotation & Label Planning |

Strategy, Primary, and Secondary Annotation / Label Planning subsystems must not publish authoritative `planningReady` state.

Assembly owns authoritative consolidation and readiness transition after successful planning.

### Persistence

Annotation & Label Planning persists as durable planning truth for the remainder of the run until invalidated by intentional upstream re-authorship / re-refinement / re-evaluation / re-validation that changes admitted authorities.

```text
Completed generation authorities
    + Quality Validation (durable overall validation truth)
    + Annotation Plan / Label Plan (durable planning truth)
        → Publication (later)
```

Later Publication builds upon the plan. It does not erase it for local convenience, and it must not invent missing guidance.

### Invalidation from upstream

If Quality Validation, Paintability Evaluation, Geometry Refinement, Region Construction, or Artwork Authoring is intentionally re-run such that admitted authorities change, prior Annotation & Label Planning becomes invalidated until planning runs again against the new admitted authoritative inputs.

---

## Provenance and Lineage

### Provenance chain

Annotation & Label Planning must preserve the complete upstream provenance chain and extend it with planning provenance:

```text
Artwork Authoring Provenance
        ↓
Region Construction Provenance
        ↓
Geometry Refinement Provenance
        ↓
Paintability Evaluation Provenance
        ↓
Quality Validation Provenance
        ↓
Annotation & Label Planning Provenance
```

No provenance may disappear.  
No upstream provenance may be rewritten.

Annotation & Label Planning adds its own planning provenance only.

### Lineage chain

Every authoritative Annotation / Label planning result must remain traceable through:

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
        ↓
Annotation & Label Planning
```

Every final Annotation Plan / Label Plan result must be traceable to:

- the source artwork
- the generation run
- the configuration
- Region Construction
- Geometry Refinement
- Paintability Evaluation
- Quality Validation
- the Annotation & Label Planning pass

Lineage is additive. It is never rewritten. No upstream lineage may disappear.

Every later Primary / Secondary / Assembly decision must be able to trace back through this chain.

---

## Confidence

Annotation & Label Planning requires its own domain-owned confidence.

It must be separate from:

- Region Construction Confidence
- Geometry Refinement Confidence
- Paintability Evaluation Confidence
- Quality Validation Confidence

### Conceptual confidence handling

| Rule | Meaning |
|------|---------|
| Domain-owned | Annotation / Label Confidence belongs only to this domain |
| No upstream upgrade | Planning must never upgrade upstream confidence |
| Conservative aggregation | Later Assembly aggregates planning confidence conservatively |
| Readiness coupling | Ambiguous / conflicting planning confidence must not publish `planningReady` |
| Honesty | Weak/incomplete confidence remains visible; it is not silently promoted |

Exact confidence calculations belong to later milestones. Architecture requires separation, non-upgrade, and conservative readiness coupling only.

---

## Diagnostics

Annotation & Label Planning owns diagnostics concerning its own planning.

Diagnostics should describe:

- planning execution
- invalid inputs
- failed admission requirements
- planning decisions
- confidence
- readiness
- rejection
- successful planning
- failures
- identity / provenance / lineage mismatches

Diagnostics must never become a hidden input to later decisions.

Diagnostics must never influence planning execution as a silent secondary channel.

---

## Failure Model

Annotation & Label Planning is fail-closed.

### Invalid admission boundary

If Quality Validation is missing, non-authoritative, or not `validationReady`, or if required authoritative representations are missing, incomplete, invalid, inconsistent, from mismatched execution passes, missing required provenance, or missing required lineage:

```text
Invalid / incomplete admission boundary
        ↓
Annotation & Label Planning blocked
```

Consequences:

- planning must not proceed to authoritative completion
- no partial authoritative Annotation Plan may be published
- no partial authoritative Label Plan may be published
- no authoritative Decision Collection may be published
- no authoritative Annotation / Label Confidence may be published
- Annotation / Label State remains unchanged / non-`planningReady`
- no publication readiness is created
- diagnostics are recorded
- Publication remains blocked

### Failed planning requirements

If admission succeeds but planning rejects the attempt to produce a coherent authoritative plan:

```text
Annotation & Label Planning executed
        ↓
Requirements failed / rejection recorded
        ↓
No Publication-eligible authoritative completion
        ↓
Publication blocked
```

Rejection is recorded as planning truth. Upstream artefacts are not repaired. Quality Validation is not rerun as a side effect of planning failure.

### Incomplete Annotation & Label Planning

```text
Incomplete Annotation & Label Planning
        ↓
Publication blocked
```

No downstream domain may consume incomplete authoritative Annotation / Label Plans.

### Working collection / commit discipline

Architecture requires transactional behaviour:

```text
Working Collection
        ↓
Validation of planning commit conditions
        ↓
Commit
```

Failure must leave durable authoritative state unchanged.

No partial authoritative output may be published.

---

## Determinism

Annotation & Label Planning must be deterministic.

Identical:

- Quality Validation (`validationReady`)
- Refined Geometry
- Region Model
- Paintability Evaluation
- Artwork Authoring output
- provenance / lineage
- Generation Configuration

must result in identical:

- annotation decisions
- label decisions
- decision ordering
- Annotation Plan structure
- Label Plan structure
- Annotation / Label Confidence
- Annotation / Label State / readiness
- provenance
- lineage
- diagnostics where deterministic

No randomness.  
No timestamp-based semantics.  
No machine-dependent ordering.

Non-reviewable exploratory judgement is unlawful as authority.

This document defines the architectural requirement only. Deterministic algorithms belong to later milestones.

---

## Strategy Boundary

Future Strategy owns orchestration only.

It may determine:

- planning admission
- planning sequence
- planning priority
- planning order
- planning readiness requirements
- confidence constraints

It must **not**:

- perform actual annotation placement
- create final Annotation Plan / Label Plan readiness
- publish `planningReady`
- mutate upstream authorities
- invent Publication Readiness
- render labels

Strategy is fail-closed and deterministic. Strategy decisions preserve provenance and lineage.

---

## Primary Boundary

Future Primary Annotation / Label Planning owns core / direct annotation planning responsibilities.

Examples of future Primary ownership:

- direct label eligibility
- direct annotation association
- core label placement planning
- primary annotation ordering
- direct readiness evidence

Primary:

- executes only after valid Strategy admission
- records Primary decisions
- produces Primary confidence
- remains intermediate
- must not publish final `planningReady`
- must not perform Secondary relationship consolidation or Assembly consolidation
- must preserve upstream objects, confidence, provenance, and lineage

Primary does not depend on Secondary.

---

## Secondary Boundary

Future Secondary Annotation / Label Planning owns complementary relationship responsibilities.

Examples of future Secondary ownership:

- label-to-label relationships
- collision relationships
- neighbouring labels
- cross-region annotation relationships
- global layout relationships

Secondary:

- executes only after valid Strategy + Primary
- records Secondary decisions
- produces separate Secondary confidence
- preserves Primary decisions byte-identically
- remains intermediate
- must not publish final `planningReady`
- must not replace Primary
- must preserve provenance and lineage

Primary ≠ Secondary.  
Secondary complements Primary; it does not rewrite it.

---

## Assembly Boundary

Future Assembly must:

- consume Strategy + Primary + Secondary
- consolidate without creating new placement decisions
- preserve decision bodies and identifiers
- preserve ordering
- preserve provenance and lineage
- aggregate confidence conservatively
- validate completeness / identity / descriptor / lineage contracts
- determine final Annotation / Label Planning readiness
- publish the authoritative Annotation Plan / Label Plan

Assembly must **not**:

- perform new placement
- rerun Primary
- rerun Secondary
- invent decisions
- publish artwork
- export artwork
- accept Publication Readiness ownership

Assembly alone may publish:

```text
Annotation / Label State == planningReady
```

---

## Downstream Boundary

Annotation & Label Planning feeds:

**Publication**

It must expose only its authoritative outputs.

Publication must not need to invent labels because planning failed to produce an authoritative plan.

### Publication contract to the next domain

```text
Quality Validation
        ↓
Authoritative Quality Validation (validationReady)
        ↓
Annotation & Label Planning
        ↓
Authoritative Annotation Plan / Label Plan (planningReady)
        ↓
Publication
```

### Authoritative surface for Publication

| Exposed | Meaning |
|---------|---------|
| Annotation Plan | Authoritative broader annotation planning product |
| Label Plan | Authoritative label planning product |
| Annotation / Label Decisions | Structured planning explanation |
| Annotation / Label Confidence | Planning certainty owned by this domain |
| Annotation / Label State | Explicit Publication-eligible planning readiness signalling |
| Provenance / lineage | Traceability through admitted upstream authorities |
| Diagnostics | Transparent planning audit trail |

### Not exposed as Annotation & Label Planning ownership

| Not exposed as this domain’s product | Reason |
|--------------------------------------|--------|
| Publication Readiness | Publication owns finished publication authority |
| Package bytes / export artefacts | Publication / Export owns packaging |
| Quality Validation rewrite | Quality Validation remains upstream |
| Paintability / Geometry mutation instructions | Planning does not repair |
| Painting interaction state | Outside generation-domain ownership |

This is the publication contract **to the next domain only**.

It is **not** artwork publication.

---

## Publication Boundary

The authoritative downstream relationship is:

```text
Quality Validation
        ↓
Annotation & Label Planning
        ↓
Publication
```

Annotation & Label Planning prepares publication inputs.

It does **not**:

- publish
- decide commercial publication readiness
- create publication records
- export the final `.jeska` package
- render final published label presentation as generation authority

Publication remains a separate future domain.

Publication may later consume:

- authoritative Annotation Plan
- authoritative Label Plan
- authoritative Artwork Representation
- authoritative Region Model
- authoritative Refined Geometry
- other explicitly admitted publication inputs

Annotation & Label Planning must not consume future Publication artefacts.

---

## Architectural Questions Resolved

| # | Question | Authoritative answer |
|---|----------|----------------------|
| 1 | What exactly is Annotation & Label Planning planning? | Paint-by-number annotations and labels for a quality-validated generated artwork, as planning truth for Publication |
| 2 | What are its authoritative inputs? | Quality Validation (`validationReady`), Refined Geometry, Region Model, Paintability Evaluation, Artwork Authoring output, Generation Configuration, provenance, lineage |
| 3 | Which upstream representations are necessary? | Only those listed in the accepted input boundary, each for an explicit planning reason |
| 4 | Which upstream representations are explicitly forbidden? | Raw imagery/pixels, Scene observations, Visual Evidence, Artistic Findings, Artistic Intent, Artwork Plan as independent authority, Publication artefacts, user painting / UI state |
| 5 | What does Annotation & Label Planning own? | Annotation Plan, Label Plan, Decisions, Confidence, State, Diagnostics, planning provenance/lineage, `planningReady` signalling |
| 6 | What does it not own? | Authoring, Construction, Refinement, Paintability, Quality Validation, Publication Readiness/export, painting interaction |
| 7 | What is Annotation vs Label Planning? | Annotation Planning organises required annotation information; Label Planning owns region/number label planning inside that domain |
| 8 | What does number placement mean here? | Planning intent for where numbers/labels belong — not published rendering |
| 9 | What constitutes planning readiness? | Annotation / Label State `planningReady`: authoritative plan suitable for Publication to begin — not commercial publishability |
| 10 | What confidence does it own? | Annotation / Label Confidence only; never upgrades Construction, Refinement, Paintability, or Quality Validation confidence |
| 11 | How is provenance preserved? | Upstream provenance chain is preserved intact; planning adds its own provenance and never rewrites upstream provenance |
| 12 | How is lineage preserved? | Lineage is additive through Authoring → Construction → Refinement → Paintability → Quality Validation → Annotation & Label Planning |
| 13 | What happens when planning fails? | Fail closed: record diagnostics/rejection; publish no partial authoritative plan; leave Publication blocked; do not repair upstream artefacts |
| 14 | What is the boundary with Quality Validation? | Quality Validation decides whether planning may begin; Annotation & Label Planning decides how to plan labels/guidance |
| 15 | What is the boundary with Publication? | Annotation & Label Planning prepares authoritative plans; Publication owns finished publication / export later |
| 16 | What is the boundary with painting interaction? | Generation plans annotations; Painting Engine / app owns user interaction and paint-time behaviour |

---

## Implementation Sequence

Annotation & Label Planning follows the established Generation Engine 3 domain sequence:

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
| **E3.45 Architecture** (this document) | Define purpose, ownership, inputs, outputs, lifecycle, boundaries |
| **E3.46 Representation Framework** | Define durable Annotation / Label Planning records, decisions, confidence, and state |
| **E3.47 Strategy** | Decide how planning should be sequenced / prioritised under admitted lineage |
| **E3.48 Primary Annotation / Label Planning** | Perform core / direct annotation and label planning commitments |
| **E3.49 Secondary Annotation / Label Planning** | Perform complementary relationship planning around primary commitments |
| **E3.50 Annotation & Label Planning Assembly** | Consolidate authoritative Annotation Plan / Label Plan and advance domain readiness |
| **E3.51 Annotation & Label Planning Domain Validation** | Prove the complete domain against this architecture |

This document is Architecture only. Later milestones must not begin until this architecture is accepted.

Exact later milestone identifiers may be adjusted by project sequencing, but the domain sequence itself must not be skipped, combined, or reordered.

---

## Guarantees

Annotation & Label Planning guarantees:

1. **Non-mutation** — Planning records intent; it does not modify geometry, topology, region identity, colours, plan, authoring, paintability, or quality validation results.
2. **Downstream-only consumption of Quality Validation** — Planning begins only from authoritative Quality Validation in `validationReady` state, plus the admitted completed-generation boundary.
3. **Explicit input boundary** — Only architecturally required authoritative inputs are consumed; forbidden upstream representations are not admitted.
4. **Authoritative-representation operation** — Planning never rediscovers visual information from raw imagery.
5. **Structured planning** — Annotation / label evidence is structured and explainable, not only an opaque pass/fail bit.
6. **Determinism** — Same admitted inputs, provenance, and configuration produce the same planning outcomes.
7. **Confidence ownership** — Annotation / Label Confidence remains owned here and never upgrades upstream confidence.
8. **Provenance and lineage preservation** — Upstream provenance/lineage is preserved and extended, never rewritten.
9. **Fail-closed honesty** — Invalid admission blocks planning; incomplete or rejected planning blocks Publication.
10. **Publication support** — Authoritative Annotation Plan / Label Plan is consumable by Publication without inventing missing guidance.
11. **No publication pretence** — Completing Annotation & Label Planning is not Publication Readiness and does not invent commercial publishability.
12. **No validation pretence** — Annotation & Label Planning does not replace or rewrite Quality Validation.
13. **No painting pretence** — Annotation & Label Planning does not own painting interaction.
14. **Assembly-owned readiness** — Only Assembly publishes authoritative `planningReady`.
15. **Painting Engine independence** — Planning never weakens or depends on Painting Engine compensation.
16. **Extensible stability** — New annotation / label decision classes may be added without changing this planning role.

---

## Extension Philosophy

Future annotation and label planning capabilities will evolve.

The domain should support additional planning capabilities without changing its architectural role.

### Stable role under evolution

No matter how planning methods change, Annotation & Label Planning remains:

> the non-mutating domain that produces deterministic Annotation Plans and Label Plans for quality-validated generated artwork and `planningReady` signalling for Publication.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| New annotation / label decision categories | Extend owned decisions; keep structured and deterministic |
| Richer placement / collision / readability evidence | Attach to owned planning records without creating shadow geometry |
| Configuration-conditioned planning posture | Via Generation Configuration; same ownership |
| Studio visualisation of plans | Inspect model evidence; do not bypass ownership |
| Additional complementary planning stages | Remain Primary / Secondary / Assembly under this domain sequence |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Planning” that mutates geometry or regions | Steals Geometry Refinement / Region Construction |
| Planning that decides finished publication readiness | Steals Publication |
| Planning that rewrites Quality Validation | Steals Quality Validation |
| Planning that rediscovers regions from pixels | Breaks authoritative-representation rule |
| Direct consumption of Artwork Plan / Intent / Visual Evidence as substitute authorities | Breaks explicit input boundary |
| Private placement-only pipelines with no durable plan product | Breaks first-class planning evidence |
| Non-deterministic exploratory placement as authority | Breaks reproducibility |
| Painting Engine runtime redesign as generation substitute | Violates generation/painting boundary |
| Using planning to justify silent geometry/colour rewrite | Steals authorship / construction / refinement |

---

## Architectural Conflicts

E3.45 is authoritative for Annotation & Label Planning. The following conflicts with older Architecture v1.0 materials are recorded rather than silently ignored.

### Conflict A — Domain position

| Source | Older claim | E3.45 authority |
|--------|-------------|-----------------|
| E3.17 Annotation & Label Planning Architecture | Annotation after Geometry Refinement / before Quality Validation | Annotation after Quality Validation and before Publication |
| E3.17 pipeline diagram | Authoring branch: Annotation → Quality Validation → Export | Paintability → Quality Validation → Annotation → Publication |
| CAM / Artwork Authoring lifecycle language | `Refined → Labelled → Validated` | Label planning is a post-validation Annotate-stage domain, not a pre-validation Author enrichment |
| Implementation Roadmap / older Phase ordering | Annotation before Quality Validation | Quality Validation before Annotation |

### Conflict B — Quality Validation relationship

| Source | Older claim | E3.45 authority |
|--------|-------------|-----------------|
| E3.17 | Quality Validation judges annotated authorship, including label/number-placement quality, and owns Publication Readiness | Quality Validation is upstream and gates Annotation; it does not judge labels that do not yet exist under E3.38–E3.44 |
| Artwork Quality Model | Label Planning produces guidance judged later by Quality Validation for publication | Under E3.38/E3.45, Quality Validation gates Annotation; Publication owns finished publication later |
| Publication Architecture (E3.18) | Quality Validation supplies accepted Publication Readiness after annotated authorship | Publication remains later; Annotation prepares plans for Publication, not for a second Quality Validation pass |

E3.38–E3.44 remain authoritative for Quality Validation. This conflict is resolved by accepting the completed Quality Validation architecture and relocating Annotation downstream of `validationReady`.

### Conflict C — Publication authority

| Source | Older claim | E3.45 authority |
|--------|-------------|-----------------|
| E3.17 guarantees / ownership | Annotation prepares guidance for validation and export; Quality Validation owns Publication Readiness | Annotation prepares authoritative plans for Publication; neither Annotation nor Quality Validation owns finished publication authority under E3.38/E3.45 |
| Older readiness language | Completing labelling contributes directly to publication-candidate authorship awaiting Quality Validation | Completing Annotation publishes `planningReady` for Publication; commercial publishability remains Publication’s concern |

### Conflict D — Input reach

| Source | Older claim | E3.45 authority |
|--------|-------------|-----------------|
| E3.17 inputs | Consume Artwork Plan as readability/difficulty posture authority; Artwork Graph broadly; Artwork Quality Model as planning input authority | Consume only the explicit admitted completed-generation / validation boundary; Artwork Plan as independent authority is forbidden |
| E3.17 “Authoring-contract obedience” framing | Annotation executes under Artwork Authoring | Annotation is a distinct post-validation domain; it may consume Artwork Representation but is not an Artwork Authoring enrichment step |

### Conflict E — Number placement / painting boundary

| Source | Older claim | E3.45 authority |
|--------|-------------|-----------------|
| Roadmap / legacy “Phase 4 — Number Placement” product language | Number Placement as a product phase that can be read as generation+rendering ownership | Annotation & Label Planning owns placement planning only; Publication owns published projection; Painting Engine owns paint-time interaction |
| E3.17 export-preparedness language | Annotation meaning is prepared for Export after Quality Validation | Annotation meaning is prepared for Publication after Quality Validation; Export remains Publication’s mechanism |

These conflicts do **not** redesign completed Quality Validation, Paintability Evaluation, Geometry Refinement, Region Construction, or Artwork Authoring domains in this milestone. They establish that E3.45 is the authoritative Annotation & Label Planning architecture going forward. Publication architecture may require later reconciliation milestones; it must not silently override E3.38 for Quality Validation or E3.45 for Annotation & Label Planning.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Swift types, classes, actors, protocols, or orchestration APIs
- Framework records or strategies
- Label placement algorithms or candidate-search techniques
- Collision algorithms
- Readability scoring formulas or thresholds
- Number-placement techniques
- Rendering, typography, or overlay behaviour
- Annotation generation / image synthesis
- Publication readiness algorithms
- Export behaviour or `.jeska` package schemas
- Tests or fixtures for implementation behaviour
- UI for plan visualisation beyond ownership expectations
- Changes to Freehand First or Painting Engine behaviour
- Redesign of Quality Validation, Paintability Evaluation, Geometry Refinement, Region Construction, Artwork Authoring, or Publication documents
- Roadmap reordering implementation

Those belong to later representation, reconciliation, and implementation milestones after this architecture is accepted.

---

## Architectural Rules

1. **Annotation & Label Planning plans annotations and labels; it does not modify the quality-validated artwork.**
2. **Annotation & Label Planning begins only after Quality Validation reaches `validationReady`.**
3. **Annotation & Label Planning consumes only its explicit admitted input boundary — not raw imagery, Intent, Plan-as-independent-authority, Visual Evidence, Scene observations, Publication artefacts, or painting/UI state.**
4. **Annotation & Label Planning operates only on authoritative generated representations.**
5. **Annotation & Label Planning owns Annotation Plan, Label Plan, Decisions, Confidence, State, Diagnostics, and planning provenance/lineage only.**
6. **Annotation / Label Confidence must never upgrade Region Construction, Geometry Refinement, Paintability Evaluation, or Quality Validation Confidence.**
7. **Annotation & Label Planning establishes `planningReady`; it does not decide Publication Readiness.**
8. **Annotation & Label Planning must never perform Geometry Refinement, Region Construction, Paintability Evaluation, Quality Validation, Publication, or Export.**
9. **Number placement ownership here means planning intent, not published rendering.**
10. **Annotation & Label Planning remains completely independent from the Painting Engine / painting interaction system.**
11. **Deterministic admitted inputs + provenance + configuration must yield deterministic planning outcomes.**
12. **Invalid admission blocks Annotation & Label Planning; incomplete or rejected planning blocks Publication.**
13. **Provenance and lineage are preserved and extended; they are never rewritten.**
14. **Strategy orchestrates only; Primary owns core planning; Secondary owns complementary relationships; Assembly alone publishes authoritative `planningReady`.**
15. **Completing Annotation & Label Planning is not proof that artwork is commercially publishable.**
16. **Future planning methods extend this role; they do not bypass it or collapse planning into mutation, validation, publication, or painting authority.**
17. **Implementation follows Architecture → Framework → Strategy → Primary → Secondary → Assembly → Domain Validation with nothing skipped, combined, or reordered.**

If a proposed change violates these rules, redesign the change — do not let planning become repair, validation rewrite, publication authority, or paint-time redesign.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle; enjoyable, fair paint-by-number authorship.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Annotation & Label Planning domain summary defers to this document for role definition where they conflict.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Upstream domain that publishes `validationReady` Quality Validation; authoritative for Quality Validation under E3.38–E3.44.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Supplies authoritative Paintability Evaluation admitted where planning has an explicit reason.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Supplies authoritative Refined Geometry for placement planning against current form.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model entities labels may associate with.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Creates the structural foundation later annotated.
- `Documentation/ENGINE3_PHYSICAL_ANNOTATION.md` — Physical numeric label coordinates derived from physical regions and physical geometry; not a replacement for this semantic Annotation & Label Planning owner.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Supplies authoritative Artwork Representation admitted where planning has an explicit reason.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Hosts owned Label Plan facet under later implementation enrichment.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Relational structure on which planning evidence may hang.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality meaning that may inform planning posture; finished publication assessment is not owned here.
- `Documentation/PUBLICATION_ARCHITECTURE.md` — Authoritative Publication architecture (E3.52); begins from `planningReady`; not owned by Annotation & Label Planning under E3.45.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Historical E3.18; superseded for Publication role where conflicting.
- `Documentation/EXPORT_FORMAT.md` — Shared package format contract that may include projected guidance data after Publication readiness.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for failed generation planning or geometry.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork and live guidance behaviour.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
- `Documentation/GENERATION_ENGINE_3_IMPLEMENTATION_ROADMAP.md` — Older implementation ordering; conflicts with post-validation Annotation sequencing are documented above.
