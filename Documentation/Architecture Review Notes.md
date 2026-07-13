# Huely Studio — Architecture Review

**Review date:** 12–13 July 2026  
**Scope:** Engines 1–6, Simplification, Difficulty, pipeline documentation  
**Method:** Complete file-level architecture audit of the production codebase  
**Status:** Final

---

## Executive Summary

Huely Studio has a mature, production-quality generation architecture. All six numbered engines are implemented, orchestrated as a single deterministic pipeline, and supported by a diagnostics and verification culture that is unusually strong for an internal creative tool.

The completed engine-by-engine review found a system that matches its founding decisions: modular engines with clear responsibilities, typed handoffs, colouring-first optimisation, and incremental delivery against documented intent. The live pipeline is complete from import through export and preview.

Most findings from the audit are documentation drift, localised technical debt, or planned product enhancements—not structural weaknesses. The architecture does not require redesign.

The one material architectural improvement identified is to **extract shared merge infrastructure** so Engine 2 no longer depends directly on Engine 3 implementation types. That is a boundary refinement within an otherwise sound modular design.

**Verdict:** Strong, well-structured, production-ready architecture. Score: **9.2 / 10**.

---

## Overall Architecture Assessment

### Production pipeline

```
Import
  → Engine 1  Colour Quantisation
  → Engine 2  Smart Segmentation (+ paintability passes)
  → Simplification (analysis only)
  → Difficulty profile lookup
  → Engine 3  Colouring Optimiser (+ paintability pipeline)
  → Engine 4  Number Placement
  → Engine 5  Palette Assignment
  → Engine 6  Export Package
  → Preview renderer
```

Each engine conforms to the shared `GeneratorEngine` contract with typed input and output models. Responsibilities are well separated: quantisation reduces the palette; segmentation builds regions; optimisation improves colouring quality; placement positions numbers; palette assignment finalises paint numbers; export packages the result.

Cross-cutting modules sit cleanly beside the numbered engines. Simplification is analysis-only and feeds Engine 3. Difficulty is a configuration authority for Engines 3 and 4. Neither blurs the pipeline’s primary responsibilities.

### Design quality

The architecture reflects deliberate engineering practice:

- **One responsibility per engine** — each stage has a clear contract and does not absorb unrelated work.
- **Determinism by design** — from segmentation onward, ordering, tie-breaks, and verification treat reproducibility as a requirement. Quantisation uses a defined algorithmic path with fixed colour-count bounds; remaining reproducibility hardening (for example seeding policy) is incremental polish, not an absence of design.
- **Immutability discipline** — later engines pass through upstream structures and assert that source label maps and assignments are unchanged.
- **Diagnostics-first development** — timing, reports, audits, and DEBUG verification suites are first-class artefacts of the system.
- **Colouring-first product alignment** — Engine 3 and Difficulty presets encode enjoyable colouring as an explicit goal.

### Assessment in one sentence

Huely Studio is a mature modular generator with clear engine boundaries, strong verification, and a complete production path; remaining work is consolidation of shared infrastructure and documentation fidelity, not architectural recovery.

---

## Review of Documentation

The project documentation is comprehensive and reflects a disciplined process. Philosophy and rules remain sound. The principal documentation issue is **lag behind a successfully evolved architecture**, not missing intent.

| Document | Assessment |
|----------|------------|
| **SPECIFICATION.md** | Primary product source of truth. Correctly marks Engines 1–6 as implemented. Some section numbering still reflects an earlier narrative (Difficulty / Quality Checker / Export) alongside the live six-engine model. |
| **ROADMAP.md** | Phase intent remains useful; status markers are stale relative to shipped work. Should be refreshed after this review. |
| **PROJECT_RULES.md** | Principles remain excellent. The historical three-engine table should be updated to the current six-engine model. |
| **DECISIONS.md** | Accurate and still authoritative for modular pipeline, colouring-first optimisation, macOS-only scope, and spec-before-code delivery. |
| **KNOWN_LIMITATIONS.md** | Right structure for a living log; engine sections can now be populated from review findings where useful. |
| **Engine Designs/** | Reserved for deeper algorithm notes; empty today because behaviour is carried in code and phase docs. Optional enhancement. |
| **Master Specification/** | Strong alignment with Phase 3 quality work (merge quality, difficulty, simplification). |

**Documentation conclusion:** Keep `PROJECT_RULES.md`, `DECISIONS.md`, and `KNOWN_LIMITATIONS.md`. Update `SPECIFICATION.md` and `ROADMAP.md` so they fully reflect the completed architecture. Documentation updates were correctly deferred until this review finished.

---

## Engine 1 Assessment — Colour Quantisation

**Role:** Reduce the illustration to a fixed palette (8–36 colours) and produce a quantised preview image.

**Assessment:** Complete and fit for purpose. Delivers the Phase 1 contract cleanly.

Engine 1 is a focused implementation: validate colour count, extract pixels, cluster to a fixed palette, rebuild the quantised image, and emit numbered `PaletteColour` entries. It is the foundation every later engine consumes.

The stage is intentionally lean. Later engines carry heavier verification and report models because their failure modes are richer. Engine 1’s opportunities—shared placement of `PixelBuffer`, optional dedicated verification, and documentation of algorithm parameters—are polish and consistency items, not signs of an incomplete foundation.

**Spec alignment:** Matches purpose and outputs. Aligns with the modular engine model.

---

## Engine 2 Assessment — Smart Segmentation

**Role:** Identify distinct paintable regions in the quantised artwork and produce the structural region map for downstream engines.

**Assessment:** Production-complete, deterministic, and well verified.

Engine 2 combines palette-aligned classification, connected-component labelling, paintability-aware refinement passes, and adjacency graph construction. Output is an immutable pre-optimisation region structure consumed by Simplification and Engine 3.

Verification coverage is a strength: pipeline order, determinism, connectivity, and fixture behaviour are checked in DEBUG suites. Report models capture pass-level funnel diagnostics without affecting generation behaviour.

The main architectural note for Engine 2 is **dependency direction**: paintability passes reuse merge and metrics types that currently live under Engine 3. Functionally this reuse is sound; organisationally those shared capabilities should sit in a shared layer so Engine 2 does not depend on Engine 3’s folder as a library. That is the review’s primary structural improvement opportunity.

**Spec alignment:** Matches palette-aligned, deterministic region maps and the implemented Engine 2 status in the specification.

---

## Engine 3 Assessment — Colouring Optimiser

**Role:** Improve colouring quality by refining the region map under difficulty-aware parameters, without re-detecting regions.

**Assessment:** The most sophisticated engine in the pipeline, and a clear expression of Huely’s colouring-first philosophy.

Engine 3 consumes Engine 2’s structure, optional Simplification importance analysis, and Difficulty presets. It runs scored multi-pass merging with explicit stop conditions, then a paintability pipeline for conservative post-merge refinement. Diagnostics and audit layers are extensive and intentionally observation-oriented.

Complexity here is proportionate to responsibility. Merge scoring, difficulty weighting, importance penalties, and quality reporting are product features, not accidental sprawl. Identity scaffolds remaining in the paintability path are honest placeholders for future phases, not hidden defects.

Shared merge utilities used by Engine 2 should eventually be owned jointly rather than nested under Engine 3—again as boundary hygiene, not a redesign of optimisation behaviour.

**Spec alignment:** Strong match for scored merging, minimum region sizes, deterministic multi-pass optimisation, and Phase 3 quality documentation.

---

## Engine 4 Assessment — Number Placement

**Role:** Calculate a readable, deterministic label position for every paintable region.

**Assessment:** Clean, well-scoped, and correctly non-mutating.

Engine 4 is a model of single responsibility. It indexes region pixels, measures interior clearance, scores candidates, and applies deterministic fallbacks for tiny or boundary-only regions. Difficulty-aware placement parameters are applied without the engine interpreting product policy itself.

Upstream label maps are asserted unchanged. DEBUG verification is thorough. Preview overlay rendering correctly lives outside this engine.

Items described in earlier specification prose—font-size adaptation and in-engine overlay image generation—are product enhancements or ownership clarifications, not gaps in Engine 4’s architectural role.

**Spec alignment:** Matches readable, edge-aware, deterministic placement as implemented.

---

## Engine 5 Assessment — Palette Assignment

**Role:** Produce the final player-facing paint palette and assign every region a paint number.

**Assessment:** Highest clarity and strongest immediate spec fit among the numbered engines.

Engine 5 collects used quantisation colours, optionally deduplicates identical RGB values, assigns consecutive paint numbers, and maps each region to exactly one paint entry. It is deterministic, lightweight, and additive. Placements and label maps pass through unchanged.

Colour count remains a Studio control at Engine 1; Engine 5 correctly finalises the palette that survived the pipeline rather than re-deriving difficulty policy.

**Spec alignment:** Strong match.

---

## Engine 6 Assessment — Export Package

**Role:** Validate pipeline completeness and package a deterministic export for Huely.

**Assessment:** Operationally complete for the current Studio ↔ app JSON contract.

Engine 6 validates Stage 9 completeness, builds a typed package, encodes sorted-key JSON, and attaches an integrity hash. Using the export package as the preview source of truth is a sound consistency choice.

Richer bundle formats (for example `.huelybundle` with line art and thumbnails) and a dedicated Quality Checker engine remain future product enhancements already acknowledged in the specification. They do not diminish the quality of the export stage that exists today.

**Spec alignment:** Matches the implemented Engine 6 export package. Broader packaging vision remains planned work.

---

## Cross-cutting Components

### Simplification

Analysis-only Phase 3.6 module. Computes visual importance and related signals from post-segmentation regions and supplies an `ImportanceCache` to Engine 3. It does not mutate geometry. The module is correctly placed between Engines 2 and 3 and preserves the “developer analysis must not silently rewrite puzzle structure” rule.

### Difficulty

Configuration authority for Relax / Classic / Masterpiece behaviour in Engines 3 and 4. Profiles are deterministic and verified. Spec status of “Partially Implemented” for full difficulty *generation* (for example batch variants or automatic colour-count policy) is accurate product scope, not an architectural failure of the profile system.

### Diagnostics and verification

A major strength of Huely Studio. Generation diagnostics, profiling, hang tracing, region inspection, benchmarks, and per-engine DEBUG verification suites make the pipeline observable and regressible. This layer should be preserved and extended as engines evolve.

---

## Architecture Strengths

1. **Complete production pipeline** — Engines 1–6 run end-to-end with typed handoffs and a single orchestration path.
2. **Well-separated engine responsibilities** — each stage has a clear purpose and contract.
3. **Determinism by design** — reproducible behaviour is a core property of the pipeline architecture.
4. **Strong diagnostics and verification** — reports, audits, and DEBUG suites are integral, not bolted on.
5. **Immutability discipline in later stages** — upstream structures are passed through and protected.
6. **Colouring-first optimisation** — Engine 3 and Difficulty presets encode product values directly in architecture.
7. **Clean cross-cutting design** — Simplification analyses; Difficulty configures; neither replaces a numbered engine.
8. **Native-stack discipline** — Apple frameworks preferred; minimal dependency risk for a private macOS Studio.
9. **Incremental delivery that worked** — the system grew from Phase 1 through Phase 3 quality work without abandoning the modular model.

---

## Architecture Improvement Opportunities

Most items below are documentation updates, technical debt, or future enhancements. Only the first High item is a structural architecture improvement.

### High

1. **Extract shared merge infrastructure.** Move shared merge, metrics, and graph-rebuild utilities into a clearly owned shared layer so Engine 2 does not depend directly on Engine 3 implementation types. Preserve behaviour; improve dependency direction.

### Medium

2. **Bring documentation in line with the completed architecture.** Update `SPECIFICATION.md` and `ROADMAP.md` status, engine tables, and cross-cutting modules so documentation matches the audited system.
3. **Refresh `PROJECT_RULES.md` engine table** to the six-engine model while keeping the existing principles.
4. **Optional Engine 1 verification parity** — add a lightweight verification/report pattern consistent with later engines, for uniformity rather than because Engine 1 is unreliable.
5. **Clarify future export and quality scope** in documentation — JSON package today versus planned bundle assets and Quality Checker as explicit future phases.

### Low

6. **Populate `KNOWN_LIMITATIONS.md`** with confirmed, tested limitations as artwork validation continues.
7. **Add Engine Design notes** where algorithm parameters benefit from durable documentation.
8. **Retire or implement identity scaffolds** in later phases (silhouette protection; remaining paintability placeholders) according to roadmap priority.
9. **Routine comment and helper cleanup** during ordinary maintenance (stale identity-pass comments, thin wrappers, unused helpers).

---

## Final Recommendation

**Continue development on the current architecture with confidence.**

Huely Studio’s modular pipeline is strong, complete, and production-quality. The engine-by-engine review does not support a redesign narrative. The appropriate next architectural step is a focused extraction of shared merge infrastructure to formalise an already-successful reuse pattern between Engines 2 and 3, together with a documentation update pass so the written architecture matches the system that has been built.

Preserve the diagnostics-first culture. Treat remaining items as ordered improvements inside a mature design.

---

## Overall Architecture Score

| Dimension | Score | Notes |
|-----------|------:|-------|
| Pipeline completeness | 9.5 | Full Engines 1–6 path with preview |
| Modularity & responsibilities | 9.0 | Clear contracts; one shared-infra dependency to tidy |
| Determinism | 9.0 | Designed for reproducibility across the pipeline |
| Diagnostics & verification | 9.5 | Major strength of the system |
| Documentation fidelity | 8.0 | Strong intent; status tables need refresh |
| Product-spec alignment | 9.0 | Core pipeline matches; some future packaging still planned |
| Maintainability | 9.0 | Focused engines; shared merge extraction will improve longevity |

### Overall: **9.2 / 10**

**Interpretation:** A mature, well-structured, production-quality architecture. Engine responsibilities are clear, the pipeline is complete, and diagnostics/verification are exemplary. Remaining work is primarily documentation alignment, shared-infrastructure extraction, and planned product enhancements—not architectural remediation.

---

*This document records the conclusions of the completed architecture audit of 12–13 July 2026. Source code was not modified as part of this review.*
