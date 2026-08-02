# Generation Engine 3 – Core Design Principle

**Status:** Official Design Principle  
**Applies to:** All artwork generation, region construction, and export-geometry decisions  
**Last updated:** 2026-08-01

---

## Mission

Generation Engine 3 is **not** an image segmentation engine.

It is a deterministic **paint-by-number artwork authoring system** whose purpose is to transform a source image into premium-quality paint-by-number artwork that is beautiful, enjoyable to paint, fair to complete, and faithful to the artistic intent of the original image.

The engine must think like an artist first and a segmentation algorithm second.

---

## Fundamental Philosophy

The goal of Generation Engine 3 is **not** to reproduce every pixel of the source image.

Its goal is to design an artwork that a human would naturally choose to paint.

Every decision made by the engine should improve one or more of the following:

* Visual quality
* Paintability
* Readability
* Artistic composition
* Completion satisfaction
* Long-term maintainability

Implementation convenience must never take priority over artwork quality.

---

## Responsibilities

Generation Engine 3 owns every aspect of artwork creation, including:

* Visual scene analysis
* Artistic interpretation
* Detail adaptation
* Colour simplification
* Region construction
* Region topology
* Boundary generation
* Paintable geometry
* Region refinement
* Paintability validation
* Number placement preparation
* Export geometry

The Painting Engine deliberately owns none of these responsibilities.

---

## Separation of Concerns

The Painting Engine exists solely to render and observe painting.

It must remain deterministic, predictable, and freehand-first.

It must never compensate for poor artwork generation by:

* Clipping brush strokes
* Snapping painting to regions
* Locking colours
* Automatically correcting user input
* Expanding painted areas
* Weakening completion rules to hide generation errors

If artwork is difficult or unfair to paint, the problem belongs to the Generation Engine, not the Painting Engine.

---

## Guiding Principle

Every generated region should feel as though it was intentionally designed by a professional paint-by-number artist rather than mechanically extracted from an image.

Generation Engine 3 should create paintable regions—not merely segmented regions.

---

## Long-Term Vision

Generation Engine 3 is intended to become one of the highest-quality automatic paint-by-number generation systems available.

Success will be measured not by algorithmic complexity, but by the quality of the finished artwork and the enjoyment of the painting experience.

Every architectural decision should support this long-term vision.

---

## Related Documents

- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master architectural specification for Generation Engine 3.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Authoritative Canonical Artwork Model definition (Milestone E3.1).
- `Documentation/ARTWORK_GRAPH_ARCHITECTURE.md` — Authoritative Artwork Graph architecture (Milestone E3.2).
- `Documentation/ARTWORK_QUALITY_MODEL.md` — Authoritative Artwork Quality Model (Milestone E3.3).
- `Documentation/SCENE_UNDERSTANDING_ARCHITECTURE.md` — Authoritative Scene Understanding architecture (Milestone E3.4).
- `Documentation/VISUAL_EVIDENCE_MODEL.md` — Authoritative Visual Evidence Model (Milestone E3.5).
- `Documentation/VISUAL_ANALYSIS_ARCHITECTURE.md` — Authoritative Visual Analysis architecture (Milestone E3.6).
- `Documentation/ARTISTIC_INTERPRETATION_ARCHITECTURE.md` — Authoritative Artistic Interpretation architecture (Milestone E3.20); refined after Visual Analysis completion.
- `Documentation/ARTWORK_PLANNING_ARCHITECTURE.md` — Authoritative Artwork Planning architecture (Milestone E3.21).
- `Documentation/ARTWORK_AUTHORING_ARCHITECTURE.md` — Authoritative Artwork Authoring architecture (Milestone E3.22).
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE_REVIEW.md` — Foundational architecture review (Milestone E3.10).
- `Documentation/IMPORT_ARCHITECTURE.md` — Authoritative Import architecture (Milestone E3.11).
- `Documentation/REGION_MODEL_ARCHITECTURE.md` — Authoritative Region Model architecture (Milestone E3.12).
- `Documentation/REGION_CONSTRUCTION_ARCHITECTURE.md` — Authoritative Region Construction architecture (Milestone E3.13).
- `Documentation/GEOMETRY_REFINEMENT_ARCHITECTURE.md` — Authoritative Geometry Refinement architecture (Milestone E3.14).
- `Documentation/PAINTABILITY_EVALUATION_ARCHITECTURE.md` — Authoritative Paintability Evaluation architecture (Milestone E3.15).
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Authoritative Quality Validation architecture (Milestone E3.16).
- `Documentation/ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md` — Authoritative Annotation & Label Planning architecture (Milestone E3.17).
- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Authoritative Publication & Export architecture (Milestone E3.18).
- `Documentation/GENERATION_ENGINE_3_IMPLEMENTATION_ROADMAP.md` — Master engineering implementation roadmap (Milestone E3.19); Architecture v1.0 frozen.
- `Documentation/PROJECT_RULES.md` — Core architectural guidelines; Generation Engine 3 responsibilities and Painting Engine boundaries are mandatory.
- `Documentation/DESIGN_PRINCIPLE_FREEHAND_FIRST.md` — Painting freedom; the Painting Engine must not compensate for generation quality.
- `Documentation/PAINTING_SYSTEM.md` — Authoritative painting behaviour specification.
- `Documentation/PAINTING_ENGINE_ARCHITECTURE.md` — Painting Engine ownership and non-ownership boundaries.
- `Documentation/EXPORT_FORMAT.md` — Published `.jeska` package contract for generated artwork.
- `Documentation/ROADMAP.md` — Development roadmap and guiding principles.
