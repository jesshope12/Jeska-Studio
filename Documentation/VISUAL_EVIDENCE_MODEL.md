# Generation Engine 3 – Visual Evidence Model

**Milestone:** E3.5  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Visual Evidence Model  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why the Visual Evidence Model Exists](#why-the-visual-evidence-model-exists)
4. [Evidence vs Interpretation](#evidence-vs-interpretation)
5. [Relationship to Prior Architecture](#relationship-to-prior-architecture)
6. [Guiding Principles](#guiding-principles)
7. [Evidence Categories](#evidence-categories)
8. [How Evidence Categories Complement One Another](#how-evidence-categories-complement-one-another)
9. [Evidence Vocabulary Rules](#evidence-vocabulary-rules)
10. [Lifecycle](#lifecycle)
11. [Ownership](#ownership)
12. [Publication Boundary](#publication-boundary)
13. [Extensibility](#extensibility)
14. [Non-Goals for This Document](#non-goals-for-this-document)
15. [Architectural Rules](#architectural-rules)
16. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative definition of **visual evidence** for Generation Engine 3.

It defines **what** categories of visual evidence may exist within the Canonical Artwork Model.

It does **not** define **how** evidence is extracted.

The Visual Evidence Model provides the shared vocabulary every subsystem uses when reasoning about observed source material — before artistic interpretation, planning, geometry authorship, or publication.

This is an architecture specification. It does **not** prescribe:

- Image-processing techniques
- Computer-vision algorithms
- Feature detectors or model architectures
- Swift types, classes, or encodings
- Numerical confidence formulas

Those belong to later implementation milestones.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md`
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — subsystem that populates these evidence categories

---

## Definition

**Visual evidence** is structured, descriptive information about what is present in an admitted source image.

The **Visual Evidence Model** is the architectural catalogue of evidence categories that Generation Engine 3 may collect, preserve, and share.

It answers:

> What kinds of observed facts may the engine know about this source?

It does **not** answer:

> What should this paint-by-number artwork become?
> How should those facts be computed from pixels?

Generation Engine 3 should reason about observed evidence rather than raw pixels as soon as Scene Understanding has written evidence into the Canonical Artwork Model.

---

## Why the Visual Evidence Model Exists

Before artistic interpretation, planning, or geometry generation can occur, the engine needs a structured understanding of the source.

Without a shared evidence model:

| Failure mode | Consequence |
|--------------|-------------|
| Domains invent private observation vocabularies | Inconsistent meaning across the pipeline |
| Pixels remain the only shared medium | Later stages re-observe incompatibly |
| Evidence is conflated with intent | Observation silently becomes authorship |
| Technique-specific outputs become architecture | Every new analyser forks the model |
| Evidence is discarded after one stage | Downstream domains lose grounding |

The Visual Evidence Model exists so Scene Understanding and all later subsystems share one durable vocabulary of observation.

Evidence is the common language of “what was seen.”  
Interpretation is the language of “what we will author.”

---

## Evidence vs Interpretation

Separating evidence from interpretation is a core Generation Engine 3 boundary.

| Visual evidence | Interpretation / authorship |
|-----------------|-----------------------------|
| Descriptive | Normative |
| What is present | What should be emphasised, simplified, preserved, or released |
| Observed | Decided |
| Supports many later choices | Commits one authorship posture |
| Written primarily by Scene Understanding | Written by Artistic Interpretation and later domains |
| Must not create final regions | May eventually lead to authored regions |

### Why evidence is separated from interpretation

1. **Artist-first authorship requires study before decision.**  
   Evidence is the study; intent is the decision.

2. **The same evidence can support different plans.**  
   Difficulty posture or collection style may interpret identical evidence differently.

3. **Evidence remains auditable.**  
   Later trade-offs can be explained against what was observed, not only against final geometry.

4. **Techniques can evolve safely.**  
   Extraction methods may change; evidence categories remain stable contracts.

### Why evidence should be preserved

Evidence should outlive the subsystem moment that created it because later domains need shared grounding:

- Artistic Interpretation judges evidence
- Artwork Planning realises Artistic Intent (not evidence) as an executable Artwork Plan
- Region Construction may cite evidence without re-deriving private vision
- Quality Validation may ask whether authorship remained faithful to intent grounded in evidence
- Studio tooling can explain decisions without reverse-engineering pixels

Discarding evidence after Scene Understanding forces every later domain back to raw pixels — recreating the region-first failure mode the architecture forbids.

### Why evidence supports deterministic decision making

Deterministic evidence enables deterministic downstream reasoning:

- Same source + configuration → same evidence
- Same evidence + same interpretation/planning configuration → same intent/plan trajectory
- Audit and regression can compare evidence states across engine versions

If evidence is non-deterministic or privately recomputed, later “deterministic” domains become illusory.

---

## Relationship to Prior Architecture

```
Source Identity (Import)
    → Visual Evidence (Scene Understanding writes; this model defines categories)
        → Artistic Intent
            → Artwork Plan
                → Region Design / Geometry / …
```

| Document | Role relative to visual evidence |
|----------|----------------------------------|
| Design Principle | Requires artist-first authorship grounded in understanding, not blind segmentation |
| Master Architecture | Places Scene Understanding before interpretation and construction |
| Canonical Artwork Model | Stores evidence inside the Scene Understanding facet |
| Artwork Graph | Holds analysis entities and descriptive relationships expressing evidence |
| Artwork Quality Model | Uses evidence indirectly; does not treat evidence as finished quality |
| Scene Understanding Architecture | Domain that owns observation and the Scene Understanding facet |
| Visual Analysis Architecture | Subsystem that organises, validates, and enriches observations into evidence categories |
| Visual Evidence Model | Authoritative catalogue of evidence categories (what may exist) |

### Authority rule

If documents conflict on **what categories of visual evidence exist**, **this document wins**.

If documents conflict on **who may write observational evidence**, `SCENE_UNDERSTANDING_ARCHITECTURE.md` and `CANONICAL_ARTWORK_MODEL.md` ownership rules win.

---

## Guiding Principles

The Visual Evidence Model should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Evidence for the same admitted source and configuration is reproducible |
| Be independent of algorithms | Categories define meaning; extraction methods are replaceable |
| Preserve information rather than replace it | New evidence enriches; it does not casually erase prior observational truth |
| Support future analysis techniques | New methods deepen categories or add lawful categories without forking vocabulary |
| Avoid duplicated observations | One shared evidence body per run; no competing private observation stores |
| Scale across every artwork type | Same categories for simple and complex sources; density varies |
| Remain independent from the Painting Engine | Evidence is generation-internal authorship support |
| Stay descriptive | Evidence must not smuggle artistic conclusions or final geometry |
| Prefer explicit absence/uncertainty | Weak or missing evidence is recorded as such, not silently invented |
| Outlive creator timing | Evidence remains available after Scene Understanding completes |

---

## Evidence Categories

Categories below are conceptual. They define **what** may be known. They do not define extraction methods.

Not every artwork run must populate every category densely. Absence or sparsity is itself meaningful when recorded through integrity/confidence evidence.

---

### 1. Structural Evidence

**Meaning:** Observed organisation of major forms, masses, and separations in the scene.

Conceptually includes:

- Major forms and masses
- Separations between forms
- Part–whole structural suggestions as observation (not authored hierarchy)
- Candidate subject vs supporting material signals as descriptive structure

Structural evidence answers: *What large organisational pieces appear to exist?*

---

### 2. Colour Evidence

**Meaning:** Observed colour organisation of the source, without committing a painter palette.

Conceptually includes:

- Major colour masses
- Contrast relationships among masses
- Colour dominance / subordination as observed
- Colour transition character at a descriptive level

Colour evidence answers: *How is colour organised in what we see?*  
It is **not** Palette Design.

---

### 3. Spatial Evidence

**Meaning:** Observed spatial arrangement and depth/layering cues.

Conceptually includes:

- Relative position relationships among major forms
- Layering / depth cues
- Occlusion suggestions as evidence
- Foreground / mid / background indications as observation

Spatial evidence answers: *How do observed parts sit in space relative to one another?*

---

### 4. Boundary Evidence

**Meaning:** Observed transition and edge character in the source.

Conceptually includes:

- Prominent transitions between masses
- Soft vs hard transition character as observation
- Ambiguous or weak boundary zones as evidence
- Outer extent / framing cues where relevant

Boundary evidence answers: *Where do visual transitions appear, and what is their character?*  
It is **not** authored Boundary nodes of final paintable geometry.

---

### 5. Continuity Evidence

**Meaning:** Observed continuity and discontinuity across the scene.

Conceptually includes:

- Continuous fields or forms that appear unified
- Breaks, gaps, and interruptions
- Continuity across weak local variation
- Discontinuity that suggests separation without yet authoring regions

Continuity evidence answers: *What appears to belong together, and what appears interrupted?*

---

### 6. Texture Evidence

**Meaning:** Observed surface character and patterning that may later influence interpretation.

Conceptually includes:

- Homogeneous vs variegated surface indications
- Repeated micro-variation fields
- Texture boundaries as descriptive cues
- Noise-like variation distinguished from structural form (as evidence, not discard commands)

Texture evidence answers: *What surface character is present that authorship may later preserve or release?*

---

### 7. Gradient Evidence

**Meaning:** Observed gradual transitions in tone, colour, or value.

Conceptually includes:

- Smooth ramp indications
- Gradient extent and directionality as observation
- Areas where gradation dominates over hard separation

Gradient evidence answers: *Where does the source change gradually rather than abruptly?*  
Interpretation later decides whether gradations become stepped regions, simplified fields, or preserved structure.

---

### 8. Saliency Evidence

**Meaning:** Observed prominence and attention-drawing character in the scene.

Conceptually includes:

- Dominant visual foci
- Secondary supporting areas
- Low-saliency fields
- Relative prominence among structural masses

Saliency evidence answers: *What appears to draw attention in the source?*  
It does **not** decide artistic emphasis by itself; Artistic Interpretation owns that decision.

---

### 9. Similarity Evidence

**Meaning:** Observed likeness and affinity among parts of the scene.

Conceptually includes:

- Visual similarity clusters
- Repeated motif or pattern affinity
- Near-duplicate mass relationships
- Homogeneous-field affinity

Similarity evidence answers: *What looks alike or related as observation?*  
It is evidence for possible later grouping — not a merge command.

---

### 10. Hierarchical Evidence

**Meaning:** Observed nesting and containment suggestions in the scene.

Conceptually includes:

- Forms that appear inside other forms
- Enclave / hole-like observational cues
- Multi-level organisation suggestions
- Group-within-group structural hints as evidence

Hierarchical evidence answers: *What appears nested or contained?*  
Authored parent–child region hierarchy remains a later construction decision.

---

### 11. Scale Evidence

**Meaning:** Observed size relationships and multi-scale organisation.

Conceptually includes:

- Relative scale among major forms
- Coarse scene organisation
- Finer supporting detail cues
- Scale bands at which structure appears meaningful

Scale evidence answers: *At what scales does structure appear?*  
Artistic Interpretation may judge scale evidence when forming Intent; Artwork Planning later budgets complexity from that Intent, not by re-reading scale evidence.

---

### 12. Confidence Evidence

**Meaning:** Explicit markers of observational certainty or weakness attached to other evidence.

Conceptually includes:

- Strong vs weak observation markers
- Ambiguity indicators
- Conflict indicators where evidence categories disagree
- Local uncertainty without converting uncertainty into artistic discard

Confidence evidence answers: *How reliable is this observation as evidence?*  
Weak confidence is still evidence. It must not be silently upgraded into false certainty.

---

### 13. Integrity Evidence

**Meaning:** Run-level status of the observational body as a whole.

Conceptually includes:

- Whether observation completed deterministically for the run
- Whether evidence is sufficient to proceed to interpretation
- Explicit incompleteness or failure of understanding
- Provenance linkage to Source Identity / observation pass identity

Integrity evidence answers: *Is the evidence body coherent and usable as shared foundation?*

---

### Category summary

| Category | Core observational question |
|----------|-----------------------------|
| Structural | What major forms and separations appear? |
| Colour | How is colour organised in the source? |
| Spatial | How are parts arranged in space/depth? |
| Boundary | Where are transitions and what is their character? |
| Continuity | What appears continuous or interrupted? |
| Texture | What surface character is present? |
| Gradient | Where do gradual transitions dominate? |
| Saliency | What appears visually prominent? |
| Similarity | What looks alike or related? |
| Hierarchical | What appears nested or contained? |
| Scale | At what scales does structure appear? |
| Confidence | How strong or ambiguous is an observation? |
| Integrity | Is the evidence body complete and usable? |

---

## How Evidence Categories Complement One Another

Evidence categories are complementary views of one scene. Later domains should read them together.

### Typical complementarities

| Decision later domains may face | Evidence that commonly co-supports it |
|---------------------------------|----------------------------------------|
| What deserves emphasis or calm | Saliency + Structural + Scale |
| What may be releasable noise vs important detail | Texture + Scale + Continuity + Confidence |
| Where separations are trustworthy | Boundary + Continuity + Colour + Confidence |
| How depth/stacking might inform composition | Spatial + Hierarchical + Structural |
| Where similarity might justify economy later | Similarity + Colour + Texture + Continuity |
| How complexity budgets should think | Scale + Structural + Saliency + Integrity |
| Where hard region cuts may be hostile to intent | Gradient + Boundary + Texture |
| Whether interpretation should proceed | Integrity (+ Confidence across key categories) |

### Complementarity rules

1. **No single category is the whole scene.**  
   Structural evidence without colour/spatial context is incomplete grounding.

2. **Categories may tension without failure.**  
   Strong similarity with weak boundary confidence is useful ambiguity for interpretation — not a defect to hide.

3. **Confidence mediates disagreement.**  
   When categories conflict, confidence/integrity evidence makes the conflict explicit.

4. **Later domains synthesise; evidence does not self-author.**  
   Complementarity informs decisions. It does not automatically create regions, palettes, or labels.

5. **Enrichment may deepen links among categories.**  
   Scene Understanding may record that structural mass A relates to colour mass B and spatial layer C — still as observation.

---

## Evidence Vocabulary Rules

1. **Evidence speaks in observations, not commands.**  
   Lawful: “these masses appear similar.”  
   Unlawful as evidence: “merge these into one region.”

2. **Evidence does not commit palette identity.**  
   Colour evidence describes source organisation; Palette Design is authored later.

3. **Evidence does not create final paintable geometry.**  
   Boundary/continuity evidence is observational; authored Boundaries belong to construction/refinement.

4. **One shared vocabulary per run.**  
   Domains must not invent synonymous private categories that redefine the same meaning.

5. **Explicit absence is preferred to invention.**  
   Missing texture evidence should be recorded as absent/weak via confidence/integrity — not fabricated.

6. **Algorithm independence.**  
   Two different extraction techniques may populate the same category if they preserve category meaning and determinism.

---

## Lifecycle

### When evidence is created

| Moment | Evidence state |
|--------|----------------|
| Before Import admission | No visual evidence in-model |
| After Import | Source Identity exists; evidence not yet written |
| During / after Scene Understanding | Visual evidence is created as the Scene Understanding facet content and descriptive graph enrichment |
| Understood lifecycle stage | Evidence body is current for the run |

Scene Understanding is the creation point for observational visual evidence.

### How evidence is enriched

- Scene Understanding may deepen evidence within its ownership during the observation pass (including multi-scale enrichment).
- Future observational techniques under Scene Understanding may enrich categories without changing category meaning.
- Enrichment adds or clarifies observational content. It does not replace Source Identity.
- Later domains may **reference** evidence and add authorship facets that cite it. That is not evidence enrichment; that is authorship built on evidence.

### What remains immutable (within a completed observation pass)

Once Scene Understanding has established the current evidence body for the run:

| Immutable without intentional re-run | Reason |
|--------------------------------------|--------|
| Observational meaning already written as current evidence | Prevents silent rewriting by later domains |
| Provenance linkage to Source Identity / observation pass | Preserves auditability |
| Integrity outcome of that observation pass | Prevents forged “understood” state |

Later domains must not quietly edit evidence to justify geometry convenience.

### What may be refined

| Refinement kind | Lawfulness |
|-----------------|------------|
| Intentional Scene Understanding re-run producing a new observation pass | Lawful; invalidates dependent authorship facets per Canonical Artwork Model rules |
| Deepening evidence during the owning observation pass before it is marked current | Lawful under Scene Understanding ownership |
| “Fixing” evidence inside Paintability Evaluation, Geometry Refinement, Export, or Painting Engine | **Unlawful** |
| Replacing evidence with authored regions and discarding observational truth | **Unlawful** |

Refinement of **authored geometry** is not refinement of visual evidence. Those are different truths.

### What is preserved throughout the pipeline

Visual evidence remains available from Understood through Validated / Published authorship as generation-internal grounding:

```
Evidence (durable)
  → Intent / Plan / Regions / Geometry / Labels / Quality
```

Dependent facets may be rewritten by their owners. Evidence remains unless an intentional new observation pass supersedes it.

### What is published vs internal

| Evidence destiny | Rule |
|------------------|------|
| Internal to Generation Engine 3 / Studio | Default — evidence supports authorship, audit, reopen, regeneration |
| Published in `.jeska` | **Not required** as consumer painting authority |
| May appear in Studio working persistence | Yes, when needed to reopen/continue authorship |
| May be optionally packaged in future format versions | Only if `EXPORT_FORMAT.md` explicitly opts in |

Painters do not need the Visual Evidence Model to paint. They need projected geometry, palette, and guidance assets.

---

## Ownership

### Create / enrich / consume / validate

| Party | Creates evidence | Enriches evidence | Consumes evidence | Validates evidence |
|-------|------------------|-------------------|-------------------|--------------------|
| Import | No (creates Source Identity only) | No | Provides admitted source for observation | Source admission suitability |
| Scene Understanding | **Yes — domain owner of observational evidence** | **Yes — via Visual Analysis under domain ownership** | Admitted source / Source Identity | Domain-level observational success |
| Visual Analysis | **Yes — analytical producer of structured evidence** | **Yes — within observation pass** | Admitted source / Source Identity / evidence contracts | Observational integrity, consistency, lineage of evidence body |
| Artistic Interpretation | No | No | **Primary consumer** for intent decisions | May require integrity sufficiency before interpreting |
| Artwork Planning | No | No | No — plans from Artistic Intent only | Requires Intent / Interpretation Confidence sufficiency, not evidence re-consumption |
| Region Construction | No | No | Supporting evidence consumer | Must not treat evidence as final regions |
| Paintability Evaluation | No | No | Optional context only | Validates authored paintability, not scene evidence meaning |
| Geometry Refinement | No | No | Optional provenance/context | Must not rewrite evidence |
| Label Planning | No | No | Not a primary evidence authority | — |
| Quality Validation | No | No | May assess grounding of authorship vs intent/evidence | Validates artwork quality; may check evidence integrity preconditions |
| Export | No | No | Does not publish evidence as painting authority by default | Package conformance only |
| Studio tooling | No | No (except requesting intentional re-run) | Inspection / explanation | Human review support |
| Painting Engine | No | No | **Prohibited** from using generation evidence as runtime authority | — |

### Who is prohibited from altering evidence

| Party | May alter current visual evidence? |
|-------|------------------------------------|
| Scene Understanding / Visual Analysis (owning observation pass / intentional re-run) | **Yes** |
| Artistic Interpretation and all later generation domains | **No** |
| Export | **No** |
| Painting Engine | **No** |
| Consumer apps / save systems | **No** |
| Ad hoc “repair” utilities that rewrite evidence to force geometry | **No** |

### Ownership laws

1. Scene Understanding owns the observational domain and facet; Visual Analysis owns analytical production of structured evidence into that facet.
2. Later domains consume evidence; they do not become alternate evidence authors.
3. Citing evidence in intent/plan/region provenance is allowed; overwriting evidence is not.
4. Paintability findings and quality records are **not** visual evidence categories. They are evaluative authorship artefacts defined elsewhere.
5. Private per-domain observation caches must not become a second evidence authority.

---

## Publication Boundary

```
Visual Evidence (internal authorship grounding)
    → Intent / Plan / Authored structure
        → Validated model
            → .jeska projection (geometry, palette, guidance assets)
                → Painting Engine (consume package only)
```

### Boundary rules

1. Visual evidence is generation-internal by default.
2. Export must not invent consumer geometry from evidence while bypassing authored validated structure.
3. Consumers must not reconstruct visual evidence from preview/line-art and treat it as Generation Engine 3 truth.
4. Absence of evidence in `.jeska` is expected and correct under current ecosystem contracts.

---

## Extensibility

The Visual Evidence Model is designed for multi-year observational evolution.

### Lawful extension patterns

- Deepen meaning inside an existing category without changing its observational role
- Add a new category when a genuinely new kind of observation is needed — with explicit definition here first
- Allow replaceable extraction techniques behind stable categories
- Add richer confidence/integrity articulations
- Add Studio-facing explanations that display shared evidence, not private forks
- Support sparse population for simple artworks and dense population for complex ones under the same catalogue

### Unlawful extension patterns

- Technique-named categories that exist only to mirror one algorithm’s outputs
- Categories that are secretly commands (“MustMerge”, “FinalRegion”)
- Parallel evidence vocabularies per subsystem
- Non-deterministic evidence presented as authoritative
- Moving evidence mutation into Painting Engine runtime

### Algorithm independence rule

A future analyser may change **how** structural or saliency evidence is obtained.

It may not redefine **what** structural or saliency evidence means, and may not bypass this catalogue with a side channel.

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Extraction algorithms or image-processing methods
- Machine-learning architectures
- Concrete schemas, tensors, maps, or file encodings
- Numerical confidence equations
- Swift types or storage layouts
- Thresholds for “enough evidence”
- UI for evidence visualisation
- Changes to Artistic Interpretation internals beyond consumption contracts
- Changes to Freehand First, Painting Engine behaviour, or `.jeska` format

Those belong to later milestones after this evidence architecture is accepted.

---

## Architectural Rules

1. **The Visual Evidence Model defines what observational evidence may exist — not how it is extracted.**
2. **Generation Engine 3 reasons about structured evidence rather than raw pixels once evidence is written.**
3. **Evidence is descriptive; interpretation and authorship remain separate.**
4. **Evidence is preserved for the run and outlives the timing of Scene Understanding’s execution.**
5. **Scene Understanding is the primary creator and observational enricher of visual evidence.**
6. **Later domains consume evidence; they do not silently alter it.**
7. **One shared evidence vocabulary exists per authoring run — no competing observation stores.**
8. **Evidence categories complement one another; no single category is the whole scene.**
9. **Visual evidence is internal to generation by default and is not consumer painting authority.**
10. **The Painting Engine is prohibited from altering or redefining visual evidence.**
11. **Future techniques must extend this model rather than fork private evidence languages.**
12. **Determinism applies to evidence for the same admitted source and configuration.**

If a proposed feature cannot express its observations in this model, redesign the feature — do not bypass the evidence vocabulary.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architectural specification.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Stores visual evidence inside the Scene Understanding facet.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Descriptive analysis entities/relationships that express evidence.
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Shared quality target; evidence supports later quality-capable authorship.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Domain that owns observational evidence; observation catalogue defers to this document for category authority.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Authoritative Visual Analysis architecture (Milestone E3.6); populates and validates evidence under Scene Understanding.
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Authoritative Artistic Interpretation architecture (Milestone E3.20); judges artistic significance of evidence without rewriting it.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Authoritative Artwork Planning architecture (Milestone E3.21); plans from Artistic Intent only — not Visual Evidence.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.9); may consult evidence as supporting context; must not rewrite it.
- `Documentation/EXPORT_FORMAT.md` — Publication contract; evidence is not required consumer painting data.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for generation defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
