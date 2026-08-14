# Generation Engine 3 – Publication Architecture

**Milestone:** E3.52  
**Version:** 2.0.0  
**Status:** Authoritative Architecture — Publication  
**Last updated:** 2026-08-09

This document supersedes the Milestone E3.18 Publication & Export Architecture boundaries where they conflict — especially domain position after Annotation & Label Planning `planningReady`, separation of Publication from Export, separation of Publication from Rendering, ownership of finished publication readiness (`publicationReady`), admission gated on Annotation & Label Planning rather than Quality Validation Publication Readiness, and the Strategy → Primary → Secondary → Assembly implementation sequence.

Older Architecture v1.0 / E3.18 materials that still treat Quality Validation as finished-publication authority, treat Export as synonymous with Publication, place Annotation before Quality Validation in the publication path, admit Publication from Quality Validation readiness alone, or allow Publication to begin before `planningReady`, are **non-authoritative for Publication role definition** where they conflict with this document. Conflicts are recorded in [Legacy Architectural Conflicts](#legacy-architectural-conflicts).

E3.38–E3.44 Quality Validation architecture remains authoritative for Quality Validation.  
E3.45–E3.51 Annotation & Label Planning architecture remains authoritative for Annotation & Label Planning.  
`Documentation/EXPORT_FORMAT.md` remains authoritative for the shared `.jeska` package contract.  
This document does not redesign completed upstream domains and does not redefine the package format.

---

## Table of Contents

1. [Purpose](#purpose)
2. [Definition](#definition)
3. [Why Publication Exists](#why-publication-exists)
4. [Design Principles](#design-principles)
5. [Place in the Architecture](#place-in-the-architecture)
6. [Domain Question](#domain-question)
7. [Responsibilities](#responsibilities)
8. [Non-Responsibilities](#non-responsibilities)
9. [Publication vs Export](#publication-vs-export)
10. [Publication vs Rendering](#publication-vs-rendering)
11. [Authoritative Inputs](#authoritative-inputs)
12. [Forbidden Inputs](#forbidden-inputs)
13. [Ownership](#ownership)
14. [Lifecycle](#lifecycle)
15. [Readiness](#readiness)
16. [Confidence](#confidence)
17. [Provenance](#provenance)
18. [Lineage](#lineage)
19. [Strategy](#strategy)
20. [Primary Publication](#primary-publication)
21. [Secondary Publication](#secondary-publication)
22. [Assembly](#assembly)
23. [Fail-Closed Behaviour](#fail-closed-behaviour)
24. [Authoritative Publication Representation](#authoritative-publication-representation)
25. [Export Boundary](#export-boundary)
26. [CAM Boundary](#cam-boundary)
27. [Downstream Boundary](#downstream-boundary)
28. [Commercial / Business Boundary](#commercial--business-boundary)
29. [Diagnostics](#diagnostics)
30. [Determinism](#determinism)
31. [Implementation Sequence](#implementation-sequence)
32. [Guarantees](#guarantees)
33. [Extension Philosophy](#extension-philosophy)
34. [Legacy Architectural Conflicts](#legacy-architectural-conflicts)
35. [Supersession / Version Authority](#supersession--version-authority)
36. [Non-Goals for This Document](#non-goals-for-this-document)
37. [Architectural Rules](#architectural-rules)
38. [Related Documents](#related-documents)

---

## Purpose

This document is the authoritative architectural definition of **Publication** for Generation Engine 3.

It defines how the engine transforms a completed, quality-validated, annotation-and-label-planned artwork into an authoritative **Publication representation** so that **Export** may later project consumer packages.

Publication is the **final Generation Engine 3 domain**.

Everything before this domain admits, observes, interprets, plans, authors, constructs, refines, evaluates paintability, validates overall quality, and plans annotations/labels.  
Everything after this domain projects/export packages for consumers under the shared ecosystem contract.

Publication answers:

> Given an authoritative, planning-ready generated artwork, can it be transformed into the authoritative distributable / publication representation?

It does **not** answer:

- Does the completed generated artwork satisfy overall quality requirements to continue? *(Quality Validation)*
- How should paint-by-number annotations and labels be planned? *(Annotation & Label Planning)*
- What package bytes / file encodings should be written? *(Export / `EXPORT_FORMAT.md`)*
- How should published guidance be rendered for preview? *(Rendering / projection)*
- How does the painter interact while painting? *(Painting Engine / Jeska app)*
- Is the artwork commercially successful, store-ready, or marketable? *(Outside Generation Engine 3)*

This is an architecture specification. It does **not** prescribe:

- Swift types, classes, or protocols
- Algorithms, heuristics, or scoring formulas
- Package schemas, binary layouts, or `.jeska` encodings
- Rendering pipelines
- Concrete encodings for decisions, confidence, or publication records
- Framework records or strategies

Those belong to later implementation milestones and, for package encoding, to `Documentation/EXPORT_FORMAT.md`.

Governing documents:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — upstream domain that supplies `planningReady`
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md`
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md`
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md`
- `Documentation/REGION_MODEL_ARCHITECTURE.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`
- `Documentation/EXPORT_FORMAT.md` — shared package contract; not this domain
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — earlier E3.18 combined document; superseded for Publication role where conflicting
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — painting must not compensate for failed generation publication

---

## Definition

**Publication** is the Generation Engine 3 domain that transforms an authoritative, annotation-and-label-planned generated artwork into an authoritative **Publication representation** — recording Publication Decisions, Publication Confidence, and Publication State as durable publication truth for the Generation Run — without mutating upstream artefacts, without redoing Quality Validation or Annotation & Label Planning, without writing package bytes, without inventing missing authorship, and without deciding commercial or store distribution outcomes.

It behaves like an experienced studio publication department examining a completed, validated, planned paint-by-number page and deciding whether and how it may become an official publication representation — without redrawing the page, inventing regions, repairing geometry, replanning labels, re-validating quality, writing consumer package files, or approving commercial release.

### Separation of concerns

| Concern | Question | Owner |
|---------|----------|-------|
| Quality validation | Does completed generation satisfy overall quality to continue? | Quality Validation |
| Annotation & Label Planning | How should annotations and labels be planned? | Annotation & Label Planning |
| **Publication** | **Can the planned artwork be transformed into the authoritative publication representation?** | **Publication** |
| Export | How is the published representation projected into package bytes / assets? | Export (downstream technical projection) |
| Package format contract | What must a published package contain? | `EXPORT_FORMAT.md` (ecosystem) |
| Rendering | How is publication data visualised for preview? | Rendering / projection (consumes Publication; not source of truth) |
| Painting interaction | How does the user paint and interact with guidance? | Painting Engine / Jeska app |

Quality Validation decides whether annotation planning may begin (`validationReady`).  
Annotation & Label Planning decides how annotations and labels are planned (`planningReady`).  
Publication decides whether and how the planned artwork becomes an authoritative publication representation (`publicationReady`).  
Export projects that representation into the shared package contract.  
Painting interaction remains outside Generation Engine 3 generation-domain ownership.

These responsibilities must never collapse into one domain.

---

## Why Publication Exists

Planning-ready generation is not automatically published.

Without a dedicated Publication domain:

| Failure without Publication | Consequence |
|-----------------------------|-------------|
| Export invents package meaning from incomplete authorship | Non-deterministic, unsafe consumer packages |
| Quality Validation is treated as finished publication | Annotation planning and publication collapse |
| Annotation plans are treated as package bytes | Planning and Export collapse |
| Multiple private “publish” paths appear | Consumers disagree about authority |
| Rendering previews become publication truth | Authorship truth collapses into pixels |
| Painting Engine compensates for packaging gaps | Freehand First boundary erodes |

Publication exists so finished publication eligibility and authoritative publication representation are a **first-class, deterministic, non-mutating evidence surface** grounded in Annotation & Label Planning `planningReady` — durable enough for Export to know whether projection may begin, honest enough never to pretend Export, commercial release, or upstream repair occurred when only Publication did.

---

## Design Principles

Publication should:

| Principle | Meaning |
|-----------|---------|
| Remain deterministic | Same authoritative planning-ready inputs and configuration produce the same Publication decisions / representation |
| Publish rather than create | Transform approved authorship into publication representation; invent nothing authoritative |
| Preserve authored artwork | Do not mutate upstream CAM facets / authorities during Publication |
| Preserve provenance and lineage | Carry complete upstream identity chain; add Publication pass only |
| Remain fail-closed | Missing `planningReady`, incomplete inputs, identity mismatch, or contradictory evidence block `publicationReady` |
| Remain independent from Export bytes | Publication is not file writing |
| Remain independent from Rendering | Publication is not a rendered preview |
| Remain independent from Painting | Publication completes in generation; painting consumes Export projections only |
| Keep one publication path | No side-channel “quick publish” that bypasses Annotation & Label Planning |
| Conservative confidence | Never upgrade upstream confidence; never invent certainty |
| Assembly-owned readiness | Only Assembly may publish authoritative `publicationReady` |

---

## Place in the Architecture

```text
Region Construction
        ↓
Geometry Refinement
        ↓
Paintability Evaluation
        ↓
Quality Validation
        ↓
validationReady
        ↓
Annotation & Label Planning
        ↓
planningReady
        ↓
Publication
        ↓
publicationReady
        ↓
Export / Projection
```

Publication sits **immediately after Annotation & Label Planning** and **immediately before Export**.

### Architectural role

| Layer | Role relative to Publication |
|-------|------------------------------|
| Annotation & Label Planning | Supplies authoritative Annotation / Label Planning in `planningReady` state — primary admission authority |
| Quality Validation | Supplies overall quality evidence consumed only where Publication has an explicit purpose |
| Paintability Evaluation / Refined Geometry / Region Model / Artwork Representation | Supporting authoritative inputs consumed only with explicit Publication purpose |
| Publication | Transforms planning-ready authorship into authoritative Publication representation and `publicationReady` |
| Export | Later technical projection of `publicationReady` representation into package / asset bytes |
| Rendering | Later visualisation of published / exportable data — not Publication truth |
| Painting Engine | Consumes Export packages only |

### Standard ownership chain

Publication sits in the **Publish** stage of:

> Observe → Interpret → Plan → Author → Validate → Annotate → **Publish** → Export

It is a non-mutating transformation / eligibility domain. Upstream domains remain authoritative for their products. Export remains a later projection mechanism. Commercial distribution remains outside Generation Engine 3.

### Relation to earlier pipeline models

Earlier Architecture v1.0 / E3.18 drafts:

- treated Quality Validation as finished-publication authority writing Publication Readiness for Export
- conflated Publication and Export into one “Publication & Export” subsystem
- admitted publication from Quality Validation readiness after annotated authorship under an older pipeline order

Under completed Quality Validation (E3.38–E3.44) and Annotation & Label Planning (E3.45–E3.51), Publication is a **downstream, non-mutating consumer** of Annotation & Label Planning `planningReady` and related authoritative representations — and a **gate for Export**.

This document therefore establishes Publication as:

- finished publication eligibility and authoritative publication representation owner
- Export readiness authority for the next technical projection layer
- **not** Export / file writing
- **not** Rendering
- **not** Quality Validation
- **not** Annotation & Label Planning

---

## Domain Question

Publication answers exactly one architectural question:

> **Can the completed, validated, annotated and planned artwork be transformed into the authoritative distributable / publication representation?**

Everything Publication decides must serve that question.

Everything Publication refuses must also serve that question — by failing closed rather than inventing missing truth.

---

## Responsibilities

Publication owns **finished publication eligibility and authoritative publication representation**.

### Core responsibilities

1. **Admit only planning-ready Annotation & Label Planning**  
   Refuse Publication unless Annotation & Label Planning exists and state == `planningReady`.

2. **Consume only explicit authoritative inputs**  
   Use Annotation & Label Planning and other admitted upstream authorities only where each input has an explicit Publication purpose.

3. **Establish required publication components**  
   Determine whether required publication representation components can be established from admitted authorities — without inventing missing authorship.

4. **Produce Publication Decisions**  
   Emit structured, deterministic publication decisions that explain eligibility and transformation judgements.

5. **Assemble authoritative Publication**  
   Consolidate Strategy / Primary / Secondary evidence into one coherent Publication product.

6. **Record Publication Confidence and Publication State**  
   Make publication certainty and domain readiness explicit without upgrading upstream confidence.

7. **Preserve provenance and lineage**  
   Keep the complete Authoring → … → Annotation & Label Planning chain and add Publication pass identity.

8. **Signal `publicationReady` when earned**  
   Only Assembly may publish authoritative `publicationReady`, meaning Export may begin.

9. **Fail closed**  
   Record rejection when admission, identity, lineage, confidence, or component requirements are unmet — without repairing upstream domains.

10. **Remain non-mutating toward upstream authorities**  
    Do not rewrite Quality Validation, Annotation plans, geometry, regions, paintability, or artwork representation to make publication convenient.

---

## Non-Responsibilities

Publication must **never**:

| Prohibited action | Rightful owner |
|-------------------|----------------|
| Generate / repair regions | Region Construction |
| Refine geometry | Geometry Refinement |
| Evaluate paintability | Paintability Evaluation |
| Perform Quality Validation / invent `validationReady` | Quality Validation |
| Plan annotations / labels / placement / collisions | Annotation & Label Planning |
| Invent missing regions, geometry, palette, or labels | Nobody — fail closed |
| Write package bytes / `.jeska` files | Export |
| Redefine the package contract | `EXPORT_FORMAT.md` / ecosystem |
| Treat rendered previews as publication truth | Nobody — structured Publication representation is authority |
| Own Painting Engine behaviour or painter saves | Painting Engine / Jeska app |
| Decide commercial readiness, pricing, store submission, marketing, or sales | Outside Generation Engine 3 |
| Re-run generation to “fix” publication | Upstream domains / new run |

Publication transforms and gates. It is not a second generation engine and not the Export layer.

---

## Publication vs Export

This distinction is critical.

| Concept | Meaning |
|---------|---------|
| **Publication** | Domain decision and authoritative transformation layer producing Publication representation and `publicationReady` |
| **Export** | Downstream technical projection of an already-publication-ready authoritative representation into package / asset bytes |
| **Published authoritative representation** | Structured, deterministic Publication product Export may consume |
| **Package / `.jeska` projection** | Consumer package conforming to `EXPORT_FORMAT.md` |

```text
Publication
        ↓
Published authoritative representation (publicationReady)
        ↓
Export / packaging / file projection
```

Rules:

1. Publication is **not** synonymous with file export.
2. Publication does **not** write package bytes in this architecture milestone and must not become the Export implementation.
3. Export may later produce `.jeska`, images, previews, package assets, and other deterministic projections.
4. Export must not invent authoritative meaning absent from Publication.
5. E3.52 does **not** redesign `EXPORT_FORMAT.md` or modify existing Export implementation.

Where older documents say “Export” when they mean finished publication eligibility, they refer to responsibilities now owned by **Publication**.  
Where they mean package serialization / file projection, they refer to **Export**.

---

## Publication vs Rendering

Rendering is a projection of authoritative publication / export data.

| Concept | Meaning |
|---------|---------|
| **Publication representation** | Structured deterministic authority |
| **Rendered preview** | Visual projection for humans / Studio |
| **Exported visual assets** | Non-authoritative consumer visuals derived after / during Export |

Rules:

1. Publication must **not** depend on a rendered preview as its source of truth.
2. Publication must **not** reconstruct truth from rendered pixels.
3. Rendering / Export may later consume Publication.
4. Absence of a pretty preview must never block or invent Publication authority.

---

## Authoritative Inputs

### Primary admission authority

| Input | Required state / condition | Purpose |
|-------|----------------------------|---------|
| Annotation & Label Planning | Exists; authoritative; state == `planningReady` | Hard admission gate; supplies annotation / label planning meaning to transform |

Publication does **not** begin before `planningReady`.

### Supporting authoritative inputs

Supporting inputs may be admitted **only** when Publication has a specific architectural purpose for each:

| Input | Explicit Publication purpose |
|-------|------------------------------|
| Quality Validation | Confirm overall quality evidence remains coherent for publication eligibility; preserve validation lineage |
| Paintability Evaluation | Confirm paintability evidence remains coherent where publication components depend on it |
| Refined Geometry | Supply authoritative geometry needed for publication representation completeness |
| Region Model | Supply authoritative region identities / structure needed for publication components |
| Artwork Representation | Supply authored artwork meaning needed for publication completeness |
| Generation Configuration | Supply publication posture / constraints without inventing authorship |
| Provenance / lineage / identities | Enforce identity agreement and auditability |
| Source / artwork / run / configuration identities | Fail-closed identity agreement |
| Annotation & Label Planning pass identity and related pass identities | Lineage preservation into Publication pass |
| Physically validated Engine 3 artwork (raster, palette, regions, geometry, annotations, E3.69 result) | Physical publication payload; assembled by Publication, not generated by it (`Documentation/ENGINE3_PHYSICAL_PUBLICATION.md`) |

Use only authoritative representations.  
Do **not** automatically consume every upstream representation merely because it exists.

### Admission requirements

Publication cannot be admitted unless:

- Annotation & Label Planning exists
- Annotation & Label Planning is authoritative
- Annotation & Label Planning state == `planningReady`
- required supporting authoritative representations exist for the publication components being established
- identities agree
- run identity agrees
- configuration identity agrees
- provenance is complete
- lineage is complete

---

## Forbidden Inputs

Publication must **not** consume as independent authority:

| Forbidden input | Reason |
|-----------------|--------|
| Raw imagery / raw pixels | Must not rediscover visual information outside authoritative representations |
| Scene observations | Upstream observation domain; not publication authority |
| Visual Evidence | Visual Analysis authority; not publication authority |
| Artistic Findings / Artistic Intent | Interpretation authority; not independent publication authority |
| Artwork Plan as an independent authority | Already realised upstream; must not bypass completed-generation / planning boundary |
| Intermediate planning guesses / non-authoritative intermediates | Non-authoritative; not publication authority |
| Stale or superseded domain outputs | Must not publish from superseded truth |
| UI state | Outside generation-domain ownership |
| Painting interaction / user painting state | Outside generation-domain ownership |
| Non-authoritative temporary rendering state | Rendering is projection, not publication truth |
| Export package bytes as admission authority | Export is downstream; Publication must not circularly consume Export |
| Commercial / store / marketing state | Outside Generation Engine 3 |

Publication must not bypass:

- Quality Validation
- Annotation & Label Planning

If information from an earlier domain is needed, it must arrive through an authoritative representation admitted by this architecture.

---

## Ownership

### What Publication owns

- Publication
- Publication Decisions
- Publication Confidence
- Publication State
- Publication provenance
- Publication lineage
- Publication diagnostics
- Publication readiness signalling (`publicationReady`)
- Authoritative Publication representation
- Publication Assembly
- Final publication eligibility within Generation Engine 3
- Transformation from authoritative planning representation to publication representation
- Eventual CAM Publication Readiness facet meaning for finished publication (implementation later; see [CAM Boundary](#cam-boundary))

### What Publication deliberately does not own

| Concern | Owner |
|---------|-------|
| Region Construction | Region Construction |
| Geometry Refinement | Geometry Refinement |
| Paintability Evaluation | Paintability Evaluation |
| Quality Validation / Quality Record / `validationReady` | Quality Validation |
| Annotation & Label Planning / `planningReady` | Annotation & Label Planning |
| Package bytes / `.jeska` serialization | Export |
| Package format contract | `EXPORT_FORMAT.md` |
| Rendering pipelines | Rendering / Studio projection |
| Painting interaction / UI | Painting Engine / Jeska app / Studio UI |
| Commercial / store / pricing / marketing / sales / customer delivery policy | Outside Generation Engine 3 |

### Existing domain ownership

Publication uses the existing Generation Engine 3 domain ownership identity for publication (`publication`).  
E3.52 does not introduce a new domain ownership enum. Later implementation milestones must bind Publication records to that existing ownership.

---

## Lifecycle

Conceptual Publication lifecycle / state catalogue:

```text
incomplete
    →
coherent
    →
publicationReady
    →
invalidated
```

| State | Meaning |
|-------|---------|
| `incomplete` | Publication is incomplete; not a stable Export input |
| `coherent` | Publication evidence is coherent but not yet signalling Export-eligible readiness |
| `publicationReady` | Authoritative Publication representation is complete and suitable for Export / distribution projection to begin |
| `invalidated` | Prior Publication voided by intentional upstream re-authorship / re-planning / re-validation until rewritten |

Rules:

1. Publication must not claim readiness before all required authoritative inputs are valid.
2. Upstream domains must not publish `publicationReady`.
3. Strategy / Primary / Secondary remain intermediate; they must not publish authoritative `publicationReady`.
4. Assembly alone owns the final readiness transition to `publicationReady`.
5. `invalidated` exists for intentional upstream rewrite; Assembly does not “invent” invalidation as a success path.

---

## Readiness

### Readiness chain (authoritative)

| Domain | Readiness signal | Meaning |
|--------|------------------|---------|
| Quality Validation | `validationReady` | Eligible for Annotation & Label Planning |
| Annotation & Label Planning | `planningReady` | Eligible for Publication |
| Publication | `publicationReady` | Authoritative publication representation is ready for downstream Export / distribution projection |

### Naming

- Domain state / readiness concept for this domain: **`publicationReady`**
- Existing CAM facet slot name: **`publicationReadiness`**

These are related but not identical:

| Name | Layer | Meaning under E3.52 |
|------|-------|---------------------|
| `publicationReady` | Publication domain state | Assembly-owned Export eligibility signal |
| `publicationReadiness` | CAM facet slot (existing) | Eventual durable facet surface for finished publication readiness; must not be written in E3.52 |

Do **not** reuse:

- `validationReady` for Publication
- `planningReady` as the final Publication state

### What `publicationReady` means

`publicationReady` means:

> Publication may hand an authoritative Publication representation to Export / distribution projection.

It does **not** mean:

- commercial publishability
- store submission approval
- Export complete
- package bytes written
- rendered previews exist
- artwork is labelled only
- Quality Validation alone was enough

### Ownership of readiness transitions

| Transition | Owner |
|------------|-------|
| Quality Validation → `validationReady` | Quality Validation Assembly only |
| Annotation & Label Planning → `planningReady` | Annotation & Label Planning Assembly only |
| Publication → `publicationReady` | Publication Assembly only |
| `publicationReady` → Export begins | Export begins from this contract |

---

## Confidence

Publication has domain-owned confidence.

Rules:

1. Publication confidence must **not** upgrade Region Construction, Geometry Refinement, Paintability Evaluation, Quality Validation, or Annotation & Label Planning confidence.
2. Publication confidence is conservative.
3. If publication evidence is weak, ambiguous, or conflicting, Publication must fail closed or withhold `publicationReady` rather than invent certainty.
4. Confidence ownership is established now; **no confidence implementation is allowed in E3.52**.

Expected later mapping philosophy (implementation deferred; preserve if framework differs while keeping the architectural rule):

| Aggregate Publication confidence | Expected Publication state |
|----------------------------------|----------------------------|
| strong / moderate | `publicationReady` (when Assembly consolidates successfully) |
| weak | `coherent` |
| ambiguous / conflicting | `incomplete` |

---

## Provenance

Publication must preserve the complete upstream provenance chain and extend it:

```text
Artwork Authoring
        ↓
Region Construction
        ↓
Geometry Refinement
        ↓
Paintability Evaluation
        ↓
Quality Validation
        ↓
Annotation & Label Planning
        ↓
Publication
```

Publication may add its own:

- Publication pass identity
- Publication decision identity
- Publication provenance record

Upstream identities remain traceable.  
Publication must never discard upstream provenance.  
No upstream provenance may be rewritten.

---

## Lineage

The complete lineage must remain traceable:

```text
Authoring
    → Construction
    → Refinement
    → Paintability
    → Quality Validation
    → Annotation & Label Planning
    → Publication
```

At minimum, architecture must preserve:

- source identity
- artwork identity
- generation run identity
- configuration identity
- Authoring pass identity
- Construction pass identity
- Refinement pass identity
- Paintability pass identity
- Quality Validation pass identity
- Annotation & Label Planning pass identity
- Publication pass identity

Rules:

- No lineage replacement
- No lineage flattening
- No loss of upstream identity
- Lineage is additive

Every identity / pass mismatch must fail closed in later implementation.

---

## Strategy

Publication Strategy owns orchestration only.

### Strategy owns

- admission of `planningReady` Annotation & Label Planning
- sequencing
- publication ordering
- publication priority
- publication constraints
- publication readiness planning (requirements for later readiness — not publishing readiness)

### Strategy does not

- publish `publicationReady`
- perform Primary publication transformation decisions
- perform Secondary relationship decisions
- perform Assembly consolidation
- write package bytes
- mutate upstream authorities

Strategy produces intermediate Strategy decisions only.

---

## Primary Publication

Primary Publication owns **direct** publication eligibility and **direct** transformation decisions.

### Conceptual Primary responsibilities

Examples (architecture only — no algorithms in E3.52):

- required publication components
- authoritative representation completeness
- direct publication associations
- direct projection eligibility
- publication structure eligibility

### Primary does not

- publish `publicationReady`
- perform Secondary complementary relationships
- perform Assembly consolidation
- invent missing upstream authorship
- write Export bytes
- mutate upstream authorities

Primary remains intermediate.

---

## Secondary Publication

Secondary Publication owns **complementary relationships** around Primary.

### Conceptual Secondary responsibilities

Examples (architecture only — no algorithms in E3.52):

- cross-component consistency
- cross-representation relationships
- publication layout relationships
- projection compatibility
- package-level consistency (as publication evidence — not Export file writing)

### Secondary does not

- replace Primary decisions
- rewrite Primary decisions
- change Primary confidence
- create duplicate Primary decisions
- republish Primary responsibilities
- publish `publicationReady`
- perform Assembly consolidation
- mutate upstream authorities

Secondary decisions are append-only complementary evidence.  
Secondary remains intermediate.

---

## Assembly

Publication Assembly owns consolidation and final readiness.

### Assembly must

- consume Strategy
- consume Primary
- consume Secondary
- verify collection / body reconciliation
- preserve decision identity / bodies / descriptors / confidence / provenance / lineage
- consolidate deterministically
- aggregate Publication confidence conservatively (weakest across authoritative consolidated evidence)
- produce the authoritative Publication product
- publish `publicationReady` when confidence and evidence permit

### Assembly must not

- create new publication decisions
- recalculate publication evidence that Primary / Secondary already own
- perform Export file writing
- perform rendering
- modify Primary / Secondary / Strategy bodies
- upgrade upstream confidence
- claim readiness when Primary or Secondary already unlawfully claim `publicationReady`

### Assembly-only `publicationReady`

This is a critical domain invariant.

- Strategy cannot publish `publicationReady`
- Primary cannot publish `publicationReady`
- Secondary cannot publish `publicationReady`
- **Only Assembly** can publish `publicationReady`

If Primary or Secondary claim `publicationReady` before Assembly, Assembly / domain validation must reject.

---

## Fail-Closed Behaviour

Publication must fail closed if:

- Annotation & Label Planning is missing
- Annotation & Label Planning is not `planningReady`
- upstream authoritative representations required for publication are missing
- required publication inputs are incomplete
- identities disagree
- run identities disagree
- configuration identities disagree
- pass identities disagree
- provenance is incomplete
- lineage is incomplete
- contradictory evidence exists
- publication confidence is insufficient
- required publication components cannot be established
- Primary or Secondary unlawfully claim `publicationReady`

Failure must:

- reject
- produce no partial authoritative Publication output
- preserve existing durable state
- preserve upstream authorities
- record diagnostics

Failure must **not** cause:

- upstream repair
- generation rerun
- geometry mutation
- label mutation
- paintability mutation
- quality validation mutation
- annotation / label planning mutation

Publication records failure.  
It does not repair upstream domains.

---

## Authoritative Publication Representation

The architecture distinguishes four layers that must not collapse into one object:

| Layer | Meaning |
|-------|---------|
| 1. Publication decisions | Structured Strategy / Primary / Secondary judgements |
| 2. Publication assembled product | Assembly consolidation of decisions, confidence, and state |
| 3. Publication representation | Authoritative structured representation Export may consume |
| 4. Downstream Export projection | Package / asset bytes conforming to `EXPORT_FORMAT.md` |

The authoritative Publication representation must eventually contain everything required for deterministic downstream projection.

It must be independent of:

- rendered pixels
- UI state
- painting state
- temporary previews
- Export package bytes as circular authority

It must remain structured and deterministic.

---

## Export Boundary

```text
Publication
        ↓
publicationReady
        ↓
Export
```

Export may later produce:

- `.jeska`
- images
- previews
- package assets
- other deterministic projections

Rules:

1. Export is **not** part of E3.52.
2. Do not modify existing Export implementation in this milestone.
3. Do not redesign the existing `.jeska` package format here.
4. Publication must feed the existing / future export layer rather than becoming the export layer.
5. Export must not invent authoritative geometry, labels, palette, or regions absent from Publication / upstream authorities.
6. `Documentation/EXPORT_FORMAT.md` remains the package-contract authority.

---

## CAM Boundary

E3.52 is architecture only.

Publication architecture identifies the eventual CAM publication facet / output boundary:

| CAM concern | E3.52 posture |
|-------------|---------------|
| Facet slot `publicationReadiness` | Existing slot; eventual durable surface for finished publication readiness owned by Publication |
| Domain ownership identity `publication` | Existing; Publication binds to it in later milestones |
| CAM lifecycle stage `published` | Existing lifecycle vocabulary; must not be advanced in E3.52 |
| Facet writes | **Forbidden in E3.52** |

E3.52 must **not**:

- populate publication facets
- write export facets
- change CAM lifecycle
- mark artwork published
- create publication records in CAM / run state

Later Representation Framework / Assembly milestones may define lawful CAM enrichment under this architecture. Until then, Publication remains a documentation authority only.

### Legacy CAM writer note

Older CAM / ownership materials list Quality Validation as a writer / co-writer of Publication Readiness. Under E3.38 and this document, Quality Validation does **not** own finished publication readiness. Finished publication readiness is owned by Publication. Reconciling CAM writer policy to Publication-only finished-publication authorship is a later implementation concern and must not silently reassign completed Quality Validation behaviour in E3.52.

---

## Downstream Boundary

The only downstream signal Publication may publish for Export is:

`publicationReady`

which means:

> Export / distribution projection may begin.

It does **not** mean:

- export complete
- package written
- commercial release approved
- painting session started

After `publicationReady`, lawful consumers are Export / projection tooling.  
Unlawful consumers include Painting Engine as a generation substitute, commercial systems as generation authority, or rendering as publication truth.

---

## Commercial / Business Boundary

Publication owns final publication eligibility **within Generation Engine 3**.

Publication does **not** own:

- commercial readiness
- store submission
- pricing
- marketing
- distribution policy
- sales
- customer delivery policy
- business decisions

Those are outside Generation Engine 3.

---

## Diagnostics

Publication owns diagnostics concerning its own publication work.

Diagnostics should describe:

- successful / rejected Strategy
- successful / rejected Primary
- successful / rejected Secondary
- successful / rejected Assembly
- identity / provenance / lineage failures
- confidence failures
- policy failures
- collection reconciliation failures
- readiness outcomes

Diagnostics must be deterministic and must never alter execution as a silent secondary channel.

---

## Determinism

Publication must be deterministic.

Identical authoritative inputs and configuration must yield identical:

- Strategy decisions
- Primary decisions
- Secondary decisions
- Assembly consolidation
- identifiers / ordering / descriptors
- confidence / state
- provenance / lineage
- final Publication representation

No randomness.  
No timestamps as semantic inputs.  
No unordered-collection dependence.

---

## Implementation Sequence

Publication follows the established Engine 3 domain sequence. Nothing is skipped, combined, or reordered:

```text
E3.52  Publication Architecture          ← this document
E3.53  Publication Representation Framework
E3.54  Publication Strategy
E3.55  Primary Publication
E3.56  Secondary Publication
E3.57  Publication Assembly
E3.58  Publication Domain Validation
```

E3.52 defines architecture only. Later milestones implement representations, behaviour, and validation under this authority.

---

## Guarantees

1. Publication begins only from Annotation & Label Planning `planningReady`.
2. Publication does not bypass Quality Validation or Annotation & Label Planning.
3. Publication does not mutate upstream authorities.
4. Publication does not write Export package bytes.
5. Publication does not treat rendering as truth.
6. Publication owns `publicationReady`; Assembly alone may publish it.
7. Publication confidence never upgrades upstream confidence.
8. Provenance and lineage remain complete and additive.
9. Failures fail closed without upstream repair.
10. Commercial / store decisions remain outside Generation Engine 3.

---

## Extension Philosophy

The domain should support richer publication components and projection-compatibility evidence without changing its architectural role.

### Stable role under evolution

No matter how publication methods change, Publication remains:

> the non-mutating domain that produces deterministic Publication representations for planning-ready generated artwork and `publicationReady` signalling for Export.

### Lawful extension patterns

| Extension | How it should land |
|-----------|--------------------|
| New publication decision categories | Extend owned decisions; keep structured and deterministic |
| Richer projection-compatibility evidence | Attach to owned publication records without inventing authorship |
| Configuration-conditioned publication posture | Via Generation Configuration; same ownership |
| Studio visualisation of publication readiness | Inspect model evidence; do not bypass ownership |
| Additional complementary publication stages | Remain Primary / Secondary / Assembly under this domain sequence |

### Unlawful extension patterns

| Anti-pattern | Why unlawful |
|--------------|--------------|
| “Publication” that writes `.jeska` as its core meaning | Steals Export |
| Publication that mutates geometry / labels / quality | Steals upstream domains |
| Publication that begins before `planningReady` | Breaks admission gate |
| Publication that treats preview pixels as authority | Breaks structured-representation rule |
| Publication that decides commercial release | Leaves Generation Engine 3 |
| Private export-only pipelines with no durable Publication product | Breaks first-class publication evidence |
| Non-deterministic exploratory packaging as authority | Breaks reproducibility |

---

## Legacy Architectural Conflicts

E3.52 / Publication Architecture v2.0.0 is authoritative for Publication. The following conflicts with older materials are recorded rather than silently ignored.

### Conflict A — Domain position and admission gate

| Source | Older claim | E3.52 authority |
|--------|-------------|-----------------|
| E3.18 Publication & Export Architecture | Publication admitted from Quality Validation accepted Publication Readiness | Publication admitted from Annotation & Label Planning `planningReady` |
| E3.18 pipeline diagram | Annotation before Quality Validation under Artwork Authoring branch ending in Publication & Export | Paintability → Quality Validation → Annotation → Publication → Export |
| Older master architecture / roadmap language | Quality Validation writes publication readiness; Export publishes when readiness allows | Quality Validation writes `validationReady` for Annotation; Annotation writes `planningReady` for Publication; Publication writes `publicationReady` for Export |

### Conflict B — Quality Validation as finished-publication authority

| Source | Older claim | E3.52 authority |
|--------|-------------|-----------------|
| E3.18 / CAM / Artwork Quality Model / older GE3 architecture | Quality Validation owns Publication Readiness / gates Export | Quality Validation owns Annotation readiness (`validationReady`) only; finished publication readiness owned by Publication |
| E3.18 “Publication Ready status = accepted Publication Readiness from Quality Validation” | QV is hard publication gate | Annotation & Label Planning `planningReady` is the hard Publication admission gate; Publication owns finished readiness |

E3.38–E3.44 already restricted Quality Validation away from finished publication. E3.52 completes the Publication-side authority statement.

### Conflict C — Publication conflated with Export

| Source | Older claim | E3.52 authority |
|--------|-------------|-----------------|
| E3.18 | “Export is the mechanism through which publication occurs”; domain named Publication & Export | Publication and Export are distinct layers; Publication produces authoritative representation / `publicationReady`; Export projects bytes |
| Older GE3 architecture “Export” domain | Export is the final authorship publication step | Final domain is Publication; Export is downstream technical projection |
| SPECIFICATION.md Engine 6 — Export | Studio export package is the publication story | Legacy Studio Engine 6 language remains historical for pre–Engine 3 pipelines; Engine 3 Publication ≠ Export |

### Conflict D — Annotation / Label Planning relationship

| Source | Older claim | E3.52 authority |
|--------|-------------|-----------------|
| E3.18 | Annotation completeness is a Publication Contract check after Quality Validation under older order | Annotation & Label Planning is an upstream domain producing `planningReady`; Publication consumes that product |
| Older readiness language | Labelling contributes to publication-candidate authorship awaiting Quality Validation | Labelling / planning contributes `planningReady` for Publication; Quality Validation is upstream of Annotation |

### Conflict E — CAM Publication Readiness writers

| Source | Older claim | E3.52 authority |
|--------|-------------|-----------------|
| CAM ownership / facet writer tables | Quality Validation / Export gate write Publication Readiness | Finished publication readiness meaning is owned by Publication; CAM writes are deferred and must not occur in E3.52 |
| Existing code ownership policy listing `.qualityValidation` and `.publication` as `publicationReadiness` writers | Dual writer model from earlier architecture | Architectural finished-publication authority is Publication; reconciling writer policy is a later implementation milestone and must not redesign completed QV behaviour here |

### Conflict F — Rendering / package bytes as publication truth

| Source | Older claim / risk | E3.52 authority |
|--------|--------------------|-----------------|
| Packaging-first mental models | Package / preview becomes the published truth | Structured Publication representation is authority; Export / rendering are projections |
| Legacy export-validator-centric Studio language | Export validation is the quality/publication gate | Engine 3 separates Quality Validation, Annotation planning, Publication, and Export |

These conflicts do **not** redesign completed Quality Validation, Annotation & Label Planning, Paintability Evaluation, Geometry Refinement, Region Construction, or Artwork Authoring domains in this milestone. They establish that E3.52 is the authoritative Publication architecture going forward. Export format and existing Export implementation remain separately owned and are not modified here.

---

## Supersession / Version Authority

**E3.52 / v2.0.0 supersedes earlier Publication architecture where position, ownership, readiness, or Export boundaries conflict.**

Specifically:

- This document is authoritative for **Publication** domain role, inputs, ownership, readiness (`publicationReady`), Strategy / Primary / Secondary / Assembly responsibilities, fail-closed behaviour, CAM non-write boundary, and Publication → Export separation.
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` (E3.18 / v1.0.0) remains historical context and may retain useful Export-projection discussion, but is **non-authoritative for Publication role definition** where it conflicts with this document.
- `Documentation/EXPORT_FORMAT.md` remains authoritative for the shared package contract.
- E3.38–E3.51 remain authoritative for Quality Validation and Annotation & Label Planning.

Do not maintain ambiguous dual authority for Publication.

---

## Non-Goals for This Document

E3.52 does **not**:

- implement Swift models, protocols, strategies, evaluators, planners, or assemblers
- implement algorithms, heuristics, or scoring
- create implementation tests
- write CAM facets or advance CAM lifecycle
- modify Export implementation
- redesign `.jeska` / `EXPORT_FORMAT.md`
- implement rendering
- modify previous-domain production behaviour
- decide commercial / store policy

---

## Architectural Rules

1. **Publication is downstream of `planningReady` and upstream of Export.**
2. **Publication is distinct from Export and distinct from Rendering.**
3. **Publication owns finished publication readiness (`publicationReady`).**
4. **Assembly alone may publish authoritative `publicationReady`.**
5. **Publication does not repair upstream artefacts.**
6. **Authoritative inputs are explicit; forbidden inputs are explicit.**
7. **Provenance and lineage are complete and additive.**
8. **Confidence is domain-owned and never upgrades upstream confidence.**
9. **Strategy / Primary / Secondary / Assembly responsibilities remain separated.**
10. **Fail-closed behaviour is mandatory.**
11. **CAM writes and Export changes are forbidden in E3.52.**
12. **Commercial / business decisions are outside Generation Engine 3.**

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md`
- `Documentation/CANONICAL_ARTWORK_MODEL.md`
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md`
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md`
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md`
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md`
- `Documentation/REGION_MODEL_ARCHITECTURE.md`
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`
- `Documentation/ARTWORK_QUALITY_MODEL.md`
- `Documentation/EXPORT_FORMAT.md`
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — superseded for Publication role where conflicting
- `Documentation/PUBLICATION_EXPORT_CONTRACT.md` — Publication → Export admission boundary
- `Documentation/ENGINE3_PHYSICAL_PUBLICATION.md` — Physical artwork assembly/admission; not Export
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md`
