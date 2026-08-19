# Engine 3 Physical Publication

**Milestone:** E3.70 — Publication Integration  
**Status:** Implemented — assembly and admission of physically validated artwork into Publication  
**Date:** 2026-08-14  
**Authority:** Publication owns the assembled/admitted publication representation, including the physical payload binding. It does not own physical raster, palette, regions, geometry, annotations, or physical quality. It does not write `.jeska` or execute Export.

---

## 1. Ownership

**Publication assembles and admits physical authority. It does not generate it.**

| Concern | Owner |
|---------|--------|
| Canonical physical raster | Import (`ge3.physical-raster.v1`) |
| Physical palette / paint numbers | Physical Palette Materialization (`ge3.physical-palette.v1`) |
| Physical pixel ownership | Physical Region Materialization (`ge3.physical-regions.v1`) |
| Derived physical contours | Physical Geometry Materialization (`ge3.physical-geometry.v1`) |
| Derived numeric label coordinates | Physical Annotation Materialization (`ge3.physical-annotation.v1`) |
| Physical correctness | Physical Quality Validation (`ge3.physical-quality.v1`) |
| Assembled/admitted publication representation | Publication |
| Package bytes / `.jeska` | Export (`Documentation/ENGINE3_PHYSICAL_EXPORT.md`) |

Semantic Publication Decisions, Publication Confidence, and `publicationReady` remain owned by Publication. They are not a substitute for the E3.69 physical quality gate.

---

## 2. Physical payload

The physical publication payload is an immutable binding of existing authorities:

- decoded physical raster;
- physical palette;
- physical regions;
- physical geometry;
- physical annotations;
- E3.69 physical quality validation result;
- source / run / configuration identities;
- physical policy identities;
- the existing Publication pass identity.

Publication does not copy raster storage into a second raster owner. It does not mutate bound authorities.

---

## 3. Admission

Physical admission extends the existing `PublicationExportContract` path. It does not create a second publication contract.

Sequence:

1. Existing semantic Publication prerequisites (`publicationReady`, non-empty representation, identity expectations).
2. Physical payload completeness.
3. Physical identity / lineage against Publication context.
4. Valid E3.69 result bound to these exact authorities.
5. Known physical policies.
6. Explicit one-to-one cardinality.
7. Construct the immutable payload and attach it to the existing contract.
8. Stop. Do not Export.

If any required physical authority is missing, invalid, mismatched, or unbound: **fail closed**. Do not repair. Do not fill from legacy palette, `PaintableRegion`, `RegionLabelMap`, preview, lineart, or old Export artefacts.

---

## 4. Quality gate

A physical artwork that fails E3.69 cannot become physically admitted Publication.

The supplied quality result must:

- exist;
- use `ge3.physical-quality.v1`;
- be `valid`;
- match source / run / configuration / policies / pass identities / dimensions of the bound authorities;
- equal an observational re-validation of those same authorities.

A generic `valid` flag from another artwork is rejected.

---

## 5. Lineage

The admitted chain remains traceable:

**Source → Raster → Palette → Regions → Geometry → Annotations → Quality Validation → Publication**

Publication identity does not replace source / run / configuration identity. The existing `GenerationEngine3PublicationPassIdentity` is reused; no random publication UUID is invented.

---

## 6. Cardinality

Identity relationships are checked explicitly:

- every physical region has exactly one physical geometry;
- every physical region has exactly one numeric annotation;
- every geometry refers to exactly one physical region;
- every annotation refers to exactly one physical region;
- every region references exactly one physical palette colour;
- annotation paint numbers match the bound region.

---

## 7. `PublicationExportContract`

Existing semantic-only admission is unchanged: it still admits `publicationReady` Publication without a physical payload.

Physical admission is an additive overload. A physically admitted contract carries `physicalPayload`. Codable JSON for the contract remains the existing semantic surface; the physical payload is an in-memory binding consumed by Export Integration (`Documentation/ENGINE3_PHYSICAL_EXPORT.md`).

Runtime Composition may supply an optional physical request. When omitted, existing semantic composition remains valid and does not invent physical artwork.

---

## 8. Non-mutation and determinism

Admission does not mutate raster, palette, regions, geometry, annotations, quality, or Publication. Same physical authorities, policies, and Publication identity produce the same admitted representation.

---

## 9. Export boundary

This milestone ends at **validated physical artwork → Publication**.

Export Integration is implemented in `Documentation/ENGINE3_PHYSICAL_EXPORT.md`. Publication still does not write `.jeska` or advance lifecycle to `.published`.

End-to-end synthetic composition of this physical chain is documented in `Documentation/ENGINE3_PHYSICAL_END_TO_END.md`. That validation is not real-artwork production validation.

E3.73 production-artwork validation is documented in `Documentation/ENGINE3_PHYSICAL_PRODUCTION_VALIDATION.md`. It remains outstanding because the seven genuine production artworks were unavailable.
