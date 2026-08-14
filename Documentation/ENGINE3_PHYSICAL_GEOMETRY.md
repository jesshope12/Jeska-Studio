# Engine 3 Physical Geometry

**Milestone:** E3.67 — Physical Geometry Refinement  
**Status:** Implemented — physical geometry derived from E3.66 physical region membership  
**Policy identity:** `ge3.physical-geometry.v1`  
**Date:** 2026-08-14  
**Authority:** Physical Geometry Materialization owns the derived contour representation. Physical Region Materialization remains the pixel-membership authority. Numeric label coordinates are a later derived layer (`Documentation/ENGINE3_PHYSICAL_ANNOTATION.md`). This document does not authorise Publication, Export, `.jeska`, or R6.

---

## 1. Ownership

**Physical Region remains the pixel-membership authority.**

Physical geometry is a deterministic derived representation of that membership. It does not replace spans, labels, region identity, or palette assignment.

| Concern | Owner |
|---------|--------|
| Canonical physical raster | Import / decoded source authority (`ge3.physical-raster.v1`) |
| Physical palette | Physical Palette Materialization (`ge3.physical-palette.v1`) |
| Physical pixel ownership | Physical Region Materialization (`ge3.physical-regions.v1`) |
| Derived physical contours | Physical Geometry Materialization (`ge3.physical-geometry.v1`) |
| Derived numeric label coordinates | Physical Annotation Materialization (`ge3.physical-annotation.v1`) |
| Intended refinement behaviour (form, ordering, priority, readiness, confidence) | Geometry Refinement semantic architecture |
| Authored painter-facing Geometry facet | Geometry Refinement (semantic Refined Geometry; not this layer) |

This layer bridges already-authoritative physical regions into ordered boundary geometry. It does not replace Geometry Refinement, does not assemble Refined Geometry decisions, and does not invent a second semantic refinement planner.

Semantic Geometry Refinement remains the owner of intended geometry behaviour. Its current decision contracts specify form, ordering, priority, readiness, confidence, boundary-quality posture, and related judgements. They do **not** specify boundary extraction, contour connectivity, vertex coordinates, winding, hole rings, or a simplification tolerance. Those unimplemented semantic policies are not applied here.

---

## 2. Input authorities

Required inputs:

- physical regions (`ge3.physical-regions.v1`);
- run identity;
- configuration identity;
- physical geometry pass identity;
- physical geometry policy identity `ge3.physical-geometry.v1`.

Optional bindings, when supplied, must match the physical region lineage:

- decoded physical raster (`ge3.physical-raster.v1`);
- physical palette (`ge3.physical-palette.v1`).

The E3.66 region membership — identity, spans, inclusive pixel bounds, centroid, label map — is the source of truth for which pixels belong to a region. Geometry is traced from that membership. Colour alone is not used to extract boundaries.

---

## 3. Coordinate convention

Policy `ge3.physical-geometry.v1` uses **integer pixel-boundary (crack) coordinates**.

- Raster origin is top-left; +X right; +Y down.
- Pixel `(x, y)` occupies the unit square with corners `(x, y)`, `(x+1, y)`, `(x+1, y+1)`, `(x, y+1)`.
- Vertices lie on the integer dual grid `[0...width] × [0...height]`.

This is not:

- the E3.66 centroid convention (mean of integer owned pixel coordinates);
- a pixel-centre (`+0.5`) convention;
- a Y-up mathematical convention.

Engine 3 had no approved pixel-centre geometry contract. Pixel-boundary coordinates are the smallest physically correct vertex convention for exposed pixel edges: a one-pixel region is a unit square, and adjacent regions share exact cracks without gaps.

Geometry bounds are the inclusive axis-aligned box of those vertices. For a region whose owned pixels span inclusive pixel bounds `(minX, minY, maxX, maxY)`, the geometry box is `(minX, minY, maxX+1, maxY+1)`.

---

## 4. Boundary extraction

For each owned pixel, an orthogonal side is exposed when:

- the neighbour is outside the raster; or
- the neighbour belongs to a different physical region.

Diagonals are not used to determine edge exposure. Neighbourhood is the same orthogonal 4-neighbourhood as `ge3.physical-regions.v1`.

Each exposed side becomes a directed unit crack, oriented clockwise around the owned pixel so the region interior lies to the right in raster coordinates.

---

## 5. Contour representation

Each physical region produces one or more closed contour rings:

- **outer** — region interior is inside the ring;
- **hole** — region interior is outside the ring.

Vertices are stored without repeating the start vertex; the ring is closed by the implied edge from last to first. Collinear crack vertices are preserved. Holes are explicit rings; they are not flattened into a single ambiguous contour.

A hole is not a separate physical region merely because it is enclosed. The enclosed pixels belong to whatever physical region E3.66 assigned. This region’s geometry records the inner boundary of *this* membership.

A 4-connected region that pinches at a vertex may produce more than one outer ring that share a vertex. That does not split the physical region.

---

## 6. Connectivity and saddle rule

Boundary tracing follows unused directed cracks. Dictionary and set iteration are never used as an order source.

Most dual-grid vertices have a unique unused successor. Where four pixels meet and a single region’s crack graph has a degree-4 saddle, the successor is chosen by an explicit right-hand rule:

1. prefer a right turn;
2. then straight;
3. then left;
4. then reverse;
5. remaining ties use successor vertex order `(y, x)`.

This keeps region interior on the right and does not connect diagonally through the vertex. Two diagonally adjacent same-colour pixels remain separate physical regions under E3.66, so each keeps its own unit-square contour and may share only the corner vertex.

---

## 7. Winding

Contours are oriented with the physical region’s interior to the right of each directed edge in raster coordinates (+Y down).

| Ring | Screen appearance | Signed shoelace area |
|------|-------------------|----------------------|
| Outer | clockwise | positive |
| Hole | counter-clockwise | negative |

Winding is computed in the Engine 3 Y-down space. Y-up mathematical CCW-outer conventions are not used.

---

## 8. Deterministic ordering

- The first unused start crack is the lexicographically smallest unused directed edge `(start.y, start.x, end.y, end.x)`.
- After a ring is closed, vertices are rotated so the lexicographically smallest vertex `(y, x)` is first. If that vertex occurs more than once (a pinch), the occurrence with the smaller next vertex wins, then the smaller previous vertex.
- Contours of one region are stored outers first, then holes. Each group is ordered by vertex sequence.

Collection order matches the bound physical region collection.

---

## 9. Simplification

**Exact boundary geometry is the authoritative derived geometry for `ge3.physical-geometry.v1`.**

No simplification tolerance is applied. Semantic Geometry Refinement does not currently specify a deterministic simplification rule. A later versioned policy may introduce simplification; this policy must not be silently changed.

---

## 10. Identity

A physical geometry identity is:

- the geometry policy identifier `ge3.physical-geometry.v1`;
- plus the bound `GenerationEngine3PhysicalRegionIdentity`.

Identity does not depend on UUID generation, memory addresses, object identity, process order, hash-table order, or current time.

---

## 11. Lineage

The materialised collection records:

- physical geometry policy identity;
- physical geometry pass identity;
- run identity;
- configuration identity;
- source identity;
- physical raster policy identity `ge3.physical-raster.v1`;
- physical palette policy identity `ge3.physical-palette.v1`;
- physical palette pass identity;
- physical region policy identity `ge3.physical-regions.v1`;
- physical region pass identity;
- decoder implementation identity;
- source colour interpretation;
- raster width, height, and pixel count;
- encoded snapshot byte count.

Each geometry stores the same lineage value. Raster storage and region membership are not copied. Geometry binds to exactly one physical region identity and label.

---

## 12. Validation

Materialization validates:

- every contour closes over unit orthogonal cracks;
- a valid physical region produces at least one outer ring;
- vertices lie on the raster dual grid and inside stored geometry bounds;
- geometry bounds match the region’s pixel bounds expanded by one;
- each geometry binds to exactly one physical region;
- repeated materialisation of identical inputs is identical;
- contours do not properly self-intersect and do not share a crack within one region;
- holes have negative winding and lie inside an outer ring of the same region;
- contour order and start vertices match the declared convention;
- winding matches interior-on-right.

One-pixel, one-pixel-wide, L-shaped, and other small regions are preserved. There is no minimum geometry area.

---

## 13. Fail-closed behaviour

Materialization fails closed when:

- physical regions are absent;
- region membership is invalid;
- raster dimensions do not match;
- the label map is inconsistent;
- region identity cannot be bound;
- a region has no valid boundary;
- a contour cannot be deterministically ordered or closed;
- contour topology is contradictory;
- geometry self-intersects where prohibited;
- required lineage is absent;
- policy identity is absent or unknown;
- arithmetic overflows;
- non-finite geometry values are produced.

It must not fall back to Engine 1, legacy `PaintableRegion` contours, connected-component polygons, lineart, preview geometry, exported `geometry.bin`, cached polygons, silent simplification, silent hole dropping, silent tiny-region dropping, or invented geometry.

Contract diagnostics use `GenerationEngine3PhysicalGeometryFailureReason` on the existing `GenerationEngine3ContractError` surface with domain `.geometryRefinement`. That does not make this layer a competing semantic Geometry Refinement planner.

---

## 14. Explicit non-authority of legacy geometry systems

The following remain non-authoritative for Engine 3 physical geometry:

- legacy `PaintableRegion` geometry;
- legacy connected-component contours;
- legacy polygon caches;
- lineart;
- preview geometry;
- exported `geometry.bin`;
- legacy label maps;
- cached geometry;
- semantic Refined Geometry decision records (they remain semantic authority, not physical contours).

Physical geometry is derived only from E3.66 physical region membership.

---

## 15. Coverage

If geometry is later rasterised, any difference from the label map is a validation or rendering concern. It is not permission to change physical membership. E3.66 ownership is not modified to make geometry easier.

---

## 16. Scope boundary

This milestone ends at **physical regions → physical geometry**.

Numeric label coordinates are owned by Physical Annotation Materialization (`Documentation/ENGINE3_PHYSICAL_ANNOTATION.md`). Physical correctness of the complete chain is owned by Physical Quality Validation (`Documentation/ENGINE3_PHYSICAL_QUALITY.md`). This document does not implement numeric label placement, label collision handling, annotation publication, quality publication, `.jeska` export, `geometry.bin` changes, palette JSON changes, publication transitions, or R6.
