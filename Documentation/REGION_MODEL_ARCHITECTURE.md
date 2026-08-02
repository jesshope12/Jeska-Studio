# Generation Engine 3 – Region Model Architecture

**Milestone:** E3.12  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Region Model  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Paintable Regions Are First-Class](#why-paintable-regions-are-first-class)
4. [Why Every Subsystem Shares One Region Model](#why-every-subsystem-shares-one-region-model)
5. [Place in the Canonical Artwork Model](#place-in-the-canonical-artwork-model)
6. [Participation in the Artwork Graph](#participation-in-the-artwork-graph)
7. [Centrality to Artwork Quality](#centrality-to-artwork-quality)
8. [Design Principles](#design-principles)
9. [Region Identity](#region-identity)
10. [Region Contents](#region-contents)
11. [Region Relationships](#region-relationships)
12. [Region Lifecycle](#region-lifecycle)
13. [Ownership](#ownership)
14. [Guarantees](#guarantees)
15. [Extension Philosophy](#extension-philosophy)
16. [Non-Goals for This Document](#non-goals-for-this-document)
17. [Architectural Rules](#architectural-rules)
18. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of a **Paintable Region** for Generation Engine 3.

It defines what a region *is* as an authored entity — the fundamental unit of authored artwork that every later authoring subsystem will manipulate.

This document does **not** define how regions are generated.

It defines the architectural concept that:

- Region Construction creates
- Region Topology connects
- Geometry Refinement improves
- Paintability Evaluation assesses
- Label Planning annotates
- Export serialises

All of those systems must share exactly one architectural definition of a region.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms or construction techniques
- Region-growing, segmentation, or merge/split procedures
- Concrete encodings, memory layouts, or persistence schemas

Those belong to later subsystem and implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`
- `Documentation/IMPORT_ARCHITECTURE.md`
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md`
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md`
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md`
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md`
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md`
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md`

---

## Definition

A **Paintable Region** is an authored unit of paint-by-number artwork: a deliberately designed area that a painter is expected to paint as one colour identity under the Artwork Plan.

Generation Engine 3 does not author pixels.

It authors Paintable Regions.

The **Region Model** is the shared architectural definition of that unit — its identity, contents, relationships, lifecycle, and ownership — inside the Canonical Artwork Model and Artwork Graph.

The Region Model answers:

> What is a Paintable Region, what meaning belongs to it, and how do authoring subsystems lawfully create, enrich, validate, and publish it?

It does **not** answer:

> How should regions be constructed from an image?
> Which algorithm grows, merges, or splits regions?
> What concrete type stores a region in memory?

### What a Paintable Region is not

| Misconception | Clarification |
|---------------|---------------|
| A segmentation fragment | Segmentation may inform construction; a region is authored paintability |
| A pixel cluster | Raster evidence may support decisions; the region carries durable authored meaning |
| A preview shape | Visual derivatives are not region authority |
| A Painting Engine runtime object | Painters consume published package geometry; they do not own the Region Model |
| An ephemeral working buffer | Regions persist as first-class authored entities through the Generation Run |
| An algorithm result awaiting meaning | Meaning is part of the region from construction onward |

A Paintable Region must feel as though it was intentionally designed by a professional paint-by-number artist rather than mechanically extracted from an image.

---

## Why Paintable Regions Are First-Class

Paint-by-number authorship is region authorship.

Without first-class regions:

| Failure mode | Consequence |
|--------------|-------------|
| Domains reason primarily in pixels | Artist-first decisions collapse into raster residue |
| Geometry, colour, labels, and findings drift apart | Incoherent artwork truth |
| Quality cannot localise fairness problems | Hostile shapes remain opaque |
| Export invents painter-facing units at packaging time | Publication invents authorship |
| Refinement repairs anonymous shapes | Identity and intent are lost across stages |

Regions are first-class because they are the entities painters experience:

- Each region has a colour identity
- Each region has a paintable form
- Each region participates in neighbourhood and hierarchy
- Each region may receive guidance
- Each region contributes to fairness, balance, and completion satisfaction

The Region Model exists so Generation Engine 3 can treat those entities as durable authored meaning rather than temporary segmentation leftovers.

---

## Why Every Subsystem Shares One Region Model

Every authoring subsystem must operate on the **same** Region Model because authorship decisions compound.

If Region Construction creates one kind of region, Paintability Evaluation judges another, Label Planning annotates a third, and Export projects a fourth:

- Identity diverges
- Topology and geometry disagree
- Quality judges structure that publication will not ship
- Maintainability collapses into private caches and silent repairs

### Shared-model guarantees

| Guarantee | Meaning |
|-----------|---------|
| One vocabulary | “Region” means the same authored unit everywhere |
| Stable identity | Enrichment accumulates against the same region identity |
| Progressive enrichment | Later domains deepen region meaning; they do not invent parallel region objects |
| Explainability | Findings, labels, and quality judgements point at real regions |
| Determinism | Same inputs and configuration evolve the same region set |
| Publication integrity | Export projects validated regions; it does not invent substitute units |

Local working views are allowed for computation. Persisting a second authored region truth is not.

---

## Place in the Canonical Artwork Model

Paintable Regions live inside the Canonical Artwork Model as authored truth for the Generation Run.

```
Canonical Artwork Model
 ├── Facets of authored meaning
 │    ├── Artwork Plan (constrains regions)
 │    ├── Palette Design (colour identity for regions)
 │    ├── Region Design (region set + relationships)
 │    ├── Geometry (paintable form of regions)
 │    ├── Paintability Findings (judgement about regions)
 │    ├── Label Plan (guidance for regions)
 │    └── Quality / Publication Readiness (gate on region-bearing authorship)
 └── Artwork Graph
      └── Region nodes + relationships
```

### Facet roles for regions

| Facet | Region Model role |
|-------|-------------------|
| Artwork Plan | Constrains what regions may be authored (budget, grouping, difficulty posture) |
| Palette Design | Provides colour / numbering identity that regions realise |
| Region Design | Holds the authored set of Paintable Regions and their structural relationships |
| Geometry | Carries painter-facing shape and boundary authority for regions |
| Paintability Findings | Records fairness / readability risks attached to regions and neighbourhoods |
| Label Plan | Attaches guidance placement intent to regions |
| Quality Record | Judges region-bearing authorship against the Artwork Quality Model |
| Publication Readiness | Gates whether region-bearing authorship may be projected |

### Integration rules

1. Regions are not a parallel artwork truth outside the Canonical Artwork Model.
2. Region Design and Geometry express region meaning under Canonical Artwork Model ownership laws.
3. Upstream facets (intent, plan, evidence) constrain regions; they do not replace the Region Model.
4. Downstream facets (findings, labels, quality, readiness) enrich or judge regions; they do not invent private region substitutes.
5. Diagnostic history of prior region states may exist for audit; current region meaning must remain unambiguous.

Region Design is the facet most directly identified with the Region Model. Geometry, findings, labels, and quality deepen region meaning without creating a second definition of what a region is.

---

## Participation in the Artwork Graph

In the Artwork Graph, a Paintable Region is a primary node type — the heart of relational authorship.

```
Artwork
 └── Layer / Group (where authored)
      └── Region  ← Paintable Region
           ├── shares Boundary with neighbouring Region
           ├── assigned to Palette Entry
           ├── may own / receive Label
           └── may carry Findings / Quality annotations
```

### Graph role

| Graph concept | Meaning for the Region Model |
|---------------|------------------------------|
| Region node | The Paintable Region as a relational entity |
| Boundary node | Shared or owned edge meaning between regions |
| Adjacency / hierarchy / grouping | How regions relate structurally |
| Palette assignment | Colour identity relationship |
| Label dependency | Guidance attachment to a region |
| Finding / quality annotation | Evaluative meaning hung on regions or neighbourhoods |

### Graph participation rules

1. Most authoring reasoning centres on how regions relate — not on isolated shapes.
2. Boundaries are first-class companions of regions; edge hostility is often a region-neighbourhood problem.
3. Candidate markers (merge/split/refinement) refer to existing regions; they do not silently redefine the Region Model.
4. There is one current graph-backed region set per Generation Run.
5. Export projects from validated graph-backed region meaning; it does not reconstruct regions from preview images.

The Artwork Graph organises regions relationally. The Region Model defines what those region entities *are*.

---

## Centrality to Artwork Quality

Artwork quality is judged largely through regions.

A beautiful, fair paint-by-number page is a designed set of Paintable Regions — not a high-scoring segmentation.

| Quality concern | Why regions are central |
|-----------------|-------------------------|
| Paintability | Painters fill regions freehand |
| Region readability | Painters must understand where regions begin and end |
| Region balance | Fair distribution of complexity is a region-set property |
| Boundary quality | Boundaries exist between regions |
| Geometry quality | Shapes are the forms of regions |
| Number placement | Labels attach to regions |
| Completion fairness | Completing the artwork means completing regions |
| Composition / fidelity | Regions realise artistic intent under the plan |

The Artwork Quality Model therefore evaluates region-bearing authorship. The Region Model must remain expressive enough for findings and quality records to attach explainably to regions, boundaries, groups, and neighbourhoods — without requiring domains to invent private region definitions for scoring.

Poor regions are generation defects. The Painting Engine must never compensate for them.

---

## Design Principles

The Region Model should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same inputs and configuration produce the same region identities and lawful state transitions |
| Represent paintable artwork | Regions are painter-facing authored units, not image-segmentation leftovers |
| Preserve artistic intent | Region meaning remains constrained by Artistic Intent and the Artwork Plan |
| Support future authoring techniques | Construction and refinement strategies may evolve behind stable region contracts |
| Support future quality evaluation | Findings and quality dimensions can deepen without redefining what a region is |
| Remain independent from the Painting Engine | Regions are generation authorship; painting consumes published projections only |
| Prefer enrichment over replacement | Later domains deepen region meaning under ownership; they do not silently reinvent regions |
| Keep one shared definition | No subsystem may promote a private region object to authored truth |
| Fail closed for publication | Incomplete or incoherent region state cannot be papered over at Export |
| Stay artist-first | A region should feel intentionally designed for painting enjoyment and readability |

---

## Region Identity

Region identity is an architectural concept: the durable individuality of a Paintable Region within a Generation Run.

Exact identifier encodings are deferred. Architecturally, identity must be sufficient for construction, refinement, evaluation, labelling, publication projection, tooling, and regression.

### Stable identity throughout a Generation Run

Once a region is constructed, its identity remains stable while enrichment accumulates:

- Geometry may be refined
- Topology may lawfully update
- Findings may attach and refresh
- Labels may be planned
- Quality annotations may accumulate

Those changes deepen or update the same region. They do not casually mint a new anonymous entity for every local edit.

Lawful structural change (for example an explicit merge or split performed by an owning construction/refinement domain) may retire identities and create successor identities. Such change must be explicit, owned, deterministic, and coherent with intent/plan constraints. It must not appear as silent identity churn.

### Relationship to Artwork identity

| Identity layer | Meaning |
|----------------|---------|
| Artwork identity | Stable identity of the Artwork being authored |
| Generation Run / authoring run identity | Identity of this generation attempt |
| Region identity | Identity of one Paintable Region inside that run’s Canonical Artwork Model |

Rules:

1. Every region belongs to exactly one Artwork / Generation Run model instance.
2. Region identity is meaningful only within that run’s authored truth.
3. Concurrent runs must not share mutable region identity space.
4. Re-running generation produces a new run (and a new region evolution), not an invisible patch of a previously published consumer package.
5. Published packages may project stable consumer-facing region references derived from validated region identity; package encoding remains owned by `EXPORT_FORMAT.md`.

### Deterministic identity

For the same:

- admitted source and Source Identity
- Artistic Intent
- Artwork Plan
- authoring configuration
- lawful construction / refinement progression

the engine must produce the same region identity outcomes and the same current region-set meaning.

Deterministic identity forbids:

- Random region minting presented as authority
- Race-dependent identity assignment
- Non-reviewable “creative drift” that renames or recreates regions without ownership
- Export-time identity invention for missing regions

### Region lifecycle and identity

Identity accompanies the region through lifecycle stages (see [Region Lifecycle](#region-lifecycle)).

- Planned targets are not yet region identities.
- Construction creates region identities.
- Refinement preserves identities unless an explicit lawful structural change retires/replaces them.
- Validation and publication reason about current identities.
- Diagnostic history may retain superseded identities for audit; current identity pointers must be unambiguous.

### Region ownership (identity sense)

A region is owned by the Generation Run’s Canonical Artwork Model.

Operationally:

- Region Construction is the primary creator of region identities.
- Geometry Refinement may lawfully update topology/shape-bearing identity relationships under intent/plan constraints.
- Evaluation, labelling, quality, and export attach to or project from identities; they do not casually reassign ownership of what a region *is*.
- The Painting Engine never owns or mutates generation region identity.

---

## Region Contents

A Paintable Region conceptually accumulates categories of information over the Generation Run.

These are meaning categories, not implementation structures. Not every category is present at every lifecycle stage. Absence is meaningful.

### Geometry

Painter-facing form of the region: the shape authority later domains evaluate, label against, and Export may project.

Geometry may begin provisional after construction and become refined thereafter. Current geometry is the only geometric truth for later domains in the run.

### Boundary ownership

Meaning about edges the region participates in: shared boundaries with neighbours, ownership/contribution to boundary entities, and relationship to artwork extent where relevant.

Boundary ownership keeps edge problems addressable as authored relationship meaning, not as anonymous contour pixels.

### Topological relationships

How the region connects within the Artwork Graph: adjacency, hierarchy/nesting, layer membership, grouping, and other structural relationships needed for intelligent authorship.

Topology is region meaning expressed relationally. It is not a private cache recomputed differently by each domain.

### Palette assignment

Authored colour identity for the region, consistent with Palette Design.

Palette assignment makes the region a paint-colour unit. Domains must not invent a parallel colour truth per region outside Palette Design realisation rules.

### Label assignment

Guidance / numbering placement intent associated with the region after Label Planning.

Labels depend on region identity, palette identity, and current refined geometry. They do not redefine the region.

### Paintability information

Structured findings about whether the region (alone or with its neighbourhood) is fair, readable, and enjoyable to paint.

Paintability information annotates regions; it does not silently rewrite them.

### Quality information

Quality judgements and annotations that concern the region or its local subgraph — contributing to whole-artwork Quality Record meaning without replacing it.

### Artistic significance

Signals that connect the region to Artistic Intent and plan posture: emphasis, preservation, supporting/decorative role, subject association, or other authored significance needed so refinement and evaluation remain artist-first.

Artistic significance may be inherited from intent/plan anchors and traceability links. It is not a licence for domains to reinterpret the artwork locally.

### Planning constraints

Binding expectations from the Artwork Plan that the region must continue to respect: budget/density posture, grouping targets, difficulty/fairness posture, and other generation constraints relevant to that region or its group.

Planning constraints constrain lawful change. They are not optional hints after construction begins.

### Construction state

Where the region stands in structural authorship: created, provisionally geometric, topologically current, awaiting lawful structural update, and similar architectural state needed for coherent progression.

Construction state supports lifecycle clarity. It is not an algorithm checkpoint schema.

### Validation state

Whether evaluative and publication-facing judgements about the region (or its dependencies) are current, stale after structural change, accepted under local coherence checks, or implicated in publication readiness concerns.

Validation state prevents Export from treating stale or unvalidated region meaning as finished authorship.

### Content rules

1. Contents accumulate under ownership; readers do not persist competing content categories.
2. Categories deepen over time; later categories must not erase upstream intent/plan meaning for convenience.
3. After lawful structural change, dependent paintability/label/quality contents become stale until refreshed by their owners.
4. Preview images, line art, and other derivatives are never authoritative region contents.

---

## Region Relationships

Paintable Regions are meaningful largely through relationships.

### Other regions

| Relationship kind | Architectural meaning |
|-------------------|-----------------------|
| Adjacency | Regions meet in a topologically meaningful way |
| Hierarchy / containment | Nesting, enclaves, holes, or authored parent–child structure |
| Group membership | Shared object/subject/compositional grouping |
| Layer membership | Compositional stratification where authored |
| Candidate merge / split association | Advisory markers that owning domains may act on |

Regions must remain interpretable as a designed set, not as an unordered bag of shapes.

### Boundaries

Boundaries are first-class companions of regions.

A region may:

- Own or contribute to boundary entities
- Share a boundary with a neighbour
- Meet the artwork extent

Boundary relationships are essential for paintability, refinement, and readability. Hostile painting is often a boundary-neighbourhood problem expressed through region relationships.

### Artwork Graph

Regions are primary nodes in the Artwork Graph.

Through the graph, a region participates in:

- Artwork containment
- Structural topology
- Palette assignment relationships
- Label dependencies
- Finding and quality annotations
- Traceability to analysis/intent/plan anchors where useful

The Region Model and Artwork Graph are complementary views of one authored truth: entity meaning and relational organisation.

### Artwork Plan

Regions realise the Artwork Plan; they do not replace it.

| Plan → Region relationship | Meaning |
|----------------------------|---------|
| Constrains | Budgets, grouping targets, difficulty/fairness posture bind construction and lawful refinement |
| Authorises | Construction begins only from a coherent plan |
| Remains binding | Later enrichment may not silently substitute a new blueprint through local region edits |

If a plan cannot be realised under constraints, lawful responses remain controlled refinement, intentional re-planning/re-interpretation under orchestration, or fail/review — not private region redesign presented as plan obedience.

### Quality Model

Regions are primary subjects of quality judgement.

| Quality → Region relationship | Meaning |
|-------------------------------|---------|
| Evaluates | Paintability, readability, balance, geometry, boundaries, labels, completion fairness |
| Localises | Findings and annotations attach to regions, boundaries, groups, and neighbourhoods |
| Gates | Publication readiness depends on region-bearing authorship meeting the quality bar |

The Quality Model does not redefine regions. It judges them against Jeska’s authorship bar.

---

## Region Lifecycle

A Paintable Region progresses through an architectural lifecycle inside Artwork Authoring.

Not every planned target becomes a region. Lifecycle below applies once construction creates region identity, and to the region set as authored structure evolves.

```
Planned
    ↓
Constructed
    ↓
Refined
    ↓
Validated
    ↓
Published
```

Evaluative enrichment (paintability findings) and guidance enrichment (labels) occur around refinement and validation under Artwork Authoring. They deepen region meaning; they do not create a separate region lifecycle fork.

### Planned

**Purpose:** Establish that the Artwork Plan authorises and constrains future regions, without yet minting Paintable Region identities.

At this stage:

- Region-budget / grouping / difficulty posture exist as plan meaning
- Intended groups may exist as planning targets
- No final paintable region set yet exists

Planning prepares authorship. It does not construct regions.

### Constructed

**Purpose:** Create Paintable Regions as authored units realising the plan.

At this stage, regions gain:

- Stable region identity
- Initial geometry (often provisional)
- Topological relationships and boundary participation
- Realised palette assignment intent
- Traceability to intent/plan/evidence where useful

After construction, the artwork exists as a set of intentional paintable units.

### Refined

**Purpose:** Improve painter-facing form and lawful structural currency while preserving artistic intent and plan constraints.

At this stage:

- Geometry becomes current refined authority
- Boundary meaning updates under ownership
- Topology updates only when lawful and necessary
- Dependent findings become stale until refreshed
- Artistic significance and planning constraints remain binding

Refinement improves regions. It does not reinterpret the artwork’s purpose.

### Validated

**Purpose:** Establish that region-bearing authorship meets local coherence expectations and whole-artwork quality/publication gates.

At this stage:

- Paintability and quality judgements refer to current region/geometry state
- Label plan associates with existing region/colour identities
- Validation state is current rather than stale
- Publication Readiness may accept, demand refinement, or reject/review

Validation judges regions. It does not invent missing region meaning to force success.

### Published

**Purpose:** Project validated region-bearing authorship into the consumer package contract.

At this stage:

- Export serialises painter-facing region results from validated current meaning
- The Canonical Artwork Model remains the authorship truth
- The `.jeska` package is the immutable consumer snapshot for that publication path

Publication projects regions. It does not author new ones.

### Lifecycle completeness rules

1. A stage is complete only when required region meaning for that stage is present and coherent.
2. Skipping construction, refinement discipline, or validation is not an optimisation strategy.
3. Controlled refinement loops may return from evaluative stages to refinement (and, when justified, limited structural re-entry) under Artwork Authoring rules — still one Region Model, still deterministic and bounded.
4. The Painting Engine is never a lifecycle stage for generation regions.

---

## Ownership

Clear ownership protects the Region Model from silent divergence.

### Creates regions

| Subsystem | Ownership role |
|-----------|----------------|
| Region Construction | **Primary creator** of Paintable Regions, topology/boundary participation, and realised palette assignments — see `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` (Milestone E3.23). Geometry ownership belongs to Geometry Refinement. |

Artwork Planning may define targets and constraints. It does not create Paintable Regions.

### Enriches regions

| Subsystem | Enrichment role |
|-----------|-----------------|
| Region Topology (structural relationship authorship within/alongside construction and lawful refinement) | Keeps adjacency/hierarchy/grouping/boundary relationships coherent with authored structure |
| Geometry Refinement | Improves geometry and may lawfully update topology/shape-driven region relationships under intent/plan constraints — see `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` (Milestone E3.14) |
| Paintability Evaluation | Attaches paintability findings and advisory candidate markers — see `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` (Milestone E3.15) |
| Label Planning | Attaches label / guidance assignment — see `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` (Milestone E3.17) |
| Quality Validation | Attaches quality annotations and contributes to publication readiness judgement — see `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` (Milestone E3.16) |
| Studio guided overrides | May enrich only by writing through owning domains and model ownership rules |

Enrichment deepens current region meaning. It must not fork a private region store.

### Validates regions

| Subsystem | Validation role |
|-----------|-----------------|
| Paintability Evaluation | Painter-facing fairness/readability judgement of current regions |
| Quality Validation | Whole-artwork quality bar and publication readiness over region-bearing authorship |
| Local owning domains | Local coherence checks for the meaning they write |

Validation records judgement. It does not silently rebuild regions to obtain a better score.

### Publishes regions

| Subsystem | Publication role |
|-----------|------------------|
| Export / Export Preparation | Projects validated region-bearing authorship into the `.jeska` contract |

Export serialises. It does not create authoritative regions during packaging.

### Must never modify regions

| Party | Restriction |
|-------|-------------|
| Scene Understanding / Visual Analysis | Observes and produces evidence; does not author regions |
| Artistic Interpretation | Constrains significance; does not mint or mutate regions |
| Artwork Planning | Plans and constrains; does not construct regions |
| Import | Admits source and initialises run identity; does not create regions |
| Paintability Evaluation | Annotates; does not silently edit geometry or identity |
| Label Planning | Annotates guidance; does not invent regions or reassign palette identity as a shortcut |
| Quality Validation | Judges and gates; does not quietly “fix” topology to force readiness |
| Export | Projects only; no authorship mutation |
| Painting Engine | **Prohibited** from modifying generation regions |
| Jeska application save/progress systems | **Prohibited** as generation substitutes |
| Ad hoc consumer repair utilities | **Prohibited** as authorship replacements |

### Ownership laws

1. Region Construction is the primary authority that creates Paintable Regions.
2. Geometry Refinement may update geometric and lawful topological region meaning; it may not reinterpret artistic purpose.
3. Evaluative domains annotate and gate; they do not secretly rebuild the region set.
4. Label Planning owns guidance relationships only.
5. Export projects validated current region meaning; it never invents authoritative regions.
6. No domain may persist a competing region model used as a shadow source of truth.
7. When upstream intent/plan is intentionally rewritten, dependent region meaning is invalidated until lawful owners reconstruct it.
8. Studio overrides write through owning domains and still require validation before publication.

---

## Guarantees

The Region Model guarantees:

1. **Single definition** — Every Generation Engine 3 subsystem shares one architectural meaning of Paintable Region.
2. **Authored units** — Regions are intentional paintable artwork entities, not unnamed segmentation leftovers.
3. **Stable identity** — Region identity remains coherent through enrichment unless an explicit lawful structural change retires/replaces it.
4. **Deterministic evolution** — Same run inputs and configuration produce the same region-set meaning transitions.
5. **Model integration** — Regions live in the Canonical Artwork Model; they are not a parallel truth.
6. **Graph participation** — Regions are first-class Artwork Graph entities with relational meaning.
7. **Owned mutation** — Creation, enrichment, validation, and publication follow explicit ownership laws.
8. **Intent/plan preservation** — Lawful region change remains constrained by Artistic Intent and the Artwork Plan.
9. **Quality addressability** — Findings and quality judgements can attach explainably to regions and their relationships.
10. **Publication integrity** — Export projects validated regions; it does not author substitutes.
11. **Painting Engine independence** — Generation region meaning is never mutated by painting runtime systems.
12. **Extensible stability** — Future authoring capabilities may enrich regions without redefining the Region Model’s role.

---

## Extension Philosophy

Future versions of Generation Engine 3 will continue to evolve.

The Region Model should remain stable while allowing additional authoring capabilities to enrich regions over time.

### Stable core under evolution

No matter how construction techniques, topology policies, refinement strategies, or evaluative metrics evolve, a Paintable Region remains:

> an authored paint-by-number unit with stable identity, painter-facing meaning, relational participation, and owned lifecycle inside one Canonical Artwork Model / Artwork Graph truth.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Alternative construction strategies | Replace methods behind Region Construction; keep Region Model contracts |
| Richer topology semantics | Deepen relationship meaning without creating a second region definition |
| New paintability risk classes | Attach new findings to existing regions/boundaries/groups |
| New quality dimensions involving regions | Extend Quality Model / Quality Record; do not fork region meaning |
| Additional artistic significance signals | Enrich significance under intent/plan traceability rules |
| Studio-assisted region edits | Write through owning domains; re-validate before publication |
| Future guidance features | Attach to region identity; do not invent regions for tooling convenience |
| Optional audit metadata | Add diagnostic enrichment that never becomes a second export truth |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Fast segmentation regions” preferred by Export | Forks authored truth |
| Per-domain private region objects promoted to authority | Breaks shared model |
| Painting Engine runtime region repair as generation substitute | Violates generation/painting boundary |
| Non-deterministic identity churn | Breaks reproducibility |
| Redefining regions as pixels whenever convenient | Collapses artist-first architecture |
| Inventing regions at label or export time | Steals construction / invents authorship |

### Configuration vs architecture

Difficulty posture, collection style, and construction strategy may vary by configuration already captured in plan and run posture.

Architecture must not vary per technique convenience. New capabilities enrich the same Region Model; they do not create parallel region pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Region construction algorithms or region-growing techniques
- Merge/split scoring or topology extraction methods
- Geometry representations or boundary encodings
- Paintability metric formulas or thresholds
- Label placement algorithms
- Swift types, classes, actors, or protocols
- Persistence schemas or binary layouts
- UI for region inspection
- Changes to Freehand First or Painting Engine behaviour
- Changes to the `.jeska` package contract
- Replacement of existing Engine 1–6 implementation code

Those belong to later subsystem and implementation milestones after this Region Model is accepted.

---

## Architectural Rules

1. **A Paintable Region is the fundamental authored unit of Generation Engine 3 artwork.**
2. **The Region Model defines what a region is; it does not define how regions are generated.**
3. **Every authoring subsystem must share exactly one Region Model.**
4. **Regions live inside the Canonical Artwork Model and participate as first-class Artwork Graph entities.**
5. **Region identity is stable, deterministic, and owned for the Generation Run.**
6. **Region Construction creates regions; later domains enrich, validate, or publish under ownership laws.**
7. **Evaluative domains annotate regions; they do not silently rebuild them.**
8. **Geometry Refinement may improve form and lawful topology; it may not reinterpret artistic purpose.**
9. **Export projects validated regions; it must never invent authoritative regions.**
10. **The Painting Engine is prohibited from modifying the Region Model.**
11. **Regions represent paintable artwork, not image segmentation residue.**
12. **Extensions enrich regions under this model; they do not fork parallel region truths.**

If a proposed feature cannot express its needs in this Region Model, redesign the feature — do not bypass the model.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle; paintable regions over mechanical segmentation.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architectural specification; region-bearing domains operate under this Region Model.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Authoritative Canonical Artwork Model; Region Design, Geometry, and related facets host region meaning.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Authoritative Artwork Graph; regions are primary relational entities.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Authoritative Artwork Quality Model; quality is judged largely through regions.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Artwork Plan constrains and authorises region authorship without creating regions.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Plan execution framework under which region creation and enrichment proceed.
- `Documentation/IMPORT_ARCHITECTURE.md` — Generation Run admission and identity initialisation; Import does not create regions.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Authoritative Region Construction architecture (Milestone E3.23); primary creator of Paintable Regions under this model.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Authoritative Geometry Refinement architecture (Milestone E3.14); improves region geometry while preserving identity and intent.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Authoritative Paintability Evaluation architecture (Milestone E3.15); measures paintability without mutating regions.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Authoritative Quality Validation architecture (Milestone E3.16); publication authority over region-bearing authorship.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Authoritative Annotation & Label Planning architecture (Milestone E3.17); communicates regions via the Annotation Layer.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Authoritative Publication & Export architecture (Milestone E3.18); projects validated region-bearing authorship into published packages.
- `Documentation/EXPORT_FORMAT.md` — Shared `.jeska` publication contract projected from validated region-bearing authorship.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for hostile or unfair regions.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PAINTING_SYSTEM.md` — Authoritative painting behaviour specification.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
