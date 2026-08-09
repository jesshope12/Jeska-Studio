# Generation Engine 3 – Artwork Quality Model

**Milestone:** E3.3  
**Version:** 1.0.0  
**Status:** Authoritative Architecture — Artwork Quality Model  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why the Artwork Quality Model Exists](#why-the-artwork-quality-model-exists)
4. [Why Quality Must Be Defined Before Algorithms](#why-quality-must-be-defined-before-algorithms)
5. [Relationship to Prior Architecture](#relationship-to-prior-architecture)
6. [Guiding Principles](#guiding-principles)
7. [Quality Dimensions](#quality-dimensions)
8. [Dimension Interactions and Trade-offs](#dimension-interactions-and-trade-offs)
9. [Quality Throughout the Pipeline](#quality-throughout-the-pipeline)
10. [Quality Evidence in the Canonical Artwork Model](#quality-evidence-in-the-canonical-artwork-model)
11. [Ownership](#ownership)
12. [Publication Gate](#publication-gate)
13. [Difficulty, Collections, and Scale](#difficulty-collections-and-scale)
14. [Extensibility and Continuous Improvement](#extensibility-and-continuous-improvement)
15. [Non-Goals for This Document](#non-goals-for-this-document)
16. [Architectural Rules](#architectural-rules)
17. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative definition of **artwork quality** for Generation Engine 3.

Every subsystem should ultimately optimise toward this model. Every architectural decision should improve one or more quality dimensions — or at minimum avoid harming them without an explicit, lawful trade-off.

Generation Engine 3 is **not** trying to maximise segmentation accuracy.

It is trying to maximise **paint-by-number artwork quality**: beauty, paintability, fairness, readability, compositional integrity, and faithfulness to artistic intent.

This is an architecture specification. It does **not** prescribe:

- Numerical scoring formulas or weights
- Algorithms for measuring dimensions
- Swift types, classes, or protocols
- Threshold tables or pass/fail equations

Those belong to later measurement and implementation milestones. This document defines what quality means, how dimensions interact, who owns quality information, and how quality guides the engine over years of development.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md`

---

## Definition

The **Artwork Quality Model** is the shared target that defines what constitutes premium-quality paint-by-number artwork inside Generation Engine 3.

It answers:

> What must be true of an authored artwork for Jeska to consider it high quality — beautiful to look at as a design, enjoyable and fair to paint, and faithful to the artistic intent of the source?

The model is a multi-dimensional architectural standard, not a single score.

A generation run succeeds only when the authored result meets this quality target sufficiently for publication — not when every pipeline stage merely emitted an artefact.

---

## Why the Artwork Quality Model Exists

Without an explicit quality model, engines drift toward whatever is easiest to compute:

| Drift without a quality model | Consequence |
|-------------------------------|-------------|
| Maximise pixel similarity | Noisy micro-regions and hostile painting |
| Maximise region count or minimisation alone | Chaotic or barren compositions |
| Treat quality as a final polish pass | Defects locked in by earlier stages |
| Let each domain invent private “good enough” | Inconsistent artwork character across the pipeline |
| Push unfair geometry to the Painting Engine | Runtime compensation that violates Freehand First |

The Artwork Quality Model exists so Generation Engine 3 can make artist-first trade-offs against a shared definition of success.

Quality is the product. Algorithms are means.

---

## Why Quality Must Be Defined Before Algorithms

Algorithms optimise what architecture rewards.

If quality is undefined, implementers will inevitably optimise:

- Segmentation purity
- Colour-distance minima
- Stage runtime
- Local geometric neatness

Those may correlate with quality sometimes. They are not quality.

Defining the Artwork Quality Model first ensures that later algorithms, metrics, and refinement strategies are judged by painter-facing outcomes:

1. **Shared target** — Domains aim at the same definition of success.
2. **Lawful trade-offs** — Conflicts between dimensions are reasoned, not accidental.
3. **Validation meaning** — Quality Validation asks the right question, not only “did stages complete?”
4. **Maintainability** — Future contributors can evaluate changes against stable dimensions.
5. **Independence from convenience** — Implementation difficulty never redefines what good artwork is.

Quality before algorithms is how Generation Engine 3 stays an artwork authoring system rather than a segmentation toolkit.

---

## Relationship to Prior Architecture

```
Design Principle
    → Master Architecture
        → Canonical Artwork Model   (authored truth)
            → Artwork Graph         (relational organisation)
                → Artwork Quality Model  (shared success target)
```

| Document | Role relative to quality |
|----------|--------------------------|
| Design Principle | Declares that artwork quality outranks implementation convenience |
| Master Architecture | Establishes quality as first-class architecture and validation philosophy |
| Canonical Artwork Model | Stores Paintability Findings, Quality Record, and Publication Readiness |
| Artwork Graph | Localises quality findings on regions, boundaries, labels, and groups |
| Artwork Quality Model | Defines the dimensions and trade-off reasoning every subsystem optimises toward |

### Integration rules

1. Quality dimensions are architectural concepts shared by all domains.
2. Quality evidence accumulates in the Canonical Artwork Model; it is not an external afterthought spreadsheet.
3. Relational quality defects are expressed against the Artwork Graph.
4. Publication readiness is a quality gate, not a packaging courtesy.
5. The Painting Engine is outside this model’s mutation authority.

If this document and an earlier summary conflict on quality meaning, **this document wins** for quality-dimension definition. Facet ownership remains governed by `CANONICAL_ARTWORK_MODEL.md`. Graph relationship ownership remains governed by `ARTWORK_GRAPH_ARCHITECTURE.md`.

---

## Guiding Principles

The Artwork Quality Model must:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Quality judgements for the same authored state and configuration are reproducible |
| Be measurable in the future | Dimensions are defined so later milestones can attach metrics without changing meaning |
| Support continuous improvement | New findings, diagnostics, and regressions deepen the model without replacing it |
| Scale across complexity | Children’s artwork and professional masterpieces share dimensions; posture varies by plan |
| Encourage artist-like decisions | Prefer choices a paint-by-number artist would make over mechanical extraction |
| Optimise painting experience | Success is enjoyment, fairness, clarity, and beauty — not segmentation maths |
| Remain independent from the Painting Engine | Quality defects are fixed in generation; painting never redefines the quality bar to hide them |
| Treat quality as architecture | Quality shapes early decisions; it is not only a final filter |
| Prefer explainability | Quality records identify concerns; they do not hide unfair geometry behind one vanity number |
| Fail closed for publication | Unmet quality bars block finished publication |

---

## Quality Dimensions

Dimensions below are architectural concepts. They describe painter-facing meaning. They do **not** define scores, weights, or formulas.

Not every dimension is fully evaluable at every lifecycle stage. Together they define premium Jeska artwork quality.

---

### 1. Paintability

**Meaning:** Regions are practical to paint freehand with fair effort.

Paintability asks whether a diligent painter can fill regions without fighting tiny pockets, hostile corridors, unreachable slivers, or shapes that punish natural brush motion.

Paintability is judged for a **freehand-first** painter, not a tap-to-fill user.

---

### 2. Visual Fidelity

**Meaning:** The authored result remains faithful to the **artistic intent** of the source image.

Visual fidelity is not maximal pixel reproduction.

Over-preserving noise, micro-detail, or unreadable fragments can reduce fidelity to what a painter should experience — even if naive pixel similarity rises.

Fidelity is faithfulness to the artwork the engine meant to author, guided by Artistic Intent.

---

### 3. Artistic Composition

**Meaning:** The paint-by-number design feels intentionally composed.

Composition includes hierarchy of attention, calm vs emphasis, coherent simplification, and a sense that regions belong to a designed whole rather than an accidental partition of the image.

A preview can look “similar” and still feel compositionally broken as a painting page.

---

### 4. Boundary Quality

**Meaning:** Boundaries guide painting without creating hostility or ambiguity.

High-quality boundaries are intelligible, intentional, and fair. They avoid spikes, hairline slivers, oscillating edges, and unclear ownership between neighbouring regions.

Boundaries are part of the authored experience, not disposable contours.

---

### 5. Region Readability

**Meaning:** Painters can understand where regions begin and end, and which colour identity they belong to.

Readability includes shape clarity, neighbour distinction, and cognitive calm. Regions should be recognisable units, not visually confusing fragments.

---

### 6. Detail Preservation

**Meaning:** Important detail survives where intent and plan require it; unimportant noise does not.

Detail preservation is selective. Preserving everything is not a virtue. Preserving the wrong things harms paintability, readability, and fidelity-to-intent.

---

### 7. Region Balance

**Meaning:** Region sizes and distribution feel fair and composed rather than chaotic or barren.

Balance concerns extremes: swarms of tiny regions, vast empty fields where the plan promised structure, or complexity concentrated where calm was intended.

---

### 8. Geometry Quality

**Meaning:** Paintable shapes are coherent, intentional, and stable as authored forms.

Geometry quality concerns the integrity of region shapes as things a human would choose to paint — not merely closed paths derived from segmentation.

---

### 9. Number Placement Suitability

**Meaning:** Guidance numbers are readable, calm, correctly associated, and spatially practical.

Numbers are part of authored quality. Poor placement can make a structurally decent artwork feel stressful or confusing.

Number placement suitability includes association with the correct region/colour identity and respect for refined geometry.

---

### 10. Completion Fairness

**Meaning:** A diligent painter can complete regions and the whole artwork without fighting the design.

Completion fairness covers reachability, effort proportionality, absence of trap geometries, and consistency with the artwork’s difficulty posture.

An artwork can look plausible in preview and still be unfair to finish.

---

### 11. Overall Painting Experience

**Meaning:** The combined effect of all dimensions produces an enjoyable, premium painting session.

This is the integrative dimension. It recognises that Jeska’s product success is experiential:

- Beautiful as a designed page
- Calm enough to enter
- Clear enough to navigate
- Fair enough to complete
- Satisfying when finished

Overall Painting Experience is not a substitute for the other dimensions. It is the reminder that dimensions exist to serve the painter’s experience.

---

### Dimension map (summary)

| Dimension | Core painter-facing question |
|-----------|------------------------------|
| Paintability | Can I paint these regions freehand without fighting them? |
| Visual Fidelity | Does this still feel true to the artwork’s artistic intent? |
| Artistic Composition | Does this feel designed as a whole? |
| Boundary Quality | Do edges help me, or punish me? |
| Region Readability | Can I clearly see and understand the regions? |
| Detail Preservation | Were the right details kept and the wrong ones released? |
| Region Balance | Is complexity distributed fairly and composedly? |
| Geometry Quality | Are shapes intentional paintable forms? |
| Number Placement Suitability | Are numbers calm, clear, and correctly associated? |
| Completion Fairness | Can a diligent painter finish without unfair struggle? |
| Overall Painting Experience | Would a person enjoy painting this? |

---

## Dimension Interactions and Trade-offs

Quality dimensions influence one another. Engine 3 must reason about trade-offs explicitly rather than maximising one dimension until others collapse.

### Common tensions

| Tension | Typical interaction |
|---------|---------------------|
| Paintability vs Visual Fidelity | Simplifying hostile micro-structure can improve painting while reducing literal pixel match |
| Detail Preservation vs Region Balance | Keeping more detail can raise region count and fragment balance |
| Detail Preservation vs Paintability | Preserved noise often becomes unpaintable pockets |
| Region Balance vs Realism / Fidelity | Larger calmer regions can improve accessibility while reducing fine realism |
| Boundary smoothness vs fidelity-to-form | Over-smoothing can erase intentional silhouette; under-smoothing can leave hostile edges |
| Number Placement vs Geometry / Composition | Dense regions may need calmer geometry or fewer labels competing for space |
| Completion Fairness vs Complexity ambition | Ambitious detail can violate fairness for the chosen difficulty posture |
| Artistic Composition vs local geometric neatness | Locally tidy merges can harm global hierarchy if intent is ignored |

### How Engine 3 should reason about trade-offs

1. **Intent and plan are the tie-breakers.**  
   Artistic Intent and Artwork Plan define which dimensions may yield in a given run. A Masterpiece posture may accept more complexity than a children’s calm posture — still without accepting unfair hostility.

2. **No dimension may be sacrificed into absurdity for another.**  
   Extreme pixel fidelity that destroys paintability is failure. Extreme simplification that destroys recognisable intent is failure.

3. **Painter experience outranks segmentation purity.**  
   When mathematical segmentation quality conflicts with paintability, readability, or fairness, authorship quality wins.

4. **Trade-offs must remain explainable.**  
   The Quality Record and findings should make major compromises auditable. Silent irreversible trade-offs are unlawful architecture.

5. **Difficulty posture conditions expectations; it does not cancel dimensions.**  
   Harder artworks may allow denser structure. They do not allow trap geometries, unreadable numbers, or completion hostility.

6. **Local gains must not create global losses.**  
   A merge that improves one pocket but wrecks composition or fidelity-to-intent is not automatically good.

7. **Controlled refinement resolves tensions under ownership.**  
   Findings propose; owning domains change structure; validation re-judges. Random score-chasing is incompatible with determinism.

### Trade-off authority

| Authority | Role in trade-offs |
|-----------|--------------------|
| Artistic Intent | Declares what must be preserved, emphasised, or releasable |
| Artwork Plan | Budgets complexity, fairness posture, and composition priorities |
| Paintability Evaluation | Surfaces painter-facing risks created by current trade-offs |
| Geometry Refinement | Applies lawful geometric repairs without rewriting purpose |
| Quality Validation | Judges whether the resulting balance meets Jeska’s bar |
| Export | May not invent a different trade-off balance during packaging |
| Painting Engine | May not redefine trade-offs at paint time |

---

## Quality Throughout the Pipeline

Quality is progressively authored and protected throughout generation. It is not evaluated only at the end.

```
Import                 → admit only suitable material for quality authorship
Scene Understanding    → see structure well enough to support good interpretation
Artistic Interpretation→ choose an intent that can become enjoyable artwork
Artwork Planning       → budget complexity, palette, and fairness posture
Region Construction    → create paintable relational structure
Paintability Evaluation→ expose painter-facing risks early enough to act
Geometry Refinement    → improve form without abandoning intent
Label Planning         → make guidance calm and readable
Quality Validation     → judge the whole against this model
Export                 → publish only when readiness affirms quality
```

### Contribution by subsystem

| Subsystem | Quality contribution |
|-----------|----------------------|
| Import | Prevents authorship on inadmissible sources that cannot support quality outcomes |
| Scene Understanding | Provides structural truthfulness so later intent is grounded |
| Artistic Interpretation | Establishes artist-first priorities that define meaningful fidelity and detail posture |
| Artwork Planning | Converts intent into budgets that protect balance, fairness, and composition |
| Region Construction | Realises paintable regions and relationships that embody the plan |
| Paintability Evaluation | Creates structured paintability evidence against current structure |
| Geometry Refinement | Improves geometry and boundary quality under intent/plan constraints |
| Label Planning | Establishes number placement suitability on refined geometry |
| Quality Validation | Integrates evidence into the Quality Record and publication readiness |
| Export | Preserves validated quality by projecting without reinterpretation |

### Progressive improvement rule

Each domain should leave the Canonical Artwork Model closer to the Artwork Quality Model — or explicitly record risks that later owning domains must address.

A domain that “completes” while knowingly depositing unrecorded hostility has not fulfilled its quality responsibility.

### End-stage validation is necessary, not sufficient alone

Quality Validation is the whole-artwork judgement and publication gate. It does not excuse earlier domains from quality-aware authorship.

Mechanical completeness across stages is necessary and insufficient.

---

## Quality Evidence in the Canonical Artwork Model

Quality meaning is durable only if stored as authored evidence.

| Model facet | Quality role |
|-------------|--------------|
| Artistic Intent | Defines fidelity and preservation posture |
| Artwork Plan | Defines expected complexity / fairness posture |
| Region Design + Geometry + Artwork Graph | Structure being judged |
| Palette Design | Colour identity context for readability and guidance |
| Paintability Findings | Structured early/mid evidence for painter-facing risks |
| Label Plan | Guidance quality surface |
| Quality Record | Whole-artwork judgement across dimensions |
| Publication Readiness | Gate decision derived from quality judgement |

### Evidence rules

1. Paintability Findings are quality evidence, not optional logs.
2. The Quality Record judges a set of dimensions; it must not collapse into one vanity metric that hides unfair geometry.
3. Findings and quality annotations should be attachable to Artwork Graph entities where locality matters.
4. Diagnostic history may exist; publication reads current validated quality state only.

---

## Ownership

### Create / enrich / validate / consume

| Party | Creates | Enriches | Validates | Consumes |
|-------|---------|----------|-----------|----------|
| Import | Admission constraints relevant to quality feasibility | — | Source suitability | Source material / configuration |
| Scene Understanding | Descriptive evidence supporting later quality-capable intent | Structural clarity for interpretation | Local descriptive coherence | Admitted source |
| Artistic Interpretation | Intent posture for fidelity, emphasis, releasable detail | Quality priorities as authorship constraints | Local intent coherence | Scene understanding |
| Artwork Planning | Plan-level quality budgets (complexity, fairness, composition) | Expected posture for later judgement | Plan coherence vs intent | Artistic Intent, Interpretation Confidence, Generation Configuration |
| Region Construction | Structural basis on which many dimensions depend | Authored regions/relationships aiming at plan quality | Local structural coherence | Intent, plan, scene evidence |
| Paintability Evaluation | Paintability Findings; candidate markers for repair | Dimension-specific painter-facing evidence | Paintability against plan posture | Regions, geometry, palette, plan, graph |
| Geometry Refinement | Improved geometry/boundary outcomes | Paintability, geometry, boundary, fairness prospects | Local refinement coherence under constraints | Findings, intent, plan, structure |
| Label Planning | Label plan affecting number placement suitability | Guidance calm/readability outcomes | Local label coherence | Refined geometry, regions, palette, plan |
| Quality Validation | Quality Record; Publication Readiness | Whole-artwork closure across dimensions | **Final quality assessment for publication** | Full current model/graph evidence |
| Export | — | — | Package conformance only (not re-authoring quality) | Publication-ready model |
| Studio tooling | Human review notes / override requests via owning domains | Inspection and explanation | Human review support | Findings, quality record, graph views |
| Painting Engine | — | — | — | Published package only |

---

### Who may modify final quality assessments

| Party | May modify final Quality Record / Publication Readiness? |
|-------|----------------------------------------------------------|
| Quality Validation | **Yes** — primary writer of final quality assessment |
| Contributing evaluators (e.g. Paintability Evaluation) | May supply evidence; may not overwrite the final whole-artwork Quality Record |
| Geometry Refinement / construction domains | May change structure, which can require re-validation; may not forge readiness |
| Export | **Prohibited** from altering quality assessments to force publish |
| Studio publishing orchestration | May request re-run/review; may not falsify readiness |
| Painting Engine | **Prohibited** |
| Consumer apps / save systems | **Prohibited** |

### Ownership laws

1. Early domains create the conditions for quality; they do not issue final publication quality judgements.
2. Paintability Evaluation owns structured paintability evidence.
3. Quality Validation owns the final multi-dimension Quality Record and readiness decision.
4. Structural domains may improve quality by lawful edits, then must accept re-evaluation.
5. No system may weaken painting rules or completion rules to compensate for failed quality.
6. No system may publish finished artwork by ignoring or rewriting the Quality Record.

---

## Publication Gate

Publication readiness is the operational expression of the Artwork Quality Model.

### Gate meaning

Accepted readiness means:

- Required authorship facets/graph meaning are present and coherent
- Quality Record judges the artwork as meeting Jeska’s bar for the run’s posture
- Export may project without inventing missing quality

Denied readiness means:

- Finished publication is unlawful
- Drafts, diagnostics, and Studio previews may still exist for authors/engineers
- Remediation must return through owning domains and re-validation

### Gate rules

1. Fail closed: absence of readiness is refusal, not a soft warning Export may ignore.
2. Package conformance is necessary and insufficient; a well-formed package can still be low quality if validation was bypassed.
3. Export projects validated quality; it does not re-score artwork into existence.
4. The Painting Engine never becomes the backstop quality gate.

---

## Difficulty, Collections, and Scale

The same quality dimensions apply from simple children’s artwork to highly detailed masterpieces.

What changes is **posture**, not the existence of dimensions.

| Context | How the Quality Model adapts |
|---------|------------------------------|
| Calm / children’s artwork | Stronger bias toward paintability, balance, readability, and completion fairness |
| Classic / intermediate | Balanced tension among fidelity, detail, and fairness |
| Masterpiece / high detail | Greater tolerance for complexity where intent and plan require it; still no trap geometries |
| Collection style rules | May bias composition and palette posture; may not cancel paintability or fairness |
| Dense source material | Detail preservation becomes more selective under plan budgets |

### Scale rule

Larger region counts and richer graphs are expected at higher complexity. Architecture does not change. The quality bar remains painter-facing and fail-closed.

---

## Extensibility and Continuous Improvement

The Artwork Quality Model is designed for multi-year deepening.

### Lawful extension patterns

- New sub-concerns under an existing dimension (still painter-facing)
- New finding classes mapped to existing dimensions
- Future deterministic metrics attached to dimensions without changing dimensional meaning
- Collection-specific posture profiles that weight trade-offs without deleting dimensions
- Richer Studio explanations and regression suites against Quality Records
- Additional integrative diagnostics under Overall Painting Experience

### Unlawful extension patterns

- Replacing the multi-dimension model with a single opaque score as the only truth
- Defining “quality” as segmentation accuracy
- Moving quality responsibility into Painting Engine compensation
- Non-deterministic “improve until nicer” loops without reviewable policy
- Per-feature private quality definitions that bypass Quality Validation

### Continuous improvement posture

Future milestones may make dimensions measurable. Measurement must serve this model:

- Metrics illuminate dimensions; they do not redefine success as metric-maximisation
- Regressions compare Quality Records and painter-facing outcomes across engine versions
- Human review can enrich understanding; it cannot become an excuse to skip the model

---

## Non-Goals for This Document

This milestone intentionally does **not** define:

- Numerical scores, weights, or equations
- Pass/fail thresholds per dimension
- Algorithms for computing paintability, fidelity, or balance
- Swift types or evaluation class hierarchies
- UI for quality dashboards
- Changes to Freehand First or Painting Engine behaviour
- Changes to the `.jeska` package contract
- Replacement of existing Engine 1–6 implementation code

Those belong to later milestones after this quality architecture is accepted.

---

## Architectural Rules

1. **Artwork quality is the optimisation target of Generation Engine 3 — not segmentation accuracy.**
2. **The Artwork Quality Model is the shared success definition for every subsystem.**
3. **Quality is multi-dimensional; no single vanity metric may hide unfair geometry.**
4. **Quality is architectural and progressive; it is not only a final polish pass.**
5. **Visual fidelity means faithfulness to artistic intent, not maximal pixel reproduction.**
6. **Trade-offs are resolved through intent, plan, explicit findings, and validation — not silent convenience.**
7. **Painter experience and completion fairness outrank mathematical segmentation purity.**
8. **Paintability Evaluation creates evidence; Quality Validation owns final assessment and readiness.**
9. **Export and the Painting Engine are prohibited from modifying final quality assessments to force success.**
10. **If artwork is unfair or hostile to paint, the defect belongs to Generation Engine 3.**
11. **Quality judgements are deterministic for the same authored state and configuration.**
12. **Extensions deepen dimensions and evidence; they do not bypass the Quality Model.**

If a proposed feature cannot explain which quality dimensions it improves — or which lawful trade-off it makes — redesign the feature.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architecture; quality philosophy summarised there defers to this document for dimension definition.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Stores Paintability Findings, Quality Record, and Publication Readiness.
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Relational structure on which localised quality findings hang.
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Authoritative Scene Understanding architecture (Milestone E3.4); provides observational evidence that later quality-capable authorship builds on.
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Authoritative Visual Evidence Model (Milestone E3.5); structured evidence vocabulary supporting later quality-capable authorship.
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Authoritative Visual Analysis architecture (Milestone E3.6); produces trustworthy observational evidence for later authorship.
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Authoritative Artistic Interpretation architecture (Milestone E3.20); defines fidelity-to-intent and preservation posture for later quality judgement.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Authoritative Artwork Planning architecture (Milestone E3.21); records planned quality objectives and trade-off posture.
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.22); keeps planned quality objectives binding through plan lineage during realisation.
- `Documentation/IMPORT_ARCHITECTURE.md` — Authoritative Import architecture (Milestone E3.11); admits sources into quality-capable generation runs without scoring finished artwork.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model architecture (Milestone E3.12); Paintable Regions are primary subjects of quality judgement.
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Authoritative Region Construction architecture (Milestone E3.23); creates the region foundation quality later judges.
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Authoritative Geometry Refinement architecture (Milestone E3.14); improves geometry toward quality posture without deciding readiness.
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Authoritative Paintability Evaluation architecture (Milestone E3.15); creates painter-facing evidence Quality Validation consumes.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Authoritative Quality Validation architecture (Milestone E3.16); final assessor and publication authority against this quality model.
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Authoritative Annotation & Label Planning architecture (Milestone E3.17); produces guidance meaning judged for number-placement quality.
- `Documentation/PUBLICATION_ARCHITECTURE.md` — Authoritative Publication architecture (Milestone E3.52); finished publication readiness after `planningReady`; must not reinterpret quality.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Historical Publication & Export architecture (Milestone E3.18); superseded for Publication role where conflicting.
- `Documentation/EXPORT_FORMAT.md` — Shared package format contract; projection must not reinterpret quality.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting must not compensate for generation quality defects.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Consume-only relationship to published artwork.
- `Documentation/PAINTING_SYSTEM.md` — Authoritative painting behaviour specification.
- `Documentation/PROJECT_RULES.md` — Core Studio project rules.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
