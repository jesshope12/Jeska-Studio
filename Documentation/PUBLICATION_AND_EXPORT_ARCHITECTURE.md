# Generation Engine 3 – Publication & Export Architecture

**Milestone:** E3.18  
**Version:** 1.0.0  
**Status:** Historical / Partially Superseded — Publication & Export  
**Last updated:** 2026-08-01  
**Supersession:** 2026-08-09

> **E3.52 / `Documentation/PUBLICATION_ARCHITECTURE.md` (v2.0.0) supersedes this document for Publication role definition where position, ownership, readiness, or Export boundaries conflict.**
>
> Authoritative Publication rules now include:
> - admission from Annotation & Label Planning `planningReady` (not Quality Validation Publication Readiness)
> - Publication distinct from Export
> - Publication owns finished readiness (`publicationReady`); Assembly alone publishes it
> - Export remains a downstream technical projection under `Documentation/EXPORT_FORMAT.md`
>
> This E3.18 document is retained for historical context and may still inform Export-projection discussion, but it is **non-authoritative for Publication** where it conflicts with E3.52. Do not maintain dual Publication authority.

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Publication & Export Exists](#why-publication--export-exists)
4. [Guiding Principles](#guiding-principles)
5. [Place in the Generation Pipeline](#place-in-the-generation-pipeline)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Publication Contract](#publication-contract)
9. [Published Artwork](#published-artwork)
10. [Export](#export)
11. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
12. [Inputs and Outputs](#inputs-and-outputs)
13. [Lifecycle](#lifecycle)
14. [Ownership](#ownership)
15. [Guarantees](#guarantees)
16. [Extension Philosophy](#extension-philosophy)
17. [Non-Goals for This Document](#non-goals-for-this-document)
18. [Architectural Rules](#architectural-rules)
19. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Publication & Export** for Generation Engine 3.

It defines the final architectural responsibility of Generation Engine 3.

Publication & Export transforms validated, annotated authored artwork into an official published Jeska artwork package.

Publication owns publication.

Export is the mechanism through which publication occurs.

Generation Engine 3 exists to produce premium paint-by-number artwork.

Publication & Export is responsible for ensuring that only validated, complete, internally consistent artwork becomes a published Jeska package.

It behaves like the final publishing department of a professional studio.

It never creates artwork.  
It never repairs artwork.  
It never validates artwork.

It only publishes approved artwork.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Serialization formats or binary layouts
- Package file schemas (owned by `Documentation/EXPORT_FORMAT.md`)
- Algorithms for packaging or asset derivation

Those belong to the shared export-format contract and later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md`
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md`
- `Documentation/REGION_MODEL_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`
- `Documentation/EXPORT_FORMAT.md`

---

## Definition

**Publication & Export** is the Generation Engine 3 publication subsystem that realises an accepted Publication Readiness decision as a **Published Artwork** and projects that published meaning into an official Jeska package through **Export** — without creating, repairing, or re-validating authorship.

It answers:

> How does approved authored artwork become an official published Jeska package without introducing new authorship decisions?

It does **not** answer:

> Is the artwork good enough to publish?
> What regions or geometry should exist?
> Where should labels be placed?
> How should the Painting Engine render strokes?

### Publication vs Export

| Concept | Meaning |
|---------|---------|
| **Publication** | The architectural act and state of approving authored artwork as an official published Jeska artwork |
| **Export** | The publication mechanism that faithfully projects Published Artwork into the shared package contract |
| **Publication & Export** | The subsystem that owns publication and performs export as its mechanism |

Publication owns publication.  
Export is how publication is expressed to consumers.

### Naming relationship to Export

Existing Generation Engine 3 documents often refer to this domain as **Export** or **Export Preparation**.

This milestone specialises that domain as **Publication & Export**:

| Term | Meaning |
|------|---------|
| Publication & Export | Subsystem / domain name |
| Publication | Ownership of published state and publication authority realisation |
| Export | Mechanism that projects published artwork into the ecosystem package |
| Export Preparation | Descriptive phrase for pre-projection publication-contract checks |

Where older text says “Export”, it refers to this same domain’s publication mechanism unless it specifically means the shared format document `EXPORT_FORMAT.md`.

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Quality validation | May this artwork be published? | Quality Validation |
| Annotation & Label Planning | How is artwork communicated to the painter? | Annotation & Label Planning |
| **Publication & Export** | **How does approved artwork become an official published package?** | **Publication & Export** |
| Package format contract | What must a published package contain? | `EXPORT_FORMAT.md` (ecosystem) |
| Painting | How does the user paint the published package? | Painting Engine / Jeska app |

Publication publishes approved artwork.

It does not author it.  
It does not repair it.  
It does not validate it.

---

## Why Publication & Export Exists

Authoring is incomplete until approved artwork can leave the studio as an official consumer package — without loss of meaning and without new authorship decisions.

Without a dedicated publication domain:

| Failure without Publication & Export | Consequence |
|--------------------------------------|-------------|
| Packaging invents missing regions or labels | Export becomes reinterpretation |
| Unvalidated artwork ships because stages finished | Painters receive unfit pages |
| Multiple ad hoc package writers diverge | Consumers disagree about authority |
| Geometry is reconstructed from preview images | Authorship truth collapses |
| Painting Engine compensates for packaging gaps | Freehand First boundary erodes |

Publication & Export exists so the engine has one fail-closed publishing department: accept only Publication Ready authorship, assemble one authoritative published package, preserve provenance and integrity, and hand consumers a faithful projection — never a redesigned artwork.

---

## Guiding Principles

Publication & Export should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same validated authored state, publication posture, and format version produce the same published package meaning |
| Publish rather than create | Project approved authorship; invent nothing authoritative |
| Preserve authored artwork | Do not mutate Canonical Artwork Model authorship during packaging |
| Preserve provenance | Carry identity/provenance linkage required for audit and reproducibility |
| Preserve package integrity | One coherent published package; no partial or contradictory consumer truth |
| Publish only validated artwork | Accepted Publication Readiness is a hard precondition |
| Remain independent from the Painting Engine | Publication completes in generation/Studio; painting consumes packages only |
| Honour the shared format contract | Conform to `EXPORT_FORMAT.md`; do not redefine it here |
| Fail closed | Missing readiness or contract satisfaction blocks finished publication |
| Keep one publication path | No side-channel “quick package” that bypasses validation |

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
    ├── Annotation & Label Planning
    ├── Quality Validation
    └── Publication & Export     ← final architectural responsibility
```

### Architectural role

| Layer | Role relative to Publication & Export |
|-------|---------------------------------------|
| Quality Validation | Supplies accepted Publication Readiness and Quality Record |
| Annotation Layer / Label Plan | Supplies guidance meaning that may be projected |
| Canonical Artwork Model / Artwork Graph | Source of published meaning |
| Publication & Export | Realises publication and projects the official package |
| `EXPORT_FORMAT.md` | Defines the shared consumer package contract |
| Painting Engine | Consumes published packages only |

### Standard ownership chain

Publication & Export is the **Publish** stage of:

> Observe → Interpret → Plan → Author → Validate → **Publish**

It publishes. It does not re-enter authorship or validation as a substitute for upstream domains.

---

## Responsibilities

Publication & Export owns **official publication of approved artwork**.

### Core responsibilities

1. **Accept only Publication Ready artwork**  
   Refuse finished publication unless Quality Validation has accepted Publication Readiness.

2. **Verify publication contract satisfaction**  
   Confirm architectural publication preconditions are met before projecting a finished package.

3. **Prepare export package**  
   Assemble publication-relevant authored artefacts into one package preparation suitable for the shared contract.

4. **Preserve deterministic publication**  
   Ensure reproducible published outcomes for the same validated model, posture, and format version.

5. **Generate publication metadata**  
   Produce identity, provenance, and publication metadata required for an official package without inventing authorship meaning.

6. **Assemble all authored artefacts**  
   Gather geometry, palette, annotation/guidance, and required visual derivatives from current validated authorship.

7. **Produce one authoritative published package**  
   Emit a single coherent consumer package for the publication path — not competing package truths.

8. **Preserve package integrity**  
   Ensure projected contents remain consistent with the validated Canonical Artwork Model.

9. **Faithfully express Published Artwork**  
   Use Export as a projection mechanism that introduces no new authorship decisions.

10. **Fail closed on contract failure**  
    Block finished publication when readiness or publication-contract requirements are unmet.

---

## Non-Responsibilities

Publication & Export must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Generate regions | Region Construction |
| Refine geometry | Geometry Refinement |
| Evaluate paintability | Paintability Evaluation |
| Perform Quality Validation / invent readiness | Quality Validation |
| Create artistic intent | Artistic Interpretation |
| Modify authored artwork | Owning authoring domains |
| Create or rewrite the Annotation Layer as authorship | Annotation & Label Planning |
| Redefine the `.jeska` format contract | `EXPORT_FORMAT.md` / ecosystem |
| Own Painting Engine behaviour or save files | Painting Engine / Jeska app |
| Derive authoritative regions from preview/line-art | Nobody — Geometry remains authority |

Publication projects approved authorship. It is not a second generation engine.

---

## Publication Contract

The **Publication Contract** is the architectural set of preconditions and integrity obligations that must be satisfied before authored artwork may become an official published Jeska package.

It is not a file format.  
Package format details remain owned by `Documentation/EXPORT_FORMAT.md`.

### Architectural contract concepts

| Contract concept | Meaning |
|------------------|---------|
| Publication Ready status | Accepted Publication Readiness from Quality Validation |
| Complete authored artwork | Required publication-relevant facets are present and current |
| Annotation completeness | Annotation Layer / Label Plan is present, current, and associated with authored regions |
| Quality Record present | Whole-artwork judgement exists for the current validated state |
| Deterministic package contents | Same validated inputs and format version yield the same published package meaning |
| Provenance preserved | Artwork / run / source identity linkage needed for audit remains available to publication metadata |
| Version compatibility | Publication targets a known shared format version posture under `EXPORT_FORMAT.md` |
| Package integrity | Projected contents remain coherent with validated authorship; no invented authoritative meaning |

### Contract rules

1. Finished publication requires accepted Publication Readiness.
2. Publication must not invent missing regions, geometry, palette identities, or annotations.
3. Drafts, diagnostics, and Studio previews are not substitutes for contract satisfaction.
4. If model and package would disagree, the package is wrong — fix publication/export or withhold publication.
5. Format evolution is coordinated with `EXPORT_FORMAT.md`; this architecture does not silently redefine consumer contracts.

### What the Publication Contract is not

| Misconception | Clarification |
|---------------|---------------|
| `EXPORT_FORMAT.md` itself | Format owns serialization/package topology; contract here is architectural readiness/integrity |
| A vanity checklist that ignores quality | Readiness still comes from Quality Validation |
| Permission to repair during packaging | Contract failure fail-closes; it does not authorise redesign |
| Studio working `.artwork` persistence | Working persistence is not published artwork |

---

## Published Artwork

A **Published Artwork** is the official, consumer-facing publication state of an artwork: an immutable authorship snapshot projected for Jeska consumption.

### Authored artwork vs Published Artwork

| | Authored artwork | Published Artwork |
|--|------------------|-------------------|
| Home | Canonical Artwork Model / Artwork Graph inside Generation Engine 3 | Official published package / publication snapshot |
| Mutability during generation | Evolves under ownership rules | Immutable consumer snapshot for that publication path |
| Audience | Studio / generation subsystems | Jeska application / Painting Engine |
| Authority | Authorship truth during the run | Consumer painting authority via projected package contents |
| Completeness | May be incomplete mid-run | Only exists after publication contract satisfaction |

### Publication as a state transition

Publication is a **state transition**, not a reinterpretation:

```
Validated authored artwork
    → Publication Contract satisfied
        → Published Artwork state
            → Export projection (official package)
```

Meaning:

1. Upstream domains finish authored meaning.
2. Quality Validation accepts readiness.
3. Publication & Export confirms contract satisfaction.
4. The artwork enters Published Artwork state for that publication path.
5. Export projects the published snapshot into the shared package contract.

Further generation creates a new authoring/publication path. It does not silently rewrite an already published consumer snapshot or painter save progress.

### What Published Artwork is not

| Misconception | Clarification |
|---------------|---------------|
| The Canonical Artwork Model disappearing | The model remains authorship truth; the package is the consumer snapshot |
| A Studio `.artwork` working package | Working persistence is editable Studio state, not published runtime artwork |
| A Painting Engine object | Painters consume the package; they do not own publication |
| An opportunity to improve geometry | Publication does not redesign |

---

## Export

**Export** is the publication mechanism.

It faithfully expresses Published Artwork into the shared Jeska package contract without introducing new authorship decisions.

### Architectural role of Export

| Export does | Export does not |
|-------------|-----------------|
| Project validated geometry, palette, annotation/guidance, and required assets | Invent authoritative regions or labels |
| Assemble one coherent package for the publication path | Prefer preview images over geometry authority |
| Honour `EXPORT_FORMAT.md` | Own or redefine the format specification |
| Preserve deterministic projection | Re-author or repair artwork during packaging |
| Fail closed without readiness/contract satisfaction | Soft-publish unfinished drafts as finished artwork |

### Projection principle

Export is a **projection**, not a reinterpretation.

Conceptual projection relationships (format details deferred to `EXPORT_FORMAT.md`):

| Authored / published meaning | Consumer destination (conceptual) |
|------------------------------|-----------------------------------|
| Artwork identity / publication metadata | Package / collection membership machinery |
| Palette Design | Consumer palette identity |
| Geometry + label-related publication data | Authoritative painting/guidance data |
| Required visual derivatives | Non-authoritative visual assets |

Exact encodings, file names, and binary layouts are out of scope here.

### Export Preparation

**Export Preparation** is the descriptive pre-projection phase inside Publication & Export that verifies Publication Contract satisfaction and assembles projection inputs.

It is not a second validation domain and not a licence to create missing authorship.

---

## Relationship to Existing Architecture

### Quality Validation

| Quality Validation | Publication & Export |
|--------------------|----------------------|
| Owns Publication Readiness decision | Requires accepted readiness as hard gate |
| Owns Quality Record | Reads Quality Record / readiness rationale as publication evidence |
| Does not package | Packages only after approval |
| May demand refine/reject | Must fail closed on non-accept outcomes |

Publication realises validation’s accept decision. It does not replace validation.

### Annotation Layer

| Annotation & Label Planning | Publication & Export |
|-----------------------------|----------------------|
| Creates Annotation Layer / Label Plan | Projects publication-relevant annotation/guidance meaning |
| Owns annotation authorship | Must not invent annotations at packaging time |
| Completes labelling in authoring | Confirms annotation completeness under Publication Contract |

### Region Model

Published packages project Paintable Region meaning defined by the Region Model.

Publication & Export:

- reads region/geometry/palette identities needed for consumer projection
- preserves region association integrity in projected guidance
- never creates or reconstructs regions during packaging

### Canonical Artwork Model

The Canonical Artwork Model remains the authorship truth.

Publication & Export:

- reads current validated facets needed for publication
- does not mutate authored facets as a packaging shortcut
- projects a consumer snapshot; it does not replace the model with a second authorship truth

### Artwork Graph

Publication & Export consumes current graph-backed structural, geometric, palette, and label relationships needed for projection.

It must not:

- invent adjacency or labels absent from the validated graph
- prefer a private packaging graph over the Artwork Graph
- publish despite incoherent graph state

### Artwork Quality Model / Artwork Authoring

Publication & Export sits at the end of Artwork Authoring execution:

- quality posture has already shaped authorship and validation
- publication fail-closes rather than overriding the quality bar
- controlled refinement loops are complete before finished publication

### `EXPORT_FORMAT.md`

| This architecture | `EXPORT_FORMAT.md` |
|-------------------|--------------------|
| Owns publication role and export mechanism in Generation Engine 3 | Owns shared package contract / serialization topology |
| Requires conformance | Defines consumer package contents and responsibilities |
| Must not redefine formats here | Must not become a second generation engine |

---

## Inputs and Outputs

### Reads

| Input | Source | Purpose |
|-------|--------|---------|
| Publication Readiness | Quality Validation | Hard publication gate |
| Quality Record | Quality Validation | Audit / gate rationale |
| Region Design + Geometry | Construction / Refinement | Authoritative paintable structure to project |
| Palette Design | Planning + Construction realisation | Colour/number identity to project |
| Annotation Layer / Label Plan | Annotation & Label Planning | Guidance meaning to project |
| Artwork identity / Source Identity linkage | Import / model identity | Provenance and publication metadata |
| Artwork Graph publication-relevant relationships | Shared authored truth | Structural/guidance coherence for projection |
| Format version posture | `EXPORT_FORMAT.md` / configuration | Target consumer contract |

### Packages

| Packaged meaning (conceptual) | Role |
|-------------------------------|------|
| Identity / publication metadata | Official package provenance and membership needs |
| Palette identity | Painter colour guidance |
| Geometry / guidance publication data | Consumer painting authority and labels |
| Required visual derivatives | Non-authoritative visual assets |
| Integrity / version metadata | Package coherence and compatibility posture |

### Publishes

| Output | Meaning |
|--------|---------|
| Published Artwork state | Official publication snapshot for the path |
| Authoritative published package | Consumer package conforming to `EXPORT_FORMAT.md` |
| Deterministic publication result | Reproducible for same validated inputs and format version |

### Deliberately does not modify

| Forbidden write target | Reason |
|------------------------|--------|
| Region Design / Geometry | Authorship owned upstream |
| Artistic Intent / Artwork Plan | Owned by Interpretation / Planning |
| Paintability Findings / Quality Record / Readiness (as author) | Owned by evaluation / validation |
| Annotation Layer authorship | Owned by Annotation & Label Planning |
| Visual Evidence / Source Identity meaning | Owned by observation / Import |
| Painting Engine runtime / save files | Outside generation |
| The shared format specification | Owned by `EXPORT_FORMAT.md` |

Publication may record publication-path metadata necessary to describe what was published. It must not rewrite authored artwork meaning to make packaging convenient.

---

## Lifecycle

Annotation is authored before whole-artwork validation in Artwork Authoring. Publication & Export consumes that already-annotated, validated authorship.

The final publication transition is:

```
Validated
    ↓
Annotated
    ↓
Published
    ↓
Exported
```

### Meaning of each stage

#### Validated

Quality Validation has judged current authored artwork and accepted Publication Readiness (or the publication path is blocked).

Meaning for Publication & Export:

- readiness is the hard gate
- Quality Record exists for the current state
- unfinished or rejected authorship must not proceed to finished publication

#### Annotated

For publication, annotation completeness is confirmed under the Publication Contract.

Meaning:

- Annotation Layer / Label Plan is present, current, and associated with authored regions
- This stage does **not** create labels or redesign guidance
- Annotation authorship already occurred in Annotation & Label Planning; publication verifies contract satisfaction for packaging

If annotation meaning is missing or stale, publication fail-closes or returns to lawful upstream refresh — it does not invent annotations.

#### Published

Authored artwork enters **Published Artwork** state for this publication path.

Meaning:

- publication contract is satisfied
- an official published snapshot is established
- no further packaging may introduce new authorship decisions
- the Canonical Artwork Model remains the generation authorship truth that was projected

#### Exported

Export mechanism projects the Published Artwork into the official Jeska package.

Meaning:

- one authoritative published package is produced
- contents conform to `EXPORT_FORMAT.md`
- consumers may load the package; the Painting Engine consumes only
- further generation is a new path, not an invisible rewrite of this export

### Relation to earlier authoring order

Full authoring order remains:

```
… → Refined → Labelled (Annotation Layer created) → Validated → Published → Exported
```

The publication-focused sequence above describes the final gate and projection stages, with **Annotated** meaning publication-contract confirmation of annotation completeness rather than a post-validation annotation-authoring domain.

---

## Ownership

### What Publication & Export owns

- Realisation of publication for accepted Publication Ready artwork
- Export as the publication mechanism
- Publication Contract verification for finished packaging
- Assembly of one authoritative published package per publication path
- Deterministic projection of validated authored meaning into the shared format
- Fail-closed refusal when readiness or contract requirements are unmet
- Publication-path metadata needed to describe what was published
- Protection against packaging-time reinterpretation

### What it contributes

- The official Jeska published package consumers can trust
- A clean boundary between authorship and consumer distribution
- Provenance-preserving, integrity-preserving publication
- Assurance that only validated, complete, consistent artwork ships
- A stable home for future publication targets under one publishing role

### What it guarantees

See [Guarantees](#guarantees).

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Publication Readiness decision | Quality Validation |
| Quality bar definition | `ARTWORK_QUALITY_MODEL.md` |
| Region / geometry authorship | Region Construction / Geometry Refinement |
| Annotation Layer authorship | Annotation & Label Planning |
| Shared package format / serialization contract | `EXPORT_FORMAT.md` |
| Studio `.artwork` working persistence | Studio persistence architecture |
| Painting behaviour / save files | Painting Engine / Jeska app |
| Artwork Authoring execution philosophy | Artwork Authoring |

---

## Guarantees

Publication & Export guarantees:

1. **Validated-only publication** — Finished packages require accepted Publication Readiness.
2. **No authorship invention** — Export does not create regions, geometry, palette identities, or annotations.
3. **Faithful projection** — Published packages express validated current authored meaning without reinterpretation.
4. **Determinism** — Same validated model, publication posture, and format version produce the same published package meaning.
5. **One authoritative package** — A publication path yields one coherent consumer package truth.
6. **Provenance preservation** — Required identity/provenance linkage is preserved in publication metadata.
7. **Package integrity** — Projected contents remain consistent with the validated Canonical Artwork Model / Artwork Graph.
8. **Format conformance** — Packages conform to `EXPORT_FORMAT.md`; this architecture does not redefine that contract.
9. **Fail-closed honesty** — Missing readiness or contract satisfaction blocks finished publication.
10. **Geometry authority preserved** — Consumer painting authority remains projected geometry/guidance, not preview/line-art reinterpretation.
11. **Painting Engine independence** — Publication never relies on runtime compensation.
12. **Extensible stability** — Future formats/targets may evolve under the same publish-don’t-create role.

---

## Extension Philosophy

Future package formats and publication targets may evolve.

Publication & Export should remain architecturally stable while supporting future publication mechanisms.

### Stable role under evolution

No matter how packaging targets change, Publication & Export remains:

> the subsystem that publishes only approved authored artwork by faithfully projecting Published Artwork through Export into an official Jeska package — never creating, repairing, or validating authorship.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Format version evolution | Coordinate with `EXPORT_FORMAT.md`; keep projection-only role |
| Additional package assets | Add only when the shared contract opts in |
| Batch publication | Multiple publication paths; no cross-run mutation |
| Alternate publication targets | New export mechanisms under the same publication ownership |
| Richer publication metadata | Deepen provenance/audit meaning without rewriting authorship |
| Studio publication orchestration | Invoke this subsystem; do not bypass readiness |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Smart export” that invents regions/labels | Steals construction / annotation |
| Packaging that silently repairs geometry | Steals refinement |
| Publish-without-readiness fast path | Breaks validation authority |
| Private package schema preferred over `EXPORT_FORMAT.md` | Forks ecosystem contract |
| Non-deterministic packaging | Breaks reproducibility |
| Painting Engine completion of unfinished publication | Violates generation/painting boundary |
| Treating `.artwork` working packages as published runtime packages | Conflates Studio and consumer contracts |

### Configuration vs architecture

Target format version and publication posture may vary with configuration.

Architecture must not vary per packaging convenience. New mechanisms extend Publication & Export under this role; they do not create parallel unvalidated publication pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Serialization formats or binary layouts
- Exact `.jeska` file topology or field schemas
- Asset encoding procedures for preview/line-art
- Swift types, packagers, or orchestration APIs
- Collection membership UI workflows
- Changes to Freehand First or Painting Engine behaviour
- Replacement of Quality Validation or Annotation & Label Planning
- Redefinition of `EXPORT_FORMAT.md`

Those belong to the shared format contract and later implementation milestones.

---

## Architectural Rules

1. **Publication & Export publishes approved artwork; it does not create, repair, or validate it.**
2. **Publication owns publication; Export is the mechanism through which publication occurs.**
3. **Finished publication requires accepted Publication Readiness and Publication Contract satisfaction.**
4. **Export is a faithful projection, not a reinterpretation.**
5. **One publication path produces one authoritative published package truth.**
6. **Publication must not invent regions, geometry, palette identities, or annotations.**
7. **The Canonical Artwork Model remains authorship truth; the package is the consumer snapshot.**
8. **Package formats are owned by `EXPORT_FORMAT.md`; this architecture owns the publication role.**
9. **Deterministic validated inputs and format version yield deterministic published package meaning.**
10. **Drafts and diagnostics are not substitutes for official publication.**
11. **Publication & Export remains completely independent from the Painting Engine.**
12. **Future publication mechanisms extend this role; they do not bypass validation or fork unvalidated pipelines.**

If a proposed change violates these rules, redesign the change — do not let packaging convenience become authorship or approval authority.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle; premium authorship through to publication.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Export domain summary defers to this document for publication role definition.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Owns Publication Readiness that gates this subsystem.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Owns Annotation Layer / Label Plan projected at publication.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Paintable Region meaning projected into published packages.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Authorship truth from which publication projects.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Relational authorship Export must not reinvent.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality bar already enforced before publication.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Execution domain ending in publication preparation / export.
- `Documentation/EXPORT_FORMAT.md` — Shared `.jeska` publication contract; format ownership remains here.
- `Documentation/IMPORT_ARCHITECTURE.md` — Provenance/identity publication may preserve.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for publication/authorship defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published packages.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
