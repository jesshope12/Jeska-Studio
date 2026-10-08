# S1.1 Real Artwork Diagnostic Corpus

**Milestone:** S1.1 — Generation Engine 3 Production Validation  
**Status:** Blocked — all nine images were run on the production path and rejected at physical raster admission. Later stages were not reached. Engine 3 rules were not changed.  
**Kind:** Real-artwork diagnostic / validation corpus

This corpus does not replace the seven-artwork registry in `Documentation/TEST_ARTWORK.md`. Those seven names, purposes, and statuses are unchanged. E3.73 remains blocked on that registry. S1.1 does not change Generation Engine 3 behaviour, algorithms, thresholds, heuristics, difficulty settings, or production validation rules.

---

## 1. What this corpus is

Nine supplied photographs, each chosen to exercise a different Engine 3 failure mode. They are real images, not synthetic fixtures, benchmark placeholders, or `TestAssets`.

The production path is the existing Studio adapter:

`GenerationEngine3StudioService.generate` → E3.64 physical raster → E3.65 physical palette → E3.66 physical regions → E3.67 physical geometry → E3.68 physical annotations → E3.69 physical quality → E3.70 publication (`GenerationEngine3RuntimeComposer`) → E3.71 `GenerationEngine3PhysicalExport.assemble`, then `GenerationEngine3PhysicalExport.export` writes the `.jeska` package.

No second generation pipeline was added. An optional observation record stores measurements. It does not choose outcomes. Invalid quality still refuses publication.

Files:

```text
Validation Corpus/S1.1 Real Artwork Diagnostic/
├── README.md
├── manifest.json
├── 01-classic-car.jpg
├── 02-fur-organic-boundaries.jpg
├── 03-portrait.jpg
├── 04-flower-bouquet.jpg
├── 05-alpine-lake.jpg
├── 06-mediterranean-architecture.jpg
├── 07-misty-village.jpg
├── 08-blue-tit.jpg
└── 09-coastal-village-with-cat.jpg
```

`manifest.json` is the identity record: ordinal, display name, purpose, intended characteristic, and SHA-256 of the file bytes.

---

## 2. Images and intended characteristics

| Ordinal | Name | Purpose | File |
|---------|------|---------|------|
| 01 | Classic Car | simple + complex mixed regions | `01-classic-car.jpg` |
| 02 | Golden Retriever | fur and organic boundaries | `02-fur-organic-boundaries.jpg` |
| 03 | Portrait | gradients, skin tones, facial features and subtle colour transitions | `03-portrait.jpg` |
| 04 | Flower Bouquet | dense touching organic regions, similar colours and small regions | `04-flower-bouquet.jpg` |
| 05 | Alpine Lake | large continuous regions, gradients, reflections and multi-scale detail | `05-alpine-lake.jpg` |
| 06 | Mediterranean Architecture | hard edges, repeated structures, windows, doors, arches and geometry | `06-mediterranean-architecture.jpg` |
| 07 | Misty Village | low contrast, atmospheric separation and subtle tonal differences | `07-misty-village.jpg` |
| 08 | Blue Tit | fine detail, tiny regions, feathers, branches and small enclosed features | `08-blue-tit.jpg` |
| 09 | Coastal Village with Cat | mixed-complexity scene combining architecture, vegetation, animal, foreground and background | `09-coastal-village-with-cat.jpg` |

### Image 02 subject

The milestone brief names slot 02 Golden Retriever. The supplied file is a red fox. The pixels were not replaced or relabelled as a different animal. The intended characteristic remains fur and organic boundaries. `manifest.json` records `observedSubject: red fox`.

---

## 3. Measurements

Each image is run twice through the production path. Equivalence compares the observation record and SHA-256 of the written package files (`manifest.json`, `metadata.json`, `palette.json`, `geometry.bin`, `preview.webp`, `lineart.webp`). Wall-clock time and `phys_footprint` peak delta are recorded and are not part of equivalence.

Coverage is `covered pixels / physical raster pixels`. The numerator is the E3.69 covered-pixel count when quality validation ran, otherwise the sum of physical-region pixel counts.

Paintable region count is the number of materialised physical regions whose paint number is at least 1. `ge3.physical-regions.v1` assigns a paint number to every region. This count is not a separate paintability pass.

Geometry validity is `valid` only when every geometry carries the validated contract record and the geometry count equals the region count. Annotation validity uses the same rule for annotations.

Memory is the E3.64 `PhysicalFootprintSampler` peak `phys_footprint` delta for the process during that run. It is process footprint, not object storage or package size.

---

## 4. Baseline results

Recorded from `GenerationEngine3S11RealArtworkDiagnosticCorpusTests.testRealArtworkDiagnosticCorpusBaseline` on 2026-10-08. Each image was submitted twice. The machine-readable record is `Validation Corpus/S1.1 Real Artwork Diagnostic/baseline-results.json`.

Every image failed in the same way. Source dimensions and encoded size were read while building the existing Studio development safety guard. Physical raster authority was not created. Palette, regions, geometry, annotations, quality, publication, and export were not reached.

| Image | Source | Encoded bytes | Raster | Palette | Regions | Paintable | Coverage | Geometry | Annotations | Quality | Publication | Export | Repeat |
|-------|--------|---------------|--------|---------|---------|-----------|----------|----------|-------------|---------|-------------|--------|--------|
| 01 Classic Car | 1024×853 | 333768 | not produced | — | — | — | — | — | — | — | not reached | not reached | equivalent |
| 02 Golden Retriever | 1024×682 | 150922 | not produced | — | — | — | — | — | — | — | not reached | not reached | equivalent |
| 03 Portrait | 1024×853 | 186061 | not produced | — | — | — | — | — | — | — | not reached | not reached | equivalent |
| 04 Flower Bouquet | 1024×853 | 284795 | not produced | — | — | — | — | — | — | — | not reached | not reached | equivalent |
| 05 Alpine Lake | 1024×682 | 296548 | not produced | — | — | — | — | — | — | — | not reached | not reached | equivalent |
| 06 Mediterranean Architecture | 1024×853 | 291166 | not produced | — | — | — | — | — | — | — | not reached | not reached | equivalent |
| 07 Misty Village | 1024×853 | 241456 | not produced | — | — | — | — | — | — | — | not reached | not reached | equivalent |
| 08 Blue Tit | 1024×853 | 215296 | not produced | — | — | — | — | — | — | — | not reached | not reached | equivalent |
| 09 Coastal Village with Cat | 1024×853 | 362412 | not produced | — | — | — | — | — | — | — | not reached | not reached | equivalent |

Failure stage for every run: `raster`.

Failure detail for every run:

```text
Embedded ICC payload is not registered by ge3.physical-raster.v1.
```

Repeat comparison ignored wall-clock time and footprint. The authority records matched, including the failure stage and detail. No package files were written, so there was no package-byte difference.

Wall-clock time for a full attempt, including the existing footprint sampler stop, was about 28–81 ms. The admission and raster stages themselves were about 0.3–9.3 ms. The sampler’s known utility-thread wait accounts for the rest. It is the same QoS inversion already recorded for E3.64. It is not an artwork hang.

`phys_footprint` peak delta was 32768 bytes on the first attempt and 0 bytes on the later attempts. Decode was rejected before a canonical raster existed, so these figures are not raster, region, or package allocations.

No image was skipped. No process crash. No hang.

---

## 5. Failures

All nine images fail closed at E3.64 physical raster interpretation.

The embedded profile is the same in every file:

| Fact | Value |
|------|--------|
| Container | JPEG |
| ICC size | 456 bytes |
| Profile description | sRGB |
| Copyright tag | Google Inc. 2016 |
| Colour space | RGB |
| SHA-256 | `12afb4d9953adee0607d347daee5b78b18d6b3cab2d572b88970703f5edb37bc` |

`ge3.physical-raster.v1` admits only two exact payloads: registered sRGB `2b3aa1645779a9e634744faf9b01e9102b0c9b88fd6deced7934df86b949af7e` and registered Display P3 `0ff6958f98684c61f6bbdce1368ddeaf3873baf84545baba482e920d92a914c0`. This digest matches neither. The contract error is `.unsupportedProfile`.

The images were not stripped, converted, or re-encoded. The rejection is the production result.

---

## 6. Engine 3 problems

Real photographs that carry this compact sRGB ICC cannot enter physical raster authority. Palette, regions, geometry, annotations, quality validation, publication, and `.jeska` export therefore cannot run on this corpus.

No excessive region count, invalid geometry, missing annotation, quality-validation failure, or export failure was observed, because those stages did not start.

S1.1 is blocked on this admission failure. The baseline is recorded. Engine 3 behaviour was not changed to move the images further.

