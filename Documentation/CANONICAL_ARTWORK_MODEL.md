# Generation Engine 3 – Canonical Artwork Model

**Milestone:** E3.1  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Canonical Artwork Model  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why This Model Exists](#why-this-model-exists)
4. [What the Model Is Not](#what-the-model-is-not)
5. [Place in the Jeska Ecosystem](#place-in-the-jeska-ecosystem)
6. [Governing Principles](#governing-principles)
7. [Model Identity](#model-identity)
8. [Facet Architecture](#facet-architecture)
9. [Facet Catalogue](#facet-catalogue)
10. [Facet Dependency Graph](#facet-dependency-graph)
11. [Lifecycle Presence](#lifecycle-presence)
12. [Ownership and Mutation Rules](#ownership-and-mutation-rules)
13. [Coherence Rules](#coherence-rules)
14. [Publication Projection](#publication-projection)
15. [Studio Interaction Contract](#studio-interaction-contract)
16. [Extensibility](#extensibility)
17. [Non-Goals for This Document](#non-goals-for-this-document)
18. [Architectural Rules](#architectural-rules)
19. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative definition of the **Canonical Artwork Model** for Generation Engine 3.

Every Generation Engine 3 subsystem reads from and writes to this model. It defines how authored artwork exists inside the engine throughout its entire lifecycle — from source admission through publication readiness.

This document is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms or processing strategies
- Binary encodings or on-disk schemas
- File layouts for Studio persistence

Those concerns belong to later milestones. This document defines meaning, ownership, lifecycle, and long-term maintainability of the authored artwork truth.

Product intent remains governed by:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`

The published package contract remains governed by:

- `Documentation/EXPORT_FORMAT.md`

---

## Definition

The **Canonical Artwork Model** is the single persistent authored representation of a paint-by-number artwork inside Generation Engine 3.

It is the evolving truth that carries artistic meaning, design decisions, paintable structure, evaluation findings, and publication readiness through the generation process.

Domains do not pass opaque image chains to one another as the primary contract. Domains communicate by reading and writing defined facets of this model under explicit ownership rules.

The relational organisation of this model — entities such as regions and boundaries, and the connections between them — is defined by the **Artwork Graph**. See `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`.

At any moment during an authoring run, the Canonical Artwork Model is the answer to:

> What is this artwork, what have we decided about it, and what is known about its readiness to be painted and published?

---

## Why This Model Exists

Generation Engine 3 must stop thinking primarily in pixels as soon as authoring begins.

Pixels are a convenient source medium. They are a poor long-term representation for paint-by-number authorship because:

| Problem with pixel-centric truth | Model response |
|----------------------------------|----------------|
| Artists reason in forms, colour roles, hierarchy, and paintable shapes | The model stores authored meaning, not only raster samples |
| Later domains need stable intent that survives refinement | Intent and plan are durable facets, not ephemeral side effects |
| Export consumers need geometry and palette guidance | Publication projects from validated authored structure |
| Maintainability requires one evolving truth | Domains update one model instead of inventing parallel intermediates |
| Quality must be explainable | Findings and quality records are first-class facets |

Without a Canonical Artwork Model, Generation Engine 3 collapses into a chain of incompatible intermediate images and silent repairs. That pattern favours implementation convenience over artwork quality and makes long-term evolution fragile.

The model exists so the engine can author like an artist: decide intent, plan the work, construct paintable regions, evaluate fairness, refine geometry, place guidance, validate quality, and publish — all against one coherent authored truth.

---

## What the Model Is Not

The Canonical Artwork Model is **not**:

| Misconception | Clarification |
|---------------|---------------|
| A segmentation mask | Segmentation may inform construction; the model stores authored paintable artwork |
| A preview image | Images may be derived for Studio or export; they are never the authoritative artwork truth |
| The `.jeska` package | `.jeska` is a published projection for consumers; the model is the internal authorship truth |
| The Studio `.artwork` package | `.artwork` is Studio persistence; it may store or reference the model, but persistence format is not the model itself |
| A Painting Engine structure | The Painting Engine consumes published packages; it does not own or mutate this model |
| An unbounded scratchpad | Facets have owners, readers, and lawful mutation rules |
| A complete algorithm specification | The model defines what meaning exists, not how each domain computes it |

---

## Place in the Jeska Ecosystem

```
Source material
    → Generation Engine 3
        → Canonical Artwork Model  (authoring truth)
            → Validated publication-ready model
                → .jeska package  (consumer contract)
                    → Jeska application / Painting Engine  (consume only)
```

### Relationship summary

| Representation | Role | Owner |
|----------------|------|-------|
| Source image / admitted source | Input material for authoring | Import admits; does not remain the artwork truth |
| Canonical Artwork Model | Authored truth during generation | Generation Engine 3 |
| Studio `.artwork` | Editable Studio working package | Jeska Studio persistence architecture |
| `.jeska` package | Published Collection runtime package | Shared ecosystem contract (`EXPORT_FORMAT.md`) |
| Painting session / save file | User progress while painting | Jeska application |

### Boundary rules

- Generation Engine 3 authors the Canonical Artwork Model.
- Export projects a validated model into the shared `.jeska` contract.
- The Painting Engine never writes back into the Canonical Artwork Model.
- Studio may inspect and guide overrides, but overrides must write through the model and still pass Quality Validation before Export.
- Images in published packages remain visual assets only; `geometry.bin` remains the consumer painting authority, projected from validated model geometry and related publication facets.

---

## Governing Principles

| Principle | Meaning for the model |
|-----------|------------------------|
| Single authored truth | There is one Canonical Artwork Model per authoring run. No silent competing artwork truths. |
| Artist first | Facets express authorship decisions a paint-by-number artist would recognise. |
| Meaning over pixels | Raster evidence may support decisions; authored facets carry durable meaning. |
| Explicit ownership | Every facet has a primary writer. Readers do not silently become writers. |
| Accumulating completeness | The model grows through the lifecycle; earlier facets constrain later ones. |
| Determinism | The same inputs and configuration produce the same model state transitions. |
| Quality as data | Paintability findings and quality records are model content, not external afterthoughts. |
| Fail closed for publication | Absence of publication readiness is a refusal to publish, not an invitation to invent missing meaning at export time. |
| Extensible without forks | New meaning extends facets or adds facets; it does not create parallel pipelines. |

---

## Model Identity

Each Canonical Artwork Model instance represents one authoring run for one Artwork.

Architecturally, model identity includes at least:

| Identity element | Meaning |
|------------------|---------|
| Artwork identity | Stable identity of the Artwork being authored |
| Authoring run identity | Identity of this generation attempt / revision of authorship |
| Engine posture identity | Conceptual identification of engine version / authoring configuration posture used for the run |
| Source identity linkage | Reference to the admitted source material for this run |

### Identity rules

1. One authoring run owns exactly one Canonical Artwork Model.
2. Concurrent runs must not mutate each other’s models.
3. Re-running generation produces a new authoring run (and therefore a new model evolution), not an invisible patch of a previous published consumer package.
4. Published `.jeska` packages are immutable authorship snapshots for consumers. Further generation creates a new publication path rather than rewriting painting sessions.

Exact encoding of identifiers is deferred. Architecturally, identity must be sufficient to distinguish artwork, run, and source provenance for tooling, validation, and future regression.

---

## Facet Architecture

### What a facet is

A **facet** is a named, owned body of authored meaning inside the Canonical Artwork Model.

Facets are the unit of:

- Domain read/write contracts
- Lifecycle completeness
- Ownership enforcement
- Extension over time

A facet is not required to be a single blob, file, or type. Architecturally it is a coherent meaning surface with clear writers, readers, and lifecycle expectations.

### Facet states

| State | Meaning |
|-------|---------|
| Absent | Not yet written; later domains that require it must not pretend it exists |
| Provisional | Written but expected to be refined by a lawful later owner |
| Current | Present and considered the active authored value for that facet |
| Superseded within run | Replaced by a lawful refinement in the same run; history may be retained for diagnostics, but current meaning is the replacement |
| Invalidated by re-entry | An intentional return to an earlier domain has voided dependent facets until they are rewritten |

### Accumulation rule

Not every facet exists at every moment. The model accumulates facets as domains complete their work.

Absence is meaningful. Domains must not fabricate missing upstream facets to keep processing convenient.

### Current vs diagnostic history

The model’s **current facets** are the authored truth.

Domains may also retain diagnostic history (for example previous geometry before a refinement, or prior quality records in a controlled loop). Diagnostic history must never become a second export truth. Export reads current validated facets only.

---

## Facet Catalogue

Exact encodings are out of scope. Each facet below defines meaning, ownership, readers, lifecycle role, and architectural guarantees.

---

### 1. Source Identity

**Domain architecture:** `Documentation/IMPORT_ARCHITECTURE.md` (Milestone E3.11).

#### Meaning

Provenance and admitted characteristics of the source material for this authoring run.

Conceptually includes:

- Link to admitted source material
- Admission outcome
- Source characteristics relevant to later authoring (for example dimensions class, colour-space admission notes, suitability flags)
- Run linkage sufficient for reproducibility of admission

#### Primary writer

Import

#### Typical readers

All later domains

#### Lifecycle role

Establishes that authoring has a lawful starting point.

#### Guarantees

- Present before Scene Understanding begins
- Deterministic for the same source and configuration
- Does not silently change mid-run without an intentional new admission

#### Non-contents

- Artistic intent
- Final regions
- Publication package bytes

---

### 2. Scene Understanding

**Domain architecture:** `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` (Milestone E3.4).  
**Evidence categories:** `Documentation/VISUAL_EVIDENCE_MODEL.md` (Milestone E3.5).  
**Evidence production:** `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` (Milestone E3.6).

#### Meaning

Structural and visual analysis of what is present in the admitted source — stored as visual evidence categories, not raw pixels alone.

Conceptually includes facts such as:

- Major forms and separations
- Colour masses and contrast structure
- Depth / layering cues
- Subject vs supporting material signals
- Other descriptive scene evidence needed for interpretation

#### Primary writer

Scene Understanding

#### Typical readers

Artistic Interpretation, Quality Validation

#### Lifecycle role

Describes the scene. It does not yet author the paint-by-number design.

#### Guarantees

- Deterministic for the same admitted source and configuration
- Suitable for interpretation
- Does not claim the artwork is complete merely because analysis succeeded

#### Non-contents

- Final palette commitment
- Final paintable region geometry
- Number placement
- Export readiness

---

### 3. Artistic Intent

**Domain architecture:** `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` (Milestone E3.20).

#### Meaning

Interpretation decisions that define what artistic meaning should be derived from Visual Evidence for this scene as a paint-by-number artwork — carried as Artistic Findings / Intent, not as an artwork plan or geometry.

Conceptually includes:

- What to emphasise
- What may later be simplified or merged (Simplification Intent — interpretive opportunity / priority, not executed structure)
- What to preserve (Preservation Intent)
- Detail hierarchy (Detail Intent)
- Structural Importance
- Artistic / Interpretation Confidence
- Mood / readability / fidelity posture relative to artistic intent of the source
- Subject-preserving or collection-specific interpretation posture when configured

#### Primary writer

Artistic Interpretation

#### Typical readers

Artwork Planning, Quality Validation

#### Lifecycle role

Makes “artist first” durable and reviewable inside the model.

#### Guarantees

- Explicit and durable once written
- Optimises for painter-facing authorship, not pixel reproduction
- Constrains lawful later refinement

#### Non-contents

- Final polygons
- Final number coordinates
- Package writing

#### Invalidation note

Changing artistic intent is an intentional re-interpretation. Dependent facets (plan, regions, geometry, labels, quality, readiness) become invalidated until rewritten under ownership rules.

---

### 4. Artwork Plan

**Domain architecture:** `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` (Milestone E3.21).

#### Meaning

The overall paint-by-number design strategy for the artwork — the authoritative generation blueprint before regions or geometry are authored.

Conceptually includes:

- Planning Decisions
- Detail, Simplification, Preservation, and Region Density Strategies
- Complexity / difficulty posture
- Composition priorities and execution priorities
- Planning Confidence
- Global balance expectations
- Constraints that Artwork Authoring realises as Artwork Representation; later structural domains respect that lineage through the Representation / Region Model

#### Primary writer

Artwork Planning

#### Typical readers

Artwork Authoring, Quality Validation

#### Lifecycle role

Turns Artistic Intent into a coherent authorship plan before regions are committed.

#### Guarantees

- Coherent enough to constrain authoring / construction
- Explainable as authorship choice, not accidental algorithm residue
- Deterministic for the same Artistic Intent, Interpretation Confidence, provenance, and configuration
- Does not silently override or rewrite Artistic Intent

#### Non-contents

- Final region geometry
- Stroke-level paintability acceptance
- Final label coordinates
- Artistic Intent / Artistic Findings (owned upstream)

---

### 5. Palette Design

#### Meaning

The authored colour set and numbering identity intended for the painter.

Conceptually includes:

- Authored colour identities
- Display numbering intent
- Harmony / economy strategy realisation
- Assignment relationship between colours and regions (as authored)

Palette Design may begin as strategy during Artwork Planning and become fully realised through Region Construction. Architecturally it remains one facet with staged completeness, not two competing palettes.

Physical palette authority derived from the canonical physical raster is owned by Physical Palette Materialization (`Documentation/ENGINE3_PHYSICAL_PALETTE.md`, policy `ge3.physical-palette.v1`). That physical palette is not this facet’s content, not Engine 1 `PaletteColour` / K-means output, and not realised region assignment.

#### Primary writers

- Artwork Planning — strategy and palette intent
- Region Construction — realised colour assignments consistent with the plan

No other domain may invent a parallel palette truth.

#### Typical readers

Region Construction, Label Planning, Quality Validation, Export

#### Lifecycle role

Ensures colour identity is an authored concern, not an export-time renumbering accident.

#### Guarantees

- Palette identity remains coherent with the artwork plan
- Numbering identity is stable enough for label planning and publication projection
- Deterministic for the same plan, construction, and configuration

#### Non-contents

- Live painting behaviour
- Consumer save-state colour progress

---

### 6. Region Design

**Region Model architecture:** `Documentation/REGION_MODEL_ARCHITECTURE.md` (Milestone E3.12).  
**Domain architecture:** `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` (Milestone E3.23).

#### Meaning

The authored set of paintable regions and their relationships — the Region Model for the Generation Run.

Physical region pixel ownership derived from the canonical physical raster and physical palette is owned by Physical Region Materialization (`Documentation/ENGINE3_PHYSICAL_REGIONS.md`, policy `ge3.physical-regions.v1`). That physical membership is not this facet’s content, not Engine 1 `PaintableRegion` / connected-component output, and not Geometry.

Conceptually includes:

- Region identities
- Colour assignment intent per region
- Topology and adjacency
- Hierarchy or nesting relationships where authored
- Region Construction Decisions / State / Confidence when carried as construction truth
- Region role signals needed by later evaluation (for example structural vs decorative), when such signals are part of authorship

#### Primary writer

Region Construction

Geometry Refinement may update Region Design only when topology or shape-driven identity changes are lawful under Artwork Representation and Region Model lineage.

#### Typical readers

Geometry Refinement, Paintability Evaluation, Label Planning, Quality Validation, Export

#### Lifecycle role

This is where the artwork becomes a set of intentional paintable units.

#### Guarantees

- Regions are authored paintable units, not unnamed segment leftovers
- Topology and colour assignment intent are explicit
- Deterministic for the same Artwork Representation, Authoring Confidence, provenance, and configuration

#### Non-contents

- Final paintability acceptance alone
- Final label placement alone
- Package publication

---

### 7. Geometry

**Domain architecture:** `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` (Milestone E3.14) — primary Geometry owner after Region Construction establishes the Region Model.

#### Meaning

Authoritative paintable shapes and boundaries derived from region design.

Physical geometry derived from physical region membership is owned by Physical Geometry Materialization (`Documentation/ENGINE3_PHYSICAL_GEOMETRY.md`, policy `ge3.physical-geometry.v1`). That derived contour representation is not this facet’s semantic Geometry content, not Engine 1 / `PaintableRegion` contours, and not exported `geometry.bin`. Physical Region membership remains the pixel-ownership authority; physical geometry does not replace it.

Conceptually includes:

- Boundary representation suitable for painter-facing geometry
- Paintable shape authority for each region
- Spatial relationships required for evaluation, labelling, and export projection

Geometry is owned by Geometry Refinement. Region Construction prepares the Region Model that Geometry Refinement improves; Construction does not own Geometry.

#### Primary writers

- Geometry Refinement — Geometry ownership and refinement

#### Typical readers

Paintability Evaluation, Label Planning, Quality Validation, Export

#### Lifecycle role

Carries the painter-facing form of the artwork. This is the geometric authority that publication must project from.

#### Guarantees

- Current geometry is the only geometric truth for later domains in the run
- Refinement preserves intent and plan; it does not replace interpretation
- Deterministic for the same inputs and configuration

#### Non-contents

- Artistic reinterpretation of the scene
- Consumer hit-testing implementation details
- Preview/line-art image bytes as authority

---

### 8. Paintability Findings

**Domain architecture:** `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` (Milestone E3.15).

#### Meaning

Structured evaluation of whether regions are fair, readable, and enjoyable to paint.

Conceptually includes:

- Risk findings by class (for example tiny pockets, hostile corridors, boundary hostility, imbalance)
- Severity and locality of findings
- Relationship to expected difficulty / fairness posture from the artwork plan
- Evidence sufficient for refinement and validation to act without re-deriving meaning from pixels

#### Primary writer

Paintability Evaluation

#### Typical readers

Geometry Refinement, Quality Validation, Studio diagnostics

#### Lifecycle role

Makes paintability a first-class authored concern with authority to inform refinement and block low-quality publication.

#### Guarantees

- Structured and deterministic
- Does not silently mutate geometry
- Judges for a freehand-first painter

#### Non-contents

- Permanent redesign of artistic intent
- Export packaging
- Painting Engine compensation rules

---

### 9. Label Plan

**Domain architecture:** `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` (Milestone E3.17).

#### Meaning

Number placement preparation and related guidance layout for painter readability.

Physical numeric annotations derived from physical region membership and physical geometry are owned by Physical Annotation Materialization (`Documentation/ENGINE3_PHYSICAL_ANNOTATION.md`, policy `ge3.physical-annotation.v1`). Those derived coordinates are not this facet’s semantic Label Plan content, not Engine 1 `RegionLabelMap` / `RegionLabelPlacement` output, and not exported label positions. The physical region remains the membership and paint-number authority; the annotation is a derived placement attached to that region.

Conceptually includes:

- Placement intent per region / number
- Readability posture outcomes
- Association between labels and region/colour identity
- Layout decisions needed for publication of guidance geometry

#### Primary writer

Label Planning

#### Typical readers

Quality Validation, Export, Studio review tools

#### Lifecycle role

Treats numbers as part of authored experience, not a consumer-side afterthought.

#### Guarantees

- Planned against current refined geometry
- Deterministic
- Does not mutate colour identity as a shortcut for poor placement

#### Non-contents

- Live label fading during painting
- Brush rendering
- Invented regions created only to make labelling easier

---

### 10. Quality Record

**Domain architecture:** `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` (Milestone E3.16).

#### Meaning

Measured and judged quality of the authored artwork against Jeska’s authorship bar.

Conceptually includes judgements across at least:

- Paintability
- Geometry quality
- Boundary quality
- Visual fidelity to artistic intent
- Detail preservation according to intent/plan
- Region balance
- Number placement quality
- Completion fairness

The quality record is explainable architecture-level judgement data, not a vanity score that hides unfair geometry.

Physical correctness of the complete physical chain (raster, palette, regions, geometry, annotations) is owned by Physical Quality Validation (`Documentation/ENGINE3_PHYSICAL_QUALITY.md`, policy `ge3.physical-quality.v1`). Publication assembles a valid physical chain into the existing Publication representation (`Documentation/ENGINE3_PHYSICAL_PUBLICATION.md`); it does not generate or repair physical authority. That observational pass/fail result is not this facet’s semantic Quality Record and not Annotation-readiness (`validationReady`).

Quality dimensions and trade-off meaning are defined authoritatively in `Documentation/ARTWORK_QUALITY_MODEL.md`.

#### Primary writer

Quality Validation (with contributing evaluators feeding evidence)

#### Typical readers

Export gate, Studio review, future regression tooling

#### Lifecycle role

Records whether the artwork deserves to be published as Jeska-quality authorship.

#### Guarantees

- Deterministic and explainable at an architectural level
- Evaluates a set of concerns rather than collapsing everything into one opaque metric
- Persists in the model so failures remain auditable

#### Non-contents

- Silent Painting Engine fixes
- Redefinition of Freehand First
- Consumer progress rules

---

### 11. Publication Readiness

**Domain architecture:** `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` (Milestone E3.16).

#### Meaning

Whether the current Canonical Artwork Model is eligible for export as finished Jeska artwork.

Conceptually includes:

- Readiness decision (for example accept, refine, reject / review)
- Gate rationale linked to the quality record
- Preconditions checklist completeness for publication projection

#### Primary writer

Quality Validation / Export gate

#### Typical readers

Export, Studio publishing orchestration

#### Lifecycle role

Fail-closed publication control.

#### Guarantees

- Export must not publish finished artwork without readiness
- Drafts and diagnostics are not substitutes for readiness
- Deterministic for the same validated model state

#### Non-contents

- Re-authoring during packaging
- Consumer save files
- Format ownership (remains with `EXPORT_FORMAT.md`)

---

## Facet Dependency Graph

```
Source Identity
    → Scene Understanding
        → Artistic Intent
            → Artwork Plan
                → Palette Design (strategy)
                → Artwork Representation / Authoring Decisions
                    → Region Design / Region Model
                        → Palette Design (realised assignments)
                        → Paintability Findings
                            → Geometry ± lawful Region Design updates
                                → Label Plan
                                    → Quality Record
                                        → Publication Readiness
                                            → Export projection (.jeska)
```

### Dependency rules

1. A domain may read only facets it is entitled to depend on.
2. A domain may not invent upstream meaning that is absent.
3. When an upstream facet is intentionally rewritten, dependent facets are invalidated until lawful owners rewrite them.
4. Paintability Findings depend on current region/geometry/palette state; after refinement, findings may be refreshed without discarding intent or plan.
5. Export depends on Publication Readiness and current publication-relevant facets; it does not reach backward to invent missing authorship.

---

## Lifecycle Presence

The Canonical Artwork Model participates in the Generation Engine 3 artwork lifecycle as follows:

| Lifecycle stage | Facets expected as current |
|-----------------|----------------------------|
| Sourced | None yet in-model (source exists outside admission) |
| Admitted | Source Identity |
| Understood | + Scene Understanding |
| Interpreted | + Artistic Intent |
| Planned | + Artwork Plan; Palette Design may be strategic |
| Constructed | + Region Design / Region Model; Palette Design realised; Region Construction Decisions current |
| Evaluated | + Paintability Findings |
| Refined | Geometry current; Region Design updated if lawfully required; findings refreshed as needed |
| Labelled | + Label Plan |
| Validated | + Quality Record; + Publication Readiness decision |
| Published | Model remains the authorship truth that was projected; package is the consumer snapshot |
| Consumed | Outside this engine — Painting Engine reads `.jeska` only |

### Lifecycle completeness rule

A lifecycle stage is complete only when its required facets are present and coherent in the Canonical Artwork Model.

Skipping domains is not an optimisation strategy. Any future fast path must still produce the same facets and guarantees.

---

## Ownership and Mutation Rules

### Primary ownership

| Facet | Primary writer |
|-------|----------------|
| Source Identity | Import |
| Scene Understanding | Scene Understanding |
| Artistic Intent | Artistic Interpretation |
| Artwork Plan | Artwork Planning |
| Palette Design | Artwork Planning (strategy); Region Construction (realisation) |
| Region Design | Region Construction; Geometry Refinement for lawful topology/shape updates |
| Geometry | Geometry Refinement |
| Paintability Findings | Paintability Evaluation |
| Label Plan | Label Planning |
| Quality Record | Quality Validation |
| Publication Readiness | Quality Validation / Export gate |

### Mutation laws

1. **Only the owning domain writes a facet’s meaning.**
2. **Readers may derive local working data, but must not persist a competing authored truth.**
3. **Refinement updates current facets under ownership; it does not fork a parallel “fixed” model for Export.**
4. **Later domains build upon earlier facets; they do not silently discard artistic intent or plan for local geometric convenience.**
5. **Paintability Evaluation writes findings; it does not silently edit geometry.**
6. **Geometry Refinement may change geometry (and lawful region design) only while preserving intent and plan constraints.**
7. **Label Planning must not rewrite colour identity to hide placement failure.**
8. **Export must not invent authoritative regions, palette identities, or labels absent from the validated model.**
9. **Studio overrides are lawful only when written through owning facets and re-validated before publication.**
10. **Controlled refinement loops record findings/quality data in the model and remain bounded; they never escape into the Painting Engine.**

### Unlawful mutations

- A “quick fix” representation used by Export while the model still fails validation
- Consumer-side region repair presented as generation output
- Mid-run silent replacement of intent without re-interpretation
- Parallel palette or geometry stores that diverge from current facets
- Using preview or line-art images as authoritative replacements for Geometry

---

## Coherence Rules

The model must remain internally coherent as facets accumulate.

### Structural coherence

- Every region in Region Design has colour assignment intent consistent with Palette Design.
- Current Geometry covers the authored regions without unexplained orphan authoritative shapes.
- Label Plan entries associate with existing region/colour identities.
- Publication Readiness, when accepted, implies required publication facets are present and current.

### Authorship coherence

- Region Design and Geometry remain consistent with Artwork Plan constraints.
- Geometry Refinement outcomes remain consistent with Artistic Intent.
- Paintability Findings refer to current region/geometry state, or are explicitly marked stale after mutation until refreshed.
- Quality Record judges the current authored result, not an abandoned intermediate.

### Temporal coherence

- Dependent facets must not claim currency when their upstream dependencies have been invalidated.
- Diagnostic history may exist, but current-facet pointers must be unambiguous.
- Deterministic replay of the same run inputs must regenerate the same current-facet meaning.

### Failure coherence

- Admission failure produces no partially corrupted authored artwork truth presented as success.
- Validation failure clears or denies Publication Readiness; it does not partially publish.
- Irreducible failure remains representable (reject / review) without inventing fake readiness.

---

## Publication Projection

**Publication architecture:** `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` (Milestone E3.18).

Export publishes from the Canonical Artwork Model into the ecosystem package contract.

### Projection principle

Publication is a **projection**, not a reinterpretation.

| Model meaning | Published destination (conceptual) |
|---------------|------------------------------------|
| Artwork identity and publication metadata needs | Package / collection membership machinery as defined by `EXPORT_FORMAT.md` |
| Palette Design | `palette.json` (per artwork runtime) |
| Geometry + label-related publication data | `geometry.bin` (authoritative painting data) |
| Visual derivatives required by contract | `preview.webp`, `lineart.webp` (assets only) |

Exact packaging topology and encodings remain owned by `EXPORT_FORMAT.md`.

### Projection rules

1. Only a model with accepted Publication Readiness may be published as finished artwork.
2. Export may not create new authoritative regions during packaging.
3. `geometry.bin` must be projected from current validated geometry and related publication facets.
4. Images remain non-authoritative visual assets.
5. If the model and the package would disagree, the package is wrong — fix Export or withhold publication.
6. The Canonical Artwork Model remains the authorship truth; the package is the consumer snapshot.

### What publication does not require consumers to know

Consumers of `.jeska` do not need Scene Understanding, Artistic Intent, Artwork Plan, Paintability Findings, or Quality Record to paint.

Those facets are generation and Studio concerns. They may be retained in Studio working persistence for reopen, audit, and regeneration, but they are not required members of the published runtime contract unless a future shared format version explicitly adds them.

---

## Studio Interaction Contract

Jeska Studio may orchestrate Generation Engine 3, visualise facets, and support guided human authorship.

### Lawful Studio behaviours

- Inspect any current facet for review and diagnostics
- Visualise paintability findings and quality records
- Apply guided overrides that write through owning facets
- Persist working state (for example via `.artwork`) without changing model meaning
- Re-run domains intentionally as new authoring decisions

### Unlawful Studio behaviours

- Bypass Quality Validation and mark artwork published anyway
- Edit export binaries as a substitute for model updates
- Maintain a side representation that Export prefers over the Canonical Artwork Model
- Ask the Painting Engine to compensate for hostile generation results

### Persistence distinction

| Concern | Authority |
|---------|-----------|
| Authored meaning during generation | Canonical Artwork Model |
| How Studio stores working progress on disk | Studio persistence architecture (`.artwork` and related) |
| What painters load | `.jeska` per `EXPORT_FORMAT.md` |

Studio persistence must be able to restore enough model meaning to reopen and continue authorship. Persistence format design is a later concern; it must not redefine facet ownership.

---

## Extensibility

The Canonical Artwork Model is designed for multi-year evolution.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Richer scene descriptors | Extend Scene Understanding facet meaning without breaking dependency contracts |
| New interpretation postures | Extend Artistic Intent; keep later domains reading intent |
| Collection / difficulty planning rules | Extend Artwork Plan; do not bypass planning |
| Alternative construction strategies | Replace strategy behind Region Design / Geometry contracts |
| New paintability risk classes | Extend Paintability Findings; keep structured, deterministic recording |
| New quality dimensions | Extend Quality Record; do not hide them inside Export |
| Human override metadata | Record through owning facets / explicit override provenance without creating a second truth |
| Future Studio-only audit facets | Add optional facets that never become required for consumer painting unless the shared format opts in |

### Unlawful extension patterns

- Parallel “fast path” artwork objects that skip intent, plan, findings, or validation
- Encoding-specific hacks elevated to architecture
- Consumer-only repair channels that redefine authored geometry after publication
- Non-deterministic facet rewrites that cannot be reproduced

### Versioning posture

Facet meaning may deepen over engine versions. Architectural versioning expectations:

1. Current-facet contracts remain understandable domain by domain.
2. Quality records and identity remain useful for regression across versions where practical.
3. Published packages version through `EXPORT_FORMAT.md`; model evolution must not silently break the consumer contract.
4. Adding optional facets is preferred over mutating the meaning of existing facets in incompatible ways.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Swift structs, classes, actors, or protocols
- Concrete algorithm choices for any domain
- Binary layouts for geometry or Studio persistence schemas
- Metric formulas for paintability or quality scores
- UI mockups for facet inspection
- Replacement of the existing Engine 1–6 implementation in code
- Changes to Freehand First or Painting Engine behaviour
- Changes to the `.jeska` package contract

Those belong to later milestones once this model definition is accepted.

---

## Architectural Rules

Rules specific to the Canonical Artwork Model:

1. **The Canonical Artwork Model is the single authored truth during Generation Engine 3 execution.**
2. **Artwork exists in the engine as accumulating facets of meaning, not as a chain of authoritative intermediate images.**
3. **Every facet has exactly one primary writing authority at any time.**
4. **Later domains build on earlier facets; they do not silently discard artistic intent or plan.**
5. **Refinement updates the model under ownership rules; it does not fork a competing export truth.**
6. **Paintability findings and quality records are first-class model data.**
7. **Publication readiness fail-closes Export.**
8. **Export projects the validated model; it does not reinterpret or invent authoritative artwork.**
9. **Studio overrides write through the model and still require validation before publication.**
10. **The Painting Engine consumes published packages only; it never mutates this model.**
11. **Extensions deepen facets or add facets; they do not create parallel authorship pipelines.**
12. **Determinism applies to model state transitions for the same inputs and configuration.**

If a proposed feature cannot express its results in this model, redesign the feature — do not bypass the model.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architectural specification; this document specialises its Canonical Artwork Model chapter.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Authoritative Artwork Graph architecture (Milestone E3.2); relational organisation of this model.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Authoritative Artwork Quality Model (Milestone E3.3); shared quality target for findings and Quality Record.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Authoritative Scene Understanding architecture (Milestone E3.4); primary writer of the Scene Understanding facet.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Authoritative Visual Evidence Model (Milestone E3.5); catalogue of evidence categories stored in the Scene Understanding facet.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Authoritative Visual Analysis architecture (Milestone E3.6); produces structured evidence into the Scene Understanding facet.
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Authoritative Artistic Interpretation architecture (Milestone E3.20); primary writer of the Artistic Intent facet.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Authoritative Artwork Planning architecture (Milestone E3.21); primary writer of the Artwork Plan facet.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.22); realises Artwork Plan as Artwork Representation / Authoring Decisions before Region Construction.
- `Documentation/IMPORT_ARCHITECTURE.md` — Authoritative Import architecture (Milestone E3.11); primary writer of Source Identity and run start-state initialisation.
- `Documentation/ENGINE3_PHYSICAL_PALETTE.md` — Physical palette authority derived from the canonical physical raster; not Palette Design content.
- `Documentation/ENGINE3_PHYSICAL_REGIONS.md` — Physical region pixel-ownership authority derived from the physical raster and physical palette; not Region Design content.
- `Documentation/ENGINE3_PHYSICAL_GEOMETRY.md` — Physical geometry derived from physical region membership; not semantic Geometry facet content.
- `Documentation/ENGINE3_PHYSICAL_ANNOTATION.md` — Physical numeric annotations derived from physical regions and physical geometry; not semantic Label Plan content.
- `Documentation/ENGINE3_PHYSICAL_QUALITY.md` — Observational validation of the complete physical chain; not semantic Quality Validation Decisions and not Publication.
- `Documentation/ENGINE3_PHYSICAL_PUBLICATION.md` — Publication assembly/admission of physically validated artwork; not Export.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model architecture (Milestone E3.12); defines Paintable Region meaning hosted by Region Design and related facets.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Authoritative Region Construction architecture (Milestone E3.23); primary writer of Region Design / Region Model.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Authoritative Geometry Refinement architecture (Milestone E3.14); primary owner of Geometry after Region Construction.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Authoritative Paintability Evaluation architecture (Milestone E3.15); primary writer of Paintability Findings.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Authoritative Quality Validation architecture (Milestone E3.16); primary writer of Quality Record and Publication Readiness.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Authoritative Annotation & Label Planning architecture (Milestone E3.17); primary writer of the Label Plan / Annotation Layer.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Authoritative Publication & Export architecture (Milestone E3.18); projects a validated model into the published package.
- `Documentation/EXPORT_FORMAT.md` — Shared `.jeska` publication contract projected from a validated model.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for generation defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PAINTING_SYSTEM.md` — Authoritative painting behaviour specification.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
