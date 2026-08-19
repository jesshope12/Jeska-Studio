# Engine 3 Physical Export

**Milestone:** E3.71 — Export Integration  
**Status:** Implemented — serialisation of physically admitted Publication into `.jeska`  
**Date:** 2026-08-14  
**Authority:** Export owns package serialisation only. It does not own physical raster, palette, regions, geometry, annotations, or physical quality. It does not reconstruct those authorities from legacy Export, preview, or lineart.

---

## 1. Ownership

**Export serialises admitted physical Publication. It does not generate it.**

| Concern | Owner |
|---------|--------|
| Canonical physical raster | Import (`ge3.physical-raster.v1`) |
| Physical palette / paint numbers | Physical Palette Materialization (`ge3.physical-palette.v1`) |
| Physical pixel ownership | Physical Region Materialization (`ge3.physical-regions.v1`) |
| Derived physical contours | Physical Geometry Materialization (`ge3.physical-geometry.v1`) |
| Derived numeric label coordinates | Physical Annotation Materialization (`ge3.physical-annotation.v1`) |
| Physical correctness | Physical Quality Validation (`ge3.physical-quality.v1`) |
| Assembled/admitted publication representation | Publication (E3.70) |
| Package bytes / `.jeska` | Export (this milestone) |

The Engine 3 physical export path is `GenerationEngine3PhysicalExport`. It writes through the existing `JeskaPackageWriter`. It does not invoke `ExportEngine`, `ExportInput`, `PaletteAssignmentResult`, `PaintableRegion`, or `RegionLabelMap`.

Existing Engine 1 / Stage 10 `ExportEngine` remains a separate legacy path. The physical path must not fall back to it.

---

## 2. Required input

Physical export consumes a `GenerationEngine3PublicationExportContract` that already carries `physicalPayload`.

Before serialisation Export verifies:

- physical payload exists;
- Publication is `publicationReady` and physically admitted;
- E3.69 result exists, policy is `ge3.physical-quality.v1`, and outcome is `valid`;
- quality lineage is bound to the exact raster, palette, region, geometry, and annotation authorities being exported;
- Publication pass identity matches the payload.

If any check fails: **fail closed**. Do not repair. Do not regenerate. Do not downgrade. Do not export invalid physical authority.

Export does not re-run the full E3.69 pixel validation. E3.69 remains the physical quality authority. Export verifies the admission prerequisite and the serialisation contract.

---

## 3. Projection, not reconstruction

Direction:

**Physical Raster → Palette → Regions → Geometry → Annotations → Quality → Publication → `.jeska`**

The in-memory `GenerationEngine3PhysicalExportProjection` is an immutable package projection derived from the physical payload. It is not a new authority.

Export does **not** derive:

- palette from raster or preview;
- regions from palette colours;
- geometry from lineart;
- labels from centroids, bounding-box centres, `RegionLabelPlacement`, or `RegionLabelMap`;
- validation from Export;
- Publication from legacy Export structures.

---

## 4. Package layout

Physical export writes the existing flat Studio `.jeska` runtime files via `JeskaPackageWriter`:

```
Artwork.jeska/
  manifest.json
  metadata.json
  palette.json
  geometry.bin
  preview.webp
  lineart.webp
```

Package format version in `manifest.json` remains `0.1.0` (the existing `JeskaPackageContentsBuilder` contract). Collection packaging (`0.2.0`) is unchanged and still copies already-written runtime assets.

No required files are added or removed.

`preview.webp` and `lineart.webp` remain caller-supplied presentation assets. They are not physical authority. The physical raster is not stored in the package; it remains authoritative upstream.

---

## 5. `palette.json`

Physical colours come only from E3.65.

Existing fields are reused:

| Field | Source |
|-------|--------|
| `id` | `"paint-<paintNumber>"` (existing contract) |
| `displayNumber` | Authoritative E3.65 paint number (not array index) |
| `red` / `green` / `blue` | Same-space 8-bit projection of nonlinear-sRGB Float32 |

Additive exact-colour fields (omitted by legacy packages):

| Field | Source |
|-------|--------|
| `redBits` / `greenBits` / `blueBits` | IEEE-754 binary32 bit patterns of the E3.65 colour identity |

Array order is E3.65 authoritative paint-number order. Paint numbers are the `displayNumber` field, never inferred from JSON position. Colours are not reclustered, renumbered, or converted through another colour space.

---

## 6. `geometry.bin`

Legacy layout remains **JSKG version 2** (`PaintableRegion` + Engine 1 label map). Physical export does not write version 2 and does not reinterpret version 2 bytes.

Physical layout is **JSKG version 3**, little-endian, explicit widths:

- magic `"JSKG"` (4 bytes)
- `UInt32` format version `3`
- `UInt32` width, height, region count
- per region in ascending physical region label:
  - `UInt32` region id (E3.66 region label)
  - `UInt32` paint number (E3.65)
  - `UInt8` red, green, blue, pad `0` (8-bit projection of E3.65)
  - `Float64` labelX, labelY (**E3.68 annotation**, not centroid)
  - `UInt32` pixel count (E3.66)
  - `Float64` bounds minX, minY, width, height (from E3.67 inclusive pixel-boundary box)
  - `Float64` centroid X, Y (E3.66 observational centroid; not a label)
  - `UInt32` contour count
  - per contour in E3.67 stored order:
    - `UInt32` kind (`0` outer, `1` hole)
    - `UInt32` vertex count
    - per vertex: `Int32` x, `Int32` y (E3.67 pixel-boundary vertices, stored order)
- row-major `UInt32` label map (`width * height`) from E3.66

Holes are preserved as explicit `kind = 1` rings. They are not flattened, discarded, merged, or inferred later from raster.

`PublishedGeometryHeaderReader` accepts versions 2 and 3 (header layout is shared). Physical decode requires version 3.

---

## 7. Numeric annotations

Label coordinates in `geometry.bin` are the already-authoritative E3.68 pixel-centre positions and paint numbers.

Export does not calculate label positions. Changing a region centroid without changing the annotation must not change exported `labelX` / `labelY`.

---

## 8. Manifest and metadata lineage

`manifest.json` keeps existing fields. `packageIdentifier` is the Publication artwork identity provenance string. No new random Export identity is invented.

`metadata.json` keeps existing fields. Additive `physicalLineage` records:

- generation engine identity `generation-engine-3`
- export schema `ge3.physical-export.v1`
- artwork / source / run / configuration / publication pass identities
- physical policy identities
- physical pass identities

Legacy packages omit `physicalLineage`. Existing identity fields are not replaced.

`exportVersion` for physical packages is `ge3.physical-export.v1`.

---

## 9. Determinism and round-trip

Same physical Publication payload and presentation bytes produce the same logical package contents.

JSON uses sorted keys. Binary uses explicit little-endian field order. No dictionary iteration, random ordering, object identity, or wall-clock timestamps.

A physical package can be read back without losing:

- paint numbers;
- palette RGB display bytes and exact Float32 bits;
- region labels and membership label map;
- geometry contours including holes;
- annotation positions and paint numbers;
- recorded physical lineage.

The package is a projection. In-memory physical objects need not be byte-for-byte identical to their originating Swift values.

---

## 10. Fail-closed behaviour

Missing physical payload → physical export fails. It does not call `ExportEngine`.

Invalid or unbound E3.69 quality → fail.

Unknown physical policy → fail.

Incomplete serialisation contract → fail.

---

## 11. Non-goals

This milestone does not implement:

- end-to-end production validation;
- seven-artwork resource measurements;
- new generation algorithms;
- R6;
- Collection `0.2.0` republish orchestration;
- preview/lineart generation from physical raster;
- UI rendering or Engine 4 behaviour.

End-to-end synthetic composition of Import → physical layers → Publication → Export → `.jeska` read-back is documented in `Documentation/ENGINE3_PHYSICAL_END_TO_END.md`. That validation is not real-artwork production validation.

E3.73 production-artwork validation is documented in `Documentation/ENGINE3_PHYSICAL_PRODUCTION_VALIDATION.md`. It remains outstanding because the seven genuine production artworks were unavailable.
