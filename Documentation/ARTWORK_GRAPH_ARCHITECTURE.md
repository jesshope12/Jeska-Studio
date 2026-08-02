# Generation Engine 3 – Artwork Graph Architecture

**Milestone:** E3.2  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Artwork Graph  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why the Artwork Graph Exists](#why-the-artwork-graph-exists)
4. [Relationship to the Canonical Artwork Model](#relationship-to-the-canonical-artwork-model)
5. [Why Every Subsystem Uses the Same Graph](#why-every-subsystem-uses-the-same-graph)
6. [Design Principles](#design-principles)
7. [Conceptual Nodes](#conceptual-nodes)
8. [Relationships](#relationships)
9. [Graph Layers of Meaning](#graph-layers-of-meaning)
10. [Graph Evolution Through the Pipeline](#graph-evolution-through-the-pipeline)
11. [Ownership](#ownership)
12. [Coherence and Integrity](#coherence-and-integrity)
13. [Publication and Consumer Boundary](#publication-and-consumer-boundary)
14. [Extensibility and Scale](#extensibility-and-scale)
15. [Non-Goals for This Document](#non-goals-for-this-document)
16. [Architectural Rules](#architectural-rules)
17. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of the **Artwork Graph** for Generation Engine 3.

It defines how the Canonical Artwork Model is organised into a relational graph that every Generation Engine 3 subsystem can reason about.

The Artwork Graph is the central representation that allows the engine to understand relationships between regions and other authored entities — rather than treating them as isolated shapes or pixel clusters.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms for adjacency, merging, splitting, or labelling
- Concrete in-memory or on-disk data structures
- Binary encodings or persistence schemas

Those concerns belong to later milestones. This document defines concepts, relationships, ownership, evolution, and long-term maintainability.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`

---

## Definition

The **Artwork Graph** is the relational organisation of authored artwork meaning inside the Canonical Artwork Model.

Where the Canonical Artwork Model answers:

> What is this artwork, what have we decided about it, and what is known about its readiness?

the Artwork Graph answers:

> How do the parts of this artwork relate to each other, and what do those relationships imply for authoring decisions?

The graph is not a second artwork truth. It is the structural and relational expression of the Canonical Artwork Model — the way entities and their connections are organised so domains can reason consistently.

At its heart, the Artwork Graph shifts the engine’s primary question from:

> What colour is this pixel?

to:

> How does this region relate to the rest of the artwork?

---

## Why the Artwork Graph Exists

Paint-by-number authorship is inherently relational.

A region is rarely meaningful in isolation. Its fairness, readability, colour role, and refinement options depend on neighbours, shared boundaries, hierarchy, palette identity, labels, and global composition.

Without a shared graph:

| Failure mode | Consequence |
|--------------|-------------|
| Domains invent private relationship caches | Divergent “truths” about adjacency or grouping |
| Decisions treat regions as isolated shapes | Locally clever changes that harm global composition |
| Topology is recomputed ad hoc | Non-deterministic or inconsistent downstream behaviour |
| Quality tools cannot explain relational defects | Hostile corridors, enclaves, and imbalance remain opaque |
| Export and labelling lose structural context | Guidance and geometry diverge from authored relationships |

The Artwork Graph exists so Generation Engine 3 can make intelligent, artist-first decisions on a stable relational foundation that survives the entire generation lifecycle.

---

## Relationship to the Canonical Artwork Model

```
Canonical Artwork Model
 ├── Facets of authored meaning
 │    (intent, plan, palette, regions, geometry, findings, labels, quality, readiness)
 └── Artwork Graph
      (entities + relationships that organise those meanings relationally)
```

### Architectural roles

| Concept | Role |
|---------|------|
| Canonical Artwork Model | Single authored truth for the run |
| Facets | Named bodies of meaning with owners |
| Artwork Graph | Relational organisation of entities and connections within that truth |

### Integration rules

1. The Artwork Graph lives **inside** the Canonical Artwork Model’s authorship truth. It is not a parallel pipeline artefact.
2. Graph entities and relationships express facet meaning — especially Region Design, Geometry, Palette Design, Label Plan, Scene Understanding, Paintability Findings, and Quality Record.
3. Domains read and write graph information under the same ownership laws as the facets they enrich.
4. There is exactly one current Artwork Graph per authoring run. Domains must not maintain competing relationship graphs for export or refinement.
5. Diagnostic history of prior graph states may exist for audit, but current graph meaning must be unambiguous.

### Facet mapping (conceptual)

| Model facet | Graph contribution |
|-------------|--------------------|
| Source Identity | Anchors the Artwork root to admitted provenance |
| Scene Understanding | Analysis nodes and early structural / similarity relationships |
| Artistic Intent | Intent annotations and emphasis / preservation relationships |
| Artwork Plan | Planning constraints and budget / grouping targets on the Artwork |
| Palette Design | Palette nodes and colour-assignment relationships |
| Region Design | Region nodes, hierarchy, adjacency, grouping |
| Geometry | Boundary nodes and boundary-ownership relationships |
| Paintability Findings | Risk annotations and candidate merge/split relationships |
| Label Plan | Label nodes and label-dependency relationships |
| Quality Record | Quality annotations attached to Artwork and relevant subgraphs |
| Publication Readiness | Readiness state on the Artwork root for export gating |

Exact storage packaging of graph vs facet is an implementation concern. Architecturally they are one authored truth with two complementary views: meaning facets and relational structure.

---

## Why Every Subsystem Uses the Same Graph

Every subsystem must use the **same** Artwork Graph because authorship decisions compound.

If Scene Understanding sees one topology, Region Construction invents another, and Label Planning rebuilds a third:

- Relationships diverge
- Refinement repairs the wrong neighbours
- Quality validation judges a structure Export will not publish
- Maintainability collapses into private caches and silent repairs

### Shared-graph guarantees

| Guarantee | Meaning |
|-----------|---------|
| One relational vocabulary | Adjacency, hierarchy, boundary ownership, and grouping mean the same thing everywhere |
| Stable identity | Region and boundary identities remain coherent as enrichment accumulates |
| Progressive enrichment | Later domains add information; they do not replace the graph with a private rewrite |
| Explainability | Findings and quality judgements can point at real graph entities and relationships |
| Determinism | The same inputs and configuration evolve the same graph |

Local working views are allowed for computation. Persisting a second authored relationship graph is not.

---

## Design Principles

The Artwork Graph must:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same inputs and configuration produce the same graph evolution |
| Avoid duplicated representations | One current graph; no competing adjacency/hierarchy stores |
| Preserve relationships throughout generation | Enrichment and lawful refinement update relationships; they do not casually discard topology meaning |
| Enable future optimisation | New strategies may replace how relationships are derived, not the existence of the shared graph |
| Support intelligent decision-making | Domains decide using relational context, not isolated shapes |
| Scale across complexity | From simple children’s artwork to highly detailed masterpieces under the same architecture |
| Stay independent from the Painting Engine | The graph is a generation authorship structure; painting consumes published packages only |
| Stay artist-first | Relationships express authored paint-by-number structure, not raw segmentation residue |
| Prefer enrichment over replacement | New information is attached or updated under ownership; wholesale silent reinvention is unlawful |
| Fail closed for publication | Incomplete or incoherent graph state cannot be papered over at Export |

---

## Conceptual Nodes

Nodes are conceptual entities that participate in the graph. They are not implementation structures.

Not every node type exists at every lifecycle stage. Nodes appear as authorship progresses.

---

### Artwork

The root entity for one authoring run.

Represents the artwork as a whole: identity linkage, global plan posture, publication readiness, and attachment point for global quality and analysis summaries.

Every other graph entity ultimately belongs to one Artwork node for the run.

---

### Analysis Entities

Entities created during scene understanding and early interpretation support.

Conceptually may include:

- Structural masses / major forms
- Separation cues
- Depth or layering cues
- Subject / support distinctions
- Visual similarity clusters (descriptive, not yet final regions)

Analysis entities describe what is present. They are evidence for authorship, not the final paintable region set.

---

### Intent and Plan Anchors

Conceptual nodes or annotations that make artistic intent and artwork plan addressable in graph terms.

Examples of meaning they carry:

- Emphasis targets
- Simplification / merge posture toward certain groups
- Preservation obligations
- Complexity and region-budget constraints
- Difficulty / fairness posture for later evaluation

These anchors constrain lawful construction and refinement. They are not geometry.

---

### Layers

Conceptual organisational strata within the artwork.

Layers express authored depth or compositional stacking where useful — for example background, mid-ground, subject, or decorative overlay — without requiring a fixed layer count for every artwork.

Layers help the engine reason about hierarchy and painting order of concerns. They do not imply Painting Engine layer blending behaviour.

---

### Regions

**Region Model architecture:** `Documentation/REGION_MODEL_ARCHITECTURE.md` (Milestone E3.12).

The primary paintable units of the artwork.

A Region node represents an authored area the painter is expected to paint as one colour identity unit under the plan.

Regions are the heart of the Artwork Graph. Most relational reasoning centres on how regions connect, nest, group, and share boundaries.

---

### Boundaries

Entities representing shared or owned edges between regions (and, where relevant, outer artwork extents).

Boundaries are first-class because paintability, readability, and refinement are often boundary problems:

- Hostile spikes
- Ambiguous shared edges
- Tiny corridors created by boundary shape
- Ownership of an edge between two regions

Boundaries are geometric relationship carriers, not preview strokes.

---

### Palette Entries

Entities representing authored colours and numbering identity.

Palette entries relate to regions through assignment relationships. They allow the engine to reason about colour economy, neighbour contrast, and numbering guidance without treating colour as an unstructured attribute bag.

---

### Labels

Entities representing number/guidance placement intent for regions.

Labels depend on regions, palette identity, and refined geometry. They exist so placement and readability can be reasoned about relationally — for example dense neighbourhoods, competing label spaces, or regions that are hard to annotate fairly.

---

### Findings and Quality Annotations

Entities or attachable annotations that record paintability risks and quality judgements against Artwork, Region, Boundary, Label, or group subgraphs.

These are not alternate geometry. They are structured evaluative meaning hung on the graph so refinement and validation can act without re-deriving relationships from pixels.

---

### Candidate Relationship Markers

Conceptual markers for possible future authorship actions, such as merge candidates or split candidates.

These markers are advisory graph information produced by evaluation (and sometimes planning). They do not themselves rewrite regions. Owning construction/refinement domains decide whether candidates become real structural changes.

---

## Relationships

Relationships are the graph’s reason for existing. They encode how entities relate so domains can decide intelligently.

Relationship kinds below are architectural concepts, not algorithms or edge-type enums in code.

---

### Containment and Hierarchy

| Relationship | Meaning |
|--------------|---------|
| Artwork contains Layer / Region / global annotations | Ownership within the run |
| Layer contains Region | Compositional stratification |
| Parent–child region hierarchy | Nesting, enclaves, holes, or authored containment |
| Group membership | Object or subject grouping of multiple regions |

Hierarchy lets the engine reason about wholes and parts: a face, a tree canopy, a background field — not only flat region lists.

---

### Spatial Topology

| Relationship | Meaning |
|--------------|---------|
| Region adjacency | Two regions meet in a topologically meaningful way |
| Shared boundary | Two regions participate in the same Boundary entity |
| Boundary ownership | Which regions own or contribute to a boundary |
| Touches artwork extent | Region/boundary meets the outer frame |

Topology is essential for merge/split legality, paintability corridors, neighbour contrast, and label crowding.

---

### Colour and Palette Relationships

| Relationship | Meaning |
|--------------|---------|
| Region assigned to Palette Entry | Authored colour identity for painting |
| Palette neighbour contrast context | Relational colour tension between adjacent regions (conceptual) |
| Numbering identity association | Display number linkage for guidance |

Colour relationships keep palette decisions connected to topology rather than floating free of neighbourhood context.

---

### Visual and Interpretive Relationships

| Relationship | Meaning |
|--------------|---------|
| Derived from analysis entity | Traceability from scene understanding into authored regions/groups |
| Visual similarity | Descriptive likeness used as interpretive evidence |
| Emphasis / preservation link | Intent anchors pointing at regions or groups that must be protected or highlighted |
| Simplification affinity | Intent/plan signals that certain groups are candidates for economy |

These relationships preserve artist-first reasoning. Similarity is evidence, not an automatic merge command.

---

### Authorship Action Relationships

| Relationship | Meaning |
|--------------|---------|
| Merge candidate | Evaluation/planning suggests regions could become one authored unit |
| Split candidate | Evaluation/planning suggests a region may need separation for fairness or clarity |
| Refinement target | Findings mark regions/boundaries that refinement may lawfully improve |
| Invalidation dependency | Upstream change implies dependent nodes/relationships must be refreshed |

Candidates and targets guide controlled loops. They do not silently mutate structure.

---

### Label Dependencies

| Relationship | Meaning |
|--------------|---------|
| Label belongs to Region | Guidance identity for that paintable unit |
| Label depends on Geometry / Boundary context | Placement assumes current refined form |
| Label competes with nearby Labels | Readability pressure in dense neighbourhoods |

Label dependencies ensure numbering guidance remains attached to authored structure after refinement.

---

### Evaluation and Quality Relationships

| Relationship | Meaning |
|--------------|---------|
| Finding about Region / Boundary / Label / Group | Localised paintability or quality risk |
| Quality summary on Artwork | Whole-artwork judgement aggregation |
| Blocks publication | Readiness-negative relationship from quality/readiness meaning to Artwork |

Evaluation hangs on the same graph it judges. It does not invent a shadow topology.

---

## Graph Layers of Meaning

Although there is one Artwork Graph, it accumulates distinguishable layers of meaning:

| Meaning layer | Primary question |
|---------------|------------------|
| Descriptive | What structural/visual relationships appear in the scene? |
| Interpretive | What relationships matter artistically? |
| Planned | What relational budget and grouping posture will we author? |
| Structural | What regions, hierarchies, and adjacencies exist as authored units? |
| Geometric | How do boundaries and shapes realise those units? |
| Evaluative | Where are relational paintability and quality risks? |
| Guidance | How do labels attach to the structural/geometric graph? |
| Publication | Is the Artwork relationally coherent enough to project outward? |

These layers deepen one graph. They are not separate graphs that Export must reconcile.

---

## Graph Evolution Through the Pipeline

The Artwork Graph becomes progressively richer as generation proceeds.

New information is **added or lawfully updated** under ownership. Domains must not replace the entire graph with a private rewrite, and must not duplicate relationship stores.

```
Import
  → seed Artwork root
Scene Understanding
  → add analysis entities and descriptive relationships
Artistic Interpretation
  → add intent anchors and interpretive relationships
Artwork Planning
  → add plan constraints, grouping targets, palette strategy anchors
Region Construction
  → create regions, hierarchy, adjacency, boundaries, palette assignments
Paintability Evaluation
  → attach findings; mark merge/split/refinement candidates
Geometry Refinement
  → update geometry-bearing boundary/region relationships lawfully
Label Planning
  → add labels and label dependencies
Quality Validation
  → attach quality annotations and publication readiness
Export
  → read/project; do not author new graph meaning
```

---

### Import

**Domain architecture:** `Documentation/IMPORT_ARCHITECTURE.md` (Milestone E3.11).

**Adds**

- Artwork root
- Source identity linkage on the Artwork

**Does not add**

- Final regions, boundaries, or labels

The graph begins as an admitted authorship container.

---

### Scene Understanding

**Adds**

- Analysis entities
- Descriptive structural relationships
- Early similarity / separation / layering cues

**Enrichment style**

Descriptive only. No commitment to final paintable regions.

---

### Artistic Interpretation

**Adds**

- Intent anchors
- Emphasis, preservation, simplification-affinity relationships
- Interpretive links from analysis entities toward intended authorship posture
- Artistic Findings expressed relationally where locality matters

**Enrichment style**

Artist-first constraints and significance. Still not an artwork plan or final region topology.

---

### Artwork Planning

**Adds**

- Plan-level constraints on the Artwork
- Grouping / region-budget / difficulty posture as relational targets
- Palette strategy anchors
- Quality-objective / generation-constraint relationships for later domains

**Enrichment style**

Authoritative planning contracts that construction must respect. May identify intended groups without constructing final region geometry.

---

### Region Construction

**Domain architecture:** `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` (Milestone E3.13).

**Creates the structural heart of the graph**

- Region nodes
- Layer membership where authored
- Parent–child hierarchy and object grouping
- Adjacency relationships
- Boundary nodes and boundary ownership
- Realised palette assignment relationships
- Traceability links from analysis/intent/plan where useful

After this stage, the engine can reason about paintable units and their relationships as authored structure. Geometry may still be provisional.

---

### Paintability Evaluation

**Domain architecture:** `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` (Milestone E3.15).

**Adds**

- Findings attached to regions, boundaries, groups, or neighbourhoods
- Merge candidate markers
- Split candidate markers
- Refinement target markers

**Does not**

- Silently rewrite adjacency or region identity
- Create a second topology for “what we wish existed”

Evaluation enriches the graph with judgement and options.

---

### Geometry Refinement

**Domain architecture:** `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` (Milestone E3.14).

**Updates**

- Boundary geometry-bearing meaning
- Lawful region shape/topology updates required to honour findings under intent/plan constraints
- Dependent relationship currency (adjacency/hierarchy updates when structure lawfully changes)

**Preserves**

- Artistic intent and plan anchors
- Authored meaning that remains valid
- Single-graph continuity (updates current relationships rather than forking a repair graph)

If topology changes, candidate markers and findings that depend on old structure become stale until refreshed by their owners.

---

### Label Planning

**Domain architecture:** `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` (Milestone E3.17).

**Adds**

- Label nodes
- Label-to-region relationships
- Label dependency on current refined geometry/boundary context
- Competition / crowding relationships among nearby labels where needed for reasoning

**Does not**

- Invent regions to make labelling easier
- Reassign palette identity as a placement shortcut

---

### Quality Validation

**Domain architecture:** `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` (Milestone E3.16).

**Adds**

- Quality annotations on Artwork and relevant subgraphs
- Publication readiness state on the Artwork
- Explicit blocking relationships when readiness is denied

**Does not**

- Quietly “fix” topology to force readiness
- Project packages despite incoherent graph state

---

### Export

**Domain architecture:** `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` (Milestone E3.18).

**Consumes**

- Current structural, geometric, palette, and label relationships needed for publication projection

**Prohibited from**

- Creating new authoritative regions or boundaries
- Inventing adjacency or labels absent from the validated graph
- Preferring a private packaging graph over the Artwork Graph

Export projects; it does not author.

---

### Controlled enrichment loops

When Paintability Evaluation or Quality Validation requests further refinement:

1. Findings/candidates remain explicit in the graph.
2. Geometry Refinement (and, when justified, limited return to Region Construction or Planning) updates owned structure.
3. Dependent evaluative and label relationships are refreshed by their owners.
4. Intent and plan anchors continue to constrain lawful change.
5. The loop remains bounded and deterministic.
6. The Painting Engine is never part of the loop.

---

## Ownership

### Create / enrich / validate / consume

| Domain | Creates | Enriches | Validates | Consumes |
|--------|---------|----------|-----------|----------|
| Import | Artwork root, source linkage | — | Admission suitability | Authoring configuration / source material |
| Scene Understanding | Analysis entities, descriptive relationships | Artwork with scene structure | Local descriptive coherence | Source identity |
| Artistic Interpretation | Intent anchors, interpretive relationships | Links from analysis toward authorship posture | Local intent coherence | Scene understanding |
| Artwork Planning | Plan anchors, grouping/budget targets, palette strategy anchors | Artwork-level relational constraints | Plan coherence vs intent | Artistic Intent, Interpretation Confidence, Generation Configuration |
| Region Construction | Regions, layers (as authored), hierarchy, adjacency, boundary participation, palette assignments | Traceability to Artwork Representation / construction decisions | Local structural coherence | Artwork Representation, Authoring Confidence, provenance, configuration |
| Paintability Evaluation | Findings, merge/split/refinement candidates | Evaluative annotations on existing structure | Paintability judgement of current graph | Regions, boundaries, palette, plan |
| Geometry Refinement | Lawful refined boundary/region relationship updates | Structural/geometric currency after repairs | Local refinement coherence under intent/plan | Findings, region design, geometry, intent, plan |
| Label Planning | Labels, label dependencies | Guidance relationships on refined structure | Local label coherence | Refined geometry, regions, palette, plan |
| Quality Validation | Quality annotations, publication readiness | Whole-artwork evaluative closure | Whole-graph authorship quality bar | Full current graph meaning needed for judgement |
| Export | — | — | Export conformance to package contract | Publication-ready graph projection inputs |
| Studio (tooling) | Guided override inputs only via owning domains | Inspection, visualisation | Human review support | Any facet/graph view for authors |
| Painting Engine | — | — | — | Published `.jeska` only (not this graph) |

---

### Modification authority

| Party | May modify Artwork Graph? |
|-------|---------------------------|
| Owning Generation Engine 3 domains listed above | Yes, within their create/enrich scope |
| Studio guided overrides | Only by writing through owning domains / model ownership rules |
| Export | No authorship mutation; projection only |
| Painting Engine | **Prohibited** |
| Jeska application save/progress systems | **Prohibited** |
| Ad hoc consumer repair utilities | **Prohibited** as generation substitutes |

---

### Ownership laws

1. Structural region/boundary creation belongs primarily to Region Construction.
2. Geometry Refinement may update geometric and lawful topological relationships; it may not reinterpret the artwork’s purpose.
3. Paintability Evaluation and Quality Validation annotate and gate; they do not silently rebuild topology.
4. Label Planning owns guidance relationships only.
5. No domain may persist a competing graph used as a shadow source of truth.
6. When upstream intent/plan is intentionally rewritten, dependent graph structure is invalidated until lawful owners reconstruct it.

---

## Coherence and Integrity

The Artwork Graph must remain coherent as it grows.

### Identity integrity

- Region, Boundary, Palette Entry, and Label identities remain stable unless a lawful owning domain replaces them as part of an explicit structural change.
- Relationship endpoints always refer to current entities, or are marked stale/invalidated.

### Structural integrity

- Adjacency and shared-boundary relationships agree with one another conceptually.
- Hierarchy does not invent contradictory containment.
- Every region has palette assignment intent once construction has realised palette design.
- Labels attach only to existing regions/colour identities.

### Temporal integrity

- Evaluative findings and candidates are marked stale when their target structure lawfully changes, until refreshed.
- Diagnostic historical graph states never override current graph meaning at Export.

### Deterministic integrity

- Graph evolution is reproducible for the same inputs and configuration.
- Candidate markers are deterministic proposals, not random exploration residue.

### Failure integrity

- An incoherent or incomplete graph cannot be presented as publication-ready.
- Admission or validation failure must not leave a falsely authoritative graph that Export treats as finished artwork.

---

## Publication and Consumer Boundary

The Artwork Graph is a **generation authorship structure**.

Painters and the Painting Engine do not load the Artwork Graph.

```
Artwork Graph (inside Canonical Artwork Model)
    → validated publication-ready state
        → projection into .jeska
            → Painting Engine consumes package geometry/palette/guidance assets
```

### Boundary rules

1. Publication projects necessary painter-facing results from graph-backed model facets.
2. `geometry.bin` remains the consumer painting authority per `EXPORT_FORMAT.md`.
3. Consumer apps must not reconstruct an authorship graph from preview/line-art images and treat it as generation truth.
4. Generation-only relationships (analysis provenance, merge candidates, quality annotations, intent anchors) are not required in `.jeska` unless a future shared format explicitly opts in.
5. Studio may persist graph meaning in working packages for reopen and audit; that persistence is not the consumer contract.

---

## Extensibility and Scale

### Scale expectations

| Scale dimension | Architectural expectation |
|-----------------|---------------------------|
| Simple children’s artwork | Sparse graph; few regions; shallow hierarchy; same contracts |
| Detailed masterpieces | Dense adjacency, richer hierarchy/groups, more findings — same graph architecture |
| Batch authoring | One graph per run; no cross-run mutation |
| Studio interactivity | Graph inspectable and overrideable through ownership rules |
| Engine evolution | New relationship kinds may be added without forking a second graph |

### Lawful extension patterns

- New analysis relationship kinds under Scene Understanding
- New intent/plan constraint relationships
- New finding classes attached to existing nodes
- New grouping concepts that still resolve to authored regions
- Richer boundary ownership semantics behind the same architectural role
- Optional Studio audit relationships that never become a second export truth

### Unlawful extension patterns

- A “fast segmentation graph” used by Export while the Artwork Graph is incomplete
- Painting Engine runtime topology repair presented as authorship
- Per-domain private adjacency caches promoted to authority
- Non-deterministic relationship discovery that cannot be replayed

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Swift graph types, node classes, or edge enums
- Algorithms for adjacency extraction, merge scoring, split selection, or label placement
- Concrete memory layouts, databases, or file schemas
- Metric thresholds for paintability or quality
- UI for graph visualisation
- Changes to Freehand First or Painting Engine behaviour
- Changes to the `.jeska` package contract
- Replacement of existing Engine 1–6 code

Those belong to later milestones after this architecture is accepted.

---

## Architectural Rules

1. **The Artwork Graph is the relational organisation of the Canonical Artwork Model — not a second artwork truth.**
2. **Every Generation Engine 3 subsystem reasons against the same current Artwork Graph.**
3. **The primary authorship question is relational: how does this region relate to the rest of the artwork?**
4. **The graph becomes progressively richer; domains enrich under ownership rather than silently replacing the graph.**
5. **Region and boundary relationships are first-class; isolated shape thinking is insufficient.**
6. **Evaluative domains annotate and propose; they do not secretly rebuild topology.**
7. **Refinement updates current relationships lawfully while preserving intent and plan constraints.**
8. **Export projects from the validated graph-backed model; it does not author new graph meaning.**
9. **The Painting Engine is prohibited from modifying the Artwork Graph.**
10. **Graph evolution is deterministic for the same inputs and configuration.**
11. **No competing relationship store may become an export or refinement authority.**
12. **Extensions add relationships or deepen meaning inside one graph architecture; they do not fork parallel graphs.**

If a proposed feature cannot express its relational needs in the Artwork Graph, redesign the feature — do not bypass the graph.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architectural specification for Generation Engine 3.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Authoritative Canonical Artwork Model; the Artwork Graph organises this model relationally.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Authoritative Artwork Quality Model (Milestone E3.3); quality findings attach to graph entities.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Authoritative Scene Understanding architecture (Milestone E3.4); creates descriptive analysis entities and relationships.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Authoritative Visual Evidence Model (Milestone E3.5); evidence categories expressed through descriptive graph enrichment.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Authoritative Visual Analysis architecture (Milestone E3.6); produces descriptive analysis entities/relationships from structured evidence.
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Authoritative Artistic Interpretation architecture (Milestone E3.20); adds intent anchors and interpretive relationships.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Authoritative Artwork Planning architecture (Milestone E3.21); adds plan anchors, grouping targets, and generation constraints.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.22); adds representation anchors and realisation relationships before Region Construction.
- `Documentation/IMPORT_ARCHITECTURE.md` — Authoritative Import architecture (Milestone E3.11); initialises the Artwork root and source-identity linkage.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model architecture (Milestone E3.12); defines Paintable Region entities that are primary graph nodes.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Authoritative Region Construction architecture (Milestone E3.23); creates the structural heart of the graph.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Authoritative Geometry Refinement architecture (Milestone E3.14); updates geometric/structural currency on the current graph.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Authoritative Paintability Evaluation architecture (Milestone E3.15); attaches findings and advisory candidates without mutating structure.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Authoritative Quality Validation architecture (Milestone E3.16); attaches quality/readiness closure without mutating structure.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Authoritative Annotation & Label Planning architecture (Milestone E3.17); adds label/guidance relationships on the current graph.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Authoritative Publication & Export architecture (Milestone E3.18); projects validated graph-backed authorship without inventing structure.
- `Documentation/EXPORT_FORMAT.md` — Shared `.jeska` publication contract projected from validated authorship.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for generation defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PAINTING_SYSTEM.md` — Authoritative painting behaviour specification.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
