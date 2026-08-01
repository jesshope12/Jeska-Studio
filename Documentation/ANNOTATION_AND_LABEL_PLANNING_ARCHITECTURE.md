# Generation Engine 3 – Annotation & Label Planning Architecture

**Milestone:** E3.17  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Annotation & Label Planning  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Annotation & Label Planning Exists](#why-annotation--label-planning-exists)
4. [Guiding Principles](#guiding-principles)
5. [Place in the Generation Pipeline](#place-in-the-generation-pipeline)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Annotation Layer](#annotation-layer)
9. [Label Planning](#label-planning)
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

This document is the authoritative architectural definition of **Annotation & Label Planning** for Generation Engine 3.

It defines how the engine creates the annotation layer that accompanies Paintable Regions.

The Paintable Regions define what is painted.

The Annotation Layer defines how the artwork is communicated to the painter.

Its primary responsibility is Label Planning, but the architecture should support future annotation types without changing the subsystem’s role.

Annotations must always remain separate from authored geometry.

Annotations communicate the artwork.

They do not modify the artwork.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Number-placement algorithms or techniques
- Rendering behaviour for labels or overlays
- Concrete encodings, memory layouts, or persistence schemas

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/REGION_MODEL_ARCHITECTURE.md`
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md`
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md`
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md`
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`

---

## Definition

**Annotation & Label Planning** is the Generation Engine 3 authoring subsystem that creates the authoritative **Annotation Layer** for current authored Paintable Regions — primarily through Label Planning — so painters can identify and navigate the artwork without the subsystem mutating geometry, topology, intent, or plan.

It answers:

> How should the authored artwork be communicated to the painter through annotations, especially region labels?

It does **not** answer:

> What paintable regions should exist?
> How should geometry be refined?
> Is the artwork publication-ready?
> How should labels be rendered at paint time?

### Naming relationship to Label Planning

Existing Generation Engine 3 documents refer to this domain as **Label Planning** when discussing the Label Plan facet.

This milestone specialises that domain as **Annotation & Label Planning**:

| Term | Meaning |
|------|---------|
| Annotation & Label Planning | Subsystem / domain name |
| Annotation Layer | Authoritative communication layer the subsystem owns |
| Label Planning | Primary current responsibility within the Annotation Layer |
| Label Plan | Canonical Artwork Model facet carrying label/guidance planning meaning |

Where older text says “Label Planning”, it refers to this same domain’s primary responsibility.

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Region / geometry authorship | What is painted? | Region Construction / Geometry Refinement |
| Paintability evaluation | How paintable is current authorship? | Paintability Evaluation |
| **Annotation & Label Planning** | **How is authored artwork communicated to the painter?** | **Annotation & Label Planning** |
| Quality validation | May this annotated authorship be published? | Quality Validation |
| Export | How is validated authorship projected? | Export |
| Live guidance rendering / fading | How do labels behave while painting? | Painting Engine / Jeska app |

Annotations communicate.

They do not create, repair, or approve artwork.

---

## Why Annotation & Label Planning Exists

Numbers and guidance are part of the authored experience.

Without a dedicated annotation domain:

| Failure without Annotation & Label Planning | Consequence |
|---------------------------------------------|-------------|
| Consumers invent label positions ad hoc | Non-deterministic, uneven painter guidance |
| Labels are treated as export afterthoughts | Readability and calm are accidental |
| Domains mutate geometry to make labelling easier | Authorship quality is sacrificed for placement convenience |
| Multiple private annotation stores appear | Export and validation disagree about guidance |
| Painting Engine invents guidance policy | Generation/painting boundary erodes |

Annotation & Label Planning exists so communication guidance is an **authored, deterministic, non-destructive layer** attached to Paintable Regions — planned in generation, judged in Quality Validation, projected by Export, and consumed (not redesigned) by the Painting Engine.

---

## Guiding Principles

Annotation & Label Planning should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same refined authored state, palette identity, plan posture, and configuration produce the same annotation plan |
| Preserve authored artwork | Never mutate geometry, topology, palette identity, intent, or plan to make annotation easier |
| Never modify geometry | Annotations are separate from Geometry authority |
| Communicate rather than create | Attach guidance to existing regions; do not invent regions for labelling convenience |
| Produce one authoritative annotation layer | No competing private label/annotation stores for Export or validation |
| Support future annotation capabilities | Extend the Annotation Layer without changing the subsystem’s communication role |
| Remain independent from the Painting Engine | Plan annotations in generation; do not own live rendering, fading, or brush behaviour |
| Preserve readability and clarity | Guidance should help painters identify regions without harming visual calm |
| Respect plan posture | Readability / difficulty posture from the Artwork Plan constrains annotation choices |
| Stay non-destructive | Annotation enrichment must leave Region Design and Geometry intact |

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
    ├── Paintability Evaluation
    ├── Geometry Refinement
    ├── Annotation & Label Planning   ← creates Annotation Layer / Label Plan
    ├── Quality Validation            ← judges annotated authorship, including label quality
    └── Export / Export Preparation   ← projects annotation publication data when ready
```

### Architectural role

| Layer | Role relative to Annotation & Label Planning |
|-------|----------------------------------------------|
| Region Construction / Geometry Refinement | Provide authored regions and current geometry annotations attach to |
| Artwork Plan / Palette Design | Provide readability posture and numbering identity |
| Annotation & Label Planning | Create the Annotation Layer (Label Plan as primary current content) |
| Quality Validation | Judge number-placement quality and whole-artwork readiness of annotated authorship |
| Export / Export Preparation | Project validated annotation/guidance data into the package contract |

### Standard ownership chain

Annotation & Label Planning sits in the **Author** stage of:

> Observe → Interpret → Plan → **Author** → Validate → Publish

It authors communication guidance. It does not validate publication readiness and does not publish packages.

### Lifecycle note on “validated”

Annotations attach to **current authored refined regions**, not to a second redesigned artwork.

Quality Validation still judges the labelled/annotated authorship before finished publication. Export projects only when Publication Readiness accepts.

Annotation planning therefore prepares communication for publication-candidate authorship; it does not replace Quality Validation, and it does not wait until after Export.

---

## Responsibilities

Annotation & Label Planning owns the **Annotation Layer**, with Label Planning as the primary current responsibility.

### Core responsibilities

1. **Plan label placement**  
   Prepare guidance placement intent for Paintable Regions against current refined geometry.

2. **Associate labels with authored regions**  
   Bind each planned label to existing region and colour/numbering identity.

3. **Preserve readability**  
   Plan annotations so painters can identify regions clearly under plan posture.

4. **Preserve artwork clarity**  
   Avoid guidance choices that unnecessarily harm visual calm or painter comprehension.

5. **Produce deterministic annotation plans**  
   Ensure reproducible Annotation Layer outcomes for the same inputs and configuration.

6. **Create the Annotation Layer**  
   Establish one authoritative communication layer in the Canonical Artwork Model / Artwork Graph.

7. **Prepare annotation information for export**  
   Leave publication-relevant guidance meaning ready for Export projection after Quality Validation.

8. **Maintain non-destructive separation from geometry**  
   Keep annotation meaning distinct from Geometry and Region Design authority.

9. **Support local annotation coherence**  
   Ensure labels associate only with existing region/colour identities and remain consistent with current refined form.

10. **Leave room for future annotation types**  
    Extend the same Annotation Layer role without inventing parallel communication pipelines.

---

## Non-Responsibilities

Annotation & Label Planning must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Modify geometry | Geometry Refinement |
| Reconstruct regions / rewrite topology | Region Construction / Geometry Refinement |
| Evaluate paintability | Paintability Evaluation |
| Validate publication readiness | Quality Validation |
| Export artwork / write package bytes | Export |
| Alter the Artwork Plan | Artwork Planning |
| Rewrite Artistic Intent | Artistic Interpretation |
| Invent regions to make labelling easier | Nobody — preserve authorship quality |
| Reassign palette/colour identity as a placement shortcut | Nobody — palette identity is authored truth |
| Own live label fading, brush rendering, or paint-time overlay behaviour | Painting Engine / Jeska app |

Annotations communicate authored artwork. They do not become a backdoor construction, evaluation, validation, or painting subsystem.

---

## Annotation Layer

The **Annotation Layer** is the authoritative communication layer that conveys information about authored Paintable Regions to the painter and to publication projection.

It is independent from authored geometry:

```
Authored artwork truth
 ├── Region Design / Geometry / Palette / …   ← what is painted
 └── Annotation Layer                        ← how it is communicated
      ├── Label Plan (primary current content)
      ├── Region–label associations
      ├── Annotation metadata
      └── Future annotation types
```

### Architectural properties

| Property | Meaning |
|----------|---------|
| Communicative | Expresses guidance about regions; does not redefine region geometry |
| Independent | Remains a separate meaning layer from Geometry authority |
| Authoritative | One current Annotation Layer per Generation Run |
| Region-associated | Annotations attach to existing Paintable Regions / identities |
| Deterministic | Same inputs yield the same annotation plan |
| Extensible | New annotation types enrich this layer rather than forking another |
| Non-destructive | Creating or updating annotations must not mutate Geometry or Region Design |
| Publication-relevant | Export may project required guidance data from validated annotation meaning |

### Conceptual contents

The Annotation Layer may include:

| Content concept | Meaning |
|-----------------|---------|
| Region labels | Number/guidance placement intent for regions |
| Region identifiers association | Binding from annotation to region / colour identity |
| Annotation metadata | Planning posture outcomes, readability notes, locality context needed for later judgement/export |
| Future annotation types | Additional communication aids under the same layer role |

### What the Annotation Layer is not

| Misconception | Clarification |
|---------------|---------------|
| Geometry | Geometry remains owned by Construction / Refinement |
| A paint-time render tree | Live rendering belongs to the Painting Engine / app |
| A second region set | Annotations do not mint Paintable Regions |
| Optional export garnish | Guidance is authored meaning, not an afterthought |
| Preview/line-art authority | Images are not annotation authority |

This document does not define rendering behaviour.

---

## Label Planning

**Label Planning** is the primary current responsibility of Annotation & Label Planning.

It prepares number/guidance placement intent so painters can identify regions clearly without harming visual calm or paintability of the authored page.

### Architectural concepts

| Concept | Meaning |
|---------|---------|
| Region association | Every planned label belongs to an existing Paintable Region / colour identity |
| Readability | Placement intent supports painter comprehension under plan posture |
| Deterministic placement | Same refined geometry, identities, plan posture, and configuration yield the same Label Plan |
| Visibility | Planned guidance is intended to be locatable/usable as communication, not hidden authorship residue |
| Non-destructive annotation | Label planning never mutates geometry, topology, or palette identity to force a placement |

### Relationship to the Label Plan facet

The Canonical Artwork Model’s **Label Plan** facet is the primary current storage surface for Label Planning outcomes inside the Annotation Layer.

Conceptually it includes:

- Placement intent per region / number
- Readability posture outcomes
- Association between labels and region/colour identity
- Layout decisions needed for publication of guidance geometry

Exact coordinates, candidate search methods, and encoding are out of scope.

### Label Planning rules

1. Labels attach only to existing authored regions/colour identities.
2. Labels are planned against current refined geometry.
3. Poor placement must not be “solved” by inventing regions or rewriting colour identity.
4. Label Planning may record local coherence concerns, but publication readiness remains owned by Quality Validation.
5. After lawful geometry/structure change, dependent label meaning becomes stale until Label Planning refreshes it.

---

## Relationship to Existing Architecture

### Region Model

Annotations communicate Paintable Regions defined by the Region Model.

| Relationship | Meaning |
|--------------|---------|
| Reads region identity and meaning | Knows what is being annotated |
| Writes label/annotation association | Attaches communication to regions |
| Does not redefine regions | Never changes what a region is |
| Does not mint regions | Labelling convenience is not construction authority |

### Artwork Graph

Annotation & Label Planning enriches the guidance meaning layer of the Artwork Graph:

- Label nodes
- Label-to-region relationships
- Label dependency on current refined geometry/boundary context
- Competition / crowding relationships among nearby labels where needed for reasoning
- Future annotation relationship kinds under the same graph

It must not fork a competing guidance graph for Export.

### Artwork Quality Model

Annotation quality — especially number placement suitability and related readability/calm — is part of Jeska’s quality bar.

| Quality role | Annotation & Label Planning role |
|--------------|----------------------------------|
| Number placement / guidance quality | Produces the Label Plan / Annotation Layer being judged |
| Region readability / calm | Plans communication that should not harm clarity |
| Final assessment | Remains owned by Quality Validation |

Annotation & Label Planning constructs toward guidance quality. It does not write the Quality Record or Publication Readiness.

### Quality Validation

Quality Validation reads the Annotation Layer / Label Plan as part of whole-artwork judgement.

| Annotation & Label Planning | Quality Validation |
|-----------------------------|--------------------|
| Creates annotation/guidance meaning | Judges whether annotated authorship meets the bar |
| Does not decide readiness | Owns Publication Readiness |
| May leave locally coherent plans | May still demand refine/reject for guidance or other quality failures |

### Export / Export Preparation

Export projects validated annotation/guidance publication data from the current model after accepted Publication Readiness.

| Annotation & Label Planning | Export / Export Preparation |
|-----------------------------|-----------------------------|
| Prepares authoritative annotation meaning | Projects required guidance into the package contract |
| Does not package | Must not invent labels absent from the validated Annotation Layer |
| Keeps annotations separate from geometry authority | Projects geometry and guidance according to `EXPORT_FORMAT.md` roles |

### Artwork Authoring

Annotation & Label Planning operates under the Artwork Authoring execution domain and Authoring Contract.

It contributes the **Refined → Labelled** enrichment step: attach communication guidance to refined structure without restarting authorship meaning.

### Canonical Artwork Model

Primary write target:

| Facet / meaning surface | Role |
|-------------------------|------|
| Label Plan | Primary current Annotation Layer content |
| Artwork Graph guidance relationships | Relational expression of annotation associations |

Future annotation types should extend the Annotation Layer under this ownership rather than create competing facets that bypass Label Plan / guidance contracts without architectural revision.

---

## Inputs and Outputs

### Reads

| Input | Source | Purpose |
|-------|--------|---------|
| Region Design | Region Construction (+ lawful refinement) | Regions to annotate |
| Current Geometry | Geometry Refinement (after construction) | Form against which labels are planned |
| Palette Design / numbering identity | Planning + Construction realisation | Colour/number identity for label association |
| Artwork Plan | Artwork Planning | Readability / difficulty / calm posture |
| Artwork Graph relationships | Shared authored truth | Neighbourhood and crowding context |
| Authoring configuration | Run configuration | Deterministic annotation posture |
| Artwork Quality Model | Quality architecture | Guidance-quality posture to honour |

### Creates

| Outcome | Meaning |
|---------|---------|
| Annotation Layer | Authoritative communication layer for the run |
| Label Plan facet | Primary current annotation content |
| Label–region associations | Binding of guidance to existing identities |
| Graph label/guidance relationships | Relational annotation meaning |
| Annotation metadata needed for judgement/export | Readability posture outcomes and related planning meaning |

### Enriches

| Target | Enrichment |
|--------|------------|
| Canonical Artwork Model | Adds Label Plan / Annotation Layer completeness for the Labelled stage |
| Artwork Graph | Adds guidance meaning layer |
| Export readiness inputs | Prepares annotation projection material for post-validation packaging |
| Quality Validation inputs | Provides guidance meaning to be judged |

### Deliberately does not modify

| Forbidden write target | Reason |
|------------------------|--------|
| Geometry | Owned by Construction initially; Refinement thereafter |
| Region Design / topology | Owned by Construction; lawful updates by Refinement |
| Artistic Intent | Owned by Artistic Interpretation |
| Artwork Plan | Owned by Artwork Planning |
| Paintability Findings | Owned by Paintability Evaluation |
| Quality Record / Publication Readiness | Owned by Quality Validation |
| Source Identity / Visual Evidence | Owned by Import / observation stack |
| Package bytes | Owned by Export |
| Painting Engine runtime overlays / fading | Outside generation |

---

## Lifecycle

Annotation & Label Planning occupies the **Labelled** movement in Artwork Authoring.

```
Planned
    ↓
Constructed
    ↓
Evaluated
    ↓
Refined                      ← current geometry ready for guidance planning
    ↓
Labelled                     ← Annotation & Label Planning creates Annotation Layer
    ↓
Validated                    ← Quality Validation judges annotated authorship
    ↓
Publication-prepared / Published  ← Export projects geometry + annotation guidance when ready
```

### From authored regions to annotated publication candidate

1. Region Construction creates Paintable Regions.
2. Geometry Refinement establishes current painter-facing geometry.
3. Annotation & Label Planning attaches the Annotation Layer (Label Plan) to those regions.
4. Quality Validation judges the annotated authorship, including guidance/number-placement quality, and decides Publication Readiness.
5. Export / Export Preparation projects validated geometry and annotation/guidance data into the consumer package.

### Currency after structural change

If geometry or region structure lawfully changes after labelling:

- dependent annotation meaning becomes stale
- Annotation & Label Planning refreshes the Annotation Layer against current authorship
- Quality Validation re-judges before finished publication

### Lifecycle completeness

The Labelled stage is complete only when the Annotation Layer / Label Plan is present, associated with existing region/colour identities, and coherent with current refined geometry.

Skipping annotation planning is not an optimisation strategy for artworks that require painter guidance.

---

## Ownership

### What Annotation & Label Planning owns

- The Annotation Layer as the authoritative communication layer
- Label Planning as the primary current annotation responsibility
- The Label Plan facet (and guidance relationships expressing it)
- Deterministic annotation plans for the same inputs and configuration
- Non-destructive region–annotation association rules
- Local coherence of annotation meaning against current refined authorship
- Extension surface for future annotation types under one layer

### What it contributes

- Painter-facing communication guidance for authored regions
- Deterministic label/guidance preparation for validation and export
- Separation of communication from geometry authority
- Protection against consumer-side ad hoc label invention
- A stable home for future annotation capabilities

### What it guarantees

See [Guarantees](#guarantees).

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Region creation | Region Construction |
| Geometry mutation | Geometry Refinement |
| Paintability evidence | Paintability Evaluation |
| Publication readiness | Quality Validation |
| Artwork Plan / Artistic Intent | Artwork Planning / Artistic Interpretation |
| Package projection | Export / `EXPORT_FORMAT.md` |
| Live label rendering, fading, brush behaviour | Painting Engine / Jeska app |
| Artwork Authoring execution philosophy | Artwork Authoring |
| Region Model definition | `REGION_MODEL_ARCHITECTURE.md` |

---

## Guarantees

Annotation & Label Planning guarantees:

1. **One Annotation Layer** — There is one authoritative communication layer per Generation Run.
2. **Non-mutation** — Annotation planning does not modify geometry, topology, intent, or plan.
3. **Region association** — Labels/annotations attach only to existing authored region/colour identities.
4. **Determinism** — Same relevant inputs and configuration produce the same annotation plan.
5. **Geometry independence** — Annotations remain separate from Geometry authority.
6. **Refined-geometry basis** — Labels are planned against current refined geometry, not abandoned intermediates.
7. **No convenience authorship** — The subsystem does not invent regions or rewrite palette identity to make labelling easier.
8. **Export preparedness** — Annotation meaning is coherent enough for projection after accepted readiness.
9. **Validation support** — Quality Validation can judge guidance quality from the Annotation Layer / Label Plan.
10. **Painting Engine independence** — Generation plans annotations; paint-time behaviour remains outside this subsystem.
11. **Extensible coherence** — Future annotation types enrich the same layer rather than forking communication truth.
12. **Authoring-contract obedience** — Annotation planning executes under Artwork Authoring without re-planning or reinterpretation.

---

## Extension Philosophy

Future annotation capabilities may expand.

The architecture should allow additional annotation types while preserving one coherent Annotation Layer.

### Stable role under evolution

No matter how annotation types evolve, Annotation & Label Planning remains:

> the non-mutating subsystem that creates one authoritative Annotation Layer communicating authored Paintable Regions to the painter — with Label Planning as the primary current responsibility.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Richer label-placement strategies | Replace methods behind Label Plan contracts |
| Dense-region / accessibility guidance policies | Extend Label Planning under plan posture |
| New annotation types | Add to the Annotation Layer; keep one authoritative layer |
| Studio-guided annotation edits | Write through this ownership; re-validate before publication |
| Additional graph annotation relationships | Enrich guidance layer without creating a second truth |
| Collection-specific annotation posture | Via plan/configuration; same subsystem role |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| Annotation system that mutates geometry | Steals refinement |
| Consumer-only label invention as authorship substitute | Breaks generation ownership |
| Parallel annotation stores preferred by Export | Forks communication truth |
| Inventing regions for easier labelling | Steals construction / harms authorship |
| Non-deterministic placement as authority | Breaks reproducibility |
| Paint-time redesign of the Annotation Layer as generation truth | Violates generation/painting boundary |
| Treating preview images as annotation authority | Breaks model ownership |

### Configuration vs architecture

Annotation posture may vary with difficulty/collection configuration already expressed in the plan and run posture.

Architecture must not vary per technique convenience. New annotation capabilities extend this subsystem under one Annotation Layer; they do not create parallel guidance pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Number-placement algorithms or candidate-search techniques
- Rendering, typography, or overlay behaviour
- Label fading / progress UX
- Geometry encodings for guidance publication beyond ownership expectations
- Swift types, classes, actors, or orchestration APIs
- Thresholds for crowding or readability scores
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format
- Replacement of Quality Validation or Export

Those belong to later implementation and package milestones after this architecture is accepted.

---

## Architectural Rules

1. **Annotation & Label Planning creates the Annotation Layer; it does not modify authored geometry or regions.**
2. **Annotations communicate Paintable Regions; they do not create them.**
3. **Label Planning is the primary current responsibility within one authoritative Annotation Layer.**
4. **Labels associate only with existing region/colour identities.**
5. **Annotation planning is deterministic for the same refined authored state, plan posture, and configuration.**
6. **The Annotation Layer remains independent from Geometry authority.**
7. **Poor placement must not be solved by inventing regions or rewriting palette identity.**
8. **Quality Validation judges annotated authorship; Annotation & Label Planning does not decide Publication Readiness.**
9. **Export projects validated annotation meaning; it does not invent guidance absent from the Annotation Layer.**
10. **After geometry/structure change, dependent annotations are refreshed by this subsystem.**
11. **Annotation & Label Planning remains completely independent from the Painting Engine.**
12. **Future annotation types extend this layer; they do not fork parallel communication truths.**

If a proposed change violates these rules, redesign the change — do not let guidance planning become construction, validation, packaging, or paint-time redesign.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle; painter-facing authored experience.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Label Planning domain summary defers to this document for role definition.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Paintable Regions that annotations communicate.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Creates regions annotations may associate with.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Provides current geometry Label Planning plans against.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Evaluates paintability; does not plan labels.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Judges annotated authorship and publication readiness.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Authoritative Publication & Export architecture (Milestone E3.18); projects annotation guidance after readiness.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Hosts the Label Plan facet within authored truth.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Relational home for label/guidance relationships.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Includes number-placement / guidance quality concerns.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Execution domain under which annotation planning runs.
- `Documentation/EXPORT_FORMAT.md` — Shared package format contract that may include projected guidance data after readiness.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for poor generation guidance or geometry.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork and live guidance behaviour.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
