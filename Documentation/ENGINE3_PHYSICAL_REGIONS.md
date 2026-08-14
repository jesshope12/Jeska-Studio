# Engine 3 Physical Regions

**Milestone:** E3.66 — Physical Region Materialization  
**Status:** Implemented — physical region authority derived from the E3.64 canonical physical raster and the E3.65 physical palette  
**Policy identity:** `ge3.physical-regions.v1`  
**Date:** 2026-08-14  
**Authority:** Physical Region Materialization owns physical pixel membership. Derived physical contours are a later layer (`Documentation/ENGINE3_PHYSICAL_GEOMETRY.md`). Derived numeric labels are a later layer (`Documentation/ENGINE3_PHYSICAL_ANNOTATION.md`). This document does not authorise Publication, Export, `.jeska`, or R6.

---

## 1. Ownership

**Physical Region Materialization owns physical pixel membership.**

| Concern | Owner |
|---------|--------|
| Canonical physical raster | Import / decoded source authority (`ge3.physical-raster.v1`) |
| Physical palette | Physical Palette Materialization (`ge3.physical-palette.v1`) |
| Intended region behaviour (primary/secondary posture, ordering, priority, readiness, confidence) | Region Construction semantic architecture |
| Physical pixel ownership | Physical Region Materialization (`ge3.physical-regions.v1`) |
| Derived physical contours | Physical Geometry Materialization (`ge3.physical-geometry.v1`) |
| Derived numeric label coordinates | Physical Annotation Materialization (`ge3.physical-annotation.v1`) |
| Authored Region Design / Paintable Regions | Region Construction (semantic Region Model; not this layer) |
| Intended refinement behaviour / authored Geometry facet | Geometry Refinement (semantic architecture; not this layer) |

This layer bridges already-authoritative physical raster + physical palette into exact pixel ownership. It does not replace Region Construction, does not assemble Region Design, and does not invent a second semantic region planner.

---

## 2. Input authorities

Required inputs:

- decoded physical raster (`ge3.physical-raster.v1`);
- physical palette (`ge3.physical-palette.v1`) bound to that raster;
- run identity;
- configuration identity;
- physical region pass identity;
- physical region policy identity `ge3.physical-regions.v1`.

The raster is nonlinear sRGB Float32 RGB, opaque, finite, components in `[0, 1]`, top-left origin, +X right, +Y down, row-major index `y * width + x`.

The palette is not mutated. No new palette colours are created. Paint numbers come only from the E3.65 palette.

Semantic Region Construction remains the owner of intended region behaviour. Its current decision contracts specify primary/secondary posture, sequencing, priority, readiness, and confidence. They do **not** specify pixel extents, neighbourhood, merge, split, or a physical region budget. Those unimplemented semantic policies are not applied here — the same stance E3.65 took toward unimplemented palette-strategy reduction.

The required region-domain lineage for this pass is the caller-supplied physical region pass identity. A populated Region Model is not consumed, because mapping construction-decision records onto pixels would invent a pixel-assignment policy the semantic contracts do not provide.

---

## 3. Materialisation rule

Policy `ge3.physical-regions.v1` materialises one physical region per orthogonally connected component of identical physical-palette colour.

1. Verify raster/palette lineage: source identity, raster policy, decoder identity, source-colour interpretation, dimensions, pixel count, encoded snapshot size, run, and configuration.
2. Scan pixels with `y` from `0..<height` and `x` from `0..<width`, using the raster’s checked `pixel(x:y:)`.
3. Assign each pixel the existing physical palette colour with bit-exact RGB equality after signed-zero canonicalisation. Fail closed if a pixel has no palette colour.
4. Unite pixels that share a palette colour and are orthogonal neighbours: `(x±1, y)` and `(x, y±1)`. Diagonals are not adjacent. There is no wrap-around.
5. Derive membership spans, inclusive bounds, integer-coordinate centroid, and seed pixel from the owned pixels.
6. Identify each region by policy + colour identity + seed pixel index.
7. Order regions and write the label map.

This is physical membership. It is not global colour grouping, not K-means, not Engine 1 `ConnectedComponentLabeller`, and not authored Paintable Region construction.

A palette colour may therefore produce many physical regions. Disconnected same-colour areas remain separate regions.

---

## 4. Why this neighbourhood

Engine 3 semantic region construction does not define 4-connected or 8-connected pixel adjacency. Legacy `PixelConnectivity` is not Engine 3 authority.

The physical rule is the residual neighbourhood that the current contracts do specify:

- unique palette colours are not automatically regions;
- global merge of every identical RGB pixel is not authorised;
- diagonal adjacency is not an approved Engine 3 contract;
- merge/split/budget/minimum-area policies are not authorised for this layer.

Orthogonal 4-neighbourhood is therefore the explicit `ge3.physical-regions.v1` connectivity. It is recorded here as Engine 3 physical policy, not imported from Engine 1.

---

## 5. Membership representation

Authoritative membership is exact.

Each region stores compact half-open row spans: row `y`, `x` in `[xStart, xEnd)`, in raster order.

The collection also stores a row-major label map indexed by `y * width + x`. Label `0` is uncovered. Labels `1...regionCount` identify regions in collection order.

The opaque physical raster has a colour at every pixel, and every colour must exist in the bound palette, so every pixel is owned. Uncovered pixels are not a silent remainder; they fail closed.

A pixel cannot belong to two regions.

---

## 6. Identity

A physical region identity is:

- the region policy identifier `ge3.physical-regions.v1`;
- plus the assigned `GenerationEngine3PhysicalColourIdentity`;
- plus the seed pixel index of the first owned pixel in raster scan order (`y * width + x`).

Identity does not depend on UUID generation, memory addresses, object identity, process order, hash-table order, current time, or label ordinals. Labels are a deterministic map encoding of collection order; they are not the identity.

Equivalent inputs produce equivalent identities.

---

## 7. Ordering

Collection order is explicit. Dictionary / set iteration is never used as an order source.

| Key | Direction |
|-----|-----------|
| bounding-box `minY` | ascending |
| bounding-box `minX` | ascending |
| paint number | ascending |
| pixel count | descending |
| stable identity | ascending |

Labels `1...n` are assigned after this sort.

---

## 8. Palette assignment

Every region references an existing E3.65 physical palette colour and that colour’s paint number.

Region materialization does not:

- create palette colours;
- alter the palette;
- assign Engine 1 / legacy palette output;
- invent a nearest colour.

If a pixel cannot be associated with the bound palette, materialization fails closed.

---

## 9. Derived properties

All derived properties are reproducible from membership.

### Pixel count

Exact number of owned raster pixels, accumulated with overflow checks.

### Bounding box

Inclusive integer bounds of owned pixels: `minX`, `minY`, `maxX`, `maxY`. Every owned pixel satisfies `minX <= x <= maxX` and `minY <= y <= maxY`.

### Centroid

Arithmetic mean of owned integer pixel coordinates:

`(sumX / pixelCount, sumY / pixelCount)`

Accumulators are `Int64` sums. Intermediate values are not rounded. The centroid is not the bounding-box centre and not a pixel-centre (`+0.5`) offset. Physical geometry vertices use a separate pixel-boundary convention (`Documentation/ENGINE3_PHYSICAL_GEOMETRY.md`, policy `ge3.physical-geometry.v1`). That convention does not change this centroid definition.

---

## 10. Lineage

The materialised collection records:

- physical region policy identity;
- physical region pass identity;
- run identity;
- configuration identity;
- source identity;
- physical raster policy identity `ge3.physical-raster.v1`;
- physical palette policy identity `ge3.physical-palette.v1`;
- physical palette pass identity;
- decoder implementation identity;
- source colour interpretation;
- raster width, height, and pixel count;
- encoded snapshot byte count.

Each region stores the same lineage value. Raster storage is not copied.

---

## 11. Invariants

Materialization validates:

- region identities are unique;
- labels are consecutive from `1` in collection order;
- no pixel is owned twice;
- every raster pixel is owned exactly once;
- stored pixel count equals membership count;
- every owned pixel lies inside stored inclusive bounds;
- centroid sums match membership;
- seed pixel is the first owned pixel in raster order;
- every region references a valid physical palette colour and paint number;
- aggregated region counts per colour equal that colour’s palette `sampleCount`;
- region raster dimensions and lineage match the raster and palette inputs.

---

## 12. Fail-closed behaviour

Materialization fails closed when:

- physical raster is absent;
- physical palette is absent;
- raster values cannot be read consistently;
- run, pass, configuration, or policy identity is absent;
- physical region pass identity is empty;
- palette or region policy is unknown;
- palette lineage does not match the raster / run / configuration;
- a pixel has no palette colour;
- duplicate ownership is detected;
- membership cannot be represented exactly;
- numerical overflow or invalid arithmetic occurs.

It must not fall back to Engine 1, use legacy segmentation, use cached region data, use preview/lineart, invent a colour, silently drop pixels, or silently merge/split regions.

Tiny regions are preserved. No minimum-area threshold is applied. No physical region budget is invented.

Contract diagnostics use `GenerationEngine3PhysicalRegionFailureReason` on the existing `GenerationEngine3ContractError` surface with domain `.regionConstruction`. That does not make this layer a competing semantic Region Construction planner.

---

## 13. Explicit non-authority of legacy region systems

The following remain non-authoritative for Engine 3 physical regions:

- `PaintableRegion`
- `ConnectedComponentSmartSegmentationEngine` / `ConnectedComponentLabeller`
- `RegionLabelMap` and other Engine 1 region maps
- legacy segmentation output, region IDs, masks, and assignments
- cached region data
- preview / lineart-derived regions
- exported geometry

Physical regions are materially derived from the E3 physical raster and E3 physical palette.

---

## 14. Scope boundary

This milestone ends at **physical raster + physical palette → physical regions**.

Derived physical contours are owned by Physical Geometry Materialization (`Documentation/ENGINE3_PHYSICAL_GEOMETRY.md`). Numeric label coordinates are owned by Physical Annotation Materialization (`Documentation/ENGINE3_PHYSICAL_ANNOTATION.md`). Physical correctness of the complete chain is owned by Physical Quality Validation (`Documentation/ENGINE3_PHYSICAL_QUALITY.md`). This document does not implement numeric label placement, publication, export, `.jeska` package changes, or R6.
