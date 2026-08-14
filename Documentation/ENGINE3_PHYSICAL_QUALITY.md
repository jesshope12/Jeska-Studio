# Engine 3 Physical Quality Validation

**Milestone:** E3.69 — Physical Quality Validation  
**Status:** Implemented — observational validation of the complete physical Engine 3 artwork  
**Policy identity:** `ge3.physical-quality.v1`  
**Date:** 2026-08-14  
**Authority:** Physical Quality Validation owns the structured pass/fail result for the complete physical chain. It does not own physical raster, palette, region, geometry, or annotation content. It does not own semantic Quality Validation Decisions. It does not publish, export, or write `.jeska`.

---

## 1. Ownership

**Physical Quality Validation validates. It does not generate or repair.**

This layer extends the existing Engine 3 Quality Validation owner as the architectural home of validation admission (`GenerationEngine3Domain.qualityValidation`). It does **not** replace E3.38 semantic Quality Validation.

| Concern | Owner |
|---------|--------|
| Canonical physical raster | Import / decoded source authority (`ge3.physical-raster.v1`) |
| Physical palette / paint numbers | Physical Palette Materialization (`ge3.physical-palette.v1`) |
| Physical pixel ownership | Physical Region Materialization (`ge3.physical-regions.v1`) |
| Derived physical contours | Physical Geometry Materialization (`ge3.physical-geometry.v1`) |
| Derived numeric label coordinates | Physical Annotation Materialization (`ge3.physical-annotation.v1`) |
| Physical correctness of that chain | Physical Quality Validation (`ge3.physical-quality.v1`) |
| Semantic overall-quality / Annotation readiness | Quality Validation (E3.38 decisions, confidence, `validationReady`) |
| Finished publication readiness | Publication |
| Package bytes / `.jeska` | Publication / Export (future) |

Semantic Quality Validation records intent and Annotation-readiness. Those descriptors are not physical invariant rules. E3.69 does not emit Quality Validation Decisions, does not change Quality Validation State, and does not invent aesthetic scores.

---

## 2. Policy

Policy identity: `ge3.physical-quality.v1`.

The policy defines objective physical correctness and already-justified publishability prerequisites:

- each physical authority is internally consistent;
- the chain is fully covered under `ge3.physical-regions.v1`;
- palette linkage is exact RGB identity under `ge3.physical-palette.v1`;
- geometry is consistent with region membership under `ge3.physical-geometry.v1`;
- annotations are consistent with region membership and geometry under `ge3.physical-annotation.v1`;
- lineage and one-to-one cardinality hold;
- validation itself is deterministic and non-mutating.

The policy must not silently change meaning later. Future subjective or presentation preferences require a new versioned policy.

---

## 3. Result

The structured validation result is the authority.

It records:

- `valid` or `invalid`;
- the physical quality policy and pass identity;
- source / raster / palette / region / geometry / annotation lineage;
- structured failure reasons;
- bounded deterministic diagnostics;
- objective counts (pixels, colours, regions, geometries, annotations, coverage).

There is no "probably valid", "mostly valid", or "warning = publish anyway" state.

Diagnostics explain failures. They are not a second authority and must not be used to repair the artwork.

---

## 4. Validated authorities and invariants

### Physical raster

Positive dimensions, storage count `width × height`, finite RGB in `[0,1]`, canonical nonlinear sRGB (including signed-zero canonicalisation), opaque RGB storage, top-left / +X right / +Y down / row-major contract, known `ge3.physical-raster.v1` policy, valid source/snapshot binding.

The validator does not re-run colour interpretation.

### Physical palette

Non-empty palette, unique colour identities, valid unique consecutive paint numbers from 1, finite RGB in `[0,1]`, known `ge3.physical-palette.v1` policy, lineage and dimensions bound to the raster, valid sample counts consistent with the raster.

### Raster ↔ palette

Every physical raster colour used by the artwork has an exact E3.65 palette entry. Comparison is bit-exact canonical RGB identity. No colour distance. No nearest-colour matching.

### Physical regions

Unique region identities, valid palette colour and paint-number binding, matching raster dimensions, valid membership, in-range indices, exclusive ownership, full coverage, pixel count / bounds / centroid / seed consistent with membership, known `ge3.physical-regions.v1` policy, matching lineage.

### Region coverage

For every raster pixel, exactly one physical region owns it. Label `0` is uncovered and fails. The total owned pixel count must equal `width × height`.

### Physical geometry

Every region has exactly one geometry. Unique identities, correct region binding, known `ge3.physical-geometry.v1` policy, matching lineage and dimensions, closed outer contour, finite in-bounds dual-grid vertices, interior-on-right winding, explicit holes contained by their parent outer, no prohibited self-intersection, bounds consistent with region pixel bounds, contour edges identical to the region's exposed membership boundary.

The validator does not regenerate, simplify, or rasterise geometry to replace the E3.66 label map.

### Physical annotations

Exactly one annotation per physical region. Unique identities, correct region and geometry binding, paint number equal to the region, finite pixel-centre coordinates, containing pixel owned by the region, not inside a hole, known `ge3.physical-annotation.v1` policy, matching lineage.

If placement claims to be inside the region but geometry disagrees with membership: fail closed. Do not move the annotation.

### Cardinality

Identity relationships are checked explicitly, not assumed from array lengths:

- every physical region has exactly one physical geometry;
- every physical region has exactly one numeric annotation;
- every geometry refers to exactly one physical region;
- every annotation refers to exactly one physical region;
- every region references exactly one physical palette colour.

### Lineage

The chain remains traceable:

**Source → Raster → Palette → Regions → Geometry → Annotations**

Matching source, run, configuration, policy, pass, and dimension/source bindings are required. Mismatched lineage is rejected. Lineage is not repaired.

---

## 5. Fail-closed behaviour

If any required invariant fails, the result is `invalid`.

The validator must not:

- merge or split regions;
- move annotations;
- simplify geometry;
- change palette colours or paint numbers;
- fill missing pixels;
- regenerate contours or labels;
- use legacy fallbacks;
- promote Engine 1 / preview / export artefacts into authority.

Repair belongs to an explicit future generation milestone, not to validation.

---

## 6. Non-mutation

Validation is observational.

It must not mutate raster, palette, regions, geometry, or annotations. It must not sort or normalise authoritative inputs in place. Derived structures used during checking are local to the validator.

---

## 7. Determinism

Identical physical inputs, configuration, and `ge3.physical-quality.v1` produce the identical outcome, failure tallies, and diagnostic ordering.

Diagnostics do not include timestamps, random UUIDs, memory addresses, or dictionary iteration order. Each structured reason retains at most eight diagnostics; the tally still records the full count so systemic corruption is not hidden.

---

## 8. Quality versus presentation

`ge3.physical-quality.v1` does not score aesthetic quality, attractiveness, artistic quality, font readability, perceived visual balance, colour taste, or subjective difficulty.

Those require separate product policies. E3.69 validates objective physical correctness and already-defined publication prerequisites.

---

## 9. Publication boundary

A valid physical quality result is required input for physical Publication admission (`Documentation/ENGINE3_PHYSICAL_PUBLICATION.md`).

Physical Quality Validation does not:

- publish;
- transition artwork status;
- write `.jeska`, `palette.json`, or `geometry.bin`;
- create previews;
- modify publication state;
- implement R6 or production resource measurements.

Publication assembles and admits the physical chain. Export remains the next architectural boundary.

---

## 10. Explicit non-authority of legacy validation

The following remain non-authoritative for Engine 3 physical quality:

- Engine 1 / Colouring Optimiser quality reports;
- `ExportValidator`;
- `RegionQualityAnalyzer` / `RegionQuality`;
- `MergeQualityBenchmark`;
- `ShapeQuality`;
- semantic Quality Validation Decisions and `validationReady` (Annotation-readiness, not physical coverage);
- `PublicationExportContract` semantic-only admission (admits `publicationReady` Publication into Export without a physical payload; physical admission is a later, additive gate documented in `Documentation/ENGINE3_PHYSICAL_PUBLICATION.md`).

---

## 11. Scope boundary

This milestone ends at **complete physical artwork → physical quality validation result**.

It does not implement Publication, `.jeska` package export, preview generation, lineart, artwork status transitions, R6, production resource measurements, label collision resolution, typography, or UI rendering.
