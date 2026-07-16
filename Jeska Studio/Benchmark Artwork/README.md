# Jeska Studio — Benchmark Artwork Suite

Development-only reference set used to evaluate puzzle quality after engine changes.

This suite does **not** alter generator behaviour, Engines 1–6, merge scoring, palette generation, numbering, exports, or any pipeline output.

---

## Purpose

As Jeska evolves, every improvement to the generation pipeline must be measurable.

The Benchmark Artwork Suite provides:

- A fixed folder of representative images
- A deterministic manifest describing each image
- Studio diagnostics that validate structure and report missing assets

Future phases will run the pipeline against this suite and compare quality metrics over time.

---

## Folder Structure

```
Benchmark Artwork/
├── README.md
├── manifest.json
├── Landscapes/
├── Wildlife/
├── Portraits/
├── Architecture/
├── Flowers/
├── Pets/
├── Vehicles/
├── Simple/
├── Complex/
├── High Detail/
└── Low Detail/
```

Each category starts with a placeholder PNG. Replace placeholders with final Jeska illustrations when available — keep filenames in sync with `manifest.json`.

---

## Manifest

`manifest.json` is the authoritative registry for every benchmark image.

Required fields per entry:

| Field | Description |
|-------|-------------|
| `identifier` | Stable unique id (e.g. `landscapes.placeholder`) |
| `displayName` | Human-readable name |
| `category` | Must match a category folder name |
| `filename` | Image file name inside the category folder |
| `expectedPaletteSize` | Expected final palette size (optional guidance) |
| `expectedDifficulty` | `relax` / `classic` / `masterpiece` (optional) |
| `notes` | Free-form notes |
| `creationDate` | ISO-8601 date (`YYYY-MM-DD`) |
| `version` | Entry version string |

The root object also carries a suite `version` and sorted `entries` array.

---

## Workflow

### Adding or replacing artwork

1. Place the image in the correct category folder
2. Update or add the corresponding entry in `manifest.json`
3. Keep `identifier` stable when replacing a placeholder with final art
4. Bump the entry `version` when expectations change
5. Confirm the Benchmark panel in Studio shows a valid suite with no missing assets

### After an engine change

1. Open Studio (DEBUG) and confirm the Benchmark panel reports a valid suite
2. Run the pipeline against each available benchmark image with fixed settings
3. Compare quality against the previous baseline (future Benchmark Runner phases)
4. Record regressions in [`KNOWN_LIMITATIONS.md`](../../../Documentation/KNOWN_LIMITATIONS.md)

---

## Studio Integration

`BenchmarkManager` discovers this folder, loads `manifest.json`, validates category folders, and reports missing assets.

The **Benchmark Artwork** diagnostics panel shows:

- Total benchmark images
- Categories available
- Missing assets
- Manifest validation status

Release builds disable the suite (`BenchmarkSuite.isEnabled == false`).

---

## Related Documents

- [`TEST_ARTWORK.md`](../../../Documentation/TEST_ARTWORK.md) — Manual test artwork registry (files outside VCS)
- [`SPECIFICATION.md`](../../../Documentation/SPECIFICATION.md) — Product and developer tooling
- [`ROADMAP.md`](../../../Documentation/ROADMAP.md) — Development phases

---

*Same artwork. Same standard. Better pages.*
