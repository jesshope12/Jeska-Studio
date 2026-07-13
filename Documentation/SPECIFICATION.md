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
- ✓ Engine 3 — Colouring Optimiser
- ✓ Engine 4 — Number Placement
- ✓ Engine 5 — Palette Assignment
- ✓ Engine 6 — Export
- ✓ Paintability pipeline (Engine 2 refinement passes + Engine 3 post-optimisation passes)
- ✓ Export validation (`ExportValidator`, package integrity)



### Cross-cutting Systems

- ✓ Simplification (analysis only)
- ✓ Difficulty Engine (Relax / Classic / Masterpiece profiles for Engines 3 and 4)



### Preview System

- ✓ Original Artwork Preview
- ✓ Quantised Preview
- ✓ Paint-by-Number Preview
- ✓ Palette Preview
- ✓ Region Quality Heatmap



### Developer Tooling

- ✓ Generation Diagnostics
- ✓ Pipeline Profiler
- ✓ Hang detection (`HangTrace`)
- ✓ Performance Breakdown
- ✓ Generation History
- ✓ Interactive Region Inspector
- ✓ Region quality analysis (`RegionQualityAnalyzer`)
- ✓ Benchmark Artwork Suite
- ✓ Merge Quality Improvements
- ✓ Number Placement Optimisation



## Planned

- □ Dedicated shared merge infrastructure (extract shared utilities so Engine 2 does not depend on Engine 3 types)
- □ Standalone Quality Checker engine
- □ `.huelybundle` asset packaging (line art, thumbnails, richer media bundle)
- □ Silhouette Protection implementation (currently an identity scaffold)
- □ Boundary simplification stage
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
Simplification (analysis only)
        ↓
Difficulty Profile
        ↓
Engine 3 — Colouring Optimiser
        ↓
Engine 4 — Number Placement
        ↓
Engine 5 — Palette Assignment
        ↓
Engine 6 — Export
        ↓
PaintByNumberPreviewRenderer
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

This is the foundation of the paint-by-number page. Every subsequent engine works from this limited palette rather than the original continuous-tone image. The colour count is adjustable (8–36) and directly influences how complex the final page feels.

Algorithm choice is an implementation detail. The engine contract is the quantised result, not a specific clustering method.

**Output:** A quantised image and a numbered palette (`PaletteColour` list).

**Status:** Implemented (Engine 1).

---



### 2. Smart Segmentation

**Purpose:** Identify distinct paintable regions within the quantised artwork.

Smart Segmentation classifies pixels against the Engine 1 palette, labels connected components of matching colour, then applies paintability refinement before building the region graph. Refinement includes Texture Simplification and Paintability Grouping. The engine then generates an adjacency graph of neighbouring regions.

It must respect the palette produced by Colour Quantisation — regions correspond to palette entries, not arbitrary colour values.

Engine 2 creates **deterministic structural regions** that Engine 3 refines for colouring quality. Meaningful colourist shapes emerge from this foundation plus later optimisation, not from segmentation alone.

**Output:** A region label map, region metadata (including palette index), and an adjacency graph.

**Status:** Implemented (Engine 2).

Smart Segmentation is fully implemented and forms the second stage of the Huely Studio generation pipeline.

Future work will focus on improving segmentation quality, reducing unnecessary fragmentation and refining region boundaries while preserving deterministic output.

---



### 3. Colouring Optimiser

**Purpose:** Refine segmented regions for an enjoyable colouring experience.

Raw segmentation often produces regions that are technically correct but poor to paint: tiny slivers, isolated single-pixel areas, excessively complex boundaries, or regions too small to tap on iPad.

The Colouring Optimiser performs scored multi-pass optimisation: it evaluates neighbouring regions, calculates merge scores, and applies deterministic merges while preserving overall appearance. It consumes Difficulty profiles for parameter presets and optional Simplification importance analysis when scoring merges.

After scored optimisation, a paintability pipeline runs further conservative refinement (including noise removal and shape recovery stages).

**Output:** An optimised region map with merged small areas and improved colouring structure.

**Status:** Implemented (Engine 3).

The Colouring Optimiser is fully implemented.

Future development will improve merge heuristics, region quality and performance without changing the overall pipeline architecture.

---



### 4. Number Placement

**Purpose:** Compute a readable label position for every paintable region.

Number Placement does not assign paint numbers and does not draw overlay images. It calculates where each region's label should sit — typically toward the visual interior, avoiding edges and overlapping boundaries — and records that position for later preview and export.

**Output:** Label position data per region (and placement diagnostics).

**Status:** Implemented (Engine 4).

Number Placement is fully implemented.

The engine determines suitable label positions for each optimised region while keeping numbers readable and inside paintable boundaries.

Future work will improve placement quality, readability and generation performance for complex artwork.

---



### 5. Palette Assignment

**Purpose:** Produce the final player-facing paint palette and assign every region a paint number.

Palette Assignment collects the colours used by the optimised regions, performs RGB deduplication where enabled, and assigns consecutive paint numbers (1…N). Each region is mapped to exactly one paint number and RGB value for export and preview.

**Output:** A final ordered palette and a paint assignment for every region.

**Status:** Implemented (Engine 5).

---



### 6. Export

**Purpose:** Validate pipeline completeness and package the finished paint-by-number page for Huely.

Export validates Stage 9 completeness, builds a `HuelyExportPackage`, encodes deterministic sorted-key JSON, and attaches an integrity hash. The package is the Studio preview source of truth.

Richer asset bundles (for example line art, thumbnails, or a `.huelybundle` container) remain future work agreed with the Huely iPad app.

**Output:** A validated `HuelyExportPackage` with deterministic JSON encoding and integrity hash.

**Status:** Implemented (Engine 6).

The export pipeline is fully implemented and produces deterministic paint-by-number packages for preview and future consumption by the Huely iPad application.

The export format will continue to evolve alongside the Huely app while maintaining backwards compatibility wherever practical.

---



## Cross-cutting Systems

These systems support the numbered pipeline. They are not Engines 1–6.

### Simplification

**Purpose:** Analyse segmented regions before optimisation without changing puzzle geometry.

Simplification is an analysis-only stage between Engine 2 and Engine 3. It produces `RegionImportance` data (and related shape/noise signals) and supplies importance-aware information to Engine 3 via an importance cache.

It does **not** modify regions, merge areas, or alter the Engine 2 label map.

**Status:** Implemented.

---



### Difficulty

**Purpose:** Provide Relax, Classic, and Masterpiece behaviour through configuration profiles.

| Difficulty      | Character                                          |
| --------------- | -------------------------------------------------- |
| **Relax**       | Larger regions, gentler optimisation               |
| **Classic**     | Balanced optimisation and placement for most players |
| **Masterpiece** | Finer detail for advanced colourists               |

Difficulty supplies parameter presets to Engine 3 optimisation and Engine 4 placement. It does **not** determine Engine 1 colour count — colour count remains a separate Studio control.

One difficulty profile is applied per generation run. Generating all three variants from a single artwork remains a future workflow enhancement.

**Status:** Partially Implemented (profiles for Engines 3 and 4 are implemented; batch multi-variant generation is not).

---



### Quality Checker

**Purpose:** Validate the generated page before it reaches the artist or export.

A standalone Quality Checker engine is still **future work**. It is intended to surface warnings and blockers for problems such as unnumbered regions, numbers outside their region, regions too small to colour comfortably, palette gaps or duplicates, and missing or corrupt assets.

Current validation is provided through `ExportValidator`, generation diagnostics, and per-engine verification suites rather than a dedicated Quality Checker stage.

**Status:** Future (supporting validation already exists in export and developer tooling).

---



### Diagnostics

Huely Studio follows a diagnostics-first development philosophy. Developer tooling observes the pipeline without changing exported puzzle data.

Current diagnostics include:

- `GenerationDiagnostics` — stage timings and generation metrics
- `PipelineProfiler` — accurate per-stage profiling
- `HangTrace` — DEBUG hang and progress instrumentation
- `RegionQualityAnalyzer` — post-generation region quality analysis

Related surfaces such as Generation History and the Region Inspector present these signals to developers. Diagnostics must remain development-oriented and must not modify exported puzzle data.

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