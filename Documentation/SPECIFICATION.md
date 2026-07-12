# Huely Studio Specification

This document is the **single source of truth** for Huely Studio. When product intent, architecture, or priorities are unclear, refer here first.

---

## Purpose

Huely Studio is a private macOS application used to create premium paint-by-number artwork for the **Huely iPad app**.

It is **not** a customer application. It is an internal creative tool built for one purpose: transforming finished illustrations into paint-by-number pages that feel beautiful and enjoyable to colour on iPad.

---

---

# What Huely Studio Is

Huely Studio is the internal production application used to create every paint-by-number puzzle available inside the Huely iPad app.

It exists to transform finished illustrations into premium paint-by-number experiences through a deterministic generation pipeline.

Huely Studio is designed for artists and developers—not customers.

---



# What Huely Studio Is Not

Huely Studio is not:

- A customer-facing application.
- A digital colouring app.
- A drawing or illustration program.
- A replacement for Photoshop, Affinity Designer or Procreate.
- An AI image generator.

Its sole purpose is generating, validating and exporting professional-quality paint-by-number artwork.

## Vision

Generate the **highest-quality paint-by-number pages possible** from a single finished coloured illustration.

The priority is creating an **enjoyable colouring experience** rather than mathematically perfect segmentation. A page that paints well is more valuable than a page that scores well on abstract metrics.

Huely Studio progressively transforms one source image through a pipeline of specialised engines. Each step refines the artwork toward something a Huely player will love to complete.

---

---



# Current Project Status

**Specification Version:** 1.0

**Studio Version:** Developer Preview v0.2

## Completed



### Core Generation Pipeline

- ✓ Engine 1 — Colour Quantisation
- ✓ Engine 2 — Smart Segmentation
- ✓ Engine 3 — Region Optimisation
- ✓ Engine 4 — Number Placement
- ✓ Engine 5 — Palette Assignment
- ✓ Engine 6 — Export Package



### Preview System

- ✓ Original Artwork Preview
- ✓ Quantised Preview
- ✓ Paint-by-Number Preview
- ✓ Palette Preview



### Developer Tooling

- ✓ Generation Diagnostics
- ✓ Accurate Pipeline Profiling
- ✓ Performance Breakdown
- ✓ Generation History
- ✓ Interactive Region Inspector
- ✓ Benchmark Artwork Suite
- ✓ Merge Quality Improvements
- ✓ Number Placement Optimisation



## Planned

- □ Region Quality Heatmap
- □ Merge Visualiser
- □ Difficulty Comparison
- □ Benchmark Runner
- □ Batch Generation
- □ Collection Builder

This document evolves with the project and should always reflect the current implementation.

---



# Core Design Principles

Every future feature must follow these principles.

## 1. Deterministic Generation

The same source artwork with identical settings must always produce identical output.

## 2. Quality Before Speed

Generation quality is always more important than generation speed.

Performance improvements must never reduce puzzle quality.

## 3. Developer Tools Never Affect Output

Diagnostics, profiling, overlays and inspectors exist only for development.

They must never modify exported puzzle data.

## 4. Independent Engines

Each engine has one responsibility.

Engines communicate only through typed outputs.

## 5. Immutable Pipeline

Each stage receives immutable input and produces immutable output for the next stage.

## 6. Apple-Native Technology

The Studio should use Apple frameworks whenever practical.

SwiftUI

Core Graphics

Accelerate

ImageIO

Vision (where appropriate)

Metal (future)

## 7. Production First

The Studio is designed for creating thousands of high-quality puzzle packages rather than processing user images on demand.

## Generator Pipeline

```
Import Artwork
        ↓
Engine 1 — Colour Quantisation
        ↓
Engine 2 — Smart Segmentation
        ↓
Engine 3 — Region Optimisation
        ↓
Engine 4 — Number Placement
        ↓
Engine 5 — Palette Assignment
        ↓
Engine 6 — Export Package
        ↓
Preview Rendering
        ↓
Developer Diagnostics
        ↓
Region Inspector
```

The pipeline is **sequential and composable**. Each stage receives typed output from the previous stage and produces typed output for the next. Engines are independent — any engine may be improved or replaced without rewriting the entire application.

Manual editing exists only to **refine** automatically generated results. The generator remains the primary workflow.

---



# Developer Tooling

Developer tools exist to improve the generation engine without affecting exported puzzles.

Current tools include:

- Generation Diagnostics
- Pipeline Profiler
- Performance Breakdown
- Generation History
- Interactive Region Inspector

Future tools include:

- Region Quality Heatmap
- Merge Visualiser
- Difficulty Comparison
- Benchmark Runner

Available developer tools also include the **Benchmark Artwork Suite** (folder + manifest + diagnostics validation). The suite does not run generation; Benchmark Runner remains planned.

All developer tools must be disabled or have zero measurable impact in Release builds.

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

**Status:** **Status:** Implemented (Engine 2)

Smart Segmentation is fully implemented and forms the second stage of the Huely Studio generation pipeline.

The engine produces deterministic region maps from quantised artwork and provides the foundation for all downstream processing.

Future work will focus on improving segmentation quality, reducing unnecessary fragmentation and refining region boundaries while preserving deterministic output.

---



### 3. Region Optimisation

**Purpose:** Refine segmented regions for an enjoyable colouring experience.

Raw segmentation often produces regions that are technically correct but poor to paint: tiny slivers, isolated single-pixel areas, excessively complex boundaries, or regions too small to tap on iPad.

Region Optimisation merges, simplifies, and cleans regions while preserving the overall appearance of the artwork. It enforces minimum region sizes and removes frustrating micro-regions.

**Output:** An optimised region map with simplified boundaries and merged small areas.

**Status:** **Status:** Implemented (Engine 3)

Region Optimisation is fully implemented.

The engine evaluates neighbouring regions, calculates merge scores and performs deterministic multi-pass optimisation to simplify artwork while preserving the original appearance.

Future development will improve merge heuristics, region quality and performance without changing the overall pipeline architecture.

---



### 4. Number Placement

**Purpose:** Assign numbers to regions and position them for readability.

Each region receives the palette number corresponding to its colour. Numbers must be placed where they are **easy to read** within the region — typically near the visual centroid, avoiding edges and overlapping boundaries.

Number size and contrast should adapt to region area so that small regions still remain legible without dominating large ones.

**Output:** A numbered overlay image and number position data per region.

**Status:** **Status:** Implemented (Engine 4)

Number Placement is fully implemented.

The engine determines suitable label positions for each optimised region while keeping numbers readable and inside paintable boundaries.

Future work will improve placement quality, readability and generation performance for complex artwork.

---



### 5. Difficulty Generation

**Purpose:** Produce Relax, Classic, and Masterpiece variants from the same artwork.

All three difficulty levels share the same source illustration but apply different pipeline parameters:


| Difficulty      | Character                                          |
| --------------- | -------------------------------------------------- |
| **Relax**       | Fewer colours, larger regions, gentle detail       |
| **Classic**     | Balanced palette and region count for most players |
| **Masterpiece** | Maximum detail for advanced colourists             |


Difficulty Generation orchestrates parameter changes across upstream engines (colour count, merge thresholds, minimum region size) rather than running separate pipelines.

**Output:** One or more complete paint-by-number pages at the requested difficulty level(s).

**Status:** **Status:** Partially Implemented

The current generation pipeline supports configurable parameters and palette sizes that provide the foundation for multiple difficulty levels.

Dedicated Relax, Classic and Masterpiece generation will continue to evolve as optimisation heuristics and quality tuning improve.

The long-term objective is to generate all difficulty variants from a single deterministic pipeline using different configuration presets.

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

**Status:** **Status:** Partially Implemented

Generation Diagnostics, Pipeline Profiling, Performance Breakdown, Generation History and the Region Inspector already provide significant validation during development.

A dedicated Quality Checker engine will be introduced in a future version to perform automated validation before export, including region quality analysis, numbering verification and export integrity checks.

---



### 7. Export

**Purpose:** Package the finished paint-by-number page for the Huely iPad app.

Export produces a bundle containing everything the iPad app needs: numbered artwork, line art (if applicable), palette definition, region data, difficulty metadata, and preview thumbnails.

The export format is defined jointly with the Huely iPad app and must be validated by the Quality Checker before writing to disk.

**Output:** A `.huelybundle` (or agreed format) ready for import into Huely.

**Status:** **Status:** Implemented (Engine 6)

The export pipeline is fully implemented and produces deterministic paint-by-number packages for preview and future consumption by the Huely iPad application.

The export format will continue to evolve alongside the Huely app while maintaining backwards compatibility wherever practical.

---



## Product Philosophy

- **Quality over quantity.** One excellent page is worth more than ten mediocre ones.
- **Optimise for enjoyable colouring.** Every engine decision should ask: *will this be pleasant to paint on iPad?*
- **Avoid frustrating tiny regions.** If a region is too small to tap and fill comfortably, it should be merged or removed — even if that slightly reduces mathematical accuracy.
- **Keep the artwork looking beautiful.** The generated page should honour the original illustration. Quantisation, segmentation, and optimisation must preserve the artist's intent and visual harmony.
- **The software should assist the artist, not replace them.** Huely Studio automates the mechanical work. The artist reviews, refines, and approves. Manual tools are for correction, not creation from scratch.

---



## Platform


| Attribute        | Value                                                                |
| ---------------- | -------------------------------------------------------------------- |
| Platform         | macOS only                                                           |
| UI framework     | SwiftUI                                                              |
| Image processing | Native Apple frameworks (vImage, Accelerate, Core Graphics, ImageIO) |
| Distribution     | Private / internal                                                   |
| Architecture     | Modular pipeline of independent engines                              |


---

---



# Export Philosophy

Huely Studio performs all computationally expensive generation on macOS.

The iPad application never generates paint-by-number puzzles.

Instead:

Illustration

↓

Huely Studio

↓

Export Package

↓

Huely iPad App

↓

Apple Pencil Colouring

This keeps the iPad application lightweight, deterministic and consistent across every device.

The Studio is responsible for producing complete export packages.

The app is responsible only for presenting and colouring those packages.

## Related Documents

- `[PROJECT_RULES.md](PROJECT_RULES.md)` — Development rules and process for every task
- Xcode project — Implementation source of truth for current build configuration

---

---



# Acceptance Criteria

Every completed feature must satisfy the following requirements before being committed.

- Builds successfully with no warnings.
- Existing engine behaviour remains unchanged unless explicitly intended.
- Export compatibility is maintained.
- Developer tools remain development-only.
- No measurable performance regression.
- Manual verification completed.
- Committed with a single-purpose Git commit.
- Pushed to GitHub before the next phase begins.

---

*Huely Studio — from illustration to joyful colouring.*