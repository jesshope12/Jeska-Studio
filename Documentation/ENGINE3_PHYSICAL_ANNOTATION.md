# Engine 3 Physical Annotation

**Milestone:** E3.68 — Numeric Annotation / Label Materialization  
**Status:** Implemented — physical numeric annotations derived from E3.66 physical regions and E3.67 physical geometry  
**Policy identity:** `ge3.physical-annotation.v1`  
**Date:** 2026-08-14  
**Authority:** Physical Annotation Materialization owns derived numeric label coordinates. Physical Region Materialization remains the membership and paint-number authority. Physical Geometry Materialization remains the contour authority. Physical correctness of the complete chain is owned later by Physical Quality Validation (`Documentation/ENGINE3_PHYSICAL_QUALITY.md`). This document does not authorise collision resolution, typography, UI rendering, Publication, Export, `.jeska`, or R6.

---

## 1. Ownership

**The annotation belongs to the physical region.**

It is a derived placement attached to that region. It does not replace region identity, pixel membership, paint number, or geometry.

| Concern | Owner |
|---------|--------|
| Canonical physical raster | Import / decoded source authority (`ge3.physical-raster.v1`) |
| Physical palette / paint numbers | Physical Palette Materialization (`ge3.physical-palette.v1`) |
| Physical pixel ownership and region identity | Physical Region Materialization (`ge3.physical-regions.v1`) |
| Derived physical contours | Physical Geometry Materialization (`ge3.physical-geometry.v1`) |
| Derived numeric label coordinates | Physical Annotation Materialization (`ge3.physical-annotation.v1`) |
| Intended annotation behaviour (readiness, priority, confidence, placement intent) | Annotation & Label Planning semantic architecture |

This layer bridges already-authoritative physical regions and physical geometry into exact numeric label positions. It does not replace Annotation & Label Planning, does not assemble Label Plan decisions, and does not invent a second semantic planner.

Semantic Annotation & Label Planning remains the owner of intended annotation behaviour. Its current decision contracts specify association, placement intent, readiness, priority, confidence, and readability posture. They store opaque placement descriptors. They do **not** specify pixel-centre coordinates, candidate mathematics, or a clearance threshold. Those unimplemented semantic policies are not applied here.

---

## 2. Input authorities

Required inputs:

- physical regions (`ge3.physical-regions.v1`);
- physical geometry (`ge3.physical-geometry.v1`) bound to those regions;
- run identity;
- configuration identity;
- physical annotation pass identity;
- physical annotation policy identity `ge3.physical-annotation.v1`.

Optional bindings, when supplied, must match the physical region lineage:

- decoded physical raster (`ge3.physical-raster.v1`);
- physical palette (`ge3.physical-palette.v1`).

E3.66 membership — identity, spans, label map, paint number — is the source of truth for which pixels belong to a region and which number the annotation displays. E3.67 geometry is required for lineage and consistency. Geometry must not override membership.

---

## 3. Coordinate convention

Policy `ge3.physical-annotation.v1` uses **pixel-centre coordinates**.

- Raster origin is top-left; +X right; +Y down.
- Raster pixel `(x, y)` is annotated at `(x + 0.5, y + 0.5)`.
- The containing pixel of a position is `(floor(x), floor(y))`.

This is not:

- the E3.66 centroid convention (mean of integer owned pixel coordinates);
- the E3.67 integer pixel-boundary / crack convention;
- a UIKit/AppKit point;
- a display-rounded export coordinate.

A label occupies the interior of an owned pixel, not a boundary crack. The E3.66 centroid is unchanged.

---

## 4. Paint number authority

The displayed number is the bound physical region's authoritative E3.65 paint number.

Materialization does not renumber colours, invent numbers, derive numbers from RGB, or use array position as numbering authority.

If the region has no valid paint number (`< 1`), materialization fails closed.

---

## 5. Placement strategy

Every physical region receives exactly one annotation. Tiny regions are preserved. There is no minimum-area threshold and no collision resolution.

Candidate ordering is explicit. Dictionary, set, hash-table, and clock order are never used.

### Primary candidate

Integer pixel

`(floor(cx + 0.5), floor(cy + 0.5))`

from the E3.66 centroid `(cx, cy)`. The annotation is placed at that pixel's centre.

The candidate is **rejected** (not clamped) when:

- it is outside the raster; or
- the E3.66 label map says it is not owned by this region.

That rejection covers holes and concave exterior, including cases where the mathematical centroid or bounding-box centre lies outside the region.

### Fallback candidate

If the primary candidate is rejected, use the owned pixel nearest the centroid by Euclidean distance on integer pixel coordinates. Ties break by raster order `(y, x)`.

Place that pixel's centre. If no owned pixel exists, fail closed.

### Validation

An accepted candidate must:

1. be owned by the physical region according to the label map;
2. have finite pixel-centre coordinates;
3. lie inside the bound geometry by even-odd fill of all contours (outers and holes).

If an **owned** candidate fails geometry fill, membership and geometry disagree: fail closed. Do not search for a different owned pixel to hide the disagreement. Do not alter the region.

### Boundary clearance

Semantic Annotation & Label Planning does not specify a numeric clearance threshold. This policy therefore requires only that the label lie inside the region (pixel centre of an owned pixel). A later versioned policy may add visual clearance. This policy must not be silently changed.

### Collision

Label collision, packing, typography, and font size are out of scope. Two valid labels may be visually close.

---

## 6. Holes, concavities, and tiny regions

A point inside an outer contour may still be a hole. Hole pixels belong to whatever physical region E3.66 assigned. Membership validation therefore excludes another region's interior, including holes of this region.

Concave regions are placed by the same rule. Bounding-box centre is never used as a candidate.

One-pixel and one-pixel-wide regions keep an annotation at the selected owned pixel centre.

---

## 7. Identity

A physical annotation identity is:

- the annotation policy identifier `ge3.physical-annotation.v1`;
- plus the bound `GenerationEngine3PhysicalRegionIdentity`.

Identity does not depend on UUID generation, memory addresses, object identity, process order, hash-table order, or current time. Placement is deterministic under the policy, so the placement result is not a separate identity input.

---

## 8. Ordering

Collection order matches the bound physical region collection. That order is already authoritative in `ge3.physical-regions.v1`.

---

## 9. Lineage

The materialised collection records:

- physical annotation policy identity;
- physical annotation pass identity;
- run identity;
- configuration identity;
- source identity;
- physical raster policy identity `ge3.physical-raster.v1`;
- physical palette policy identity `ge3.physical-palette.v1`;
- physical palette pass identity;
- physical region policy identity `ge3.physical-regions.v1`;
- physical region pass identity;
- physical geometry policy identity `ge3.physical-geometry.v1`;
- physical geometry pass identity;
- decoder implementation identity;
- source colour interpretation;
- raster width, height, and pixel count;
- encoded snapshot byte count.

Each annotation stores the same lineage value. Raster storage, region membership, and geometry contours are not copied. The annotation binds to exactly one physical region identity, region label, geometry identity, and paint number.

---

## 10. Validation

Materialization validates:

- every annotation binds to exactly one physical region and its geometry;
- the annotation number equals the region's authoritative paint number;
- the position's containing pixel is owned by that region;
- the position is not inside a hole of that region (membership);
- the position is inside the bound geometry by even-odd fill;
- identities are unique and deterministic;
- collection order matches region order;
- repeated materialisation of identical inputs is identical;
- lineage matches the physical inputs.

---

## 11. Fail-closed behaviour

Materialization fails closed when:

- physical regions are absent;
- physical geometry is absent;
- region membership is invalid;
- a region has no valid paint number;
- region/geometry lineage mismatches the annotation request;
- no valid annotation position can be produced;
- an owned candidate disagrees with bound geometry;
- required policy identity is absent or unknown;
- numerical overflow or non-finite coordinates occur.

It must not fall back to `RegionLabelMap`, legacy number placement, cached label positions, preview labels, lineart labels, exported label coordinates, `geometry.bin` label positions, invented paint numbers, arbitrary coordinates, or silent omission of a region.

Contract diagnostics use `GenerationEngine3PhysicalAnnotationFailureReason` on the existing `GenerationEngine3ContractError` surface with domain `.labelPlanning`. That does not make this layer a competing semantic Annotation & Label Planning planner.

---

## 12. Explicit non-authority of legacy label systems

The following remain non-authoritative for Engine 3 physical annotations:

- `RegionLabelMap`;
- legacy region label placement / `RegionLabelPlacement`;
- legacy number placement / `LabelPositionScorer`;
- legacy `PaintableRegion` labels;
- cached label positions;
- preview labels;
- lineart labels;
- exported label coordinates;
- legacy `geometry.bin` label positions;
- semantic Annotation & Label Planning placement descriptors (they remain semantic authority, not physical coordinates).

Physical annotations are derived only from E3.66 physical regions and E3.67 physical geometry, using the E3.65 paint number carried by the region.

---

## 13. Scope boundary

This milestone ends at **physical regions + physical geometry → numeric annotations**.

Physical correctness of the complete chain is owned by Physical Quality Validation (`Documentation/ENGINE3_PHYSICAL_QUALITY.md`, policy `ge3.physical-quality.v1`). Publication assembles a valid physical chain (`Documentation/ENGINE3_PHYSICAL_PUBLICATION.md`) and does not generate annotations. This document does not implement label collision resolution, typography, font sizing, UI rendering, export, `.jeska` package changes, `geometry.bin` changes, palette JSON changes, or R6.
