# Generation Engine 3 – Architecture Specification

**Version:** 1.0.0 (Blueprint)  
**Status:** Intended Architecture — Generation Engine 3  
**Last updated:** 2026-08-01

---

## Table of Contents

1. [Purpose](#purpose)
2. [Architectural Philosophy](#architectural-philosophy)
3. [System Architecture](#system-architecture)
4. [Ownership Boundaries](#ownership-boundaries)
5. [Canonical Artwork Model](#canonical-artwork-model)
6. [Subsystem Domains](#subsystem-domains)
7. [Data Flow](#data-flow)
8. [Artwork Lifecycle](#artwork-lifecycle)
9. [Quality Philosophy](#quality-philosophy)
10. [Validation Philosophy](#validation-philosophy)
11. [Extension Points](#extension-points)
12. [Future Scalability](#future-scalability)
13. [Architectural Rules](#architectural-rules)
14. [Related Documents](#related-documents)

---

## Purpose

This document defines the long-term architecture for **Generation Engine 3**.

It is the master architectural specification for artwork authoring in the Jeska ecosystem. All future generation work should extend this design rather than invent parallel paths.

This document describes intended responsibilities, ownership, data flow, extensibility, and quality philosophy. It does **not** prescribe algorithms, data encodings, frameworks, class hierarchies, or file layouts.

Product intent for generation is defined in:

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md`
- `Documentation/PROJECT_RULES.md`

The published package contract consumed by the Jeska application is defined in:

- `Documentation/EXPORT_FORMAT.md`

Painting behaviour and Freehand First remain outside this engine’s ownership:

- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md`
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md`
- `Documentation/PAINTING_SYSTEM.md`

---

## Architectural Philosophy

Generation Engine 3 is **not** an image segmentation engine.

It is a deterministic **paint-by-number artwork authoring system** whose purpose is to transform a source image into premium-quality paint-by-number artwork that is beautiful, enjoyable to paint, fair to complete, and faithful to the artistic intent of the original image.

The engine must think like an artist first and a segmentation algorithm second.

### Governing judgements

Every architectural decision is judged against the following:

| Judgement | Meaning |
|-----------|---------|
| Artist first | Prefer decisions a professional paint-by-number artist would make over mechanical pixel extraction. |
| Artwork quality first | Visual quality, paintability, readability, composition, and completion fairness outrank implementation convenience. |
| Determinism | The same inputs and configuration produce the same authored artwork. |
| Domain independence | Subsystems are independent domains with contracts, not a tightly coupled chain of algorithms. |
| Explicit ownership | Every concern has exactly one owner. No subsystem compensates for another’s failures. |
| Quality as architecture | Quality evaluation is a first-class concern woven through the pipeline, not a final polish step. |
| Long-term maintainability | The architecture must remain coherent and extensible over years of development. |

### What success means

Success is measured by the quality of the finished artwork and the enjoyment of the painting experience — not by algorithmic complexity, stage count, or novelty of technique.

---

## System Architecture

### Conceptual pipeline

```
Import
        ↓
Scene Understanding
        ↓
Artistic Interpretation
        ↓
Artwork Planning
        ↓
Artwork Authoring          ← first execution domain (E3.22)
        ↓
Artwork Representation
        ↓
Region Construction          ← first structural authorship (E3.23)
        ↓
Region Model
        ↓
Paintability Evaluation
        ↓
Geometry Refinement
        ↓
Label Planning
        ↓
Quality Validation
        ↓
Export
```

The downward arrow means **authoring progression and dependency direction**. It does **not** mean a single opaque, tightly coupled processing chain.

**Artwork Authoring** (`Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md`, Milestone E3.22) is the first execution domain that realises the Artwork Plan as one coherent Artwork Representation. Region Construction and later domains build upon that representation; they do not replace Artwork Authoring’s ownership of representation truth.

**Region Construction** (`Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md`, Milestone E3.23) is the first structural authorship domain that realises the Artwork Representation as one coherent Region Model. Geometry Refinement owns Geometry thereafter; later domains build upon the Region Model without replacing construction’s ownership of structural region creation.

Each named stage is an **independent domain** that:

- Owns one clear responsibility
- Reads defined facets of the Canonical Artwork Model
- Writes defined facets of the Canonical Artwork Model
- Exposes guarantees and non-responsibilities
- Can evolve without rewriting neighbouring domains

Domains communicate through the Canonical Artwork Model and explicit contracts. They must not reach into each other’s internal processing.

### Domain map

| Domain | Primary question it answers |
|--------|-----------------------------|
| Import | What source material are we authoring from, and is it admissible? |
| Scene Understanding | What is structurally and visually present in the scene? |
| Artistic Interpretation | What matters artistically in this scene as paint-by-number authorship? |
| Artwork Planning | How should this artwork be authored from Artistic Intent? |
| Artwork Authoring | How should the validated Artwork Plan be realised as Artwork Representation? |
| Region Construction | How should the authored Artwork Representation become paintable regions? |
| Paintability Evaluation | Are those regions fair, readable, and enjoyable to paint? |
| Geometry Refinement | How do we improve geometry without abandoning artistic intent? |
| Label Planning | Where should guidance numbers live so painters can read and navigate? |
| Quality Validation | Does the authored artwork meet the Jeska quality bar for export? |
| Export | How do we publish a package the Painting Engine can consume without reinterpretation? |

### Why domains instead of a linear algorithm stack

A linear stack of algorithms tends to:

- Encode artistic decisions as irreversible side effects of early stages
- Force later stages to repair earlier mistakes without authority to reconsider intent
- Couple representation choices across the whole pipeline
- Make quality an afterthought bolted onto the end

Independent domains organised around authoring questions keep artistic intent, geometry, paintability, labelling, and publication separable. Later domains may refine earlier results through the Canonical Artwork Model, but they do so under explicit ownership rules — not by silently rewriting another domain’s meaning.

---

## Ownership Boundaries

### Generation Engine 3 owns

Everything required to author paintable artwork from source material through published package geometry, including:

- Source admission and normalisation for authoring
- Visual scene analysis
- Artistic interpretation and detail adaptation
- Colour simplification intent
- Artwork plan (composition, complexity, palette strategy, difficulty posture)
- Region construction and topology
- Boundary and paintable geometry
- Paintability evaluation and geometry refinement
- Number placement preparation
- Generation-time quality validation
- Export of package contents that conform to the shared export contract

### Generation Engine 3 does not own

| Concern | Owner |
|---------|-------|
| Freehand brush behaviour | Painting Engine |
| Stroke rendering and live feedback | Painting Engine |
| Observing painted coverage | Painting Engine (Painting Intelligence) |
| Completion presentation and celebration | Painting Engine (Progress) |
| Session persistence / save files | Jeska application |
| Weakening painting rules to hide bad artwork | Nobody — fix generation instead |
| The `.jeska` format definition itself | Jeska ecosystem (`EXPORT_FORMAT.md`) |

### Painting Engine boundary

The Painting Engine exists solely to render and observe painting.

It must never compensate for poor artwork generation by clipping strokes, snapping paint to regions, locking colours, auto-correcting input, expanding painted areas, or weakening completion rules.

If artwork is difficult or unfair to paint, the defect belongs to Generation Engine 3.

### Export format boundary

Generation Engine 3 **produces** packages that conform to `Documentation/EXPORT_FORMAT.md`.

It does not redefine the package contract. Export is an authorship publication step into a shared ecosystem format owned by neither Studio nor the iPad app alone.

`geometry.bin` remains the authoritative painting data for consumers. Images in the package are visual assets only.

---

## Canonical Artwork Model

The Canonical Artwork Model is the persistent authored representation that carries meaning through the generation process.

**Authoritative definition:** `Documentation/CANONICAL_ARTWORK_MODEL.md` (Milestone E3.1).

That document defines facet meaning, ownership, lifecycle presence, mutation laws, coherence rules, publication projection, Studio interaction, and extensibility. The summary below exists for orientation inside this master architecture; if anything conflicts, `CANONICAL_ARTWORK_MODEL.md` wins.

**Relational organisation:** `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` (Milestone E3.2) defines the Artwork Graph — how model entities and relationships are organised so every subsystem can reason about connections between regions and other authored parts, rather than isolated shapes.

### Why this model exists

Generation Engine 3 must stop thinking primarily in pixels as soon as authoring begins.

Pixels are a convenient source medium. They are a poor long-term representation for paint-by-number authorship because:

- Artists reason in forms, colour roles, hierarchy, and paintable shapes — not raster samples
- Later domains need stable meaning (intent, plan, regions, labels, quality) that survives refinement
- Export consumers need geometry and palette guidance, not a regenerated segmentation of a preview image
- Maintainability requires one evolving authored truth rather than a chain of incompatible intermediate images

### Facet summary

Conceptually, the Canonical Artwork Model accumulates facets of authorship. Exact encodings are out of scope for this document. Architecturally, it represents at least:

| Facet | Meaning |
|-------|---------|
| Source identity | Provenance and admitted source characteristics for this authoring run |
| Scene understanding | Structural and visual analysis of what is present |
| Artistic intent | Interpretation decisions: emphasis, simplification, preservation, mood/readability posture |
| Artwork plan | Target complexity, palette strategy, composition priorities, difficulty posture |
| Palette design | Authored colour set and numbering identity intended for the painter |
| Region design | Paintable regions, topology, adjacency, and colour assignment intent |
| Geometry | Boundaries and authoritative paintable shapes derived from region design |
| Paintability findings | Structured evaluation of fairness, readability, and painting risk |
| Label plan | Number placement preparation suitable for guidance rendering |
| Quality record | Measured and judged quality against Jeska’s authorship bar |
| Publication readiness | Whether the model is eligible for export |

Not every facet exists at every moment. The model grows and is refined as domains complete their work.

### Ownership summary

| Facet | Primary writer | Typical readers |
|-------|----------------|-----------------|
| Source identity | Import | All later domains |
| Scene understanding | Scene Understanding | Artistic Interpretation, Quality Validation |
| Artistic intent | Artistic Interpretation | Artwork Planning, Quality Validation |
| Artwork plan | Artwork Planning | Artwork Authoring, Quality Validation |
| Palette design | Artwork Planning (strategy); Region Construction may realise assignments | Region Construction, Label Planning, Export, Quality Validation |
| Region design | Region Construction | Geometry Refinement, Paintability Evaluation, Label Planning, Quality Validation |
| Geometry | Geometry Refinement | Paintability Evaluation, Label Planning, Quality Validation, Export |
| Paintability findings | Paintability Evaluation | Geometry Refinement, Quality Validation |
| Label plan | Label Planning | Quality Validation, Export |
| Quality record | Quality Validation (and contributing evaluators) | Export gate, future tooling |
| Publication readiness | Quality Validation / Export gate | Export |

No domain may silently invent a second competing artwork truth. Refinement updates the Canonical Artwork Model under ownership rules; it does not fork a parallel “fixed” representation that Export might ignore.

### How later systems build on earlier analysis

Later domains **build upon** earlier facets; they do not re-derive artistic intent from pixels unless Import/Scene Understanding is intentionally re-run as a new authoring pass.

Examples of lawful progression:

- Artistic Interpretation consumes Visual Evidence and records intent.
- Artwork Planning consumes intent and produces a coherent plan.
- Region Construction realises the Artwork Representation as a Region Model.
- Paintability Evaluation judges those regions without redesigning the artwork’s purpose.
- Geometry Refinement owns Geometry and improves painter-facing form while preserving representation / construction lineage.
- Label Planning assumes refined geometry is the surface on which guidance will live.
- Quality Validation judges the whole authored result against the quality bar.
- Export publishes the validated model into the ecosystem package contract.

Unlawful progression includes later domains discarding intent to chase local geometric convenience, or Export inventing regions that never passed quality validation.

---

## Subsystem Domains

Every subsystem below has a single responsibility, deterministic behaviour, defined inputs/outputs, guarantees, non-responsibilities, and extension points.

---

### Import

**Authoritative definition:** `Documentation/IMPORT_ARCHITECTURE.md` (Milestone E3.11).

#### Responsibility

Admit source material into an authoring run and establish a stable source identity for the Canonical Artwork Model.

#### Inputs

- Source image (or future admitted source media)
- Authoring configuration / run identity (conceptual)

#### Outputs

- Source identity facet
- Normalised source access for Scene Understanding
- Admission failures when material is unsuitable

#### Guarantees

- Deterministic admission for the same source and configuration
- Clear success/failure without partial silent corruption of the model
- Source identity remains available to all later domains

#### Non-responsibilities

- Artistic interpretation
- Region construction
- Palette design
- Quality scoring of the finished artwork
- Export packaging

#### Why it exists

Authoring must begin from an explicit, admissible source. Import prevents later domains from inventing provenance or working from undefined material.

#### Extension points

- Additional source media types
- Source provenance metadata
- Studio ingestion workflows
- Batch admission of multiple sources under the same architectural contract

---

### Scene Understanding

**Authoritative definition:** `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` (Milestone E3.4).  
**Structured evidence production:** `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` (Milestone E3.6).  
**Evidence categories:** `Documentation/VISUAL_EVIDENCE_MODEL.md` (Milestone E3.5).

#### Responsibility

Analyse what is structurally and visually present in the admitted source — forms, separations, major colour masses, depth/layering cues, and other scene facts needed for artistic decisions.

#### Inputs

- Admitted source identity and source access from Import

#### Outputs

- Scene understanding facet of the Canonical Artwork Model

#### Guarantees

- Deterministic analysis for the same admitted source and configuration
- Produces understanding suitable for interpretation — not final paint-by-number regions
- Does not claim artistic completion merely because analysis succeeded

#### Non-responsibilities

- Deciding what should be simplified away for painting
- Committing final palette or region geometry
- Paintability judgement of final regions
- Number placement
- Export

#### Why it exists

The engine must see the scene before it can author an artwork. Understanding is descriptive; it is not yet a paint-by-number design.

#### Extension points

- Richer structural descriptors
- Subject/background hierarchy signals
- Material or texture cues as interpretive inputs
- Multi-scale scene descriptions without changing downstream contracts

---

### Artistic Interpretation

**Authoritative definition:** `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` (Milestone E3.20).

#### Responsibility

Decide what artistic meaning should be derived from trustworthy Visual Evidence: emphasis, preservation, hierarchy, essential vs releasable detail, and related Artistic Findings — without creating the artwork plan or generating geometry.

#### Inputs

- Structural, Colour, Spatial, and Cross-domain Visual Evidence
- Authoring goals / style posture (conceptual configuration)
- Source Identity for provenance

#### Outputs

- Artistic Intent facet, including Artistic Findings and Interpretation Confidence

#### Guarantees

- Intent is explicit and durable in the Canonical Artwork Model
- Interpretation optimises for painter-facing quality, not pixel reproduction
- Deterministic intent for the same Visual Evidence and configuration
- Does not consume raw imagery, Observations, Region Models, or Geometry

#### Non-responsibilities

- Artwork plan creation (budgets, palette strategy, difficulty contracts)
- Final region polygons or boundaries
- Executed simplification / merge / split of structure
- Colour merging, palette generation, paint-number assignment, or label placement
- Paintability optimisation, quality validation, or package writing
- Compensating for Painting Engine limitations

#### Why it exists

Without a dedicated interpretation domain, generation collapses into mechanical segmentation. This domain is the first creative stage — where “artist first” becomes architectural, not aspirational.

#### Extension points

- Artistic styles, abstraction levels, and genre-specific interpretation postures
- Difficulty-aware and collection-wide consistency postures
- Subject-preserving policies for portraits, typography-like shapes, or high-contrast icons
- Human-in-the-loop intent overrides in Studio without bypassing the model

---

### Artwork Planning

**Authoritative definition:** `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` (Milestone E3.21).

#### Responsibility

Translate Artistic Intent into an executable Artwork Plan: detail, preservation, simplification, and region-density strategies; execution priorities; plan-level palette strategy; and Planning Confidence.

#### Inputs

- Artistic Intent
- Interpretation Confidence
- Provenance (Source Identity / run linkage)
- Generation Configuration (difficulty, size class, collection, style, and related posture)

#### Outputs

- Artwork Plan facet (including Planning Decisions and Planning Confidence)
- Palette design strategy (authored colour intent at plan level)

#### Guarantees

- The plan is coherent enough to constrain Artwork Authoring / Region Construction
- Planning decisions are explainable as authorship choices, not accidental algorithm outputs
- Deterministic planning for the same Artistic Intent, Interpretation Confidence, provenance, and configuration
- Planning never overrides or silently rewrites Artistic Intent

#### Non-responsibilities

- Reinterpreting the artwork or rewriting Artistic Intent
- Consuming raw imagery, Observations, Visual Evidence, Region Models, or Geometry
- Constructing final region geometry
- Evaluating stroke-level paintability of finished shapes
- Label coordinate placement
- Export encoding

#### Why it exists

Region construction without a plan produces local shapes without global authorship. Planning is where balance, palette economy, and composition become first-class — bridging creative intent and technical execution.

#### Extension points

- Collection templates and brand/series planning rules
- Difficulty profiles
- Genre-specific / style-aware planning posture
- Palette size targets and harmony policies
- Plan previews for Studio review before expensive construction

---

### Artwork Authoring

**Authoritative definition:** `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` (Milestone E3.22).

#### Responsibility

Realise the validated Artwork Plan as one coherent Artwork Representation: Authoring Decisions, Authoring State, and Authoring Confidence that prepare Region Construction without creating regions or geometry.

#### Inputs

- Artwork Plan
- Planning Confidence
- Provenance (Source Identity / run linkage)
- Generation Configuration (difficulty, size class, collection, style, and related posture)

#### Outputs

- Artwork Representation
- Authoring Decisions
- Authoring State
- Authoring Confidence

#### Guarantees

- The representation is coherent enough to constrain Region Construction
- Authoring decisions are explainable as plan realisation, not accidental algorithm outputs
- Deterministic authoring for the same Artwork Plan, Planning Confidence, provenance, and configuration
- Authoring never overrides or silently rewrites the Artwork Plan

#### Non-responsibilities

- Reinterpreting the artwork or rewriting Artistic Intent
- Creating or replacing the Artwork Plan
- Consuming raw imagery, Observations, Visual Evidence, Artistic Findings, or Artistic Intent
- Constructing regions or refining geometry
- Evaluating paintability, validating quality, placing labels, or publishing artwork

#### Why it exists

Region construction without a first authored representation invents private realisation posture. Authoring is where the Artwork Plan becomes durable execution truth — bridging planning and structural realisation.

#### Extension points

- Difficulty-aware / style-aware authoring posture
- Adaptive authoring strategies under configuration
- Collection consistency posture
- Representation previews for Studio review before expensive construction

---

### Region Construction

**Authoritative definition:** `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` (Milestone E3.23).  
**Region Model definition:** `Documentation/REGION_MODEL_ARCHITECTURE.md` (Milestone E3.12).

#### Responsibility

Realise the Artwork Representation as one coherent Region Model: Paintable Region identities, structural relationships, realised palette assignments, Region Construction Decisions, Region Construction State, and Region Construction Confidence — preparing Geometry Refinement without owning Geometry.

#### Inputs

- Artwork Representation
- Authoring Confidence
- Provenance
- Generation Configuration

#### Outputs

- Region Model / Region Design
- Region Construction Decisions
- Region Construction State
- Region Construction Confidence
- Realised palette assignments under representation lineage

#### Guarantees

- Regions are created as authored paintable units, not as raw segments awaiting meaning
- Topology / structural relationships and colour assignment intent are explicit in the model
- Deterministic construction for the same Artwork Representation, Authoring Confidence, provenance, and configuration
- Construction preserves Artwork Representation lineage without reopening Artwork Plan, Artistic Intent, or evidence domains

#### Non-responsibilities

- Geometry ownership or geometry optimisation
- Final paintability acceptance
- Final label placement
- Package publication
- Reinterpreting Artistic Intent, rewriting Artwork Plan, or performing Artwork Authoring
- Changing Freehand First painting rules

#### Why it exists

This is where the artwork becomes a set of paintable regions. It is the heart of paint-by-number structural authorship — and must remain guided by Artwork Representation lineage rather than raw imagery, evidence, intent, or plan as direct construction inputs.

#### Extension points

- Adaptive, difficulty-aware, and style-aware construction strategies behind the same contracts
- Topology policies for islands, enclaves, and shared boundaries
- Collection-consistent construction postures via configuration
- Studio-assisted region edits that write back into the Canonical Artwork Model

---

### Paintability Evaluation

**Authoritative definition:** `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` (Milestone E3.15).

#### Responsibility

Evaluate whether constructed regions are fair, readable, and enjoyable to paint — producing structured findings the refinement and validation domains can act on.

#### Inputs

- Region design
- Geometry
- Palette assignments
- Artwork plan (for expected difficulty/fairness posture)

#### Outputs

- Paintability findings facet

#### Guarantees

- Evaluation is deterministic and structured (not a single opaque pass/fail bit alone)
- Findings identify painting risk without silently mutating geometry
- Paintability is judged for a freehand-first painter, not a tap-to-fill user

#### Non-responsibilities

- Permanently redesigning artistic intent
- Exporting packages
- Weakening completion thresholds in the Painting Engine
- Final number layout

#### Why it exists

Paintability is too important to discover only after users struggle. It must be an architectural domain with authority to inform refinement and block low-quality export.

#### Extension points

- Additional paintability metrics and risk classes
- Difficulty-conditioned thresholds
- Studio visualisation of findings
- Targeted re-evaluation after refinement without re-running the entire pipeline

---

### Geometry Refinement

**Authoritative definition:** `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` (Milestone E3.14).

#### Responsibility

Own Geometry and improve region geometry / boundaries in response to paintability findings and authorship goals, while preserving Artwork Representation and Region Model lineage.

#### Inputs

- Region Model / Region Design
- Geometry (when already present)
- Paintability findings
- Artwork Representation lineage (as constraint on lawful change)

#### Outputs

- Geometry facet
- Updated Region Design where topology/shape changes are required and lawful

#### Guarantees

- Refinement preserves representation / construction lineage; it does not replace interpretation, planning, authoring, or construction
- Changes remain deterministic for the same inputs and configuration
- Refinement improves painter-facing geometry rather than chasing pixel fidelity

#### Non-responsibilities

- Creating the first Region Model / inventing private region sets
- Re-interpreting the scene from scratch as a default behaviour
- Label planning
- Package encoding
- Compensating inside the Painting Engine

#### Why it exists

Region Construction and Geometry ownership are different jobs. Refinement is where painter-facing form is established and improved without abandoning the Region Model.

#### Extension points

- Boundary smoothing / simplification policies
- Minimum-feature and corridor repairs
- Controlled merge/split repairs driven by findings
- Bounded refinement loops with explicit stop conditions (see Validation Philosophy)

---

### Label Planning

**Authoritative definition:** `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` (Milestone E3.17).

#### Responsibility

Prepare number placement and related guidance layout so painters can identify regions clearly without harming visual calm or paintability.

#### Inputs

- Refined geometry and region design
- Palette / numbering identity
- Artwork plan (readability posture)

#### Outputs

- Label plan facet suitable for export and consumer guidance rendering

#### Guarantees

- Placement preparation is deterministic
- Labels are planned against refined geometry, not discarded afterthoughts
- Label planning does not mutate region colour identity as a shortcut for poor placement

#### Non-responsibilities

- Live label fading during painting (Painting Engine Progress)
- Brush rendering
- Inventing regions to make labelling easier at the cost of authorship quality

#### Why it exists

Numbers are part of the authored experience. Placement quality affects readability, calmness, and completion satisfaction, so it belongs in generation — not in ad hoc consumer heuristics.

#### Extension points

- Multi-candidate placement strategies
- Dense-region labelling policies
- Accessibility-oriented placement variants
- Studio override of placements written back to the model

---

### Quality Validation

**Authoritative definition:** `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` (Milestone E3.16).

#### Responsibility

Judge whether the authored artwork meets Jeska’s quality bar across paintability, geometry, boundaries, visual fidelity-to-intent, detail preservation, region balance, number placement, and completion fairness — and record that judgement as a first-class quality record.

#### Inputs

- The populated Canonical Artwork Model (intent, plan, regions, geometry, paintability findings, label plan)

#### Outputs

- Quality record facet
- Publication readiness decision (accept, refine, or reject)

#### Guarantees

- Validation is deterministic and explainable at an architectural level
- Failure prevents Export from publishing an unfit artwork as if it were complete
- Quality concerns are evaluated as a set, not collapsed into a single vanity metric that hides unfair geometry

#### Non-responsibilities

- Silently “fixing” artwork inside the Painting Engine after export
- Redefining Freehand First
- Owning consumer progress rules

#### Why it exists

Quality must gate publication. Without a validation domain, generation can ship mechanically complete but painter-hostile artwork.

#### Extension points

- Weighted quality profiles by collection or difficulty
- Human review checkpoints in Studio
- Regression suites comparing quality records over engine versions
- Richer diagnostic exports for authors and engineers

---

### Export

**Authoritative definition:** `Documentation/PUBLICATION_ARCHITECTURE.md` (Milestone E3.52).  
Historical combined Publication & Export note: `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` (E3.18; superseded for Publication role where conflicting). Package contract remains `Documentation/EXPORT_FORMAT.md`.

#### Responsibility

Publish a validated Canonical Artwork Model into a `.jeska` package that conforms to the ecosystem export contract, suitable for deterministic consumption by the Jeska application.

#### Inputs

- Publication-ready Canonical Artwork Model
- Quality record indicating readiness

#### Outputs

- Package contents conforming to `Documentation/EXPORT_FORMAT.md` (manifest, metadata, palette, authoritative geometry, preview and line-art assets as required)

#### Guarantees

- Export does not invent new authoritative regions that bypass validation
- `geometry.bin` published from the Canonical Artwork Model remains the consumer source of truth for painting geometry
- Deterministic package contents for the same validated model and format version

#### Non-responsibilities

- Re-authoring artwork during packaging
- User save files / progress
- Painting Engine behaviour
- Owning the format specification itself

#### Why it exists

Authoring is incomplete until the artwork can be published into the shared Jeska package contract without loss of meaning.

#### Extension points

- Format version evolution in cooperation with `EXPORT_FORMAT.md`
- Additional package assets when the ecosystem contract expands
- Studio batch export and validation reports alongside packages

---

## Data Flow

### Primary flow

1. **Import** admits source material and writes source identity.
2. **Scene Understanding** observes the source; **Visual Analysis** structures observations into the Visual Evidence Model / Scene Understanding facet.
3. **Artistic Interpretation** writes artistic intent / findings.
4. **Artwork Planning** writes the artwork plan and palette strategy.
5. **Artwork Authoring** realises the Artwork Plan as Artwork Representation / Authoring Decisions.
6. **Region Construction** writes the Region Model / Region Design and Region Construction Decisions from that representation.
7. **Paintability Evaluation** writes paintability findings (no silent geometry mutation).
8. **Geometry Refinement** owns Geometry and updates it (with lawful Region Design changes) using findings + representation / construction constraints.
9. **Label Planning** writes the label plan against refined geometry.
10. **Quality Validation** writes the quality record and publication readiness.
11. **Export** publishes only when readiness allows.

### Feedback within generation

Paintability Evaluation and Quality Validation may request further refinement before publication. Architecturally this is a **controlled authorship loop**, not an unbounded optimiser:

- Findings and quality records are data in the Canonical Artwork Model
- Geometry Refinement (and, when explicitly justified, limited return to Region Construction or Planning) may run again under stop conditions
- The loop may not silently discard artistic intent to chase a score
- The Painting Engine is never part of this loop

### Forbidden flows

- Painting Engine → Generation Engine “fix my unfair regions” at paint time
- Export → invent geometry absent from the validated model
- Consumer apps → derive authoritative regions from preview/line-art images when geometry is present
- Later domains → overwrite intent without an explicit re-interpretation pass

### Dependency direction

```
Source material
    → Canonical Artwork Model (accumulating facets)
        → Validated publication-ready model
            → .jeska package
                → Jeska application / Painting Engine (consume only)
```

Generation depends on source material and authoring configuration.  
Painting depends on published packages.  
Painting must not become a dependency of generation quality.

---

## Artwork Lifecycle

### Lifecycle stages

| Stage | Meaning |
|-------|---------|
| Sourced | Source material exists but is not yet admitted |
| Admitted | Import succeeded; source identity exists |
| Understood | Scene understanding is available |
| Interpreted | Artistic intent is recorded |
| Planned | Artwork plan (and palette strategy) exists |
| Constructed | Region Model / Region Design exists; Region Construction Decisions current |
| Evaluated | Paintability findings exist |
| Refined | Geometry refined under intent/plan constraints |
| Labelled | Label plan exists |
| Validated | Quality record exists; readiness decided |
| Published | `.jeska` package produced |
| Consumed | Jeska application loads package for painting (outside this engine) |

### Lifecycle rules

- A stage is complete only when its facet is present and coherent in the Canonical Artwork Model.
- Skipping domains is not an optimisation strategy; if a future fast path exists, it must still produce the same facets and guarantees.
- Re-entering an earlier domain constitutes a new authoring decision and must remain deterministic and intentional.
- Published packages are immutable authorship snapshots for consumers; further generation produces a new package/version rather than patching painting sessions.

### Studio vs engine

Generation Engine 3 is the authorship engine. Jeska Studio (or equivalent tooling) may orchestrate runs, display intermediate facets, and allow guided overrides — but overrides must write through the Canonical Artwork Model and still pass Quality Validation before Export.

---

## Quality Philosophy

**Authoritative definition:** `Documentation/ARTWORK_QUALITY_MODEL.md` (Milestone E3.3).

That document defines quality dimensions, trade-off reasoning, pipeline contribution, ownership of quality evidence and final assessment, and publication-gate meaning. The summary below exists for orientation inside this master architecture; if anything conflicts on quality-dimension definition, `ARTWORK_QUALITY_MODEL.md` wins.

### Quality is first-class architecture

Artwork quality is not a final optimisation pass bolted onto a segmentation pipeline.

Quality concerns shape:

- What Artistic Interpretation is allowed to discard or preserve
- What Artwork Planning may budget
- What Region Construction may emit
- What Paintability Evaluation must measure
- What Geometry Refinement may change
- What Label Planning must achieve
- Whether Export may publish

A generation run that produces geometry quickly but fails painter-facing quality has not succeeded.

### Quality dimensions

The architecture recognises at least these dimensions. Exact metrics belong to future quality specifications; the dimensions themselves are architectural.

| Dimension | Painter-facing meaning |
|-----------|------------------------|
| Paintability | Regions are practical to paint freehand with fair effort |
| Geometry quality | Shapes are coherent, intentional, and stable as paintable forms |
| Boundary quality | Boundaries guide without creating hostile spikes, slivers, or ambiguous edges |
| Visual fidelity | Result remains faithful to artistic intent of the source — not necessarily to every pixel |
| Detail preservation | Important detail survives where the plan and intent require it; unimportant noise does not |
| Region balance | Region sizes and distribution feel fair and composed rather than chaotic or barren |
| Number placement quality | Numbers are readable, calm, and associated with the correct regions |
| Completion fairness | A diligent painter can complete regions and the artwork without fighting the design |

### Fidelity clarified

Visual fidelity means faithfulness to **artistic intent**, not maximal pixel reproduction.

Over-preserving noise, micro-regions, or unreadable detail can reduce fidelity to what a painter should experience — even if it increases naive pixel similarity.

### Region balance and completion fairness

An artwork can look plausible in a preview and still be unfair:

- Tiny unreachable pockets
- Extreme region-size imbalance
- Boundaries that punish freehand painting
- Numbers that obscure or mislead
- Complexity concentrated where the plan promised calm

These are generation defects. They are not Painting Engine defects.

### Quality record

Quality Validation persists a quality record in the Canonical Artwork Model so that:

- Export can gate publication
- Studio can explain failures
- Future engine versions can regress against known quality expectations
- Humans can audit authorship decisions without reverse-engineering intermediate images

---

## Validation Philosophy

### Validate meaning, not only completion

Validation asks: “Is this a Jeska-quality paint-by-number artwork?” — not merely “Did every stage emit an artefact?”

Mechanical completeness is necessary and insufficient.

### Layered validation

| Layer | Role |
|-------|------|
| Domain self-checks | Each domain guarantees its outputs meet local contracts before writing facets |
| Paintability Evaluation | Structured painter-facing risk findings after construction (and after refinement as needed) |
| Quality Validation | Whole-artwork judgement and publication readiness |
| Export conformance | Package matches `EXPORT_FORMAT.md` |

### Controlled refinement loops

When validation fails, the engine may refine — but only under architectural discipline:

1. Findings are explicit in the model.
2. The refining domain has ownership to make the change.
3. Intent and plan constrain lawful repairs.
4. Stop conditions exist (bounded attempts, irreducible failure → reject/review).
5. Loops never escape into the Painting Engine as runtime compensation.

### Fail closed for publication

If Quality Validation does not establish publication readiness, Export must not present the result as a finished Jeska artwork.

Drafts, diagnostics, and Studio previews may exist for authors and engineers; they are not substitutes for validated publication.

### Determinism under validation

Validation and refinement remain deterministic. Random “improve until score rises” behaviour is incompatible with this architecture unless replaced by deterministic, reviewable policies.

---

## Extension Points

Generation Engine 3 is designed for multi-year evolution. Extensions should plug into domains and model facets rather than bypass them.

### Lawful extension patterns

- New analysis descriptors inside Scene Understanding that enrich, rather than replace, the understanding facet
- New interpretation postures or collection policies in Artistic Interpretation / Artwork Planning
- Replaceable construction or refinement strategies behind stable contracts
- Additional paintability and quality dimensions with explicit recording in findings/quality records
- Studio human overrides that write through the Canonical Artwork Model
- Export format evolution coordinated with `EXPORT_FORMAT.md`

### Unlawful extension patterns

- A parallel “quick segmenter” that writes packages without intent, plan, paintability, or validation facets
- Consumer-side region repair presented as generation
- Painting Engine features that exist primarily to hide generation defects
- Hidden non-deterministic passes that cannot be reproduced for the same inputs

### Configuration vs architecture

Authoring configuration (difficulty posture, collection rules, style posture) is expected to vary.

Architecture must not vary per feature convenience. New features extend domains and contracts; they do not create one-off pipelines.

---

## Future Scalability

### Scale dimensions the architecture must tolerate

| Dimension | Architectural expectation |
|-----------|---------------------------|
| Artwork complexity | Plans and budgets scale; domains remain separable under larger region counts |
| Batch authoring | Multiple runs share contracts; no run mutates another’s Canonical Artwork Model |
| Studio interactivity | Intermediate facets can be inspected and optionally overridden without breaking ownership |
| Engine versioning | Quality records and packages remain interpretable across versions where practical |
| Format evolution | Export adapts through the ecosystem contract, not through private side channels |
| Team evolution | New contributors can reason domain-by-domain without learning one monolithic script |

### Performance posture

Performance matters, but not at the expense of authorship quality or determinism.

Optimisations must:

- Preserve domain contracts and model facets
- Preserve deterministic outputs for the same inputs and configuration
- Avoid moving quality responsibility into the Painting Engine
- Prefer accelerating domains over deleting domains

### Tooling posture

Long-term quality depends on tooling that can:

- Inspect Canonical Artwork Model facets
- Visualise paintability findings and quality records
- Compare engine versions on painter-facing dimensions
- Support guided human authorship without abandoning validation

Tooling is not a substitute for architecture; it rests on the model and domain contracts defined here.

---

## Architectural Rules

Architectural rules for Generation Engine 3:

1. **Generation Engine 3 authors artwork; it does not merely segment images.**
2. **Artist-first decisions outrank mechanical pixel fidelity.**
3. **Artwork quality outranks implementation convenience.**
4. **Behaviour is deterministic for the same inputs and configuration.**
5. **Subsystems are independent domains with contracts, not a tightly coupled algorithm chain.**
6. **Every subsystem has one responsibility, explicit inputs/outputs, guarantees, and non-responsibilities.**
7. **The Canonical Artwork Model is the persistent authored truth during generation.**
8. **Later domains build on earlier facets; they do not silently discard artistic intent.**
9. **Paintability and quality validation are first-class domains, not optional polish.**
10. **Export publishes validated authorship into the shared `.jeska` contract; it does not invent authoritative geometry.**
11. **The Painting Engine never compensates for generation defects.**
12. **If artwork is unfair or hostile to paint, fix Generation Engine 3.**
13. **Extensions must extend domains and model facets rather than bypass them.**
14. **New features should extend this architecture rather than create parallel generation paths.**

If a proposed change violates these rules, redesign the change — do not carve an exception into the engine.

---

## Related Documents

- `Documentation/DESIGN_PRINCIPLE_GENERATION_ENGINE_3.md` — Official Generation Engine 3 design principle.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Authoritative Canonical Artwork Model definition (Milestone E3.1).
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Authoritative Artwork Graph architecture (Milestone E3.2).
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Authoritative Artwork Quality Model (Milestone E3.3).
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Authoritative Scene Understanding architecture (Milestone E3.4).
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Authoritative Visual Evidence Model (Milestone E3.5).
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Authoritative Visual Analysis architecture (Milestone E3.6).
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Authoritative Artistic Interpretation architecture (Milestone E3.20).
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Authoritative Artwork Planning architecture (Milestone E3.21).
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.22).
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE_REVIEW.md` — Foundational architecture review (Milestone E3.10).
- `Documentation/IMPORT_ARCHITECTURE.md` — Authoritative Import architecture (Milestone E3.11).
- `Documentation/ENGINE3_PHYSICAL_PALETTE.md` — Physical palette authority derived from the canonical physical raster.
- `Documentation/ENGINE3_PHYSICAL_REGIONS.md` — Physical region pixel-ownership authority derived from the physical raster and physical palette.
- `Documentation/ENGINE3_PHYSICAL_GEOMETRY.md` — Physical geometry derived from physical region membership; pixel ownership remains with physical regions.
- `Documentation/ENGINE3_PHYSICAL_ANNOTATION.md` — Physical numeric annotations derived from physical regions and physical geometry; not a replacement for semantic Annotation & Label Planning.
- `Documentation/ENGINE3_PHYSICAL_QUALITY.md` — Observational physical quality validation of the complete physical chain; not semantic Quality Validation and not Publication.
- `Documentation/ENGINE3_PHYSICAL_PUBLICATION.md` — Publication assembly/admission of physically validated artwork; not Export and not physical generation.
- `Documentation/ENGINE3_PHYSICAL_EXPORT.md` — Physical Publication → `.jeska` serialisation; Export does not own physical authority.
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model architecture (Milestone E3.12).
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Authoritative Region Construction architecture (Milestone E3.23).
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Authoritative Geometry Refinement architecture (Milestone E3.14).
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Authoritative Paintability Evaluation architecture (Milestone E3.15).
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Authoritative Quality Validation architecture (Milestone E3.16).
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Authoritative Annotation & Label Planning architecture (Milestone E3.17).
- `Documentation/PUBLICATION_ARCHITECTURE.md` — Authoritative Publication architecture (Milestone E3.52).
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Historical Publication & Export architecture (Milestone E3.18); superseded for Publication role where conflicting.
- `Documentation/GENERATION_ENGINE_3_IMPLEMENTATION_ROADMAP.md` — Master engineering implementation roadmap (Milestone E3.19); Architecture v1.0 frozen for implementation.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Official Freehand First principle; painting must not compensate for generation.
- `Documentation/PROJECT_RULES.md` — Mandatory project rules elevating both principles.
- `Documentation/EXPORT_FORMAT.md` — Shared `.jeska` package contract for published artwork.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Painting Engine ownership; consume-only relationship to generated artwork.
- `Documentation/PAINTING_SYSTEM.md` — Authoritative painting behaviour specification.
- `Documentation/APP_ARCHITECTURE.md` — Jeska application organisation reference.
- `Documentation/ROADMAP.md` — Product and engineering sequencing.
