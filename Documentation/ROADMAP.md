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

**Status:** Planned

**Goal:** Identify distinct paintable regions within the quantised artwork, bounded by natural edges and aligned to the palette.

**Inputs:**
- Quantised image from Phase 1
- Palette from Phase 1

**Outputs:**
- Region map (pixel or path data associating each area with a palette index)
- Region count
- Region metadata (area, bounding box, palette assignment)

---

## Phase 3 — Region Optimisation

**Status:** Planned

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

**Status:** Planned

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

## Phase 5 — Difficulty Generation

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

---

## Phase 6 — Quality Checker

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

## Phase 7 — Export

**Status:** Planned

**Goal:** Package validated paint-by-number pages into a bundle the Huely iPad app can consume.

**Inputs:**
- Quality-checked paint-by-number page from Phase 6
- Export destination (user-selected path)
- Bundle format specification (agreed with Huely iPad app)

**Outputs:**
- Huely bundle file (e.g. `.huelybundle`)
- Manifest, numbered artwork, palette JSON, region data, preview thumbnail(s)
- Export confirmation or error

---

## Summary

| Phase | Engine / Capability | Status |
|-------|---------------------|--------|
| 1 | Colour Quantisation | ✓ Complete |
| 2 | Smart Segmentation | Planned |
| 3 | Region Optimisation | Planned |
| 4 | Number Placement | Planned |
| 5 | Difficulty Generation | Planned |
| 6 | Quality Checker | Planned |
| 7 | Export | Planned |

---

*One phase at a time. Quality over speed.*
