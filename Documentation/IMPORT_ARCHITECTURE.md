# Generation Engine 3 – Import Architecture

**Milestone:** E3.11  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Import  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Import Exists](#why-import-exists)
4. [Guiding Principles](#guiding-principles)
5. [Place in the Generation Pipeline](#place-in-the-generation-pipeline)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
9. [Generation Identity](#generation-identity)
10. [Admission Contract](#admission-contract)
11. [Initialisation](#initialisation)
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

This document is the authoritative architectural definition of **Import** for Generation Engine 3.

It defines the architectural boundary between external image sources and the internal Generation Engine 3 domain.

Import admits source artwork into Generation Engine 3 in a deterministic, validated, and reproducible manner.

Import does **not** perform analysis.  
Import does **not** perform artistic interpretation.  
Import does **not** generate artwork.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Image decoding techniques or codecs
- File-system layouts or persistence schemas
- Concrete identifier encodings

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md`
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE_REVIEW.md`

---

## Definition

**Import** is the Generation Engine 3 domain that transforms an external source into an **admitted generation input**, establishing the trusted starting point for a Generation Run.

It answers:

> Is this source admissible, and what is the stable identity and starting state for this generation run?

It does **not** answer:

> What can we observe in the image?
> What matters artistically?
> What artwork will we create?

From successful Import onward, every subsystem works from the Canonical Artwork Model (and its Artwork Graph organisation). Later domains must not invent provenance or begin from undefined material.

---

## Why Import Exists

Without a dedicated Import domain, generation begins from informal, unreproducible source handling:

| Failure without Import | Consequence |
|------------------------|-------------|
| Later domains invent provenance | Non-reproducible runs |
| Invalid sources enter analysis silently | Corrupted or undefined understanding |
| No stable Generation Run identity | Tooling and regression cannot replay authorship |
| Pixels remain the only shared contract | Engine never leaves ad hoc image passing |
| Partial failed loads look like success | Downstream domains build on broken state |

Import exists to create a **trusted starting point**: validated admission, generation identity, and an initialised Canonical Artwork Model / Artwork Graph that later domains enrich rather than replace.

---

## Guiding Principles

Import should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same external source and configuration produce the same admission outcome and starting state |
| Preserve source integrity | Admission records provenance; it does not silently alter artistic meaning of the source |
| Never perform downstream responsibilities | No analysis, interpretation, planning, geometry, or export |
| Create a trusted generation starting point | Scene Understanding and all later domains begin only after admission succeeds |
| Support reproducibility | Generation identity and source linkage enable replay and audit |
| Remain independent from the Painting Engine | Import is generation entry only |
| Fail closed | Unsuitable sources fail admission; they do not partially initialise a false “Admitted” state |
| Keep one starting truth | One Generation Run → one Canonical Artwork Model starting state |
| Normalise access, not authorship | Provide stable admitted source access for observation; do not author paint-by-number meaning |
| Stay format-extensible | New source kinds may be admitted under the same architectural role |

---

## Place in the Generation Pipeline

```
External source
    ↓
Import                 ← this domain
    ↓
Scene Understanding
    └── Visual Analysis → Visual Evidence
    ↓
Artistic Interpretation
    ↓
Artwork Planning
    ↓
Artwork Authoring
    …
```

### Pipeline role

| Position | Meaning |
|----------|---------|
| Entry point | Boundary between external sources and Engine 3 |
| Before Scene Understanding | Observation requires admitted Source Identity and source access |
| Before all authorship | No intent, plan, regions, or quality records yet |
| Lifecycle founder | Moves the run from Sourced to Admitted |

Import is the only lawful way external material becomes Generation Engine 3 input.

---

## Responsibilities

Import owns **admission and generation start-state initialisation**.

### Core responsibilities

1. **Admit supported source artwork**  
   Accept external sources that meet Engine 3 admission requirements for the run configuration.

2. **Validate source integrity**  
   Establish that the source is suitable and coherent enough to begin generation — without analysing artistic content.

3. **Establish generation identity**  
   Create or bind Artwork identity, Generation Run identity, and configuration posture identity for the run.

4. **Record source metadata**  
   Capture provenance and admission-relevant characteristics needed for reproducibility and later domains.

5. **Initialise the Canonical Artwork Model**  
   Create the run’s model instance and write the Source Identity facet.

6. **Initialise the Artwork Graph**  
   Seed the Artwork root and source-identity linkage as the empty admitted authorship container.

7. **Initialise the Generation Run**  
   Establish the run as the unit of deterministic authorship progression.

8. **Produce a deterministic starting state**  
   Leave a clear Admitted lifecycle state — or an explicit admission failure.

9. **Provide normalised source access for observation**  
   Make admitted source material available to Scene Understanding under a stable access contract.

### Responsibility boundary in one sentence

Import admits and identifies; it does not observe, interpret, plan, or author artwork.

---

## Non-Responsibilities

Import must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Analyse imagery / produce visual evidence | Scene Understanding / Visual Analysis |
| Perform artistic interpretation | Artistic Interpretation |
| Plan artwork | Artwork Planning |
| Generate geometry or regions | Region Construction / Geometry Refinement (under Artwork Authoring) |
| Modify quality information / Quality Record | Quality Validation (and evaluative contributors) |
| Export artwork | Export |
| Decide artistic emphasis, preservation, or simplification meaning | Artistic Interpretation |
| Decide how intent will be authored (Artwork Plan) | Artwork Planning |
| Construct labels | Label Planning |
| Compensate inside the Painting Engine | Nobody — fix generation instead |
| Rewrite later authored facets | Their owning domains |

If a proposed Import feature requires any prohibited action, it is mis-scoped.

---

## Relationship to Existing Architecture

### Canonical Artwork Model

Import is the **primary writer** of the Source Identity facet and the **initialiser** of the Canonical Artwork Model for the run.

| Model interaction | Rule |
|-------------------|------|
| Creates | Canonical Artwork Model instance for the Generation Run |
| Writes | Source Identity facet |
| Initialises | Empty/absent later facets awaiting lawful owners |
| Must never write | Scene Understanding evidence, Artistic Intent, Artwork Plan, Region Design, Geometry, Paintability Findings, Label Plan, Quality Record, Publication Readiness |

Later systems enrich the model. They build upon Source Identity; they do not replace it for convenience.

### Artwork Graph

Import initialises the graph as an admitted authorship container:

- Artwork root
- Source identity linkage on the Artwork

Import does not add analysis entities, intent anchors, plan constraints, regions, boundaries, or labels.

### Artwork Quality Model

Import does not score finished artwork quality.

It contributes indirectly by refusing unsuitable sources that cannot support quality-capable authorship, and by establishing reproducible identity for later quality audit/regression.

Import does not write Quality Record or Publication Readiness.

### Scene Understanding

Scene Understanding is the first consumer after Import.

It requires:

- Current Source Identity
- Normalised admitted source access
- Generation Run identity linkage

Scene Understanding must not invent provenance if Import has not succeeded.

### Artwork Planning

Planning may read Source Identity for provenance/run linkage and configuration posture. It does not depend on Import to invent artistic meaning.

### Artwork Authoring

Authoring executes after planning and must preserve Source Identity as immutable provenance for the run (unless an intentional new admission/run is orchestrated). Authoring must never re-admit sources as a shortcut for geometry convenience.

---

## Generation Identity

Import establishes **Generation Identity** — the architectural identity bundle that makes a run reproducible and auditable.

### Generation Run

A **Generation Run** is one deterministic authorship attempt for one Artwork under an explicit configuration posture.

Rules:

1. One Generation Run owns exactly one Canonical Artwork Model.
2. Concurrent runs must not mutate each other’s models.
3. Re-running generation creates a new Generation Run (new model evolution), not an invisible patch of a previous published consumer package.
4. Published `.jeska` packages remain immutable consumer snapshots; further generation is a new publication path.

### Identity elements

| Identity element | Meaning |
|------------------|---------|
| Source identity | Provenance and admission record for the external material used by this run |
| Artwork identity | Stable identity of the Artwork being authored |
| Generation Run identity | Identity of this specific authorship attempt / revision |
| Deterministic configuration | Authoring/admission posture that participates in reproducibility |
| Engine posture identity | Conceptual engine/version/posture identity used for the run |
| Provenance | Traceable relationship from run → admitted source → external origin as far as architecture requires |

Exact encodings are out of scope. Architecturally, identity must be sufficient to distinguish artwork, run, source, and configuration for tooling, validation, and regression.

### Source identity

Source Identity records that material was admitted and how it is linked to the run.

Conceptually includes:

- Link to admitted source material
- Admission outcome
- Admission-relevant source characteristics (for example dimensions class, colour-space admission notes, suitability flags)
- Run linkage sufficient for reproducible admission

Source Identity is not visual evidence and not artistic intent.

### Deterministic configuration

Configuration that affects admission or later authorship posture is part of Generation Identity.

Different configurations may yield different later results for the same source. That remains deterministic when configuration is explicit in the run identity.

### Reproducibility

Reproducibility means:

- Same admitted source material
- Same configuration posture
- Same engine posture

produce the same Import starting state, and therefore the same lawful foundation for deterministic downstream progression.

### Provenance

Provenance ensures later domains, Studio tooling, and future regression can answer:

> Which source, under which run and configuration, produced this authored model?

Import is the origin of that provenance chain inside Generation Engine 3.

---

## Admission Contract

### Admission outcomes

| Outcome | Meaning |
|---------|---------|
| Admitted | Source Identity written; model/graph/run initialised; lifecycle stage Admitted |
| Rejected | Explicit failure; no false Admitted starting state presented as success |

### What “validate source integrity” means architecturally

Import validates that the source is **admissible as generation input**, for example:

- Supported source kind for the configured engine posture
- Integrity sufficient to provide stable admitted access
- Suitability flags / constraints required before observation may begin

Import does **not** validate artistic quality of a finished paint-by-number page. That is Quality Validation after authorship.

### Fail-closed rule

Partial, silent, or corrupted initialisation is unlawful.

If admission fails:

- Scene Understanding must not proceed as if Source Identity exists
- No pretended Canonical Artwork Model “success” state is published downstream as Admitted

### Normalised source access

Successful Import provides Scene Understanding with stable access to the admitted source.

“Normalised” means architecturally stable and deterministic for the run — not that Import has artistically simplified or reinterpreted the source.

---

## Initialisation

Successful Import initialises the generation starting state.

### Creates

| Created artefact | Meaning |
|------------------|---------|
| Generation Run | Authorship attempt unit |
| Canonical Artwork Model instance | Empty authored truth container for the run |
| Source Identity facet | Current provenance/admission meaning |
| Artwork Graph root | Admitted authorship container with source linkage |
| Normalised source access contract | Input surface for Scene Understanding |

### Initialises as absent / awaiting owners

Later facets begin absent and are enriched only by their owners:

| Later meaning | First lawful writer |
|---------------|---------------------|
| Visual evidence / Scene Understanding | Scene Understanding / Visual Analysis |
| Artistic Intent / Findings | Artistic Interpretation |
| Artwork Plan / palette strategy | Artwork Planning |
| Region Design / Geometry / labels / findings / quality / readiness | Post-plan authoring subsystems under Artwork Authoring |

### What later systems enrich

```
Import starting state
  + Scene Understanding / Visual Evidence
  + Artistic Intent
  + Artwork Plan
  + Authored structure / evaluation / labels / quality
  → publication-ready model
```

Enrichment accumulates. Import’s Source Identity remains the provenance foundation unless an intentional new admission/run replaces the starting point.

---

## Inputs and Outputs

### Reads

| Input | Source | Purpose |
|-------|--------|---------|
| External source artwork | Outside Engine 3 | Material to admit |
| Authoring / admission configuration | Run configuration | Deterministic admission posture and supported-source rules |
| Artwork identity (when preexisting) | Studio / orchestration | Bind run to the Artwork being authored |

### Creates

| Output | Destination | Purpose |
|--------|-------------|---------|
| Source Identity | Canonical Artwork Model | Provenance and admission record |
| Generation Run identity bundle | Model / orchestration | Reproducibility and audit |
| Initialised Canonical Artwork Model | Generation Engine 3 | Starting authored-truth container |
| Initialised Artwork Graph root | Artwork Graph | Admitted container |
| Normalised source access | Observation contract | Input for Scene Understanding |
| Admission success / failure | Orchestration | Lifecycle gating |

### Deliberately does not modify / create

| Forbidden | Reason |
|-----------|--------|
| Visual evidence categories | Observation stack |
| Artistic Findings / Intent | Artistic Interpretation |
| Artwork Plan | Artwork Planning |
| Regions / geometry / labels | Authoring subsystems |
| Quality Record / Publication Readiness | Quality Validation / export gate |
| `.jeska` package contents | Export |
| Painting session state | Jeska application / Painting Engine |

---

## Lifecycle

### Lifecycle position

| Stage | Import state |
|-------|--------------|
| Sourced | External source exists; not yet admitted |
| Admitted | Import succeeded; Source Identity and run starting state exist |
| Understood and beyond | Import outputs remain durable provenance; later domains enrich |

### Beginning of the Generation Engine lifecycle

Import is the beginning of a Generation Run inside Engine 3:

```
Sourced
  → Admitted          ← Import completes here
  → Understood
  → Interpreted
  → Planned
  → Constructed …
```

### Persistence and non-replacement

1. Source Identity persists for the remainder of the run.
2. Later domains build upon the admitted source and identity; they do not replace Import’s provenance for convenience.
3. Re-admission is an intentional new Import / new Generation Run decision.
4. Re-admission invalidates dependent facets under Canonical Artwork Model rules until lawful owners rewrite them.
5. Published packages do not mutate Import identity retroactively.

### Studio vs engine

Studio may orchestrate file picking, reopen, and batch ingestion. Those workflows must still enter Engine 3 through Import’s admission contract. Studio convenience paths must not bypass Source Identity initialisation.

---

## Ownership

### What Import owns

- Admission of external sources into Generation Engine 3
- Source Identity facet
- Generation Run start-state initialisation (model + graph root + identity bundle)
- Admission success/failure semantics
- Normalised admitted source access contract for observation
- Deterministic admission behaviour for the same source and configuration

### What it contributes

- Trusted starting point for every Generation Run
- Reproducible provenance for audit and regression
- Prevention of undefined-source authorship
- Stable foundation for Scene Understanding and all later domains
- Format-extensible entry boundary for future source kinds

### What it guarantees

See [Guarantees](#guarantees).

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Visual evidence / analysis | Scene Understanding / Visual Analysis |
| Artistic interpretation | Artistic Interpretation |
| Artwork plan | Artwork Planning |
| Plan execution / authored structure | Artwork Authoring and subsystems |
| Quality judgement of finished artwork | Quality Validation |
| Package publication | Export |
| Studio persistence format (`.artwork`) | Studio persistence architecture |
| Published package contract | `EXPORT_FORMAT.md` |
| Painting behaviour | Painting Engine / Jeska app |

---

## Guarantees

Import guarantees:

1. **Determinism** — Same external source and configuration produce the same admission outcome and starting state.
2. **Fail-closed admission** — Failure does not present a corrupted Admitted model as success.
3. **Source Identity durability** — Successful admission leaves Source Identity available to all later domains for the run.
4. **Model/graph initialisation** — Successful admission initialises one Canonical Artwork Model and Artwork Graph root for the run.
5. **Generation identity completeness** — Run identity elements needed for reproducibility are established at start.
6. **Downstream non-ownership** — Import does not analyse, interpret, plan, author geometry, judge finished quality, or export.
7. **Stable observation handoff** — Scene Understanding receives normalised admitted source access only after admission succeeds.
8. **Painting Engine independence** — Import has no dependency on painting runtime behaviour.

---

## Extension Philosophy

Future import sources may expand.

Examples of future admitted source kinds:

- Raster images (current primary case)
- RAW artwork inputs
- Vector artwork
- Layered artwork

### Stable role under evolution

No matter how many source kinds exist, Import remains:

> the domain that admits external material into a deterministic Generation Run and initialises Source Identity plus the Canonical Artwork Model / Artwork Graph starting state — without analysis or authorship.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| New source media type | New admission path under the same Import role and Source Identity contracts |
| Richer provenance metadata | Deepen Source Identity meaning without becoming visual evidence |
| Studio ingestion workflows | Orchestrate into Import; do not bypass admission |
| Batch admission | Multiple runs/models; no cross-run mutation |
| Source suitability policies by configuration | Deterministic admission posture; still not artistic interpretation |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Smart import” that emits regions or evidence | Steals observation/construction |
| Import that writes Artistic Intent or Artwork Plan | Steals interpretation/planning |
| Format-specific side channels that bypass Source Identity | Breaks single starting truth |
| Non-deterministic admission | Breaks reproducibility |
| Painting Engine re-import at paint time as generation substitute | Violates generation/painting boundary |

### Configuration vs architecture

Supported source kinds and suitability rules may grow with configuration and engine versions.

Architecture must not vary per format convenience. New formats extend Import’s admission surface; they do not create parallel generation entry pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Image decoding / codec procedures
- Colour-management implementation details
- File pickers or Studio UI
- Concrete ID formats or database schemas
- Swift types or importer classes
- Threshold tables for suitability
- Changes to Scene Understanding internals beyond the admission handoff
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format

Those belong to later milestones after this architecture is accepted.

---

## Architectural Rules

1. **Import is the sole entry boundary from external sources into Generation Engine 3.**
2. **Import admits and identifies; it does not analyse, interpret, plan, or author artwork.**
3. **Successful Import initialises one Generation Run, one Canonical Artwork Model, and one Artwork Graph root.**
4. **Source Identity is the durable provenance facet for the run.**
5. **Later domains build upon the admitted starting state; they do not replace Import provenance for convenience.**
6. **Admission is deterministic and fail-closed.**
7. **Scene Understanding begins only after admission succeeds.**
8. **Import never writes visual evidence, artistic intent, plans, geometry, quality records, or exports.**
9. **Future source formats extend Import under the same architectural role.**
10. **Import remains completely independent from the Painting Engine.**
11. **Re-admission is an intentional new run decision, not a silent mid-pipeline patch.**
12. **If a feature requires observation or authorship, it does not belong in Import.**

If a proposed change violates these rules, redesign the change — do not weaken the admission boundary.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Import domain summary defers to this document for role definition.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Defines Source Identity and model/run identity rules Import initialises.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Artwork root initialised by Import.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality target; Import enables quality-capable runs by admission, does not score finished artwork.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — First consumer of admitted Source Identity and source access.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Observational producer after Import.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Evidence vocabulary written after Import.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Authoritative Artwork Planning architecture (Milestone E3.21); reads identity/provenance for planning, not admission ownership.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.22); later execution domain; must not re-admit as an authoring shortcut.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model architecture (Milestone E3.12); Import initialises run identity but does not create Paintable Regions.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE_REVIEW.md` — E3.10 review identifying Import specialised architecture as next-phase work.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; Import does not publish.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for generation defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
