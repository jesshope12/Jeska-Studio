# Huely Studio Specification

This document is the **single source of truth** for Huely Studio. When product intent, architecture, or priorities are unclear, refer here first.

---

## Purpose

Huely Studio is a private macOS application used to create premium paint-by-number artwork for the **Huely iPad app**.

It is **not** a customer application. It is an internal creative tool built for one purpose: transforming finished illustrations into paint-by-number pages that feel beautiful and enjoyable to colour on iPad.

---

## Vision

Generate the **highest-quality paint-by-number pages possible** from a single finished coloured illustration.

The priority is creating an **enjoyable colouring experience** rather than mathematically perfect segmentation. A page that paints well is more valuable than a page that scores well on abstract metrics.

Huely Studio progressively transforms one source image through a pipeline of specialised engines. Each step refines the artwork toward something a Huely player will love to complete.

---

## Generator Pipeline

```
Import Artwork
        ↓
Colour Quantisation
        ↓
Smart Segmentation
        ↓
Region Optimisation
        ↓
Number Placement
        ↓
Difficulty Generation
        ↓
Quality Check
        ↓
Preview
        ↓
Export
```

The pipeline is **sequential and composable**. Each stage receives typed output from the previous stage and produces typed output for the next. Engines are independent — any engine may be improved or replaced without rewriting the entire application.

Manual editing exists only to **refine** automatically generated results. The generator remains the primary workflow.

---

## Engines

Each engine has **one responsibility**. Engines do not share logic with siblings.

### 1. Colour Quantisation

**Purpose:** Reduce the full-colour illustration to a fixed palette of distinct colours.

This is the foundation of the paint-by-number page. Every subsequent engine works from this limited palette rather than the original continuous-tone image. The colour count is adjustable (typically 8–36) and directly influences how complex the final page feels.

**Output:** A quantised image and a numbered palette (`PaletteColour` entries).

**Status:** Implemented (Engine 1).

---

### 2. Smart Segmentation

**Purpose:** Identify distinct paintable regions within the quantised artwork.

Smart Segmentation analyses the quantised image to find areas of uniform colour bounded by natural edges. It must respect the palette produced by Colour Quantisation — regions correspond to palette entries, not arbitrary colour values.

The goal is regions that are **meaningful to a colourist**: a petal, a leaf, a shadow — not arbitrary pixel blobs.

**Output:** A region map associating each pixel (or vector path) with a palette index.

**Status:** Planned.

---

### 3. Region Optimisation

**Purpose:** Refine segmented regions for an enjoyable colouring experience.

Raw segmentation often produces regions that are technically correct but poor to paint: tiny slivers, isolated single-pixel areas, excessively complex boundaries, or regions too small to tap on iPad.

Region Optimisation merges, simplifies, and cleans regions while preserving the overall appearance of the artwork. It enforces minimum region sizes and removes frustrating micro-regions.

**Output:** An optimised region map with simplified boundaries and merged small areas.

**Status:** Planned.

---

### 4. Number Placement

**Purpose:** Assign numbers to regions and position them for readability.

Each region receives the palette number corresponding to its colour. Numbers must be placed where they are **easy to read** within the region — typically near the visual centroid, avoiding edges and overlapping boundaries.

Number size and contrast should adapt to region area so that small regions still remain legible without dominating large ones.

**Output:** A numbered overlay image and number position data per region.

**Status:** Planned.

---

### 5. Difficulty Generation

**Purpose:** Produce Relax, Classic, and Masterpiece variants from the same artwork.

All three difficulty levels share the same source illustration but apply different pipeline parameters:

| Difficulty | Character |
|------------|-----------|
| **Relax** | Fewer colours, larger regions, gentle detail |
| **Classic** | Balanced palette and region count for most players |
| **Masterpiece** | Maximum detail for advanced colourists |

Difficulty Generation orchestrates parameter changes across upstream engines (colour count, merge thresholds, minimum region size) rather than running separate pipelines.

**Output:** One or more complete paint-by-number pages at the requested difficulty level(s).

**Status:** Planned (`DifficultyGenerationService` stub exists).

---

### 6. Quality Checker

**Purpose:** Validate the generated page before it reaches the artist or export.

The Quality Checker inspects the final output for common problems:

- Unnumbered regions
- Numbers placed outside their region
- Regions too small to colour comfortably on iPad
- Palette gaps or duplicate entries
- Missing or corrupt assets

It surfaces warnings and blockers so issues are caught **before export**, not after a page reaches the Huely app.

**Output:** A quality report (pass, warnings, or failures) with actionable detail.

**Status:** Planned.

---

### 7. Export

**Purpose:** Package the finished paint-by-number page for the Huely iPad app.

Export produces a bundle containing everything the iPad app needs: numbered artwork, line art (if applicable), palette definition, region data, difficulty metadata, and preview thumbnails.

The export format is defined jointly with the Huely iPad app and must be validated by the Quality Checker before writing to disk.

**Output:** A `.huelybundle` (or agreed format) ready for import into Huely.

**Status:** Planned (Phase 4).

---

## Product Philosophy

- **Quality over quantity.** One excellent page is worth more than ten mediocre ones.
- **Optimise for enjoyable colouring.** Every engine decision should ask: *will this be pleasant to paint on iPad?*
- **Avoid frustrating tiny regions.** If a region is too small to tap and fill comfortably, it should be merged or removed — even if that slightly reduces mathematical accuracy.
- **Keep the artwork looking beautiful.** The generated page should honour the original illustration. Quantisation, segmentation, and optimisation must preserve the artist's intent and visual harmony.
- **The software should assist the artist, not replace them.** Huely Studio automates the mechanical work. The artist reviews, refines, and approves. Manual tools are for correction, not creation from scratch.

---

## Platform

| Attribute | Value |
|-----------|-------|
| Platform | macOS only |
| UI framework | SwiftUI |
| Image processing | Native Apple frameworks (vImage, Accelerate, Core Graphics, ImageIO) |
| Distribution | Private / internal |
| Architecture | Modular pipeline of independent engines |

---

## Related Documents

- [`PROJECT_RULES.md`](PROJECT_RULES.md) — Development rules and process for every task
- Xcode project — Implementation source of truth for current build configuration

---

*Huely Studio — from illustration to joyful colouring.*
