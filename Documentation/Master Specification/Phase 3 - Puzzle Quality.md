# Phase 3 — Puzzle Quality

Status: 🚧 IN PROGRESS

---

## 3.1 Region Quality Heatmap

✓ Complete — Studio diagnostics classify final regions and optionally overlay a heatmap. Analysis-only; does not alter Engines 1–6.

---

## 3.2 Benchmark Artwork Suite

✓ Complete — Permanent development-only benchmarking foundation.

### Delivered

- Committed `Huely Studio/Benchmark Artwork/` category folders with placeholders
- Deterministic `manifest.json` + `BenchmarkManifest` / `BenchmarkEntry` models
- `BenchmarkManager` discovery, structure validation, missing-asset reporting
- `BenchmarkReport` aggregate validation model
- Studio diagnostics `BenchmarkPanel` (DEBUG / `BenchmarkSuite.isEnabled`)

### Constraints

Does **not** alter generator behaviour, Engines 1–6, merge scoring, palette generation, numbering, exports, or pipeline output.

---

## 3.3 Merge Quality Improvements

✓ Complete — Engine 3 merge scoring and diagnostics improved for puzzle quality.

### Delivered

- Additional deterministic scoring factors:
  - `mergedShapeBenefit` — estimated post-merge compactness / sliver reduction
  - `placementSuitabilityBenefit` — estimated number-placement suitability gain
  - Fragmentation gate — rejects merges that worsen thinness beyond preset limits
- Structured `MergeQualityReason` accept/reject explanations
- `OptimisationReport` rejection funnel + reason histograms
- Generation Diagnostics **Merge Quality** section (before/after tiny & thin/sliver counts)
- Benchmark panel merge-quality readiness summary
- Extended Engine 3 verification covering weights, shape benefit, fragmentation gate, and diagnostics

### Constraints

- Deterministic only — no randomness
- Complements existing colour compatibility and boundary scoring
- Does not significantly increase generation time
- Modular Engine 3 architecture preserved

---

## 3.4 Number Placement Optimisation

✓ Complete — Engine 4 placement quality and performance improved.

### Delivered

- Quality scoring factors:
  - Edge clearance (existing, reweighted)
  - Visual centre proximity (existing, reweighted)
  - **Readability** — clearance relative to region size / local paintable space
- Deterministic candidate pruning (minimum clearance + clearance plateaus)
- Performance:
  - Single-pass `RegionPixelIndex` (O(W×H) once per run)
  - Compact clearance storage scaled to region size
- `NumberPlacementReport` with average scores, clearance, readability, prune counts
- Generation Diagnostics **Number Placement Quality** section
- Benchmark panel Phase 3.4 readiness summary
- Extended Engine 4 verification (index parity, pruning, report aggregates)

### Constraints

- Does **not** modify Engines 1–3, palette generation, or export format
- Deterministic only — identical input → identical placements
- No randomness

### Next

Phase 3.5 — Difficulty Engine.

---

# 3.5 Difficulty Engine

✓ Complete — Dedicated Difficulty Engine is the single source of truth for Relax / Classic / Masterpiece behaviour.

### Delivered

- `DifficultyEngine` + `DifficultyProfile` (optimisation + placement parameter packages)
- Intentional behavioural differences:
  - merge aggressiveness / tiny tolerance / colour sensitivity
  - quality-weighting and pass / quality-stop behaviour
  - number-placement readability and fallback thresholds
- Diagnostics: Generation Diagnostics **Difficulty** section + console strategy summary
- Benchmark panel Phase 3.5 readiness summary (`DifficultyBenchmark`)
- `DifficultyVerification` (authority, ordering, determinism)
- `ColouringOptimisationParameters.preset` / `NumberPlacementParameters.preset` delegate to the engine

### Constraints

- Does **not** modify Engine 1 quantisation algorithm
- Does **not** alter export format
- Deterministic only — identical input + difficulty → identical profile / output
- No randomness
- Full per-image difficulty regression deferred to Benchmark Runner

### Next

Phase 3.6 — Intelligent Simplification Foundation.

---

# 3.6 Intelligent Simplification Foundation

✓ Complete — Analysis-only Simplification Engine between Smart Segmentation and Colouring Optimisation.

### Delivered

- `Engines/Simplification/` foundation:
  - `RegionImportance`, `ShapeQuality`, `NoiseAnalysis`
  - `RegionImportanceAnalyser`, `ImportanceCache`
  - `SimplificationEngine` façade + `SimplificationVerification`
- Pipeline insertion after Engine 2 / before Engine 3
- Generation Diagnostics **Simplification Analysis** section
- Deterministic cache lookups: `importance(for:)`, `shapeQuality(for:)`, `noiseProbability(for:)`

### Constraints

- Analysis only — does **not** merge, delete, or alter regions
- Deterministic only — no randomness

### Next

Phase 3.6.1 — Importance-Aware Merge Scoring.

---

# 3.6.1 Importance-Aware Merge Scoring

✓ Complete — First behavioural use of Simplification analysis in Engine 3.

### Delivered

- `ColouringOptimisationInput.importanceCache` (optional; optimiser works when nil)
- `MergeScoringEngine` subtractive `importancePenalty` from average `visualImportance` only
- Difficulty-authored `MergeRuleWeights.importancePenalty` (Relax < Classic < Masterpiece)
- Diagnostics: average / highest / lowest importance penalty; rejected due to importance; accepted despite high importance
- `SimplificationVerification` coverage for influence, determinism, stability, and nil-cache optimisation

### Behaviour

- `importancePenalty = average(visualImportanceA, visualImportanceB) × weight`
- `totalScore = clamp01(existingWeightedScore − importancePenalty)`
- Prefers merging insignificant fragments; protects high-importance subject features
- Does **not** use noiseProbability, compactness, elongation, shapeQuality, or feature detection

### Constraints

- Enhancement to scoring only — existing merge framework preserved
- Difficulty modes remain the authority for thresholds / budgets
- Deterministic only — no randomness

### Next

Phase 3.6.1a — Improve Visual Importance Analysis.

---

# 3.6.1a Improve Visual Importance Analysis

✓ Complete — Refined composite `visualImportance` model; merge scoring unchanged.

### Delivered

- Weighted composite of Edge Strength, Colour Contrast, Region Size, Shape Stability, Neighbour Consistency
- Modular `VisualImportanceWeights` (adjustable defaults)
- Region Inspector per-region component breakdown
- Diagnostics summary averages for each component + highest / lowest importance
- `SimplificationVerification` coverage for ranges, determinism, stability, completeness, normalisation

### Behaviour

```
visualImportance =
  edgeStrength × w_edge
+ colourContrast × w_contrast
+ regionSize × w_size
+ shapeStability × w_shape
+ neighbourConsistency × w_neighbour
```

- Tiny / jagged / same-colour fragments score lower
- Strong outlines, high-contrast separators, and large stable shapes score higher
- Engine 3 importance-aware merge scoring benefits automatically via improved values

### Constraints

- Improves analysis only — no new merge heuristics, stages, or feature detection
- Deterministic only — no randomness

### Next

Future phases may introduce remaining Simplification metrics individually.

---

# Future Enhancements

The following items have been identified during Phase 3 development but are intentionally deferred until the appropriate stage.

## Benchmark Runner

Following completion of the core Phase 3 quality metrics, the Benchmark Artwork Suite should be extended into a Benchmark Runner capable of automatically:

- Executing the full benchmark artwork collection
- Recording generation time
- Recording puzzle quality metrics
- Comparing results against previous benchmark runs
- Highlighting regressions and improvements
- Producing benchmark reports for engine validation

The Benchmark Runner will build upon the existing Benchmark Artwork Suite and should be implemented after the remaining Phase 3 quality systems have been completed.
