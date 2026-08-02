# Generation Engine 3 – Scene Understanding Architecture

**Milestone:** E3.4  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Scene Understanding  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Scene Understanding Exists](#why-scene-understanding-exists)
4. [Guiding Principles](#guiding-principles)
5. [Place in the Generation Pipeline](#place-in-the-generation-pipeline)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
9. [Inputs and Outputs](#inputs-and-outputs)
10. [Observation Catalogue](#observation-catalogue)
11. [Lifecycle and Persistence](#lifecycle-and-persistence)
12. [Ownership](#ownership)
13. [Guarantees](#guarantees)
14. [Downstream Use](#downstream-use)
15. [Extension Philosophy](#extension-philosophy)
16. [Non-Goals for This Document](#non-goals-for-this-document)
17. [Architectural Rules](#architectural-rules)
18. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Scene Understanding** for Generation Engine 3.

It defines how the engine observes and understands a source image **before** making artistic, planning, geometric, or publication decisions.

Scene Understanding is the first intelligent subsystem of Generation Engine 3. It must become the foundation upon which all later authorship decisions are based.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Image-processing techniques or computer-vision algorithms
- Feature detectors, model architectures, or parameter tables
- Concrete encodings for observations

Those belong to later implementation milestones. This document defines role, ownership, lifecycle, contracts, and long-term maintainability.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/IMPORT_ARCHITECTURE.md` — admission domain that provides Source Identity and admitted source access
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — authoritative catalogue of visual evidence categories this domain writes
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — analytical subsystem that populates structured evidence under this domain

---

## Definition

**Scene Understanding** is the Generation Engine 3 domain responsible for observing visual evidence in an admitted source and recording stable, descriptive observations in the Canonical Artwork Model.

It behaves like an artist carefully studying a reference before making the first pencil mark.

It answers:

> What is structurally and visually present in this source that later authorship systems need to know?

It does **not** answer:

> What should this paint-by-number artwork become?

Observation precedes interpretation. Evidence precedes conclusions. Understanding precedes region construction.

---

## Why Scene Understanding Exists

Generation Engine 3 must never begin by generating regions.

Region-first pipelines collapse into mechanical segmentation:

| Region-first failure | Consequence |
|----------------------|-------------|
| No durable description of the scene | Later stages re-derive meaning from pixels inconsistently |
| Artistic choices become side effects of segmentation | Intent cannot be reviewed or constrained |
| Topology appears before understanding | Merges and splits lack grounded evidence |
| Quality defects are discovered too late | Hostile structure is already committed |
| Domains invent private “what I saw” caches | Divergent observations across the pipeline |

Scene Understanding exists so the engine can **see the scene** before it authors an artwork.

Understanding is descriptive. It is not yet a paint-by-number design.

---

## Guiding Principles

Scene Understanding should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same admitted source and configuration produce the same observations |
| Observe before interpreting | Record what is present; do not decide what should be painted |
| Collect evidence rather than conclusions | Prefer reviewable observations over premature authorship judgements |
| Preserve information | Enrich the Canonical Artwork Model; do not replace Source Identity |
| Avoid artistic judgement | Emphasis, simplification, and preservation posture belong later |
| Be reusable by every later subsystem | One shared observation facet/graph enrichment for all readers |
| Support future evolution | New observation kinds may deepen evidence without changing role |
| Remain independent from the Painting Engine | Observation is generation authorship; painting consumes packages only |
| Stay artist-supportive, not artist-substituting | Provide what an artist would study; do not make the artist’s decisions |
| Fail clearly | Unusable or incoherent observation must not pretend to be successful understanding |

---

## Place in the Generation Pipeline

```
Import
    ↓
Scene Understanding     ← this domain
    └── Visual Analysis  ← structures observations into Visual Evidence
    ↓
Artistic Interpretation
    ↓
Artwork Planning
    ↓
Region Construction
    …
```

**Analytical subsystem:** `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` (Milestone E3.6) defines Visual Analysis — the subsystem that organises, validates, and enriches observations into the Visual Evidence Model under this domain’s ownership.

### Pipeline role

| Position | Meaning |
|----------|---------|
| After Import | Requires admitted Source Identity and lawful source access |
| Before Artistic Interpretation | Supplies evidence that interpretation may judge |
| Before Artistic Interpretation (and therefore before Artwork Planning) | Understanding grounds Intent; Planning judges Intent only, not understanding directly |
| Before Region Construction | Construction may use understanding as evidence, never as a mandate to over-segment |
| Before all geometry authorship | No paintable regions exist yet as authored truth |

Scene Understanding is the bridge from admitted source material to artist-first authorship. Without it, later domains are forced to invent vision privately.

---

## Responsibilities

Scene Understanding owns the act of **observation**.

### Core responsibilities

1. **Observe the admitted source**  
   Study the source material available through Import’s admission contract.

2. **Collect visual evidence**  
   Gather descriptive characteristics needed by later subsystems.

3. **Produce stable observations**  
   Write a durable Scene Understanding facet that later domains can trust for the run.

4. **Identify significant visual characteristics**  
   Recognise structural and visual signals that matter for authorship support — without deciding authorship outcomes.

5. **Enrich the Artwork Graph descriptively**  
   Add analysis entities and descriptive relationships that express what was observed.

6. **Supply information to later subsystems**  
   Make observations reusable by Artistic Interpretation, Region Construction, and any future evidence-consuming domain. Artwork Planning consumes Artistic Intent, not Observations.

7. **Preserve provenance of observation**  
   Keep understanding linked to Source Identity so replay, audit, and invalidation remain coherent.

8. **Report observation integrity**  
   Make success/failure of understanding explicit. Do not silently emit empty or corrupted understanding as success.

### Responsibility boundary in one sentence

Scene Understanding records what the scene contains; later domains decide what the artwork should become.

---

## Non-Responsibilities

Scene Understanding must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Create final paintable regions | Region Construction |
| Simplify artwork for painting | Artistic Interpretation / Artwork Planning / later refinement |
| Merge or split authored geometry | Region Construction / Geometry Refinement |
| Commit palette design | Artwork Planning / Region Construction |
| Place labels / numbers | Label Planning |
| Optimise paintability of final regions | Paintability Evaluation / Geometry Refinement |
| Make artistic decisions (emphasise, preserve, discard) | Artistic Interpretation |
| Author the artwork plan | Artwork Planning |
| Judge publication quality of finished artwork | Quality Validation |
| Write export packages | Export |
| Compensate inside the Painting Engine | Nobody — fix generation instead |
| Re-admit or redefine Source Identity | Import |
| Overwrite Artistic Intent, Artwork Plan, Region Design, Geometry, Label Plan, Quality Record, or Publication Readiness | Their owning domains |

If a proposed Scene Understanding feature requires any prohibited action, it is mis-scoped and belongs in a later domain.

---

## Relationship to Existing Architecture

### Generation Engine 3 Architecture

In the master architecture, Scene Understanding is an independent domain that:

- Owns one clear responsibility: descriptive scene analysis
- Reads defined facets of the Canonical Artwork Model
- Writes defined facets of the Canonical Artwork Model
- Exposes guarantees and non-responsibilities
- Evolves without rewriting neighbouring domains

This document specialises that domain definition. If anything conflicts on Scene Understanding’s role, **this document wins**. Broader pipeline rules remain governed by `GENERATION_ENGINE_3_ARCHITECTURE.md`.

### Canonical Artwork Model

Scene Understanding is the **primary writer** of the Scene Understanding facet.

| Model interaction | Rule |
|-------------------|------|
| Reads | Source Identity (and admitted source access established by Import) |
| Writes | Scene Understanding facet |
| May enrich | Descriptive analysis entities/relationships associated with that facet |
| Must never modify | Artistic Intent, Artwork Plan, Palette Design, Region Design, Geometry, Paintability Findings, Label Plan, Quality Record, Publication Readiness, Source Identity |

Observations enrich the model. They do not replace earlier admission information.

### Artwork Graph

Scene Understanding contributes the **descriptive meaning layer** of the Artwork Graph:

- Analysis entities (structural masses, separation cues, layering cues, similarity clusters, and similar observational entities)
- Descriptive relationships among those entities and to the Artwork root
- Traceability that later authored regions may optionally link back to

It does **not** create the structural heart of the graph (authored regions, boundaries, labels). That begins at Region Construction and later domains.

### Artwork Quality Model

Scene Understanding does not score finished artwork quality.

It contributes to quality **indirectly** by providing structural truthfulness sufficient for good interpretation and planning:

- Better observation enables better fidelity-to-intent decisions later
- Better structural evidence supports selective detail preservation later
- Poor or absent understanding undermines every downstream quality dimension

Scene Understanding may record observation integrity relevant to whether later quality-capable authorship can proceed. It does not own the Quality Record or Publication Readiness.

---

## Inputs and Outputs

### Reads

| Input | Source | Purpose |
|-------|--------|---------|
| Source Identity | Import via Canonical Artwork Model | Know what was admitted and run linkage |
| Admitted source access | Import contract | Observe the actual source material |
| Authoring configuration (conceptual) | Run configuration | Deterministic observation posture where configuration lawfully affects analysis depth — not artistic style decisions |

Scene Understanding does not require Artistic Intent, Artwork Plan, regions, or quality records. Those do not exist yet as authored outputs when understanding begins.

### Produces

| Output | Destination | Purpose |
|--------|-------------|---------|
| Scene Understanding facet | Canonical Artwork Model | Durable descriptive evidence for the run |
| Analysis entities | Artwork Graph | Addressable observational nodes |
| Descriptive relationships | Artwork Graph | Separations, groupings, layering cues, similarity evidence, and related observational links |
| Observation integrity status | Model / domain result contract | Explicit success, partial, or failure semantics for orchestration |

Exact encoding is out of scope. Architecturally, outputs must be stable enough for later domains to read without re-observing pixels as their primary contract.

### Must never modify

| Forbidden write target | Reason |
|------------------------|--------|
| Source Identity | Owned by Import |
| Artistic Intent | Owned by Artistic Interpretation |
| Artwork Plan / Palette Design | Owned by planning/construction |
| Region Design / Geometry | Owned by construction/refinement |
| Paintability Findings | Owned by Paintability Evaluation |
| Label Plan | Owned by Label Planning |
| Quality Record / Publication Readiness | Owned by Quality Validation / export gate |
| Published package contents | Owned by Export projection rules |

---

## Observation Catalogue

**Authoritative evidence categories:** `Documentation/VISUAL_EVIDENCE_MODEL.md` (Milestone E3.5).

Observations are architectural categories of evidence. They are not algorithms or feature lists in code.

Scene Understanding may record evidence such as the following. The summary below is orientation only; if anything conflicts on evidence-category definition, `VISUAL_EVIDENCE_MODEL.md` wins. Future techniques may deepen these categories; they should not change the domain’s observational role.

### Structural observations

- Major forms and masses
- Separations between forms
- Continuity and discontinuity cues
- Candidate subject vs supporting material signals (descriptive, not final authorship)

### Visual organisation observations

- Contrast structure
- Major colour masses
- Dominant vs subordinate visual areas (as observed, not as planned complexity budgets)
- Edge/transition prominence as visual evidence

### Spatial and depth observations

- Layering / depth cues
- Occlusion suggestions as evidence
- Relative scale relationships among major forms

### Similarity and affinity observations

- Visual similarity clusters
- Repeated motif or pattern affinity as descriptive evidence
- Homogeneous field indications

### Multi-scale observations

- Coarse scene organisation
- Finer supporting detail cues
- Evidence that later domains may weigh differently under intent/plan

### Observation integrity

- Whether understanding completed deterministically for the run
- Whether observations are sufficient to proceed to interpretation
- Explicit absence/uncertainty markers where evidence is weak (as evidence, not as artistic discard decisions)

### What observations are not

| Observation is not… | Because… |
|---------------------|----------|
| Final paintable regions | Authorship not yet decided |
| Merge/split commands | Action authority belongs later |
| Palette commitment | Colour strategy is planning/construction |
| Quality pass/fail for finished artwork | Validation comes after authorship |
| Permission to skip interpretation | Understanding never replaces artist-first intent |

---

## Lifecycle and Persistence

### Lifecycle position

| Stage | Scene Understanding state |
|-------|---------------------------|
| Sourced | Not started |
| Admitted | Eligible to run; Source Identity present |
| Understood | Scene Understanding facet current; descriptive graph enrichment present |
| Interpreted and beyond | Understanding remains available as durable evidence |

### Persistence rules

1. Observations persist in the Canonical Artwork Model for the remainder of the authoring run.
2. Later domains **build upon** understanding; they do not erase it to chase local convenience.
3. Understanding enriches the model; it does not replace Source Identity.
4. Re-running Scene Understanding is an intentional new observation pass. Dependent facets (intent, plan, regions, geometry, labels, quality, readiness) become invalidated under Canonical Artwork Model rules until rewritten by their owners.
5. Later domains must not silently re-derive a private competing “scene understanding” and treat it as authority when the facet already exists — unless an intentional re-run is orchestrated.

### Enrichment without replacement

```
Source Identity
    + Scene Understanding observations
        + Artistic Intent
            + Artwork Plan
                + Region Design / Geometry / …
```

Each step adds authored meaning. Scene Understanding is the first enrichment after admission, not a temporary scratch buffer discarded after interpretation.

---

## Ownership

### What Scene Understanding owns

- The Scene Understanding facet of the Canonical Artwork Model
- The observation domain and lifecycle stage in which Visual Analysis operates
- Descriptive analysis entities and descriptive relationships created for understanding
- Observation integrity signalling for domain success
- Deterministic observational behaviour for the same admitted source and configuration

Structured evidence production inside this ownership is defined by `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md`.

### What it contributes

- Shared visual evidence for the whole pipeline
- Traceable observational structure that later authorship may reference
- The factual foundation for artist-first interpretation
- Early protection against region-first mechanical generation

### What it guarantees

See [Guarantees](#guarantees).

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Source admission | Import |
| Artistic intent | Artistic Interpretation |
| Complexity / fairness / palette strategy | Artwork Planning |
| Paintable regions and topology | Region Construction |
| Geometry refinement | Geometry Refinement |
| Paintability judgement of authored regions | Paintability Evaluation |
| Label placement | Label Planning |
| Final quality assessment | Quality Validation |
| Package publication | Export |
| Brushing, progress, completion presentation | Painting Engine / Jeska app |

---

## Guarantees

Scene Understanding guarantees:

1. **Determinism** — The same admitted source and configuration produce the same observations.
2. **Descriptive purity** — Outputs are suitable for interpretation and later evidence use; they are not final paint-by-number regions.
3. **Model write discipline** — Successful understanding writes the Scene Understanding facet under ownership rules.
4. **Non-claim of completion** — Success at understanding never claims the artwork is authored, validated, or publication-ready.
5. **Shared reusability** — Observations are the pipeline’s common evidence, not a private cache for one downstream stage.
6. **Clear failure semantics** — If observation cannot lawfully complete, the domain fails closed rather than emitting pretended understanding.
7. **Independence** — No dependency on Painting Engine behaviour or runtime compensation.
8. **Stability for the run** — Current understanding remains coherent until intentionally re-run or the run ends.

---

## Downstream Use

Later domains consume Scene Understanding as **supporting evidence**.

| Downstream domain | Lawful use of understanding |
|-------------------|-----------------------------|
| Artistic Interpretation | Primary evidence for deciding emphasise / simplify / preserve / de-emphasise |
| Artwork Planning | Does not consume understanding directly; plans from Artistic Intent only |
| Region Construction | Supporting evidence for realising the plan — never a mandate to over-segment |
| Geometry Refinement | Optional provenance/context; must not replace intent/plan constraints |
| Paintability Evaluation | Not a substitute for evaluating authored regions; may provide context only if needed |
| Label Planning | Not a primary placement authority |
| Quality Validation | May consider whether authorship remained grounded in scene evidence vs intent; does not treat understanding as a finished-quality score |
| Export | Does not publish understanding as consumer painting authority |

### Unlawful downstream use

- Treating analysis entities as final regions
- Skipping Artistic Interpretation because understanding “looks segmented enough”
- Rebuilding a private observation graph and ignoring the shared facet
- Asking Scene Understanding to re-run as a silent paintability fix without intentional orchestration

---

## Extension Philosophy

Generation Engine 3 will improve observational capability over many years.

Scene Understanding must be designed so future visual analysis techniques can be added **without changing its architectural role**.

### Stable role under evolution

No matter how sophisticated observation becomes, Scene Understanding remains:

> the domain that collects deterministic descriptive evidence before authorship decisions.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Richer structural descriptors | Deepen the Scene Understanding facet / analysis entities |
| Subject/background hierarchy signals | Add observational signals; keep final hierarchy authorship later |
| Material, texture, or edge-character cues | Add evidence categories consumable by interpretation/planning |
| Multi-scale scene descriptions | Enrich observation layers without creating a second understanding authority |
| Better uncertainty / confidence markers | Improve evidence quality; do not convert uncertainty into artistic discard decisions here |
| Replaceable analysis strategies | Swap techniques behind the same observational contracts |
| Studio visualisation of observations | Inspect shared facet/graph enrichment; do not fork private truth |

### Unlawful extension patterns

| Extension anti-pattern | Why it is unlawful |
|------------------------|--------------------|
| “Smart understanding” that emits final regions | Violates observe-before-interpret |
| Observation that simplifies for paintability | Steals later domain ownership |
| Non-deterministic exploratory vision presented as authority | Breaks reproducibility |
| Technique-specific outputs that bypass the Scene Understanding facet | Creates competing truths |
| Painting Engine hooks that “fix” misunderstood scenes at runtime | Violates generation/painting boundary |

### Configuration vs architecture

Observation depth or enabled evidence families may vary by configuration over time.

Architecture must not vary per technique convenience. New techniques extend evidence inside Scene Understanding; they do not create parallel pre-region authoring pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Image-processing methods or computer-vision algorithms
- Machine-learning model choices
- Feature schemas in code
- Thresholds, kernels, pyramid levels, or colour-space procedures
- Swift interfaces or concrete types
- Performance budgets
- UI for observation visualisation
- Changes to Import, Artistic Interpretation, or later domain internals beyond contracts named here
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format

Those belong to later milestones after this architecture is accepted.

---

## Architectural Rules

1. **Generation Engine 3 observes the scene before it authors regions.**
2. **Scene Understanding collects evidence; it does not make artistic or geometric authorship decisions.**
3. **Scene Understanding is the primary writer of the Scene Understanding facet and descriptive analysis graph enrichment.**
4. **Observations enrich the Canonical Artwork Model; they do not replace Source Identity.**
5. **Later domains build on shared understanding; they do not invent competing observational truth by default.**
6. **Understanding success never means artwork completion, validation, or publication readiness.**
7. **Scene Understanding remains deterministic for the same admitted source and configuration.**
8. **Future analysis techniques may deepen evidence but must not change the domain’s observational role.**
9. **Scene Understanding is completely independent from the Painting Engine.**
10. **If a feature requires simplification, region creation, labelling, paintability optimisation, or artistic judgement, it does not belong in Scene Understanding.**

If a proposed change violates these rules, redesign the change — do not weaken the observe-before-interpret boundary.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Scene Understanding domain summary defers to this document for role definition.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Defines the Scene Understanding facet this domain writes.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Defines descriptive analysis entities/relationships this domain enriches.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Shared quality target; understanding supports later quality-capable authorship but does not score finished artwork.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Authoritative Visual Evidence Model (Milestone E3.5); defines what evidence categories this domain may write.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Authoritative Visual Analysis architecture (Milestone E3.6); produces structured evidence under this domain.
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Authoritative Artistic Interpretation architecture (Milestone E3.20); consumes Visual Evidence for artistic significance, not Observations.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Authoritative Artwork Planning architecture (Milestone E3.21); plans from Artistic Intent only — not Scene Understanding.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.22); does not re-observe; executes Artwork Plan only.
- `Documentation/IMPORT_ARCHITECTURE.md` — Authoritative Import architecture (Milestone E3.11); provides Source Identity and admitted source access this domain requires.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; understanding is not consumer painting authority.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for generation defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
