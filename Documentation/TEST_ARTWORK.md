# Jeska Studio — Test Artwork

This document defines the **standard artwork set** used to test Jeska Studio. Every engine improvement should be evaluated against the same files so quality can be compared over time.

---

## Why a Standard Test Set?

Jeska Studio is tuned for **real illustrations**, not synthetic benchmarks. When an engine changes — colour quantisation, segmentation, region merging, number placement — the same artwork must be run through the pipeline again.

Testing against a fixed set ensures:

- Improvements in one area do not silently regress another
- Quality trends are visible across development phases
- Decisions are grounded in how actual Jeska pages look and feel to colour
- The team builds a shared reference for what "good" looks like

**Do not judge an engine change on a single image.** Run the full test set before marking a phase complete or logging limitations in [`KNOWN_LIMITATIONS.md`](KNOWN_LIMITATIONS.md).

---

## Test Artwork Registry

| Artwork Name | Purpose | Current Status | Notes |
|--------------|---------|----------------|-------|
| Cherry Blossom Garden | Soft gradients, delicate detail, pastel palette | Not yet tested | Tests quantisation of subtle pinks and greens without banding |
| Lavender Fields | Large flat colour areas with gentle tonal variation | Not yet tested | Tests region simplicity and palette harmony across wide fields |
| Forest Path | Deep greens, shadows, and fine natural detail | Not yet tested | Tests segmentation of overlapping foliage and dark regions |
| Mountain Lake | Sky reflections, water, and distant landscape | Not yet tested | Tests handling of smooth gradients and high-contrast edges |
| Lighthouse | Architectural shapes, strong outlines, bold colours | Not yet tested | Tests clean region boundaries and readable number placement |
| Rose Garden | Dense floral detail with many small elements | Not yet tested | Tests region optimisation — merging micro-regions without losing form |
| Woodland Animals | Character illustration with fur texture and expressive detail | Not yet tested | Tests end-to-end quality on subject matter typical of Jeska collections |

---

## How to Use This Registry

### When testing an engine change

1. Import each artwork in the registry
2. Run through the current pipeline with consistent settings (note colour count and difficulty where relevant)
3. Compare output visually against the previous build or baseline screenshots
4. Record any new issues in [`KNOWN_LIMITATIONS.md`](KNOWN_LIMITATIONS.md)
5. Update **Current Status** and **Notes** in this table

### Status values

| Status | Meaning |
|--------|---------|
| Not yet tested | Artwork not yet run through the current pipeline |
| Baseline recorded | First successful run documented; reference output saved |
| Regression found | Latest change produced worse output than baseline |
| Improved | Latest change produced visibly better output |
| Approved | Output meets quality bar for the current pipeline phase |

### Storing test files

Keep source artwork files in a dedicated folder outside version control (or in a private asset repository). This document records **names and intent** — not the image files themselves.

E3.73 (`Documentation/ENGINE3_PHYSICAL_PRODUCTION_VALIDATION.md`) re-inspected this registry. The seven source files were still unavailable, including at the recommended local path below. Production-artwork validation therefore remains outstanding.

Recommended local path (not committed):

```
~/Documents/Jeska/Test Artwork/
├── Cherry Blossom Garden.png
├── Lavender Fields.png
├── Forest Path.png
├── Mountain Lake.png
├── Lighthouse.png
├── Rose Garden.png
└── Woodland Animals.png
```

---

## Related Documents

- [`SPECIFICATION.md`](SPECIFICATION.md) — Product and pipeline specification
- [`ROADMAP.md`](ROADMAP.md) — Development phases
- [`KNOWN_LIMITATIONS.md`](KNOWN_LIMITATIONS.md) — Observed quality issues after testing
- [`PROJECT_RULES.md`](PROJECT_RULES.md) — Development rules
- [`Benchmark Artwork/README.md`](../Jeska%20Studio/Benchmark%20Artwork/README.md) — Committed benchmark suite (placeholders + manifest)
- [`ENGINE3_PHYSICAL_PRODUCTION_VALIDATION.md`](ENGINE3_PHYSICAL_PRODUCTION_VALIDATION.md) — E3.73 production-artwork validation status
- [`S1_1_REAL_ARTWORK_DIAGNOSTIC_CORPUS.md`](S1_1_REAL_ARTWORK_DIAGNOSTIC_CORPUS.md) — separate nine-image diagnostic corpus; does not replace the registry above

---

*Same artwork. Same standard. Better pages.*
