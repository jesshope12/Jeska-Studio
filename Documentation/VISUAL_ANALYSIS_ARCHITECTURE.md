# Generation Engine 3 – Visual Analysis Architecture

**Milestone:** E3.6  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Visual Analysis  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Visual Analysis Exists](#why-visual-analysis-exists)
4. [Guiding Principles](#guiding-principles)
5. [Place in the Architecture](#place-in-the-architecture)
6. [Responsibilities](#responsibilities)
7. [Non-Responsibilities](#non-responsibilities)
8. [Relationship to Existing Architecture](#relationship-to-existing-architecture)
9. [Inputs and Outputs](#inputs-and-outputs)
10. [Evidence Integrity](#evidence-integrity)
11. [Lifecycle](#lifecycle)
12. [Ownership](#ownership)
13. [Guarantees](#guarantees)
14. [Extension Philosophy](#extension-philosophy)
15. [Non-Goals for This Document](#non-goals-for-this-document)
16. [Architectural Rules](#architectural-rules)
17. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Visual Analysis** for Generation Engine 3.

It defines the subsystem responsible for transforming raw observational access to an admitted source into structured content conforming to the Visual Evidence Model.

Visual Analysis does not interpret artistic meaning.  
It does not make planning decisions.  
It does not generate geometry.

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Computer-vision techniques or algorithms
- Feature detectors, model architectures, or parameter tables
- Concrete encodings for evidence

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md`
- `Documentation/VISUAL_EVIDENCE_MODEL.md`
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — primary consumer of stable Visual Evidence (Milestone E3.20)

---

## Definition

**Visual Analysis** is the Generation Engine 3 subsystem that analyses an admitted source and populates the Visual Evidence Model with reliable, deterministic structured evidence.

It answers:

> What can we confidently observe?

It does **not** answer:

> What should the artwork become?

### Separation of concerns

Generation Engine 3 separates observation from interpretation.

| Concern | Owner |
|---------|-------|
| Observation domain / lifecycle stage | Scene Understanding |
| Structured evidence vocabulary (what may exist) | Visual Evidence Model |
| Organisation, validation, and enrichment of observations into that vocabulary | **Visual Analysis** |
| Artistic meaning and authorship decisions | Artistic Interpretation and later domains |

Visual Analysis is the analytical engine of Scene Understanding. It is not a later authorship stage and not a substitute for interpretation.

---

## Why Visual Analysis Exists

Having a Visual Evidence Model is not enough. The engine also needs a dedicated architectural responsibility for producing that evidence well.

Without Visual Analysis as a distinct subsystem role:

| Failure mode | Consequence |
|--------------|-------------|
| Raw observations remain unstructured | Later domains cannot share a stable evidence vocabulary |
| Scene Understanding becomes an opaque “vision blob” | Integrity, lineage, and uncertainty are not reviewable |
| Every new analyser invents private output shapes | Competing evidence dialects reappear |
| Uncertainty is collapsed too early | Interpretation inherits false certainty |
| Evidence is silently replaced during “cleanup” | Determinism and auditability collapse |

Visual Analysis exists to turn observational access into **trustworthy structured evidence** that Artistic Interpretation and every later evidence consumer can rely on.

---

## Guiding Principles

Visual Analysis should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same admitted source and configuration produce the same structured evidence |
| Preserve observational truth | Organise and validate; do not invent artistic conclusions |
| Never perform artistic interpretation | No emphasise / simplify / preserve / discard authorship decisions |
| Avoid implementation-specific assumptions | Architecture must not depend on one analyser technique |
| Support continuous evolution | New evidence producers may plug in without changing subsystem role |
| Produce trustworthy evidence | Integrity, consistency, and uncertainty are first-class |
| Remain independent from the Painting Engine | Analysis is generation-internal |
| Prefer explicit uncertainty over false precision | Weak observation remains weak in the evidence body |
| No silent replacement | Evidence updates follow ownership and lineage rules |
| Serve Scene Understanding’s contracts | Writes through the Scene Understanding facet / descriptive graph enrichment |

---

## Place in the Architecture

### Pipeline position

Visual Analysis does **not** insert a new top-level pipeline stage after Scene Understanding.

It operates **within** the Scene Understanding stage:

```
Import
    ↓
Scene Understanding
    └── Visual Analysis   ← organises observations into Visual Evidence
    ↓
Artistic Interpretation   ← consumes stable structured evidence
    ↓
Artwork Planning
    …
```

### Layering

```
Scene Understanding domain
 ├── Observational responsibility and facet ownership
 ├── Visual Analysis subsystem
 │    ├── populate Visual Evidence Model categories
 │    ├── validate observational integrity
 │    └── enrich descriptive Artwork Graph meaning
 └── Current Scene Understanding facet (structured evidence body)
```

### Architectural questions by layer

| Layer | Question |
|-------|----------|
| Scene Understanding | Are we observing before interpreting, and is understanding current for the run? |
| Visual Analysis | What can we confidently observe, and is that evidence structured and coherent? |
| Visual Evidence Model | What categories of evidence may exist? |
| Artistic Interpretation | Given that evidence, what should the artwork emphasise, simplify, or preserve? |

---

## Responsibilities

Visual Analysis owns the production quality of structured observational evidence.

### Core responsibilities

1. **Transform observations into structured evidence**  
   Convert observational access to the admitted source into evidence organised by the Visual Evidence Model.

2. **Populate evidence categories**  
   Fill lawful categories (structural, colour, spatial, boundary, continuity, texture, gradient, saliency, similarity, hierarchical, scale, confidence, integrity, and future lawful categories).

3. **Maintain evidence consistency**  
   Keep category content mutually coherent enough to form one shared evidence body for the run.

4. **Validate observational integrity**  
   Establish whether the evidence body is complete, deterministic, and sufficient to proceed to interpretation.

5. **Preserve uncertainty where appropriate**  
   Record weak, ambiguous, or conflicting observations through confidence/integrity meaning rather than forcing false certainty.

6. **Establish evidence lineage**  
   Keep structured evidence traceable to Source Identity and the observation pass that produced it.

7. **Enrich descriptive graph meaning**  
   Express structured evidence as analysis entities and descriptive relationships in the Artwork Graph.

8. **Supply trustworthy evidence to later domains**  
   Leave a stable evidence body that Artistic Interpretation and other consumers can read without re-analysing pixels as their primary contract.

### Responsibility boundary in one sentence

Visual Analysis structures and validates what can be observed; it does not decide what the artwork should become.

---

## Non-Responsibilities

Visual Analysis must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Make artistic decisions | Artistic Interpretation |
| Simplify artwork for painting | Interpretation / Planning / later refinement |
| Merge or split authored regions | Region Construction / Geometry Refinement |
| Optimise paintability | Paintability Evaluation / Geometry Refinement |
| Generate final paintable geometry | Region Construction / Geometry Refinement |
| Plan artwork complexity / palette strategy | Artwork Planning |
| Place labels | Label Planning |
| Judge finished artwork quality | Quality Validation |
| Redefine evidence categories | Visual Evidence Model (architecture) |
| Re-admit source material | Import |
| Modify Artistic Intent, Artwork Plan, Region Design, Geometry, Label Plan, Quality Record, or Publication Readiness | Their owning domains |
| Compensate inside the Painting Engine | Nobody — fix generation instead |

If a proposed Visual Analysis feature requires any prohibited action, it is mis-scoped.

---

## Relationship to Existing Architecture

### Scene Understanding

| Relationship | Meaning |
|--------------|---------|
| Scene Understanding | Domain that owns observation and the Scene Understanding facet |
| Visual Analysis | Subsystem that performs structured evidence production for that domain |

Scene Understanding remains the pipeline domain and facet owner.  
Visual Analysis remains the analytical producer operating under that ownership.

Visual Analysis must not become a parallel observational authority outside Scene Understanding.

### Visual Evidence Model

| Relationship | Meaning |
|--------------|---------|
| Visual Evidence Model | Defines **what** evidence categories may exist |
| Visual Analysis | Populates, organises, validates, and enriches evidence **into** those categories |

Visual Analysis must conform to the Visual Evidence Model. It must not invent a private evidence dialect.

### Canonical Artwork Model

Visual Analysis writes structured evidence into the Scene Understanding facet of the Canonical Artwork Model.

It enriches the authored truth with observational content. It does not replace Source Identity or create later authorship facets.

### Artwork Graph

Visual Analysis contributes descriptive analysis entities and descriptive relationships that express structured evidence.

It does not create authored regions, boundaries, labels, or evaluative quality annotations.

### Artwork Quality Model

Visual Analysis does not score finished artwork quality.

It contributes indirectly by producing trustworthy evidence that later quality-capable authorship can build on, and by recording integrity/confidence so interpretation does not proceed on pretended understanding.

Paintability Findings and Quality Records are not Visual Analysis outputs.

---

## Inputs and Outputs

### Reads

| Input | Source | Purpose |
|-------|--------|---------|
| Source Identity | Import via Canonical Artwork Model | Provenance and run linkage |
| Admitted source access | Import contract | Material to analyse |
| Authoring configuration (conceptual) | Run configuration | Deterministic analysis posture / enabled evidence families — not artistic style decisions |
| Visual Evidence Model contracts | Architecture | Category vocabulary and evidence rules |

Visual Analysis does not require Artistic Intent, Artwork Plan, regions, labels, or quality records.

### Creates

| Output | Destination | Purpose |
|--------|-------------|---------|
| Structured visual evidence body | Scene Understanding facet | Shared observational foundation |
| Descriptive analysis entities | Artwork Graph | Addressable observational nodes |
| Descriptive relationships | Artwork Graph | Links expressing complementary evidence |
| Integrity / confidence outcomes | Evidence body | Trust and sufficiency signalling |
| Evidence lineage markers | Evidence body | Traceability to source and observation pass |

### Enriches

- Evidence categories within the owning observation pass
- Descriptive graph meaning expressing those categories
- Uncertainty and integrity articulation as analysis completes

### Validates

- Internal consistency of the structured evidence body
- Observational integrity sufficient (or not) for interpretation to proceed
- Conformance of produced content to Visual Evidence Model category meaning
- Deterministic completeness of the observation pass result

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
| Published package contents | Owned by Export |
| Visual Evidence Model category definitions | Architecture documents, not runtime mutation |

---

## Evidence Integrity

Evidence integrity is an architectural obligation of Visual Analysis. Exact checks are later concerns; principles are not.

### Internal consistency

Structured evidence must form one coherent body:

- Category content does not silently contradict without an explicit confidence/conflict marker
- Graph entities expressing evidence agree with the facet’s current evidence meaning
- Sparse or absent categories are represented honestly rather than filled with invented certainty

### Traceability and lineage

Every current evidence body must remain traceable to:

- Artwork / authoring run identity
- Source Identity
- Observation pass identity
- Conceptual analysis posture / configuration used for that pass

Lineage makes replay, audit, and intentional re-analysis possible.

### Preservation of uncertainty

Visual Analysis must preserve uncertainty where observation is weak:

| Lawful | Unlawful |
|--------|----------|
| Record low confidence / ambiguity | Upgrade weak observation to false certainty for convenience |
| Leave a category sparse with integrity notes | Fabricate missing category content |
| Surface conflicts among categories | Hide conflicts by deleting one side silently |

Uncertainty is evidence. Collapsing it early is interpretation by stealth.

### Deterministic outputs

For the same admitted source and configuration, Visual Analysis must produce the same structured evidence body and integrity outcome.

Non-deterministic exploration may not be presented as authoritative evidence.

### No silent replacement of observations

Within a completed observation pass, current structured evidence must not be silently rewritten by later domains or by ad hoc “cleanup.”

Lawful replacement requires:

1. An intentional new observation pass under Scene Understanding / Visual Analysis ownership, or
2. Enrichment still inside the owning pass before evidence is marked current — under the same ownership and lineage rules

Silent replacement to justify later geometry is forbidden.

### Evidence lineage across enrichment

When Visual Analysis enriches evidence during a pass:

- Enrichment extends lineage; it does not erase provenance
- Later enrichment must remain attributable to the same observation pass
- Consumers must always know which evidence body is current

---

## Lifecycle

### When Visual Analysis runs

| Lifecycle stage | Visual Analysis state |
|-----------------|-----------------------|
| Sourced | Not eligible |
| Admitted | Eligible after Source Identity and source access exist |
| Understood | Structured evidence current; integrity outcome recorded |
| Interpreted and beyond | Evidence remains stable input; Visual Analysis does not keep authoring |

### Stabilisation for Artistic Interpretation

Visual Analysis completes when:

1. Structured evidence has been written into the Scene Understanding facet
2. Descriptive graph enrichment expresses that evidence
3. Integrity evidence states whether interpretation may proceed
4. The evidence body is marked current for the run

Artistic Interpretation then consumes that stable evidence. It must not require Visual Analysis to keep mutating evidence during interpretation.

### Re-analysis

Intentional re-run of Scene Understanding / Visual Analysis produces a new observation pass:

- New structured evidence becomes current
- Dependent authorship facets invalidate under Canonical Artwork Model rules
- Prior evidence may remain as diagnostic history but must not compete as export/interpretation authority

---

## Ownership

### What Visual Analysis owns

- The analytical production of structured visual evidence conforming to the Visual Evidence Model
- Observational integrity validation for that evidence body
- Confidence/uncertainty articulation within evidence
- Evidence lineage for the observation pass it produces
- Descriptive analysis entities/relationships it creates to express evidence
- Deterministic behaviour of evidence production for the same inputs and configuration

### What it contributes

- Trustworthy shared evidence for the pipeline
- A stable bridge from admitted source access to artist-first interpretation
- Explicit integrity and uncertainty that prevent false observational certainty
- Extensible production surface for future analysers behind one role

### What it guarantees

See [Guarantees](#guarantees).

### What it deliberately does not own

| Concern | Owner |
|---------|-------|
| Source admission | Import |
| Scene Understanding domain / facet ownership at pipeline level | Scene Understanding |
| Evidence category definitions | Visual Evidence Model |
| Artistic intent | Artistic Interpretation |
| Artwork plan / palette strategy | Artwork Planning |
| Regions, boundaries, geometry | Region Construction / Geometry Refinement |
| Paintability judgement | Paintability Evaluation |
| Labels | Label Planning |
| Final quality assessment | Quality Validation |
| Package publication | Export |
| Painting behaviour | Painting Engine / Jeska app |

Facet ownership clarification:

- **Scene Understanding** owns the Scene Understanding facet as a Canonical Artwork Model facet.
- **Visual Analysis** owns producing the structured evidence content that populates that facet under Scene Understanding’s domain responsibility.

There is one observational authority, not two competing writers.

---

## Guarantees

Visual Analysis guarantees:

1. **Determinism** — Same admitted source and configuration yield the same structured evidence and integrity outcome.
2. **Model conformance** — Produced evidence conforms to Visual Evidence Model category meaning.
3. **Descriptive purity** — Outputs remain observational; they are not artistic conclusions or final regions.
4. **Integrity signalling** — Success, insufficiency, and failure are explicit; pretended understanding is forbidden.
5. **Uncertainty preservation** — Weak or conflicting observations remain visible through confidence/integrity meaning.
6. **Lineage** — Current evidence remains traceable to source and observation pass.
7. **Stability for downstream use** — Once current, evidence is a stable input for Artistic Interpretation until intentional re-analysis.
8. **No competing dialect** — Visual Analysis does not publish a private evidence language beside the Visual Evidence Model.
9. **Painting Engine independence** — No runtime dependency on painting behaviour.

---

## Extension Philosophy

Future visual analysers will be added over time.

The architecture must allow new evidence producers without changing Visual Analysis’s role.

### Stable role under evolution

No matter how many analysers exist, Visual Analysis remains:

> the subsystem that organises, validates, and enriches observations into trustworthy Visual Evidence Model content for Scene Understanding.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| New analyser producing structural or saliency evidence | Plug into Visual Analysis behind existing category contracts |
| Additional evidence family enabled by configuration | Populate lawful categories; keep role unchanged |
| Richer confidence / conflict articulation | Deepen integrity/confidence evidence |
| Multi-analyser composition | Compose deterministic producers into one current evidence body with lineage |
| Replaceable producer strategies | Swap techniques without changing subsystem boundaries |
| Studio inspection of analysis outputs | Visualise shared evidence; do not fork private truth |

### Determinism under extension

Multiple producers are lawful only if composition remains deterministic:

1. Producer set and configuration are explicit for the observation pass.
2. Composition rules do not depend on race, wall-clock time, or hidden randomness.
3. The result is still one current evidence body, not several competing bodies.
4. Integrity/lineage describe the composed result.

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| Analyser that emits final regions or merge commands | Violates descriptive purity |
| Analyser that writes Artistic Intent | Steals interpretation |
| Side-channel evidence ignored by Visual Evidence Model | Forks vocabulary |
| Non-deterministic ensemble presented as authority | Breaks reproducibility |
| Painting Engine “re-analysis” at paint time | Violates generation/painting boundary |
| Later domains silently re-running analysis to justify geometry | Bypasses intentional observation-pass rules |

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Computer-vision algorithms or image-processing techniques
- Machine-learning architectures
- Producer APIs or Swift types
- Numerical confidence formulas or integrity thresholds
- Scheduling/parallelism strategies for analysers
- UI for analysis visualisation
- Changes to Artistic Interpretation beyond consumption of stable evidence
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format

Those belong to later milestones after this architecture is accepted.

---

## Architectural Rules

1. **Visual Analysis produces structured visual evidence; it does not author artwork.**
2. **Visual Analysis answers what can be confidently observed — not what the artwork should become.**
3. **Visual Analysis operates within Scene Understanding; it is not a separate authorship stage.**
4. **Produced evidence must conform to the Visual Evidence Model.**
5. **Evidence integrity, uncertainty, and lineage are architectural obligations.**
6. **Once current, evidence is a stable input for Artistic Interpretation until intentional re-analysis.**
7. **Visual Analysis must never make artistic, planning, geometric, labelling, or paintability decisions.**
8. **New analysers extend Visual Analysis behind stable contracts; they do not change its role.**
9. **There is one current evidence body per observation pass — no competing dialects.**
10. **Visual Analysis remains completely independent from the Painting Engine.**
11. **Silent replacement of observational evidence by later domains is forbidden.**
12. **Determinism applies to structured evidence production for the same admitted source and configuration.**

If a proposed change violates these rules, redesign the change — do not weaken the analysis/interpretation boundary.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architectural specification.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Stores structured evidence in the Scene Understanding facet.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Descriptive analysis entities/relationships produced with evidence.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Shared quality target; analysis supports later quality-capable authorship.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Observation domain that Visual Analysis serves.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Authoritative catalogue of evidence categories Visual Analysis populates.
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Authoritative Artistic Interpretation architecture (Milestone E3.20); consumes stable Visual Evidence as interpretive input.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Authoritative Artwork Planning architecture (Milestone E3.21); plans from Artistic Intent only — not Visual Evidence.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.9); consumes planned authorship path; must not become a second analysis authority.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; structured evidence is not consumer painting authority by default.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for generation defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
