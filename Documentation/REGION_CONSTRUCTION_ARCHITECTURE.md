# Generation Engine 3 – Region Construction Architecture

**Milestone:** E3.13  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Region Construction  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Region Construction Exists](#why-region-construction-exists)
4. [Guiding Principles](#guiding-principles)
5. [Place in the Generation Pipeline](#place-in-the-generation-pipeline)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Construction Philosophy](#construction-philosophy)
9. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
10. [Inputs and Outputs](#inputs-and-outputs)
11. [Construction Outcomes](#construction-outcomes)
12. [Lifecycle](#lifecycle)
13. [Ownership](#ownership)
14. [Guarantees](#guarantees)
15. [Extension Philosophy](#extension-philosophy)
16. [Non-Goals for This Document](#non-goals-for-this-document)
17. [Architectural Rules](#architectural-rules)
18. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Region Construction** for Generation Engine 3.

It defines how the engine creates Paintable Regions as the first authored representation of the final paint-by-number artwork.

Artwork Planning defines what should be created.  
Artwork Authoring realises that plan as Artwork Representation.

Region Construction is responsible for creating the first faithful Paintable Regions that embody that representation.

Its goal is to author high-quality paintable regions from the outset rather than relying on downstream systems to repair poor initial geometry.

Construction should think like an artist making the first confident sketch of a painting.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms or construction techniques
- Region-growing, segmentation, merge, or split procedures
- Concrete encodings, memory layouts, or persistence schemas

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/REGION_MODEL_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`

---

## Definition

**Region Construction** is the Generation Engine 3 authoring subsystem that realises the Artwork Representation as the first set of Paintable Regions — including region identity, initial topology and boundary participation, initial geometry, and realised palette assignments — inside the Canonical Artwork Model and Artwork Graph.

It answers:

> What paintable regions and relationships realise the current Artwork Representation as the first structural artwork?

It does **not** answer:

> What should the artwork mean artistically?
> What is the generation blueprint?
> How should constructed geometry later be refined for fairness?
> Are the regions publication-ready?

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Observation | What is present? | Scene Understanding / Visual Analysis |
| Artistic interpretation | What matters artistically? | Artistic Interpretation |
| Artwork planning | What will be created? | Artwork Planning |
| Artwork authoring | How should the validated Artwork Plan be realised? | Artwork Authoring |
| **Region construction** | **What paintable units first realise that representation?** | **Region Construction** |
| Geometry refinement | How is painter-facing form improved later? | Geometry Refinement |
| Paintability evaluation | Are regions fair and enjoyable to paint? | Paintability Evaluation |
| Publication | How is validated authorship projected? | Export |

Region Construction creates regions.

It does not refine them.  
It does not optimise them.  
It does not validate them.

Those responsibilities belong to later subsystems.

---

## Why Region Construction Exists

A plan without disciplined construction collapses into either:

- mechanical segmentation pretending to be authorship, or
- unfinished sketches that force every later subsystem to repair the page

| Failure without Region Construction | Consequence |
|-------------------------------------|-------------|
| Domains invent private region sets | Competing authored truths |
| Construction is deferred to refinement | Downstream systems become repair engines |
| Segmentation residue becomes “regions” | Artist-first authorship collapses |
| Topology appears only after evaluation | Findings judge structure that was never authored |
| Palette assignments drift from plan | Colour identity becomes accidental |
| Export invents painter-facing units | Publication creates authorship |

Region Construction exists so the engine produces a **stable, plan-faithful, painter-facing foundation** early — a confident first sketch that later stages may enrich without replacing original authoring intent.

---

## Guiding Principles

Region Construction should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same Artwork Plan, Artistic Intent, supporting model state, and configuration produce the same constructed region set |
| Author rather than segment | Create intentional Paintable Regions; do not elevate image partitions to authorship |
| Produce paintable regions | Initial geometry should be painter-facing from the outset, not hostile residue awaiting rescue |
| Preserve artistic intent | Construction remains constrained by Artistic Findings / Intent |
| Respect the Artwork Plan | The plan is a binding contract, not optional advice |
| Minimise downstream correction | Prefer strong initial authorship over hoping refinement will invent quality later |
| Produce stable foundations | Region identity, topology, boundaries, and palette realisation must be coherent enough for later stages |
| Remain independent from the Painting Engine | Construction completes in generation; painting consumes published packages only |
| Fail closed | Incomplete or plan-violating construction must not pretend to be a successful Constructed stage |
| Follow Artwork Representation | Construction realises Artwork Authoring output; it does not replace authoring, planning, or reinterpretation |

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
Artwork Authoring → Artwork Representation
    ↓
Region Construction     ← first structural authorship
    ↓
Geometry Refinement / Paintability Evaluation / …
```

### Architectural role

| Layer | Role relative to Region Construction |
|-------|--------------------------------------|
| Artwork Planning | Supplies the binding blueprint lineage construction must respect |
| Artwork Authoring | Supplies Artwork Representation construction must realise as Paintable Regions |
| Region Model | Defines what a Paintable Region is |
| Region Construction | Creates the first region-bearing authored structure |
| Later domains | Enrich, refine, judge, guide, validate, or publish constructed regions |
| Canonical Artwork Model / Artwork Graph | Hold the one evolving authored truth construction writes into |

### Standard ownership chain

Region Construction sits in the **Author** stage of:

> Observe → Interpret → Plan → **Author** → Validate → Publish

It does not re-observe, re-interpret, or re-plan as a substitute for upstream domains.

---

## Responsibilities

Region Construction owns **initial structural authorship** of Paintable Regions.

### Core responsibilities

1. **Construct initial Paintable Regions**  
   Mint region identities and create the first authored region set under the Region Model.

2. **Follow the Artwork Plan**  
   Realise planned budgets, grouping targets, difficulty/fairness posture, and generation constraints as structural authorship.

3. **Respect Artistic Findings / Intent**  
   Preserve emphasis, preservation, and de-emphasis posture while constructing.

4. **Preserve planning intent**  
   Refuse local improvisation that silently substitutes a new blueprint.

5. **Produce coherent initial geometry**  
   Author provisional painter-facing geometry suitable as the starting geometric truth for later refinement.

6. **Produce deterministic authored regions**  
   Ensure reproducible construction outcomes for the same plan, intent, supporting state, and configuration.

7. **Initialise region relationships**  
   Establish initial adjacency, hierarchy/grouping, layer membership where authored, and boundary participation in the Artwork Graph.

8. **Realise palette assignments**  
   Complete Palette Design realisation for constructed regions consistently with plan-level palette strategy.

9. **Leave a coherent Constructed stage**  
   Hand later subsystems a singular, plan-faithful region foundation rather than anonymous fragments.

10. **Support local structural coherence**  
    Ensure constructed Region Design, initial Geometry, topology/boundary meaning, and palette realisation are internally coherent enough to proceed.

### Region Topology concern

**Region topology is a structural concern owned primarily by Region Construction**, not a separate top-level peer domain.

During construction, Region Construction initialises topological relationships (adjacency, hierarchy, grouping, boundary ownership participation) as part of creating Paintable Regions.

Later, Geometry Refinement may lawfully update topology only when shape-driven structural change is required under intent/plan constraints.

A future milestone may specialise topology policy documentation. Unless such a milestone proves necessity, topology remains a concern within construction and lawful refinement — not an independent foundational subsystem.

---

## Non-Responsibilities

Region Construction must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Refine geometry after the Constructed foundation is established | Geometry Refinement |
| Merge or split completed regions as optimisation / repair policy | Geometry Refinement (and controlled structural re-entry under Artwork Authoring) |
| Evaluate paintability | Paintability Evaluation |
| Place labels / number guidance | Label Planning |
| Validate publication quality or readiness | Quality Validation / Export gate |
| Export artwork | Export |
| Create or replace the Artwork Plan | Artwork Planning |
| Re-interpret artistic meaning | Artistic Interpretation |
| Rewrite visual evidence or re-admit sources | Scene Understanding / Visual Analysis / Import |
| Rely on Painting Engine compensation | Nobody — fix generation |
| Invent regions at packaging time | Nobody — construction owns creation |

Region Construction creates the first faithful implementation. Later subsystems enrich and judge it; they must not become a substitute construction engine because the first sketch was careless.

---

## Construction Philosophy

Region Construction is creative execution of a plan, not image segmentation.

### Author regions rather than discover them

Construction does not “find” regions hiding in pixels and promote them to truth.

It authors Paintable Regions that a paint-by-number designer would choose to draw.

Observational evidence and analysis entities may inform construction. They do not mandate over-segmentation or automatic region emission.

### Create paintable geometry instead of segmented geometry

Initial geometry should already be painter-facing:

- intentional forms
- coherent boundaries
- readable units under the plan

Segmentation residue, hostile micro-shapes, and anonymous fragments are construction failures — not acceptable “raw material” that refinement is obligated to launder into quality.

### Preserve artistic intent

Construction realises what Interpretation and Planning decided matters.

It may consult scene evidence for support. It may not abandon emphasis/preservation posture for local geometric convenience.

### Produce stable foundations for later refinement

Construction’s success is measured by the quality and stability of the foundation it leaves:

- stable identities
- coherent topology
- provisional but intentional geometry
- realised palette assignments
- plan fidelity

Refinement should improve form. It should not be forced to invent authorship that construction failed to provide.

### Minimise corrective work downstream

The architectural preference is:

> construct well → refine carefully → evaluate honestly

not:

> construct carelessly → repair endlessly → export hopefully

Downstream correction remains lawful under ownership rules. Dependence on correction as the primary path to quality is an architectural failure of construction philosophy.

### Treat construction as creative execution

Region Construction behaves like an artist making the first confident sketch:

- guided by the plan
- respectful of artistic intent
- decisive enough to establish structure
- humble enough not to claim final polish

It is the beginning of authored artwork, not the end of processing.

---

## Relationship to Existing Architecture

### Region Model

`Documentation/REGION_MODEL_ARCHITECTURE.md` defines what a Paintable Region is.

Region Construction is the primary subsystem that **creates** entities conforming to that model.

| Region Model concern | Construction role |
|----------------------|-------------------|
| Region identity | Mints and establishes stable identities for the run |
| Region contents | Writes initial geometry, topology/boundary participation, palette assignment, construction state, planning-constraint linkage, and artistic-significance traceability as appropriate |
| Region relationships | Initialises graph relationships among regions and boundaries |
| Region lifecycle | Moves planned authorship into the Constructed stage |

Construction must not invent a private region definition that diverges from the Region Model.

### Artwork Plan

The Artwork Plan is the binding blueprint.

| Relationship | Meaning |
|--------------|---------|
| Reads | Budgets, grouping targets, difficulty/fairness posture, palette strategy, generation constraints |
| Obeys | Construction realises the plan rather than improvising a substitute |
| Does not rewrite | Plan mutation requires intentional re-planning under orchestration |
| Fail-closed | Incomplete/incoherent plans do not authorise pretended successful construction |

### Artwork Graph

Region Construction creates the structural heart of the Artwork Graph:

- Region nodes
- Layer membership where authored
- Parent–child hierarchy and object grouping
- Adjacency relationships
- Boundary nodes and boundary ownership participation
- Realised palette assignment relationships
- Traceability links from analysis/intent/plan where useful

It must enrich the one current graph. It must not fork a competing construction graph.

### Canonical Artwork Model

Region Construction writes owned facets of the Canonical Artwork Model:

| Facet | Construction contribution |
|-------|---------------------------|
| Region Design | Primary write — authored region set and structural relationships |
| Geometry | Initial / provisional geometric authority |
| Palette Design | Realisation stage of colour assignments under plan strategy |

It builds upon Source Identity, Scene Understanding, Artistic Intent, and Artwork Plan. It does not overwrite those upstream facets for convenience.

### Artwork Quality Model

Construction does not score finished artwork.

It does construct toward planned quality posture:

- paintable initial forms
- readable units
- balance-aware realisation of region budgets
- fidelity to artistic intent under the plan

Quality Validation later judges the result. Construction’s obligation is to minimise foreseeable hostility and chaos at the foundation stage, not to emit Quality Record contents.

### Artwork Authoring

Region Construction consumes Artwork Representation produced by Artwork Authoring.

| Artwork Authoring | Region Construction |
|-------------------|---------------------|
| Owns Artwork Representation / Authoring Decisions | Owns initial Paintable Region realisation of that representation |
| Realises the Artwork Plan as authored representation | Produces the Constructed foundation later stages enrich |
| Forbids silent plan rewrite | Must not replace Artwork Representation or Artwork Plan while constructing |

Construction is the first structural domain after Artwork Representation. It is not a replacement for Artwork Authoring itself.

---

## Inputs and Outputs

### Reads

| Input | Source | Purpose |
|-------|--------|---------|
| Artwork Representation | Artwork Authoring | Primary authored execution input construction realises as regions |
| Artwork Plan | Artwork Planning | Binding blueprint lineage construction must respect |
| Supporting observational context | Scene Understanding / Visual Evidence | Evidence construction may consult without rewriting |
| Palette Design (strategy) | Artwork Planning | Colour economy / numbering posture to realise |
| Authoring configuration | Run configuration | Deterministic construction posture |
| Current Canonical Artwork Model / Artwork Graph | Shared authored truth | Write surface and upstream facet context |
| Region Model contracts | Region Model architecture | Shared definition of Paintable Region |
| Artwork Quality Model | Quality architecture | Planned quality posture construction should honour |

### Creates

| Outcome | Meaning |
|---------|---------|
| Paintable Region identities | First authored region set for the run |
| Region Design facet (initial) | Authored regions and structural relationships |
| Initial Geometry facet | Provisional painter-facing geometric authority |
| Initial topology / boundary participation | Adjacency, hierarchy/grouping, boundary ownership relationships |
| Realised palette assignments | Region-to-palette identity relationships consistent with plan strategy |
| Traceability links | Connections from constructed regions to intent/plan/analysis anchors where useful |
| Construction state for regions | Architectural readiness of the Constructed foundation |

### Enriches

| Target | Enrichment |
|--------|------------|
| Artwork Graph | Creates structural heart: regions, boundaries, assignments, groupings |
| Palette Design | Completes realisation stage under existing strategy |
| Canonical Artwork Model Constructed-stage completeness | Accumulates region-bearing authorship required to leave Planned |

### Deliberately does not modify

| Forbidden write target | Reason |
|------------------------|--------|
| Source Identity | Owned by Import |
| Scene Understanding / Visual Evidence observational content | Owned by observation stack |
| Artistic Intent / Findings | Owned by Artistic Interpretation |
| Artwork Plan | Owned by Artwork Planning |
| Paintability Findings | Owned by Paintability Evaluation |
| Label Plan | Owned by Label Planning |
| Quality Record / Publication Readiness | Owned by Quality Validation / Export gate |
| Refined geometry as a construction substitute for later refinement ownership | Geometry Refinement owns refinement thereafter |
| Painting Engine runtime state | Outside generation |
| Consumer save / progress data | Jeska application |

---

## Construction Outcomes

A successful construction stage produces a coherent Constructed foundation ready for later authoring — not a finished published artwork.

### Success criteria (architectural)

| Outcome | Meaning |
|---------|---------|
| Planned areas represented | Plan targets that require structural realisation are represented as authored regions/groups, not ignored |
| Initial topology established | Adjacency, hierarchy/grouping, and related structural relationships exist in the Artwork Graph |
| Initial boundaries authored | Boundary participation/ownership meaning exists for constructed regions |
| Initial ownership established | Region identities, palette assignments, and model/graph ownership are unambiguous |
| Plan fidelity retained | Constructed structure remains explainable as realisation of the Artwork Plan and Artistic Intent |
| Painter-facing foundation | Initial geometry is intentional enough that later stages refine rather than invent authorship |
| Deterministic closure | Same inputs/configuration yield the same constructed outcomes |
| Ready for later stages | Region Topology currency (as construction concern), Geometry Refinement, and Paintability Evaluation can proceed on one shared region truth |

### What success is not

Successful construction is **not**:

- Final paintability acceptance
- Final refined geometry
- Label placement completeness
- Publication readiness
- Pixel-perfect source reproduction
- An optimised end-state after merge/split repair policy

Those belong downstream.

### Failure posture

If the plan cannot be realised under constraints without abandoning intent or inventing a private blueprint, lawful responses are:

- fail / review
- intentional return to Planning or Interpretation under orchestration rules

Silent plan substitution or pretended Constructed success is unlawful.

---

## Lifecycle

Region Construction occupies the **Planned → Constructed** movement in Artwork Authoring.

```
Planned
    ↓
Constructed          ← Region Construction completes this transition
    ↓
Refined              ← Geometry Refinement (+ lawful topology updates)
    ↓
Validated            ← Paintability Evaluation + Quality Validation (+ Label Planning enrichment)
    ↓
Published            ← Export projects validated authorship
```

### What construction establishes

At Constructed:

- Paintable Regions exist as first-class authored entities
- Initial geometry is current (provisional)
- Topology and boundaries are initialised
- Palette assignments are realised
- Authoring intent from plan/interpretation remains binding on the region set

### How later subsystems enrich without replacing intent

| Later subsystem | May do | Must not do |
|-----------------|--------|-------------|
| Geometry Refinement | Improve form; lawfully update topology when required | Reinterpret artistic purpose; replace the plan |
| Paintability Evaluation | Attach findings and candidates | Silently rebuild the region set |
| Label Planning | Attach guidance to existing regions | Invent regions to make labelling easier |
| Quality Validation | Judge and gate | Quietly “fix” construction to force readiness |
| Export | Project validated current meaning | Create authoritative regions during packaging |

Later enrichment updates current facets under ownership. It does not restart authorship by discarding the constructed foundation’s intent.

### Controlled structural re-entry

When evaluation or validation justifies limited return to structural authorship:

1. Findings/candidates remain explicit
2. Intent and plan continue to constrain lawful change
3. Re-entry is orchestrated under Artwork Authoring — not casual local taste
4. Dependent evaluative/label meaning is refreshed by owners after structural change
5. The Painting Engine remains outside the loop

Even under re-entry, Region Construction (or its owned structural authority) remains the creator of region identity meaning. Downstream systems do not become shadow constructors.

---

## Ownership

### What Region Construction owns

- Creation of Paintable Regions conforming to the Region Model
- Initial Region Design authorship
- Initial Geometry authorship (provisional)
- Initialisation of region topology and boundary participation
- Realisation of palette assignments under plan strategy
- Local structural coherence of the Constructed foundation
- Deterministic construction outcomes for the same inputs and configuration
- Plan-faithful structural realisation under Artwork Authoring

### What it contributes

- The first authored representation of the final artwork as Paintable Regions
- A stable identity and relationship foundation for refinement, evaluation, labelling, and export
- Realised colour identity attached to constructed regions
- Reduced dependence on downstream repair as a substitute for authorship
- A clear Constructed-stage handoff inside the Canonical Artwork Model / Artwork Graph

### What it guarantees

See [Guarantees](#guarantees).

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Region Model definition | `REGION_MODEL_ARCHITECTURE.md` |
| Artwork Plan creation | Artwork Planning |
| Artistic Intent / Findings | Artistic Interpretation |
| Visual evidence | Scene Understanding / Visual Analysis |
| Geometry refinement | Geometry Refinement |
| Paintability judgement contents | Paintability Evaluation |
| Label placement | Label Planning |
| Whole-artwork quality record / readiness | Quality Validation |
| Package format / projection | `EXPORT_FORMAT.md` / Export |
| Painting behaviour | Painting Engine / Jeska app |
| Artwork Authoring execution philosophy | Artwork Authoring |

---

## Guarantees

Region Construction guarantees:

1. **Plan realisation** — Constructed regions realise the current Artwork Plan rather than a private substitute.
2. **Intent preservation** — Construction remains constrained by Artistic Intent / Findings.
3. **Region Model conformance** — Created entities obey the shared Paintable Region definition.
4. **Singular authored truth** — Construction writes one Canonical Artwork Model / Artwork Graph foundation.
5. **Initial structural completeness** — Identities, initial topology/boundaries, initial geometry, and palette realisation are present and coherent for the Constructed stage.
6. **Determinism** — Same plan, intent, supporting state, and configuration produce the same construction outcomes.
7. **Painter-facing foundation** — Initial geometry is authored for painting, not elevated segmentation residue.
8. **Downstream readiness** — Later refinement/evaluation/labelling can proceed without inventing missing region authorship.
9. **Ownership discipline** — Construction does not steal refinement, evaluation, labelling, validation, or export responsibilities.
10. **Painting Engine independence** — Construction never relies on runtime compensation.
11. **Fail-closed honesty** — Incomplete or unlawful construction does not pretend Constructed success.
12. **Extensible stability** — Construction techniques may evolve behind this stable architectural role.

---

## Extension Philosophy

Future construction techniques will evolve.

The architectural role of Region Construction should remain stable while allowing improved authoring methods to be introduced over time.

### Stable role under evolution

No matter how construction methods change, Region Construction remains:

> the subsystem that creates the first plan-faithful Paintable Region foundation — identities, initial topology/boundaries, initial geometry, and realised palette assignments — under the Region Model and Artwork Authoring contract.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Improved construction methods | Replace techniques behind the same contracts and outcomes |
| Richer topology policies | Under construction’s topology concern; still plan-aligned |
| Collection-specific construction postures | Via plan/configuration already captured upstream; same ownership |
| Studio-assisted construction edits | Write through Region Construction ownership; re-validate later |
| Better initial boundary authorship | Improve Constructed foundation quality; do not move refinement ownership backward as a permanent substitute |
| Traceability enrichment | Deepen links to intent/plan/analysis without creating a second region truth |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Construction” that is only raw segmentation | Violates author-rather-than-segment philosophy |
| Construction that emits final refined geometry as a way to absorb Geometry Refinement | Steals refinement ownership |
| Optimisation merge/split loops inside construction pretending to be evaluation | Steals paintability/refinement responsibilities |
| Private region objects preferred by Export | Forks authored truth |
| Non-deterministic creative construction | Breaks reproducibility |
| Painting Engine completion of unfinished construction | Violates generation/painting boundary |
| Construction that rewrites the Artwork Plan locally | Steals planning |

### Configuration vs architecture

Difficulty posture, collection style, and construction strategy may vary with configuration already expressed in the plan and run posture.

Architecture must not vary per technique convenience. New methods extend Region Construction under this role; they do not create parallel construction pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Region-growing, segmentation, or other construction algorithms
- Merge/split scoring or optimisation heuristics
- Geometry encodings or boundary representations
- Paintability metric formulas
- Label placement methods
- Swift types, classes, actors, or orchestration APIs
- Threshold tables for region budgets
- UI for construction inspection
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format

Those belong to later implementation milestones after this architecture is accepted.

---

## Architectural Rules

1. **Region Construction creates Paintable Regions; it does not refine, optimise, or validate them.**
2. **Construction realises the Artwork Plan and preserves Artistic Intent.**
3. **Construction authors painter-facing regions; it does not elevate segmentation residue to authorship.**
4. **Created regions conform to the shared Region Model.**
5. **Construction writes Region Design, initial Geometry, topology/boundary initialisation, and palette realisation into one Canonical Artwork Model / Artwork Graph.**
6. **Region topology is a structural concern owned primarily by Region Construction, with lawful later updates by Geometry Refinement — not a separate top-level domain by default.**
7. **Deterministic plan + intent + configuration must yield deterministic construction outcomes.**
8. **Construction must minimise foreseeable downstream repair by producing a strong foundation.**
9. **Later subsystems enrich constructed regions; they must not replace original authoring intent.**
10. **Region Construction remains completely independent from the Painting Engine.**
11. **Incomplete or plan-violating construction fail-closes; it does not pretend success.**
12. **Future techniques extend this role; they do not bypass it or fork parallel region pipelines.**

If a proposed change violates these rules, redesign the change — do not let construction become segmentation, refinement, or reinterpretation.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle; paintable authorship over mechanical segmentation.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Region Construction domain summary defers to this document for role definition.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model; defines the Paintable Region entities construction creates.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Hosts Region Design, Geometry, and Palette Design realisation written by construction.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Relational structure whose structural heart construction creates.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality posture construction should honour without emitting final quality judgement.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Artwork Plan that construction realises.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Execution domain and Authoring Contract under which construction operates.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Authoritative Geometry Refinement architecture (Milestone E3.14); improves constructed geometry without replacing construction.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Authoritative Paintability Evaluation architecture (Milestone E3.15); measures constructed authorship without modifying it.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Authoritative Quality Validation architecture (Milestone E3.16); judges constructed authorship for publication readiness.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Authoritative Annotation & Label Planning architecture (Milestone E3.17); annotates constructed regions without modifying them.
- `Documentation/IMPORT_ARCHITECTURE.md` — Run admission/identity; Import does not construct regions.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; construction does not publish.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for construction defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
