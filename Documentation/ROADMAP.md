# Huely Studio Roadmap

Development phases for the Huely Studio generator pipeline. Each phase delivers one engine or capability. See [`SPECIFICATION.md`](SPECIFICATION.md) for product intent and [`PROJECT_RULES.md`](PROJECT_RULES.md) for development rules.

---

## Phase 1 — Colour Quantisation

**Status:** ✓ Complete

**Goal:** Reduce a finished coloured illustration to a fixed palette and produce a live quantised preview.

**Inputs:**
- Imported artwork (`CGImage`) — PNG or JPG
- Target colour count (8–36)

**Outputs:**
- Quantised image (`CGImage`)
- Palette (`[PaletteColour]` — index + RGB values)
- Colour count

---

## Phase 2 — Smart Segmentation

**Status:** ✓ Complete

**Goal:** Identify distinct paintable regions within the quantised artwork, bounded by natural edges and aligned to the palette.

**Inputs:**
- Quantised image from Phase 1
- Palette from Phase 1

**Outputs:**
- Region map (pixel or path data associating each area with a palette index)
- Region count
- Region metadata (area, bounding box, palette assignment)

---

## Simplification (cross-cutting)

**Status:** ✓ Complete

**Placement:** Between Engine 2 (Smart Segmentation) and Engine 3 (Colouring Optimiser).

**Goal:** Analyse segmented regions without modifying puzzle geometry, and supply importance-aware information to Engine 3.

**Outputs:**
- `RegionImportance` data / importance cache for Engine 3
- Analysis-only metrics (does not merge or rewrite regions)

---

## Phase 3 — Colouring Optimiser

**Status:** ✓ Complete

**Goal:** Refine segmented regions for an enjoyable iPad colouring experience by merging tiny areas, simplifying boundaries, and removing frustrating micro-regions.

**Inputs:**
- Region map from Phase 2
- Quantised image from Phase 1
- Optimisation parameters (minimum region size, merge thresholds)

**Outputs:**
- Optimised region map
- Updated region count
- Merge/simplification report (regions merged, removed, or adjusted)

---

## Phase 4 — Number Placement

**Status:** ✓ Complete

**Goal:** Assign palette numbers to each region and position them for maximum readability within the artwork.

**Inputs:**
- Optimised region map from Phase 3
- Palette from Phase 1
- Quantised or line art reference image

**Outputs:**
- Numbered overlay image (`CGImage`)
- Number placement data per region (position, font size, palette index)
- Line art base (if generated or derived at this stage)

---

## Phase 5 — Palette Assignment

**Status:** ✓ Complete

**Goal:** Produce the final player-facing paint palette and assign every region a paint number.

**Inputs:**
- Number placement result from Phase 4
- Optimised regions and quantisation palette

**Outputs:**
- Final ordered palette with consecutive paint numbers (1…N)
- Per-region paint assignments (paint number + RGB)
- Palette assignment report (used/unused indices, RGB deduplication)

---

## Phase 7 — Export

**Status:** ✓ Complete

**Goal:** Package validated paint-by-number pages into a deterministic export the Huely iPad app and Studio preview can consume.

**Inputs:**
- Palette assignment result from Phase 5
- Artwork identifier, difficulty metadata, requested colour count, timestamp
- Export parameters (schema / engine / export version)

**Outputs:**
- `HuelyExportPackage` (regions, palette, metadata, generation settings)
- Deterministic sorted-key JSON encoding
- Integrity hash (SHA-256)
- Export confirmation or error

Richer `.huelybundle` asset packaging (line art, thumbnails, numbered artwork files) remains future work — see Future Architecture.

---

## Cross-cutting Systems

These capabilities support the numbered engine phases. They are not Engines 1–6.

### Difficulty Generation

**Status:** Planned

**Goal:** Produce Relax, Classic, and Masterpiece variants from the same source artwork by varying pipeline parameters across upstream engines.

**Inputs:**
- Source artwork (`CGImage`)
- Difficulty level (Relax | Classic | Masterpiece)
- Per-difficulty parameters (colour count, region size thresholds, merge aggressiveness)

**Outputs:**
- Complete paint-by-number page per difficulty level
- Numbered overlay, palette, and region data for each variant
- Difficulty metadata

### Quality Checker

**Status:** Planned

**Goal:** Validate generated pages before preview and export, catching unnumbered regions, unreadable numbers, regions too small for iPad, and missing assets.

**Inputs:**
- Complete paint-by-number page from Phase 4 or 5 (numbered overlay, palette, region map)
- Quality thresholds (minimum region size, contrast requirements)

**Outputs:**
- Quality report (pass | warnings | failures)
- Actionable issue list per region or asset
- Pass/fail gate for export

---

## Future Architecture

- Shared merge infrastructure (extract shared utilities so Engine 2 does not depend on Engine 3 types)
- Boundary simplification
- Silhouette Protection
- Standalone Quality Checker
- `.huelybundle` asset packaging
- Batch Generation
- Collection Builder
- Merge Visualiser
- Difficulty Comparison
- Benchmark Runner

---

## Summary

| Phase | Engine / Capability | Status |
|-------|---------------------|--------|
| 1 | Colour Quantisation | ✓ Complete |
| 2 | Smart Segmentation | ✓ Complete |
| — | Simplification (cross-cutting) | ✓ Complete |
| 3 | Colouring Optimiser | ✓ Complete |
| 4 | Number Placement | ✓ Complete |
| 5 | Palette Assignment | ✓ Complete |
| 7 | Export | ✓ Complete |
| — | Difficulty Generation (cross-cutting) | Planned |
| — | Quality Checker (cross-cutting) | Planned |

---

*One phase at a time. Quality over speed.*
