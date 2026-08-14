# Generation Engine 3 – Geometry Refinement Architecture

**Milestone:** E3.14  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Geometry Refinement  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Geometry Refinement Exists](#why-geometry-refinement-exists)
4. [Guiding Principles](#guiding-principles)
5. [Place in the Generation Pipeline](#place-in-the-generation-pipeline)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Refinement Philosophy](#refinement-philosophy)
9. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
10. [Inputs and Outputs](#inputs-and-outputs)
11. [Refinement Outcomes](#refinement-outcomes)
12. [Lifecycle](#lifecycle)
13. [Ownership](#ownership)
14. [Guarantees](#guarantees)
15. [Extension Philosophy](#extension-philosophy)
16. [Non-Goals for This Document](#non-goals-for-this-document)
17. [Architectural Rules](#architectural-rules)
18. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Geometry Refinement** for Generation Engine 3.

It defines how the engine improves region geometry after construction while preserving the Artwork Plan and artistic intent established upstream.

Region Construction should already produce high-quality Paintable Regions.

Geometry Refinement exists to improve those regions further — not to repair fundamentally poor authoring.

Its responsibility is to enhance the quality, readability, and paintability of authored geometry while remaining faithful to the Artwork Plan.

Geometry Refinement behaves like an artist carefully cleaning and strengthening a finished sketch before beginning the final painting.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms or refinement techniques
- Smoothing, simplification, or optimisation procedures
- Concrete encodings, memory layouts, or persistence schemas

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/REGION_MODEL_ARCHITECTURE.md`
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`

---

## Definition

**Geometry Refinement** is the Generation Engine 3 authoring subsystem that improves the painter-facing geometry and boundary meaning of already constructed Paintable Regions — and may lawfully update topology only when required — while preserving Artistic Intent, the Artwork Plan, and region identity continuity.

It answers:

> How can current authored geometry be improved for clarity, fairness, and paintability without redesigning the artwork?

It does **not** answer:

> What paintable regions should first exist?
> What should the artwork mean artistically?
> What is the generation blueprint?
> Is the artwork ready to publish?

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Artwork planning | What will be created? | Artwork Planning |
| Region construction | What paintable units first realise the plan? | Region Construction |
| **Geometry refinement** | **How is authored geometry improved while preserving intent?** | **Geometry Refinement** |
| Paintability evaluation | Are regions fair and enjoyable to paint? | Paintability Evaluation |
| Label planning | Where should guidance be placed? | Label Planning |
| Quality validation | Does authorship meet the publication bar? | Quality Validation |
| Publication | How is validated authorship projected? | Export |

Geometry Refinement improves.

It does not construct.  
It does not reinterpret.  
It does not validate publication quality.

---

## Why Geometry Refinement Exists

Construction and final painter-ready geometry are different jobs.

Even strong construction benefits from careful strengthening:

| Failure without Geometry Refinement | Consequence |
|-------------------------------------|-------------|
| Provisional geometry becomes final by default | Painters inherit avoidable hostility |
| Fairness improvements require reinterpretation | Intent and plan are silently abandoned |
| Evaluation findings have no lawful mutation owner | Findings become commentary without authorship effect |
| Export or labels “fix” shapes locally | Competing geometric truths appear |
| Painting Engine is asked to compensate | Freehand First boundary erodes |

Geometry Refinement exists so the engine can **incrementally improve authored form** under ownership, without replacing Region Construction or reopening interpretation and planning as casual local taste.

It is not a licence for weak construction. If the Constructed foundation is fundamentally poor, the correct response is to improve construction or fail/review — not to treat refinement as a second construction engine.

---

## Guiding Principles

Geometry Refinement should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same relevant model state, findings, intent, plan, and configuration produce the same refinement outcomes |
| Refine rather than redesign | Improve current authored geometry; do not invent a new artwork |
| Preserve artistic intent | Refinement remains constrained by Artistic Intent / Findings |
| Preserve region identity | Identities remain stable unless an explicit lawful structural change retires/replaces them |
| Improve paintability without replacing construction | Fairness improvements deepen constructed authorship; they do not recreate it from scratch |
| Produce stable geometry for later evaluation | Current refined geometry becomes the unambiguous geometric truth for labels, findings refresh, and validation |
| Remain independent from the Painting Engine | Refinement completes in generation; painting consumes published packages only |
| Respect authored topology | Topology remains coherent; changes are lawful, owned, and intent/plan-constrained |
| Leave planning decisions unchanged | The Artwork Plan remains binding; refinement does not re-plan |
| Fail closed toward honesty | Irreducible hostility under constraints leads to bounded stop / review — not pretended perfection |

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
    ├── Geometry Refinement     ← improves authored geometry
    ├── Label Planning
    ├── Quality Validation
    └── Export
```

### Architectural role

| Layer | Role relative to Geometry Refinement |
|-------|--------------------------------------|
| Region Construction | Creates the Paintable Region foundation refinement improves |
| Paintability Evaluation | Supplies findings and candidates refinement may lawfully act on |
| Artwork Authoring | Execution framework, Authoring Contract, and controlled-loop discipline |
| Region Model | Defines the Paintable Region entities whose geometry is refined |
| Geometry Refinement | Owns refined Geometry and lawful topology/shape updates thereafter |
| Later domains | Label, validate, and publish against current refined geometry |

### Standard ownership chain

Geometry Refinement sits in the **Author** stage of:

> Observe → Interpret → Plan → **Author** → Validate → Publish

It authors geometric improvement. It does not re-observe, re-interpret, re-plan, or publish.

### Relationship to evaluation

Paintability Evaluation annotates; Geometry Refinement mutates owned geometry (and lawful structure).

Typical progressive flow:

```
Constructed
    → Evaluated (findings / candidates)
    → Refined (owned geometric/structural updates)
    → findings refreshed as needed
    → Labelled / Validated / Published
```

Controlled refinement loops may repeat evaluation and refinement under Artwork Authoring stop conditions. Loops remain bounded, deterministic, and intent/plan-constrained.

---

## Responsibilities

Geometry Refinement owns **painter-facing geometric improvement** of constructed regions.

### Core responsibilities

1. **Improve authored geometry**  
   Update current Geometry so region forms are clearer and more intentional for painting.

2. **Improve boundary quality**  
   Strengthen boundary-bearing meaning so edges are fairer, clearer, and more coherent between neighbouring regions.

3. **Improve region readability**  
   Make region extent and separation easier for a painter to understand without abandoning authored structure.

4. **Improve paintability where appropriate**  
   Act on lawful opportunities — including paintability findings and refinement targets — while remaining within intent/plan constraints.

5. **Preserve region identity**  
   Keep identities stable through enrichment; retire/replace identities only through explicit lawful structural change.

6. **Preserve artistic intent**  
   Refuse refinements that abandon emphasis, preservation, or interpretive purpose for local convenience.

7. **Preserve topological consistency**  
   Keep adjacency, hierarchy/grouping, and boundary relationships coherent with current geometry; update topology only when lawful and necessary.

8. **Produce deterministic refinements**  
   Ensure reproducible outcomes for the same inputs and configuration.

9. **Maintain singular geometric truth**  
   Update current Geometry in the Canonical Artwork Model; do not fork a private “fixed” geometry preferred by Export.

10. **Support controlled refinement loops**  
    Accept evaluation-driven re-entry under Artwork Authoring bounds without escaping into unbounded redesign.

### Lawful structural updates

Geometry Refinement may update Region Design only when topology or shape-driven identity relationships must change to honour findings under intent and plan constraints.

Such updates:

- remain owned and explicit
- preserve single-graph continuity
- mark dependent findings/candidates/labels stale until refreshed by their owners
- never become a silent reinterpretation of the artwork’s purpose

If structural change would require a new plan or new artistic intent, refinement must stop and escalate through lawful orchestration — not invent that intent locally.

---

## Non-Responsibilities

Geometry Refinement must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Create new artistic intent | Artistic Interpretation |
| Re-plan the artwork | Artwork Planning |
| Re-interpret observations / rewrite visual evidence | Scene Understanding / Visual Analysis |
| Replace Region Construction as the primary creator of regions | Region Construction |
| Place labels / number guidance | Label Planning |
| Export artwork | Export |
| Decide publication readiness | Quality Validation / Export gate |
| Emit Paintability Findings as if evaluation | Paintability Evaluation |
| Re-admit sources or rewrite Source Identity | Import |
| Rely on Painting Engine compensation | Nobody — fix generation |
| Maintain a shadow geometry store for packaging | Nobody — singular model truth |

Geometry Refinement strengthens constructed authorship. It is not a second construction pipeline, not a planner, and not a publication authority.

---

## Refinement Philosophy

### Refine, never redesign

Refinement starts from authored Paintable Regions and improves their form.

It does not discard the Constructed foundation and invent a new artwork under the guise of cleanup.

If redesign is required, that is an intentional return to construction, planning, or interpretation under Artwork Authoring — not ordinary refinement.

### Preserve artistic intent

Artistic Intent remains an active constraint.

Refinement may improve fairness and clarity. It may not calm away preserved subjects, invent new emphasis, or abandon interpretive posture because a local shape is inconvenient.

### Preserve region identity

Region identity is part of authorship continuity.

Improving a region’s geometry deepens the same region. Identity churn is not a refinement strategy.

Lawful merges/splits, when justified, are explicit structural authorship events with clear predecessor/successor meaning — not anonymous recreation of the page.

### Improve quality incrementally

Refinement improves current geometry toward planned quality posture:

- clearer forms
- fairer boundaries
- more readable units
- better freehand paintability

Improvement is incremental and owned. It is not an unbounded search for a globally different design.

### Maintain deterministic behaviour

The same current geometry, findings, intent, plan, and configuration must yield the same refined outcomes.

Non-reviewable creative drift during refinement is unlawful.

### Respect authored topology

Topology authored at construction is meaningful.

Refinement respects that structure and updates it only when geometric improvement lawfully requires topological currency. It does not casually flatten hierarchy, dissolve groups, or rewrite adjacency for packaging convenience.

### Leave planning decisions unchanged

Budgets, grouping posture, difficulty/fairness posture, and other plan contracts remain binding.

Refinement realises those constraints more cleanly in geometry. It does not renegotiate the blueprint.

### Strengthen, do not launder

Geometry Refinement assumes Region Construction produced a serious foundation.

Using refinement to launder fundamentally poor construction into publishable artwork is an architectural failure. Prefer stronger construction, bounded fail/review, or intentional upstream re-entry.

---

## Relationship to Existing Architecture

### Region Model

`Documentation/REGION_MODEL_ARCHITECTURE.md` defines what a Paintable Region is.

Geometry Refinement **enriches** region meaning — primarily Geometry and boundary-related contents, and lawful topology/identity relationship updates — without redefining the Region Model.

| Region Model concern | Refinement role |
|----------------------|-----------------|
| Geometry | Primary writer after construction |
| Boundary ownership / edge meaning | Updates geometry-bearing boundary relationships |
| Topological relationships | Lawful currency updates when structure must change |
| Region identity | Preserves; retires/replaces only through explicit lawful structural change |
| Paintability / label / quality contents | Does not own; may cause staleness until owners refresh |
| Artistic significance / planning constraints | Remains bound by them; does not rewrite them |

### Artwork Graph

Geometry Refinement updates the current Artwork Graph rather than forking a repair graph.

| Graph contribution | Meaning |
|--------------------|---------|
| Boundary geometry-bearing updates | Stronger edge meaning for neighbouring regions |
| Lawful region relationship updates | Adjacency/hierarchy currency when structure changes |
| Continuity of region nodes | Same authored entities unless explicitly restructured |
| Stale evaluative markers | Findings/candidates dependent on old structure await owner refresh |

Export and labelling must read the same current graph-backed geometry refinement leaves behind.

### Artwork Quality Model

Refinement constructs toward quality dimensions that geometry can influence — especially paintability, boundary quality, region readability, and geometry quality — under planned posture.

It does **not**:

- write the Quality Record
- decide Publication Readiness
- override quality objectives to force completion

Quality Validation judges refined authorship. Refinement’s obligation is to improve form lawfully, not to declare success.

### Artwork Plan

The Artwork Plan remains a binding constraint during refinement.

| Relationship | Meaning |
|--------------|---------|
| Reads | Budgets, grouping targets, difficulty/fairness posture, generation constraints |
| Obeys | Lawful changes remain plan-consistent |
| Does not rewrite | Plan mutation requires intentional re-planning |
| Escalates when blocked | If improvement requires a new plan, stop and orchestrate — do not local-plan |

### Artwork Authoring

Geometry Refinement operates under the Artwork Authoring execution domain and Authoring Contract.

| Artwork Authoring | Geometry Refinement |
|-------------------|---------------------|
| Owns controlled refinement-loop discipline | Performs owned geometric/structural updates inside those loops |
| Forbids silent reinterpretation | Must preserve intent/plan while improving form |
| Requires singular authored truth | Updates current Geometry / lawful Region Design only |

Refinement is progressive enrichment of one authored artwork, not a disconnected cleanup stage with private goals.

### Region Construction

| Region Construction | Geometry Refinement |
|---------------------|---------------------|
| Creates the Region Model / Paintable Regions | Owns Geometry and improves painter-facing form |
| Initialises topology / boundary participation | Updates topology only when lawful and necessary |
| Establishes identity and palette realisation | Preserves identity/palette unless lawful structural change requires identity succession |

Refinement must not absorb construction’s role. Construction remains the primary creator of regions. Geometry ownership belongs to Geometry Refinement (`REGION_CONSTRUCTION_ARCHITECTURE.md`, Milestone E3.23).

### Canonical Artwork Model

Geometry Refinement writes:

| Facet | Refinement contribution |
|-------|-------------------------|
| Geometry | Primary Geometry owner — current geometric authority |
| Region Design | Lawful topology/shape-driven updates only |

It reads Region Design / Region Model, current Geometry (when present), Paintability Findings, and Artwork Representation lineage as constraints and inputs. It does not overwrite upstream intent/plan/representation/evidence facets.

---

## Inputs and Outputs

### Reads

| Input | Source | Purpose |
|-------|--------|---------|
| Region Design / Region Model | Region Construction (+ prior lawful updates) | Structure being refined |
| Current Geometry | Geometry Refinement ownership (when present) | Geometric truth to improve or establish |
| Paintability Findings / candidates | Paintability Evaluation | Lawful improvement targets and advisory options |
| Artistic Intent / Findings | Artistic Interpretation | Binding artistic constraints |
| Artwork Plan | Artwork Planning | Binding plan constraints |
| Artwork Graph relationships | Shared authored truth | Topology/boundary context |
| Authoring configuration | Run configuration | Deterministic refinement posture |
| Artwork Quality Model | Quality architecture | Planned quality posture refinement should honour |

### Refines

| Target | Meaning |
|--------|---------|
| Geometry facet | Becomes current refined painter-facing authority |
| Boundary geometry-bearing meaning | Clearer, fairer shared/owned edges |
| Lawful Region Design topology/shape relationships | Only when required under intent/plan constraints |
| Region identity continuity | Preserved; succession only via explicit lawful structural change |

### Enriches

| Target | Enrichment |
|--------|------------|
| Artwork Graph | Updates geometric/structural currency on the one current graph |
| Canonical Artwork Model Refined-stage completeness | Accumulates refined geometry required for later labelling/validation |
| Downstream readiness | Provides stable current geometry for Label Planning, findings refresh, and Quality Validation |

### Deliberately does not modify

| Forbidden write target | Reason |
|------------------------|--------|
| Source Identity | Owned by Import |
| Scene Understanding / Visual Evidence | Owned by observation stack |
| Artistic Intent / Findings | Owned by Artistic Interpretation |
| Artwork Plan | Owned by Artwork Planning |
| Palette Design identity as a shortcut for poor geometry | Palette identity is not a refinement escape hatch |
| Paintability Findings (as author) | Owned by Paintability Evaluation — refinement may stale them |
| Label Plan | Owned by Label Planning |
| Quality Record / Publication Readiness | Owned by Quality Validation / Export gate |
| Painting Engine runtime state | Outside generation |
| Consumer save / progress data | Jeska application |

---

## Refinement Outcomes

A successful refinement stage produces clearer, more paintable current geometry — not a redesigned artwork and not publication approval.

### Success criteria (architectural)

| Outcome | Meaning |
|---------|---------|
| Clearer geometry | Current region forms are more intentional and painter-facing than the pre-refinement state |
| More paintable regions | Foreseeable freehand hostility is reduced where lawful under intent/plan |
| Improved boundary quality | Shared/owned edges are clearer and fairer |
| Stable topology | Relationships remain coherent; any structural updates are explicit and lawful |
| Identity continuity | Region identity remains stable except for explicit lawful succession |
| Intent preserved | Artistic Intent and Artwork Plan remain intact and binding |
| Singular geometric truth | One current Geometry facet; no shadow repair geometry |
| Improved readiness for evaluation / labelling | Paintability refresh and Label Planning can proceed against current refined form |
| Deterministic closure | Same inputs/configuration yield the same refinement outcomes |

### What success is not

Successful refinement is **not**:

- Creation of a new Artwork Plan
- Re-interpretation of the scene
- Replacement of Region Construction
- Final paintability acceptance alone
- Label placement completeness
- Publication readiness
- Permission to weaken Freehand First
- Unbounded optimisation until a vanity score improves

Those belong elsewhere, or are unlawful.

### Failure posture

If geometry cannot be improved sufficiently under intent/plan constraints:

1. Stop within bounded refinement policy
2. Leave explicit unresolved risk visible via findings/quality pathways
3. Escalate to intentional construction/planning/interpretation re-entry when justified
4. Fail / review rather than invent readiness

Silent redesign to force apparent success is unlawful.

---

## Lifecycle

Geometry Refinement occupies the movement into **Refined** within Artwork Authoring, often after evaluation has attached findings.

```
Planned
    ↓
Constructed          ← Region Construction
    ↓
Evaluated            ← Paintability Evaluation (findings / candidates)
    ↓
Refined              ← Geometry Refinement
    ↓
Labelled             ← Label Planning (against refined geometry)
    ↓
Validated            ← Quality Validation
    ↓
Published            ← Export
```

### Identity through refinement

Refinement enriches authored regions while preserving their identity:

| Before refinement | After lawful refinement |
|-------------------|-------------------------|
| Region identity exists | Same identity (normal case) |
| Provisional / prior geometry | Current refined geometry |
| Topology current for constructed state | Topology current for refined state |
| Findings may target the region | Findings may become stale until refreshed if structure/geometry changed |

Identity preservation is the default. Structural succession is exceptional, explicit, and owned.

### Controlled refinement loops

When Paintability Evaluation or Quality Validation requests further work:

1. Findings/candidates remain explicit in the model/graph
2. Geometry Refinement performs owned updates only
3. Artistic Intent and Artwork Plan constrain lawful change
4. Dependent findings/labels are refreshed by their owners after mutation
5. Stop conditions exist (bounded attempts; irreducible failure → reject/review)
6. Loops never escape into the Painting Engine
7. Re-entry to Construction, Planning, or Interpretation is intentional orchestration, not casual local redesign

### Coherence across evolution

At every refinement step:

- Current Geometry is unambiguous
- Region Design remains coherent with geometry and palette assignment intent
- Diagnostic history may exist, but Export reads only current validated authorship
- Refinement does not create a parallel “cleaned” artwork preferred over the Canonical Artwork Model

---

## Ownership

### What Geometry Refinement owns

- Current Geometry authorship after Region Construction
- Boundary geometry-bearing improvement under that ownership
- Lawful Region Design topology/shape updates required for geometric integrity under intent/plan
- Deterministic refinement outcomes for the same inputs and configuration
- Local coherence of refined geometry and dependent structural currency
- Participation in controlled refinement loops as the mutation owner for geometry

### What it contributes

- Clearer, fairer, more readable painter-facing geometry
- Strengthened boundary meaning between regions
- Stable refined geometric authority for labelling, evaluation refresh, and validation
- Reduced need for Export or Painting Engine to compensate for avoidable hostility
- Continuity of authored region identity through improvement

### What it guarantees

See [Guarantees](#guarantees).

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Region Model definition | `REGION_MODEL_ARCHITECTURE.md` |
| Initial region creation | Region Construction |
| Artwork Plan creation | Artwork Planning |
| Artistic Intent / Findings | Artistic Interpretation |
| Visual evidence | Scene Understanding / Visual Analysis |
| Paintability Findings contents | Paintability Evaluation |
| Label placement | Label Planning |
| Whole-artwork quality record / readiness | Quality Validation |
| Package format / projection | `EXPORT_FORMAT.md` / Export |
| Painting behaviour | Painting Engine / Jeska app |
| Artwork Authoring execution philosophy | Artwork Authoring |

---

## Guarantees

Geometry Refinement guarantees:

1. **Improvement under constraints** — Geometry is refined while Artistic Intent and the Artwork Plan remain binding.
2. **No redesign by stealth** — Refinement does not replace Region Construction or invent a new blueprint.
3. **Identity continuity** — Region identity remains stable except for explicit lawful structural succession.
4. **Singular geometric truth** — Current Geometry is the only geometric authority for later domains in the run.
5. **Topological coherence** — Structural relationships remain consistent with refined geometry.
6. **Determinism** — Same relevant inputs and configuration produce the same refinement outcomes.
7. **Owned mutation only** — Geometry (and lawful Region Design updates) change under this ownership; evaluation annotates rather than silently editing.
8. **Loop discipline** — Evaluation-driven refinement remains bounded and intent/plan-constrained under Artwork Authoring.
9. **Downstream readiness** — Refined geometry is stable enough for labelling, findings refresh, and quality judgement.
10. **Painting Engine independence** — Refinement never relies on runtime compensation.
11. **Fail-closed honesty** — Irreducible problems remain visible; readiness is not invented.
12. **Extensible stability** — Refinement techniques may evolve behind this stable architectural role.

---

## Extension Philosophy

Future refinement techniques will evolve.

The subsystem should allow increasingly sophisticated refinement while preserving its architectural role.

### Stable role under evolution

No matter how refinement methods change, Geometry Refinement remains:

> the subsystem that improves current authored Paintable Region geometry and lawful structural currency while preserving Artistic Intent, the Artwork Plan, and region identity continuity — without constructing, reinterpreting, or publishing.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| Improved refinement methods | Replace techniques behind the same contracts and outcomes |
| Additional finding-driven repair classes | Act on new evaluative markers under the same ownership laws |
| Richer boundary-improvement policies | Deepen Geometry / boundary meaning without forking truth |
| Bounded multi-pass refinement strategies | Remain deterministic and stop-conditioned under Artwork Authoring |
| Studio-guided geometry edits | Write through Geometry Refinement ownership; re-validate later |
| Difficulty/collection-conditioned posture | Via plan/configuration already captured upstream; same role |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Refinement” that rebuilds the artwork from pixels | Steals construction / observation |
| Refinement that rewrites Artistic Intent or Artwork Plan | Steals interpretation / planning |
| Unbounded score-chasing loops as architecture | Violates controlled refinement |
| Private cleaned geometry preferred by Export | Forks authored truth |
| Non-deterministic creative cleanup | Breaks reproducibility |
| Painting Engine completion of unfinished refinement | Violates generation/painting boundary |
| Using refinement to hide construction failure without escalation | Launders poor authorship |

### Configuration vs architecture

Difficulty posture and refinement aggressiveness may vary with configuration already expressed in the plan and run posture.

Architecture must not vary per technique convenience. New methods extend Geometry Refinement under this role; they do not create parallel cleanup pipelines.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Smoothing, simplification, or optimisation techniques
- Merge/split scoring or repair heuristics
- Geometry encodings or boundary representations
- Paintability metric formulas or numeric stop thresholds
- Label placement methods
- Swift types, classes, actors, or orchestration APIs
- UI for refinement inspection
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format

Those belong to later implementation milestones after this architecture is accepted.

---

## Architectural Rules

1. **Geometry Refinement improves authored geometry; it does not construct, reinterpret, or decide publication readiness.**
2. **Refinement preserves Artistic Intent and the Artwork Plan.**
3. **Region identity remains stable unless an explicit lawful structural change occurs.**
4. **After construction, Geometry Refinement is the primary writer of current Geometry.**
5. **Topology may be updated only when lawful and necessary under intent/plan constraints.**
6. **Paintability Evaluation annotates; Geometry Refinement mutates owned geometry/structure.**
7. **There is one current geometric truth — no shadow repair geometry for Export.**
8. **Deterministic inputs must yield deterministic refinement outcomes.**
9. **Controlled refinement loops remain bounded and owned under Artwork Authoring.**
10. **Refinement strengthens construction; it must not become a substitute construction engine.**
11. **Geometry Refinement remains completely independent from the Painting Engine.**
12. **Future techniques extend this role; they do not bypass it or fork parallel geometry pipelines.**

If a proposed change violates these rules, redesign the change — do not let refinement become redesign, re-planning, or runtime compensation.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle; painter-facing authorship over mechanical residue.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; Geometry Refinement domain summary defers to this document for role definition.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model; defines Paintable Region entities whose geometry is refined.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Authoritative Region Construction architecture (Milestone E3.23); creates the Region Model refinement improves without owning Geometry.
- `Documentation/ENGINE3_PHYSICAL_GEOMETRY.md` — Physical contour geometry derived from physical region membership; not a replacement for this semantic Geometry Refinement owner.
- `Documentation/ENGINE3_PHYSICAL_ANNOTATION.md` — Physical numeric annotations bound to physical regions; not Geometry Refinement and not collision-resolved publication labels.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Hosts Geometry and lawful Region Design updates written by refinement.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Relational structure whose geometric/structural currency refinement updates.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Quality posture refinement should honour without emitting final readiness.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Artwork Plan that remains binding during refinement.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Execution domain, Authoring Contract, and controlled refinement-loop discipline.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Authoritative Paintability Evaluation architecture (Milestone E3.15); supplies findings refinement may lawfully act on.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Authoritative Quality Validation architecture (Milestone E3.16); may demand refine without performing refinement.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Authoritative Annotation & Label Planning architecture (Milestone E3.17); plans labels against refined geometry.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; refinement does not publish.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for geometric defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
