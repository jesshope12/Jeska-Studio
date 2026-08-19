# Engine 3 Physical End-to-End Integration

**Milestone:** E3.72 — End-to-End Engine 3 Integration Validation  
**Status:** Implemented — synthetic composition of the complete physical authority chain  
**Date:** 2026-08-14  
**Authority:** This milestone owns integration validation of the existing E3.64–E3.71 chain. It does not own physical raster, palette, regions, geometry, annotations, physical quality, Publication, or Export. It does not add a second Generation Engine 3 pipeline owner.

---

## 1. What this milestone proves

One physical source can pass through the complete Engine 3 physical chain and produce one physically validated, published, exported `.jeska` package.

```text
Decoded Source
    ↓
E3.64 Physical Raster          ge3.physical-raster.v1
    ↓
E3.65 Physical Palette         ge3.physical-palette.v1
    ↓
E3.66 Physical Regions         ge3.physical-regions.v1
    ↓
E3.67 Physical Geometry        ge3.physical-geometry.v1
    ↓
E3.68 Physical Annotations     ge3.physical-annotation.v1
    ↓
E3.69 Physical Quality         ge3.physical-quality.v1
    ↓
E3.70 Physical Publication
    ↓
E3.71 Physical Export
    ↓
.jeska
    ↓
Read / Verify
```

This is **end-to-end synthetic validation**. It is not real-artwork production validation.

| This milestone proves | This milestone does not prove |
|------------------------|-------------------------------|
| Architecture composition | Production performance |
| Authority flow | Production memory limits |
| Deterministic integration | Quality on the seven real artworks |
| Serialisation / round-trip projection | Acceptable visual results at scale |
| Fail-closed boundaries | R6, UI rendering, or release readiness |

Those remaining proofs belong to **E3.73 — Real Artwork / Production Validation**. E3.73 is documented in `Documentation/ENGINE3_PHYSICAL_PRODUCTION_VALIDATION.md`. Production-artwork validation remains outstanding because the seven genuine production artworks were unavailable.

---

## 2. Integration composition

The physical stages remain independently callable production components:

| Stage | Production entrypoint |
|-------|------------------------|
| Import / decode | `GenerationEngine3SourceAdmission` → `GenerationEngine3DecodedSourceFactory` → `GenerationEngine3RasterInterpreter` |
| Physical palette | `GenerationEngine3PhysicalPaletteMaterializer` |
| Physical regions | `GenerationEngine3PhysicalRegionMaterializer` |
| Physical geometry | `GenerationEngine3PhysicalGeometryMaterializer` |
| Physical annotations | `GenerationEngine3PhysicalAnnotationMaterializer` |
| Physical quality | `GenerationEngine3PhysicalQualityValidator` |
| Publication | `GenerationEngine3PublicationExportAdmissionPolicy.admit(..., physical:)` |
| Export | `GenerationEngine3PhysicalExport.assemble` / `.export` |
| Package read-back | `JSONDecoder` for JSON files; `PhysicalGeometryBinaryCodec.decode` for `geometry.bin` |

`GenerationEngine3RuntimeComposer` remains the semantic Engine 3 runtime through Publication. It may optionally admit a pre-built physical payload. It does **not** execute E3.64–E3.69 and is not a second physical pipeline owner.

E3.72 therefore composes the physical chain in tests by calling the production APIs in order. The test helper `GenerationEngine3PhysicalEndToEndSupport` is test-oriented sequencing only. It does not become a permanent Generation Engine 3 pipeline architecture.

---

## 3. Source-to-export flow

1. A deterministic untagged PNG is admitted and decoded under `ge3.physical-raster.v1`.
2. E3.65 enumerates exact raster colours and assigns paint numbers.
3. E3.66 owns every pixel as an orthogonally connected physical region.
4. E3.67 derives exact crack contours, including holes, from that membership.
5. E3.68 places exactly one numeric annotation per region from membership + geometry.
6. E3.69 observes the complete chain and must return `.valid`.
7. E3.70 admits the bound authorities into an existing `publicationReady` Publication.
8. E3.71 projects the admitted payload into the existing `.jeska` layout.
9. Package files are read back through the existing JSON and JSKG version 3 codecs.

No stage reconstructs an upstream authority. Missing input fails closed. Legacy Engine 1 quantisation, segmentation, `PaintableRegion`, `RegionLabelMap`, cached layers, preview, and lineart are not substitutes.

---

## 4. Gates

### Physical quality gate (E3.69)

The structured result is the authority. Publication and Export consume a `.valid` result bound to these exact raster, palette, region, geometry, and annotation identities. A generic valid flag from another artwork is rejected.

### Publication gate (E3.70)

Semantic `publicationReady` remains required. Physical admission then requires a complete payload, matching lineage, known policies, one-to-one cardinality, and an observational re-validation that equals the supplied E3.69 result.

### Export gate (E3.71)

Export serialises admitted physical Publication only. It does not generate physical data, recalculate labels, or invoke `ExportEngine`. Missing payload, invalid quality, lineage mismatch, unknown policy, or an incomplete serialisation contract fail closed.

---

## 5. Round-trip semantics

The `.jeska` package is a projection, not a second physical authority.

Preserved where the package contract stores them:

- paint numbers and palette RGB display bytes plus exact Float32 bits;
- region labels and the E3.66 membership label map;
- E3.67 contours including holes;
- E3.68 annotation positions and paint numbers;
- recorded physical lineage in `metadata.json`.

Intentionally not stored:

- the canonical physical raster;
- in-memory Swift object identity;
- semantic Runtime Composer assemblies.

Preview and lineart remain caller-supplied presentation bytes.

---

## 6. Determinism

Same encoded source, identities, policies, and presentation bytes produce the same:

- physical palette;
- region identities, order, and membership;
- geometry;
- annotation positions;
- quality result;
- Publication representation;
- exported package logical contents, including byte-identical JSON (sorted keys) and `geometry.bin`.

Raster interpretation timings in `GenerationEngine3RasterInterpretationMetrics` (`decodeNanoseconds`, `conversionNanoseconds`, `compositingNanoseconds`, `totalNanoseconds`) are diagnostic wall-clock facts. They are not physical authority and are not compared across repeated runs. The package contract does not write wall-clock timestamps.

---

## 7. Known production-validation limitations

Synthetic fixtures prove the chain composes. They do not:

- measure the seven real artworks;
- accept or reject production resource envelopes;
- tune visual or label-collision behaviour;
- exercise UI rendering;
- implement R6 or release workflow.

E3.73 inspected that corpus and recorded the blocker in `Documentation/ENGINE3_PHYSICAL_PRODUCTION_VALIDATION.md`. The seven genuine production artworks were still unavailable. Engine 3 remains architecturally complete and end-to-end validated; it is not production-artwork validated.
