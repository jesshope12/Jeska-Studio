# Generation Engine 3 – Quality Validation Architecture

**Milestone:** E3.16  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Quality Validation  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Quality Validation Exists](#why-quality-validation-exists)
4. [Guiding Principles](#guiding-principles)
5. [Place in the Generation Pipeline](#place-in-the-generation-pipeline)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Validation Philosophy](#validation-philosophy)
9. [Validation Findings](#validation-findings)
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

This document is the authoritative architectural definition of **Quality Validation** for Generation Engine 3.

It defines how the engine determines whether authored artwork is ready for publication.

Generation Engine 3 should never publish artwork simply because generation has completed.

Artwork must first satisfy the quality expectations established throughout the architecture.

Quality Validation is responsible for deciding whether authored artwork is sufficiently complete, coherent, paintable, and faithful to the Artwork Plan to become a published Jeska painting.

Quality Validation behaves like the final quality review performed by an experienced editor before approving artwork for release.

Quality Validation is responsible for making the final architectural publication decision.

It does not repair artwork.  
It does not redesign artwork.  
It does not export artwork.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms or validation heuristics
- Numerical scoring formulas or thresholds
- Concrete encodings, memory layouts, or persistence schemas

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/REGION_MODEL_ARCHITECTURE.md`
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md`
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md`
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`

---

## Definition

**Quality Validation** is the Generation Engine 3 publication-authority subsystem that judges whether the current Canonical Artwork Model meets Jeska’s authorship quality bar and records that judgement as the Quality Record and Publication Readiness decision — without mutating authored artwork and without projecting packages.

It answers:

> Does this authored artwork deserve to be published as finished Jeska paint-by-number artwork?

It does **not** answer:

> How should hostile geometry be repaired?
> What should the artwork mean artistically?
> What package bytes should be written?
> Did every stage merely emit an artefact?

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Paintability evaluation | How paintable is the current authored artwork? | Paintability Evaluation |
| **Quality validation** | **Is the authored artwork publication-ready under Jeska’s bar?** | **Quality Validation** |
| Geometry refinement | How is authored geometry improved? | Geometry Refinement |
| Export / Export Preparation | How is validated authorship projected into the package contract? | Export |
| Painting | How does the user paint the published package? | Painting Engine |

Quality Validation validates and decides.

It does not repair.  
It does not redesign.  
It does not export.

---

## Why Quality Validation Exists

Completion is not quality.

Without a dedicated publication authority:

| Failure without Quality Validation | Consequence |
|------------------------------------|-------------|
| Export publishes because stages finished | Unfit artwork reaches painters |
| Paintability evidence has no approval owner | Findings remain commentary without gating power |
| Studio or tooling marks work “done” informally | Premium bar becomes optional |
| Domains silently “fix” while validating | Validation and mutation collapse into one unsafe step |
| Painting Engine is asked to compensate | Freehand First boundary erodes |
| Readiness is invented at packaging time | Export becomes reinterpretation |

Quality Validation exists so publication is a **fail-closed, deterministic, explainable decision** grounded in the Artwork Quality Model and the current authored truth — not an automatic side effect of pipeline completion.

---

## Guiding Principles

Quality Validation should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same current model state and configuration produce the same Quality Record and readiness decision |
| Validate rather than modify | Record judgement and readiness; never mutate geometry, regions, intent, or plan |
| Preserve authored artwork | Leave the Canonical Artwork Model’s authored facets intact while judging them |
| Produce trustworthy publication decisions | Readiness is explainable, auditable, and tied to the Quality Record |
| Fail safely | Absence of accepted readiness is refusal to publish, not invitation to invent success |
| Support premium-quality artwork | Judge against Jeska’s authorship bar, not mechanical completeness alone |
| Remain independent from the Painting Engine | Never rely on runtime compensation or weaken painting rules to force publish |
| Separate evaluation from approval | Consume Paintability Findings and other evidence; own final whole-artwork approval |
| Respect plan and intent | Confirm fulfilment of Artwork Plan and fidelity to Artistic Intent under the Quality Model |
| Keep one publication authority | No parallel “approved anyway” channel for Export or Studio |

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
    ├── Label Planning
    ├── Quality Validation      ← publication authority
    └── Export / Export Preparation
```

### Architectural role

| Layer | Role relative to Quality Validation |
|-------|-------------------------------------|
| Artwork Quality Model | Defines the quality bar and dimensional meaning validation judges against |
| Contributing evaluators (e.g. Paintability Evaluation) | Supply evidence; do not own final readiness |
| Quality Validation | Writes Quality Record and Publication Readiness |
| Export / Export Preparation | Projects only when readiness accepts; does not invent readiness |
| Artwork Authoring | Coordinates validation within progressive enrichment and controlled loops |

### Standard ownership chain

Quality Validation is the **Validate** stage of:

> Observe → Interpret → Plan → Author → **Validate** → Publish

It owns architectural approval for publication. Export owns packaging projection under that approval.

---

## Responsibilities

Quality Validation owns **whole-artwork quality judgement and publication readiness**.

### Core responsibilities

1. **Evaluate readiness for publication**  
   Decide whether the current Canonical Artwork Model may be published as finished Jeska artwork.

2. **Review Paintability Findings**  
   Consume current painter-facing evidence as a required contributor to whole-artwork judgement.

3. **Review Artwork Quality evidence**  
   Judge across the Artwork Quality Model dimensions using available model/graph evidence.

4. **Confirm Artwork Plan fulfilment**  
   Verify that authored outcomes remain coherent with the binding Artwork Plan posture.

5. **Confirm Region Model integrity**  
   Verify that Paintable Regions, relationships, and related meaning remain coherent enough for publication.

6. **Confirm authoring completion**  
   Verify that required authored facets for publication judgement are present, current, and coherent — not merely that stages ran.

7. **Produce deterministic Validation Findings**  
   Record explainable whole-artwork judgement outcomes for the same inputs and configuration.

8. **Produce the Publication Decision**  
   Write Publication Readiness (for example accept, refine, or reject/review) as the authoritative export gate.

9. **Persist auditable quality meaning**  
   Keep the Quality Record and readiness rationale in the Canonical Artwork Model for Studio review, regression, and fail-closed Export.

10. **Support controlled refinement requests**  
    When readiness is “refine”, leave explicit unresolved concerns visible so owning mutation domains may act under Artwork Authoring bounds — without Quality Validation mutating itself.

---

## Non-Responsibilities

Quality Validation must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Modify geometry | Geometry Refinement |
| Reconstruct regions / rewrite topology as repair | Region Construction / Geometry Refinement |
| Reinterpret artwork / rewrite Artistic Intent | Artistic Interpretation |
| Perform artistic planning / rewrite the Artwork Plan | Artwork Planning |
| Create labels | Label Planning |
| Export artwork / write package bytes | Export |
| Rewrite Paintability Findings as if evaluation | Paintability Evaluation |
| Rewrite visual evidence or Source Identity | Observation stack / Import |
| Weaken Painting Engine rules to force publish | Nobody — fix generation |
| Mark unfinished drafts as published finished artwork | Nobody — fail closed |

Validation judges. Mutation, labelling, and packaging belong elsewhere.

---

## Validation Philosophy

### Validate rather than repair

Quality Validation’s authority is judgement.

If artwork is unfit, the correct act is to deny or condition readiness and leave evidence explicit — not to silently reshape the artwork while pretending only validation occurred.

Repair remains owned by Geometry Refinement (or intentional structural/planning re-entry) under Artwork Authoring.

### Publish only trusted artwork

Publication is a privilege of authorship that meets Jeska’s bar.

Trusted artwork is:

- complete enough in required facets
- coherent under Region Model / Artwork Graph integrity
- paintable under current findings and quality judgement
- faithful to Artistic Intent and Artwork Plan posture
- explainably approved in the Quality Record

Mechanical stage completion alone is never enough.

### Fail closed rather than publish uncertainty

If readiness is absent, denied, or unresolved:

- Export must not present the result as finished Jeska artwork
- Drafts, diagnostics, and Studio previews may exist for authors/engineers
- Those artefacts are not substitutes for accepted Publication Readiness

Uncertainty is refusal, not soft success.

### Preserve authored artwork

Validation is a read-and-record domain against current authored truth.

It must not:

- mutate Geometry or Region Design
- invent alternate artworks for scoring
- prefer preview/line-art images over Geometry authority
- create a private “approved” fork that Export prefers over the model

### Produce deterministic publication decisions

Same current model state and configuration must yield the same:

- Quality Record meaning
- Publication Readiness decision
- high-level rationale linkage between them

Non-reviewable “approve because we need a package” behaviour is unlawful.

### Separate evaluation from approval

| Domain | Role |
|--------|------|
| Paintability Evaluation | Measures painter-facing risk; writes Paintability Findings |
| Quality Validation | Approves or withholds publication; writes Quality Record and Publication Readiness |

Evaluation informs approval. Evaluation is not approval. Approval is not repair.

---

## Validation Findings

**Validation Findings** are the structured judgement meaning produced by Quality Validation and stored in the Canonical Artwork Model — primarily as the Quality Record and Publication Readiness decision, with related graph annotations where whole-artwork or subgraph judgement is attached.

Exact encodings, score formulas, and thresholds are out of scope. Architecturally, Validation Findings are approval evidence and decision meaning — not mutations and not package bytes.

### Architectural finding concepts

Validation Findings may address concepts such as:

| Concept | Meaning |
|---------|---------|
| Publication readiness | Whether the artwork is eligible for finished publication |
| Outstanding issues | Explicit unresolved concerns blocking or conditioning readiness |
| Integrity confirmation | Region Model / Artwork Graph / facet coherence is sufficient |
| Quality confirmation | Artwork Quality Model dimensions are judged against Jeska’s bar |
| Completion confirmation | Required authored facets are present, current, and coherent for publication judgement |
| Validation outcome | Whole-artwork closure result (for example accept, refine, reject/review) |

These are architectural concerns. They are not an exhaustive metric catalogue and not a scoring system.

### Relationship to model facets

| Facet | Validation Findings role |
|-------|--------------------------|
| Quality Record | Primary durable whole-artwork judgement across quality dimensions |
| Publication Readiness | Authoritative publication decision and gate rationale |
| Graph quality annotations | Optional relational attachment of judgement to Artwork / subgraphs |
| Blocking relationships | Explicit readiness-negative meaning when publication is denied |

### Publication Decision (conceptual outcomes)

| Outcome | Meaning |
|---------|---------|
| Accept | Current authored artwork may proceed to Export as finished Jeska artwork |
| Refine | Authorship is not yet publication-ready; owning domains may improve under controlled loops |
| Reject / Review | Authorship fails the bar or is irreducible under current constraints; do not publish as finished |

Exact naming may vary. Architecturally, absence of accepted readiness is fail-closed.

### What Validation Findings are not

| Misconception | Clarification |
|---------------|---------------|
| A geometry patch | Findings do not mutate Geometry |
| Paintability Findings | Those are contributing evidence owned by Paintability Evaluation |
| Package contents | Export projects after readiness; validation does not package |
| A vanity score | Judgement covers a set of concerns; it must not hide unfair geometry behind one number |
| Studio convenience override | Human overrides still require validation through this authority |
| Painting Engine permission | Runtime systems never grant publication readiness |

---

## Relationship to Existing Architecture

### Paintability Evaluation

| Paintability Evaluation | Quality Validation |
|-------------------------|--------------------|
| Owns painter-facing evidence | Owns whole-artwork approval |
| Writes Paintability Findings | Reads current Paintability Findings |
| Does not decide readiness | Writes Publication Readiness |
| May indicate unresolved hostility | May accept, demand refine, or reject/review |

Paintability Findings are necessary contributing evidence. They are not sufficient alone as Publication Readiness.

### Artwork Quality Model

`Documentation/ARTWORK_QUALITY_MODEL.md` defines what quality means.

Quality Validation is the primary final assessor against that model:

- judges dimensions as a set
- records explainable compromises where lawful
- does not redefine Freehand First
- does not collapse judgement into a vanity metric that hides unfair geometry

### Region Model

Quality Validation confirms Region Model integrity as part of publication judgement:

- Paintable Regions exist as coherent authored units
- identity, relationships, and publication-relevant meaning are consistent
- geometry authority aligns with region authorship
- findings referring to regions are current or explicitly handled as stale/invalid

Validation does not redefine what a region is and does not reconstruct regions.

### Artwork Graph

Quality Validation attaches whole-artwork evaluative closure to the same graph it judges:

- quality annotations on Artwork and relevant subgraphs
- publication readiness state on the Artwork
- explicit blocking relationships when readiness is denied

It must not invent a shadow topology or approve a private packaging graph.

### Artwork Authoring

Quality Validation operates under the Artwork Authoring execution domain and Authoring Contract.

Within controlled loops:

1. Validation records Quality Record and readiness
2. “Refine” outcomes request further owned mutation/evaluation
3. Intent and plan remain binding
4. Stop conditions exist
5. Loops never escape into the Painting Engine
6. Validation itself still does not mutate authored structure

### Export / Export Preparation

Export (including any Export Preparation checks) consumes accepted Publication Readiness as the authoritative gate.

| Quality Validation | Export / Export Preparation |
|--------------------|-----------------------------|
| Decides whether finished publication is allowed | Projects validated authorship into `.jeska` |
| Writes readiness and Quality Record | Must not invent readiness or missing authorship |
| Fail-closes unfinished work | Fail-closes packaging without accepted readiness |
| Does not write package bytes | Owns package projection under `EXPORT_FORMAT.md` |

Validation Findings are the authoritative input that Export Preparation requires before treating authorship as finished publication material.

### Canonical Artwork Model

Primary write targets:

| Facet | Role |
|-------|------|
| Quality Record | Whole-artwork quality judgement |
| Publication Readiness | Authoritative publication decision |

---

## Inputs and Outputs

### Reads

| Input | Source | Purpose |
|-------|--------|---------|
| Artistic Intent | Artistic Interpretation | Fidelity-to-intent judgement context |
| Artwork Plan | Artwork Planning | Plan fulfilment and posture context |
| Palette Design | Planning + Construction realisation | Colour-identity coherence |
| Region Design | Construction (+ lawful refinement) | Region Model integrity |
| Current Geometry | Construction / Geometry Refinement | Geometry / boundary quality judgement |
| Paintability Findings | Paintability Evaluation | Painter-facing contributing evidence |
| Label Plan | Label Planning | Number placement quality / guidance coherence |
| Artwork Graph | Shared authored truth | Relational integrity and localised judgement |
| Artwork Quality Model | Quality architecture | Dimensional bar and trade-off meaning |
| Authoring configuration | Run configuration | Deterministic validation posture |

### Validates

| Target | Meaning |
|--------|---------|
| Authoring completion | Completeness |
| Model / graph integrity | Coherence |
| Plan and intent fulfilment | Faithfulness |
| Painter-facing quality | Paintability and related fairness/readability concerns |
| Whole-artwork Jeska bar | Multi-dimension quality closure |
| Publication eligibility | Whether Export may publish finished artwork |

### Evidence it consumes

| Evidence | Role |
|----------|------|
| Paintability Findings | Contributing painter-facing risk evidence |
| Current authored facets | Structure/geometry/labels/plan/intent under judgement |
| Graph relationships and annotations | Integrity and locality context |
| Prior diagnostic history (if any) | Audit only; never a second export truth |

### Decision it produces

| Output | Meaning |
|--------|---------|
| Quality Record | Deterministic whole-artwork Validation Findings / judgement |
| Publication Readiness | Accept / refine / reject-review (or equivalent fail-closed decision) |
| Gate rationale | Explainable linkage from judgement to readiness |
| Graph quality / blocking annotations | Relational expression of closure where useful |

### Deliberately does not modify

| Forbidden write target | Reason |
|------------------------|--------|
| Geometry | Owned by Construction initially; Refinement thereafter |
| Region Design / topology | Owned by Construction; lawful updates by Refinement |
| Artistic Intent | Owned by Artistic Interpretation |
| Artwork Plan | Owned by Artwork Planning |
| Visual Evidence / Source Identity | Owned by observation / Import |
| Paintability Findings (as author) | Owned by Paintability Evaluation |
| Label Plan | Owned by Label Planning |
| Package bytes / export artefacts | Owned by Export |
| Painting Engine runtime behaviour | Outside generation |
| Consumer save / progress data | Jeska application |

---

## Lifecycle

Quality Validation occupies the **Validated** movement in Artwork Authoring and is the gate before publication.

```
Planned
    ↓
Constructed
    ↓
Evaluated                 ← Paintability Evaluation
    ↓
Refined                   ← Geometry Refinement
    ↓
Labelled                  ← Label Planning
    ↓
Validated                 ← Quality Validation (Quality Record + Publication Decision)
    ↓
Publication-prepared / Published  ← Export only if readiness accepts
```

### How Validation Findings become authoritative for Export Preparation

1. Authoring subsystems enrich the Canonical Artwork Model to a publication-candidate state.
2. Quality Validation consumes current evidence (including Paintability Findings) and writes the Quality Record.
3. Quality Validation writes Publication Readiness as the authoritative publication decision.
4. Export / Export Preparation reads accepted readiness as a hard precondition for finished publication.
5. If readiness is absent, refine, or reject/review, Export must not publish finished artwork.
6. Any later structural/geometry change invalidates dependent validation currency until Quality Validation re-runs against the new current state.

### Controlled refinement after validation

When the decision is refine:

1. Outstanding issues remain explicit in Validation Findings / readiness rationale
2. Owning mutation domains may act under Artwork Authoring
3. Paintability Evaluation refreshes evidence as needed
4. Quality Validation re-judges current authorship
5. Loops remain bounded and deterministic
6. The Painting Engine remains outside the loop

### Lifecycle completeness

The Validated stage is complete only when:

- Quality Record is present for the current authored state
- Publication Readiness decision is present and unambiguous
- Dependent evidence used for judgement was current (or explicitly handled)

Skipping Quality Validation is not an optimisation strategy.

---

## Ownership

### What Quality Validation owns

- The Quality Record facet
- The Publication Readiness decision (architectural publication authority)
- Whole-artwork Validation Findings and related graph closure annotations
- Deterministic publication decisions for the same current model state and configuration
- Fail-closed gating meaning that Export must honour
- The separation between contributing evaluation evidence and final approval

### What it contributes

- An authoritative answer to whether authored artwork may be published
- Auditable quality judgement for Studio review and regression
- Protection against publishing merely because generation completed
- Clear refine/reject outcomes that keep controlled loops honest
- Premium-quality assurance before painters ever see the package

### What it guarantees

See [Guarantees](#guarantees).

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Artwork Quality Model definition | `ARTWORK_QUALITY_MODEL.md` |
| Paintability Findings contents | Paintability Evaluation |
| Region creation | Region Construction |
| Geometry mutation | Geometry Refinement |
| Artwork Plan / Artistic Intent | Artwork Planning / Artistic Interpretation |
| Label placement | Label Planning |
| Package format / projection | Export / `EXPORT_FORMAT.md` |
| Painting behaviour | Painting Engine / Jeska app |
| Artwork Authoring execution philosophy | Artwork Authoring |

---

## Guarantees

Quality Validation guarantees:

1. **Publication authority** — Finished publication requires accepted Publication Readiness from this subsystem.
2. **Non-mutation** — Validation records judgement; it does not modify authored geometry, regions, intent, or plan.
3. **Fail-closed readiness** — Absence of accepted readiness is refusal to publish finished artwork.
4. **Multi-dimension judgement** — Quality Record evaluates a set of concerns; it does not hide unfair geometry behind one vanity metric.
5. **Evidence-informed approval** — Current Paintability Findings and other required model evidence inform the decision.
6. **Determinism** — Same current model state and configuration produce the same Validation Findings and readiness decision.
7. **Explainability** — Decisions remain auditable through Quality Record / readiness rationale in the model.
8. **Plan and intent respect** — Validation confirms fulfilment/fidelity rather than inventing a new blueprint or interpretation.
9. **Integrity confirmation** — Publication acceptance implies required publication-relevant authorship is present and coherent.
10. **Loop honesty** — Refine/reject outcomes leave unresolved concerns explicit for owned follow-up.
11. **Painting Engine independence** — Validation never depends on runtime compensation.
12. **Extensible stability** — Richer validation may be added without changing this publication-authority role.

---

## Extension Philosophy

Future validation capabilities will evolve.

The subsystem should allow richer validation while preserving its architectural role as the publication authority.

### Stable role under evolution

No matter how validation methods change, Quality Validation remains:

> the non-mutating publication authority that judges current authored artwork against the Artwork Quality Model and records the Quality Record and Publication Readiness decision Export must obey.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| New quality dimensions | Extend Quality Record under Artwork Quality Model; still owned here for final assessment |
| Richer outstanding-issue taxonomies | Deepen Validation Findings without mutating artwork |
| Collection/difficulty-conditioned bars | Via plan/configuration posture; same readiness ownership |
| Studio explanation surfaces | Inspect Quality Record / readiness; do not bypass the gate |
| Regression suites against Quality Records | Consume persisted judgement; do not invent parallel approval |
| Stronger integrity checks | Confirm model/graph coherence under the same fail-closed role |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Validation” that repairs geometry | Steals refinement |
| Studio publish override that skips readiness | Breaks publication authority |
| Export inventing readiness during packaging | Steals validation |
| Private score pipelines with no Quality Record | Breaks auditable approval |
| Non-deterministic approve-until-shipped behaviour | Breaks reproducibility |
| Painting Engine compensation as publication substitute | Violates generation/painting boundary |
| Collapsing Paintability Evaluation into readiness alone | Erases whole-artwork multi-dimension judgement |

### Configuration vs architecture

Validation posture may vary with difficulty/collection configuration already expressed in the plan and run posture.

Architecture must not vary per convenience. New checks extend Quality Validation under this role; they do not create parallel approval channels preferred over Publication Readiness.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Numerical scoring formulas or weights
- Threshold tables or pass/fail equations
- Validation heuristics or algorithms
- Geometry repair methods
- Package encoding details
- Swift types, classes, actors, or orchestration APIs
- UI for validation review beyond ownership expectations
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format
- Replacement of Paintability Evaluation or Export

Those belong to later measurement, packaging, and implementation milestones after this architecture is accepted.

---

## Architectural Rules

1. **Quality Validation is the architectural publication authority for finished Jeska artwork.**
2. **Validation judges; it does not repair, redesign, reinterpret, re-plan, label, or export.**
3. **Finished Export requires accepted Publication Readiness; absence fails closed.**
4. **The Quality Record is first-class Canonical Artwork Model judgement data.**
5. **Paintability Findings inform validation; they do not replace whole-artwork approval.**
6. **Validation decisions are deterministic for the same current model state and configuration.**
7. **Judgement covers a set of quality concerns; vanity metrics must not hide unfair geometry.**
8. **Drafts and diagnostics are not substitutes for accepted readiness.**
9. **Controlled refine loops remain owned, bounded, and intent/plan-constrained under Artwork Authoring.**
10. **There is no shadow approved artwork — Export reads the validated current model only.**
11. **Quality Validation remains completely independent from the Painting Engine.**
12. **Future validation capabilities extend this role; they do not bypass it.**

If a proposed change violates these rules, redesign the change — do not let completion, packaging convenience, or runtime compensation become publication authority.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle; premium authorship over mechanical completion.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Quality Validation domain summary defers to this document for role definition.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Region integrity validation confirms before publication.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Creates authored structure validation judges.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — May improve geometry when readiness demands refine; does not own approval.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Supplies painter-facing evidence validation consumes.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Hosts Quality Record and Publication Readiness.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Relational structure receiving quality/readiness closure annotations.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Defines the quality bar Quality Validation judges against.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Execution domain and controlled-loop discipline under which validation runs.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Artwork Plan fulfilment validation confirms.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Authoritative Annotation & Label Planning architecture (Milestone E3.17); creates Label Plan / Annotation Layer validation judges.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Authoritative Publication & Export architecture (Milestone E3.18); publishes only after accepted readiness.
- `Documentation/EXPORT_FORMAT.md` — Shared package format contract projected only after accepted readiness.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for failed validation.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
