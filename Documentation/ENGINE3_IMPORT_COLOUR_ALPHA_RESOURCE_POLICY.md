# Engine 3 Import Colour, Alpha, Precision and Resource Policy

**Milestone:** E3.63A
**Status:** Decision classification complete — Outcome B
**Date:** 2026-08-11
**Authority:** Policy only; no decoding, source resolution, raster materialisation, palette or geometry materialisation, labels, Publication, Export, E3.64, or R6 implementation

---

## 1. Purpose

E3.63A classifies the seven colour, alpha, precision, and resource decisions deferred by E3.63. A decision is `APPROVED`, `DEFERRED`, or `REJECTED`.

Repository and product evidence does not establish the positive product semantics or measured operating envelope needed to approve any of the seven decisions. All seven are therefore **DEFERRED**. This is not permission to select technical defaults in E3.64. Existing fail-closed safeguards remain authoritative.

The next required milestone is **E3.63B — Product Colour, Alpha and Resource Approval**, a decision-only review owned by the roles named in the decision table. E3.64 remains blocked until E3.63B approves all seven policies.

---

## 2. Current legacy behaviour

The audited production path is:

```text
local PNG/JPEG URL
    → ImageImportService
    → ImageIO CGImage
    → PixelBuffer.normalizedImage
    → 8-bit BGRA DeviceRGB context pre-filled white
    → alpha discarded
    → SIMD3<Float> values derived from UInt8 RGB
    → Engine 1 K-means and UInt8 PaletteColour
```

Repository evidence:

- `ImageImportService.swift:30-64` admits PNG/JPEG by UTType or extension, asks ImageIO for image index 0, and immediately delegates to `PixelBuffer.normalizedImage`. It does not inspect profile, component model, bit depth, alpha, dimensions, source bytes, or decoded allocation size.
- `PixelBuffer.swift:15-49` draws into an 8-bit, premultiplied-first, little-endian `DeviceRGB` context after filling it white. This converts/discards source colour and alpha information implicitly.
- `PixelBuffer.swift:52-81` emits normalized `SIMD3<Float>` components by dividing 8-bit BGRA bytes by 255.
- `PixelBuffer.swift:84-123` rounds normalized components to 8-bit output and creates another `DeviceRGB` image.
- `KMeansColourQuantisationEngine.swift:26-55` clusters those float values, then rounds centroids to `UInt8` palette components.
- `KMeansClusterer.swift:15-17` limits training to 25,000 samples and 25 iterations. These are downstream algorithm controls, not source-import resource limits.
- `KMeansClusterer.swift:64-100` seeds K-means++ using `SystemRandomNumberGenerator` and `Float.random`; identical legacy inputs are therefore not guaranteed to produce identical palettes.
- `PaletteColour.swift:10-17` stores red, green, and blue as `UInt8`; it has no colour-space or alpha field.
- `PixelClassifier.swift:49-73` rounds pixels back to 8-bit RGB, uses exact integer equality first, then unweighted squared Euclidean distance in encoded RGB.
- `PixelClassifier.swift:13` and `RegionLabelMap.swift:12` reserve zero for an unassigned or transparent background, but the classifier assigns every extracted pixel a nonzero palette entry. These comments are a dormant representation allowance, not approved transparency semantics.
- `PaintByNumberPreviewRenderer` creates 8-bit `DeviceRGB` display images. Preview rendering is display infrastructure, not physical colour authority.
- `ThumbnailProvider` downsamples to 320 or 720 maximum pixels and applies orientation metadata. Those values are UI thumbnail tiers, not source-import limits.
- `ArtworkThumbnailCache` has a 64 MiB cache cost limit. That is a UI cache eviction policy, not a decoded-source allocation limit.
- The bundled diagnostic fixtures include untagged RGB PNGs, an sRGB-tagged JPEG, and an untagged alpha PNG. They are debug inputs and do not approve production interpretation.
- No direct `ImageImportService`, `ImportedImage`, or `PixelBuffer` unit tests establish colour/profile/alpha policy.
- No repository documentation names sRGB, Display P3, or another space as Jeska’s physical colour authority.

These are legacy implementation facts only. E3.62 and E3.63 already reject `DeviceRGB`, implicit sRGB, implicit wide-gamut conversion, and white compositing as GE3 policy.

---

## 3. Canonical colour space

**Status: DEFERRED**

Candidate evaluation:

- **A. sRGB:** neither approved nor rejected. Existing `DeviceRGB` and UInt8 RGB behavior does not prove an sRGB product requirement.
- **B. Display P3:** neither approved nor rejected. The repository contains no physical-palette or iPad contract requiring P3 preservation.
- **C. Another explicit device-independent space:** neither approved nor rejected. No alternative named space, white point, primaries, or transfer function is specified.
- **D. Unresolved:** selected classification.

Final policy for this milestone:

- No canonical physical colour space is approved.
- `DeviceRGB`, current-display colour, and implicit UI conversion remain rejected.
- No decoded GE3 raster or physical colour value may be materialised.
- Product Colour Authority and Engine 3 Architecture must approve one named, device-independent colour space, including primaries, white point, transfer function, legal range, and policy/version identity.

**Owner:** Product Colour Authority + Engine 3 Architecture
**Next milestone:** E3.63B, before E3.64

---

## 4. Tagged profile policy

**Status: DEFERRED**

No profile allowlist is approved. In particular, repository use of an sRGB-tagged debug JPEG does not approve tagged sRGB, and ImageIO’s ability to decode a profile does not make that profile supported.

The following architectural invariants remain mandatory for the eventual approval:

- A canonical-profile source is interpreted without a second conversion.
- Every supported alternate profile is converted into the approved canonical physical colour space.
- Conversion occurs exactly once, before any Engine 3 analysis.
- Conversion is device-independent, deterministic, and bound to an explicit interpretation policy/version.
- Unsupported profiles fail closed; no display or `DeviceRGB` fallback is permitted.
- Malformed, contradictory, or unusable profile data fails closed.

E3.63B must name:

1. the canonical profile;
2. every supported alternate RGB/profile family;
3. whether grayscale and CMYK are supported or rejected;
4. the fixed conversion intent, gamut behavior, conversion authority, and versioning rule;
5. unsupported and malformed profile behavior.

Until then, all tagged sources fail the GE3 colour-policy gate.

**Owner:** Product Colour Authority + Engine 3 Architecture
**Next milestone:** E3.63B, before E3.64

---

## 5. Untagged input policy

**Status: DEFERRED**

Final policy for this milestone:

- Untagged input is not accepted into decoded GE3 authority.
- It has no approved interpretation.
- It must not inherit Core Graphics `DeviceRGB`, implicit sRGB, a display profile, or a decoder default.
- The result is deterministic fail-closed rejection with future structured reason `unsupportedColourSpace`.

E3.63B must approve exactly one positive rule: interpret as the approved canonical space, interpret as another explicitly named space under a recorded policy, or reject untagged input as the lasting product policy.

**Owner:** Product Colour Authority + Engine 3 Architecture
**Next milestone:** E3.63B, before E3.64

---

## 6. Wide-gamut policy

**Status: DEFERRED**

Display P3 and other wide-gamut inputs have no approved preservation, conversion, gamut mapping, or rejection policy. No repository behavior establishes that preserving P3 is required, and legacy conversion through `DeviceRGB` is not authority for converting to sRGB.

Final policy for this milestone:

- Display P3 and every other wide-gamut input fail the GE3 colour-policy gate.
- No display-profile conversion is permitted.
- No clipping, compression, relative/absolute colorimetric intent, or perceptual intent may be chosen implicitly.
- E3.63B must approve either conversion into the canonical space, preservation in one canonical wide-gamut space, or an explicit supported-profile set with deterministic rejection outside it.

**Owner:** Product Colour Authority + Engine 3 Architecture + Artwork Product
**Next milestone:** E3.63B, before E3.64

---

## 7. Alpha policy

**Status: DEFERRED**

The legacy white composite is explicitly not GE3 authority. The unused zero-label convention does not answer what transparency means in a physical paint-by-numbers artwork.

Answers to the required artwork questions:

1. **Preserve decoded alpha?** DEFERRED.
2. **Are transparent pixels paintable?** DEFERRED.
3. **Exclude transparent pixels from artwork?** DEFERRED.
4. **Composite alpha?** DEFERRED.
5. **Composite background?** None approved; implicit white is rejected.
6. **Permit partial alpha?** DEFERRED.
7. **Alpha influence on quantisation?** DEFERRED.
8. **Alpha influence on region construction?** DEFERRED.
9. **Alpha survival into physical artwork?** DEFERRED.
10. **Alpha effect on final palette?** DEFERRED.

The eventual decision must also define straight versus premultiplied canonical storage, zero-alpha hidden RGB handling, partial-alpha equality, coverage semantics, edge behavior, and whether alpha is physical source evidence or display-only information.

Final policy for this milestone:

- JPEG may proceed only through the other policy gates because the supported JPEG contract has no alpha.
- PNG containing an alpha channel or transparency chunk fails closed with future structured reason `unsupportedAlpha`.
- No compositing or alpha discard is allowed in GE3 authority.
- The same source alpha and approved future policy must always yield the same physical coverage/colour result.

**Owner:** Artwork Product Semantics + Engine 3 Artwork Architecture
**Next milestone:** E3.63B, before E3.64

---

## 8. Colour precision

**Status: DEFERRED**

Precision depends on the unresolved canonical space, transfer representation, gamut behavior, and alpha model. Neither legacy 8-bit BGRA nor `SIMD3<Float>` derived from those bytes is approved physical precision.

No component type, range, transfer representation, rounding rule, equality rule, or conversion timing is approved.

E3.63B must define:

- component model and channel order;
- integer, Float32, or another explicit numeric representation;
- component precision and legal range;
- encoded-transfer or linear-light representation;
- deterministic out-of-range behavior;
- exact conversion timing from source precision;
- fixed rounding rule, including tie behavior;
- exact equality for canonical identity;
- any separate deterministic comparison metric used by later analysis;
- serialization/projection requirements for macOS, iPad, and future Export.

Until then, no physical colour value or palette identity may be materialised.

**Owner:** Product Colour Authority + Engine 3 Architecture + Palette/Export Contract Owners
**Next milestone:** E3.63B, before E3.64

---

## 9. Resource limits

**Status: DEFERRED**

The repository has no approved production source-import maximum for:

- encoded source bytes;
- width;
- height;
- total pixels;
- decoded raster bytes.

Thumbnail sizes, cache budgets, downstream region heuristics, test fixture dimensions, and benchmark placeholders are not source limits. Current multiplication and allocation sites also demonstrate why an accidental unbounded policy is unsafe.

Final policy for this milestone:

- Unbounded encoded snapshot and decoded raster allocation is prohibited.
- E3.64 may not invent numeric limits.
- Product Platform, Performance, and Security must approve a measured envelope against supported macOS hardware and representative Jeska artwork.
- Limits must include source bytes, width, height, total pixels, canonical decoded bytes, and any peak working-memory multiplier.
- Checks must be overflow-safe, deterministic, and performed before expensive allocation whenever encoded metadata permits.
- Exceeding any approved limit must fail closed with future structured reason `resourceLimitExceeded`; partial authority is prohibited.
- Runtime memory pressure may trigger an ordinary fail-closed operational failure, but must not silently alter dimensions, precision, colour, or alpha policy.

**Owner:** Product Platform + Performance + Security
**Next milestone:** E3.63B measured resource-envelope approval, before E3.64

---

## 10. Determinism

The future approved contract must guarantee:

```text
same immutable source snapshot
+ same interpretation policy/version
= same physical colour and alpha/coverage values
```

The result must not depend on display profile, monitor, device profile, locale, timezone, appearance, current time, random values, current working directory, decoder defaults, or unrecorded environment state.

Until the seven positive policies are approved, deterministic behavior means deterministic fail-closed rejection rather than materialisation through a default.

---

## 11. Cross-platform behaviour

Physical colour and display rendering are separate:

- **Physical colour** is the future canonical, versioned, device-independent value consumed by GE3 and projected into palette identity.
- **Display rendering** is a platform adapter concern for showing that value on macOS or iPad.

Studio, the iPad painting app, and future Export must not reinterpret physical values through their current display profile. Any display conversion must leave physical values and palette identity unchanged.

No cross-platform physical representation is approved until canonical space and precision are approved in E3.63B.

---

## 12. Quantisation compatibility

Current Engine 1 assumes:

- RGB only, with no alpha or coverage;
- component values represented as `Float` in nominal range `[0, 1]`;
- values already reduced to 8-bit `DeviceRGB` by `PixelBuffer`;
- K-means distance in that encoded three-component space;
- deterministic row-stride training subsampling above 25,000 pixels, which is an Engine 1 algorithm limit rather than an import admission limit;
- nondeterministic K-means++ centroid seeding through `SystemRandomNumberGenerator`;
- centroid-to-palette conversion by multiplication by 255, `.rounded()`, and UInt8 clamping;
- palette equality as exact `UInt8` RGB equality;
- classifier matching by rounded 8-bit equality, then unweighted squared Euclidean RGB distance;
- every pixel maps to a nonzero palette index.

These are unapproved legacy assumptions. E3.63A does not change quantisation.

After E3.63B, an explicitly reviewed adapter milestone must define how approved canonical physical colour/alpha projects to Engine 1’s `CGImage` input without changing the physical authority or accidentally converting twice. That review must also resolve Engine 1’s random centroid seeding before any palette output is claimed deterministic. E3.64 must preserve the incompatibility as a documented boundary and must not make Engine 1 the canonical interpreter.

---

## 13. Future palette compatibility

The required future chain is:

```text
canonical physical colour value
    → deterministic palette identity
    → deterministic paint number
    → deterministic region assignment
```

That chain requires one named colour space, one numeric representation, exact equality/rounding, and explicit alpha/coverage semantics. The current `UInt8` RGB `PaletteColour` cannot establish those choices because it carries neither colour-space nor alpha meaning.

No palette design or materialisation is authorised by E3.63A.

---

## 14. Error mapping

All failures remain under existing `GenerationEngine3ContractError`, Import domain, and `contractUnmet` failure kind. The names below are future immutable structured diagnostic reasons approved in principle by E3.63; they are not new Error types or implemented enum cases.

| Policy case | Existing GE3 authority | Future structured reason |
|-------------|------------------------|--------------------------|
| Canonical space absent or source space unsupported | `GenerationEngine3ContractError` / Import / `contractUnmet` | `unsupportedColourSpace` |
| Tagged profile not in the approved allowlist | same | `unsupportedColourSpace` |
| Profile malformed, contradictory, or unusable | same | `invalidColourProfile` |
| Untagged input under the current unresolved policy | same | `unsupportedColourSpace` |
| Unsupported wide-gamut profile or behavior | same | `unsupportedColourSpace` |
| Alpha-bearing input under the current unresolved policy | same | `unsupportedAlpha` |
| Invalid colour/component/raster data | same | `invalidRaster`, `invalidColourProfile`, or `decodeFailure`, selected by the failing validation boundary |
| Any source-byte, dimension, pixel, decoded-byte, or peak-memory limit exceeded | same | `resourceLimitExceeded` |

No fallback may turn one of these failures into a successful decoded authority.

---

## 15. Deferred decisions

| Decision | Status | Final policy | Owner | E3.64 consequence |
|----------|--------|--------------|-------|-------------------|
| 1. Canonical colour space | DEFERRED | No canonical space is approved; `DeviceRGB` and implicit display conversion are rejected | Product Colour Authority + Engine 3 Architecture; E3.63B | Decoded raster and physical colour types remain blocked |
| 2. Tagged colour profiles | DEFERRED | No tagged-profile allowlist or fixed conversion policy is approved; tagged sources fail the colour-policy gate | Product Colour Authority + Engine 3 Architecture; E3.63B | No profile conversion or tagged raster interpretation |
| 3. Untagged input | DEFERRED | Untagged input has no interpretation and fails `unsupportedColourSpace` | Product Colour Authority + Engine 3 Architecture; E3.63B | No implicit sRGB/DeviceRGB/default decoder behavior |
| 4. Wide-gamut input | DEFERRED | Display P3 and all other wide-gamut input fail until preservation/conversion/rejection and gamut behavior are approved | Product Colour Authority + Engine 3 Architecture + Artwork Product; E3.63B | No wide-gamut conversion or materialisation |
| 5. Alpha semantics | DEFERRED | Alpha-bearing input fails `unsupportedAlpha`; no white composite, discard, paintability, or coverage rule is approved | Artwork Product Semantics + Engine 3 Artwork Architecture; E3.63B | No alpha-bearing decoded authority |
| 6. Colour precision | DEFERRED | No component precision, range, transfer representation, rounding, equality, or conversion timing is approved | Product Colour Authority + Engine 3 Architecture + Palette/Export Contract Owners; E3.63B | No canonical physical colour value or palette identity |
| 7. Resource limits | DEFERRED | Unbounded allocation is prohibited, but no numeric source/raster envelope is approved | Product Platform + Performance + Security; E3.63B | No production snapshot/decode allocation |

There are no hidden positive defaults. Negative fail-closed safeguards are active; they do not constitute approval of the missing product policies.

---

## 16. E3.64 implementation prerequisites

E3.64 must not begin until:

1. E3.63B approves all seven decisions in §15.
2. Canonical space approval names primaries, white point, transfer function, range, and policy/version identity.
3. Tagged, untagged, grayscale, CMYK, malformed-profile, and wide-gamut cases have an explicit allowlist and failure behavior.
4. Colour conversion is specified as deterministic, device-independent, exactly once, and before analysis.
5. Alpha approval answers all ten artwork questions in §7 and defines storage/coverage/hidden-RGB semantics.
6. Precision approval defines type, range, transfer representation, rounding, equality, and conversion timing.
7. Resource approval supplies measured numeric maxima for source bytes, width, height, pixels, decoded bytes, and peak working memory.
8. Deterministic cross-platform fixtures can be specified without inventing product behavior.
9. Existing GE3 error authority and the E3.63 structured-reason approach are preserved.
10. E3.64 scope remains contract/types and the separately authorised minimal Import boundary; it does not expand into decoding, Engine 1 adaptation, palette, geometry, labels, Publication, Export, `.jeska`, or R6.

**E3.63A outcome:** **OUTCOME B — all seven decisions formally deferred to named owners in E3.63B. E3.64 remains blocked only by these seven positive approvals.**

---

# E3.63B FINAL REVIEW

**Milestone:** E3.63B — Final Import Colour / Alpha / Resource Policy Approval
**Review outcome:** Outcome B
**Authority:** Decision review only; no production implementation

## B1. Evidence reviewed

The final review applied the required evidence hierarchy and examined:

- `Documentation/SPECIFICATION.md`, the stated product source of truth, including the deterministic pipeline, premium iPad painting purpose, colour quantisation, paintable-region, palette-assignment, and Export requirements;
- `Documentation/PROJECT_RULES.md`, including the premium/harmonious palette goal, quality-over-speed posture, native image-processing stack, and engine ownership boundaries;
- `Documentation/EXPORT_FORMAT.md`, including `palette.json`, `geometry.bin`, display-colour responsibilities, and the explicit deferral of colour encoding/storage details;
- `Documentation/ROADMAP.md`, `KNOWN_LIMITATIONS.md`, `GENERATION_ENGINE_3_ARCHITECTURE.md`, `GENERATION_ENGINE_3_IMPLEMENTATION_ROADMAP.md`, the Canonical Artwork Model, and artwork/palette/painting architecture documents;
- E3.62, E3.63, and the complete historical E3.63A audit above;
- production Import, ImageIO/CGImage, PixelBuffer, quantisation, segmentation, palette assignment, preview, persistence, package, and Export models;
- existing import/GE3 tests, debug fixtures, benchmark artwork, and diagnostics;
- searches for sRGB, Display P3/P3, ICC/profile, gamma/transfer, linear colour, RGB/RGBA, alpha/transparency/opacity, precision/rounding/equality, image/file/pixel/memory limits, `25_000`, and random seeding.

`APP_ARCHITECTURE.md` and `PAINTING_SYSTEM.md`, named as possible evidence locations, do not exist in the repository. `KNOWN_LIMITATIONS.md` contains no measured colour-quantisation or resource-limit entries and requires observations from real Jeska artwork before entries are added.

Evidence conclusions:

- `SPECIFICATION.md` requires a deterministic generation pipeline and a premium iPad colouring experience, but names no physical colour space, profile policy, alpha semantics, precision model, or import resource envelope.
- `PROJECT_RULES.md` requires harmonious palettes and quality over speed, but explicitly warns against theoretical colour-science choices that harm the product experience; it does not select colour semantics.
- `EXPORT_FORMAT.md:169-179` requires palette identifier, display number, and display colour but explicitly leaves colour encoding and storage details unspecified.
- Current palette/export Swift models use `UInt8` RGB without alpha. That is implementation evidence below explicit product/contract authority and cannot settle source interpretation.
- `GENERATION_ENGINE_3_IMPLEMENTATION_ROADMAP.md:441-445` asks for admission latency and memory benchmarks; it records no benchmark results or approved thresholds.
- No test establishes intentional canonical colour/profile/alpha behavior or production import limits.

## B2. Decision 1 — canonical colour space

**Status: DEFERRED**

The final evidence search found no Jeska authority naming sRGB, Display P3, or another device-independent space. References to “RGB value,” “display colour,” and an HSV helper comment describing “sRGB bytes” do not define physical source authority, primaries, white point, transfer function, range, or policy identity.

**Exact missing decision:** one canonical device-independent physical colour space with primaries, white point, transfer function, encoded/linear interpretation, legal range, and version identity.

**Owner:** Product Colour Authority + Engine 3 Architecture

**Required decision:** select and sign off the complete named-space contract.

**E3.64 blocker:** no canonical decoded colour value can be defined.

## B3. Decision 2 — tagged colour profiles

**Status: DEFERRED**

No explicit profile family is approved. ImageIO decode capability, the sRGB-tagged debug JPEG, and implicit Core Graphics conversion are not product authority.

The E3.62 architectural rules remain binding: a future supported alternate profile must convert deterministically and device-independently into the canonical space, exactly once, before Engine 3 analysis; malformed and unsupported profiles fail closed.

**Exact missing decision:** canonical profile, complete supported alternate-profile/component allowlist, conversion authority/version, rendering intent, gamut behavior, and malformed/unsupported handling.

**Owner:** Product Colour Authority + Engine 3 Architecture

**Required decision:** approve the profile matrix, including RGB, grayscale, CMYK, and malformed-profile cases.

**E3.64 blocker:** no tagged source can enter decoded authority.

## B4. Decision 3 — untagged input

**Status: DEFERRED**

No product requirement assigns a named interpretation to untagged PNG/JPEG or approves permanent rejection as the finished product policy.

**Exact missing decision:** interpret untagged input as one explicitly named space, require a recorded explicit import policy, or reject it permanently.

**Owner:** Product Colour Authority + Engine 3 Architecture

**Required decision:** approve exactly one untagged-source rule and its provenance/failure behavior.

**E3.64 blocker:** untagged input continues to fail `unsupportedColourSpace`; no implicit sRGB, DeviceRGB, or ImageIO fallback is allowed.

## B5. Decision 4 — wide-gamut input

**Status: DEFERRED**

The final search found no Jeska requirement for Display P3 preservation, wide-gamut artwork support, profile preservation, conversion, clipping, compression, or gamut mapping.

**Exact missing decision:** preserve one canonical wide-gamut space, deterministically convert approved wide-gamut profiles into another canonical space, or reject defined wide-gamut profiles.

**Owner:** Product Colour Authority + Engine 3 Architecture + Artwork Product

**Required decision:** approve supported wide-gamut profiles and exact deterministic gamut behavior.

**E3.64 blocker:** Display P3 and other wide-gamut sources continue to fail the colour-policy gate.

## B6. Decision 5 — alpha semantics

**Status: DEFERRED**

Product documents establish paintable regions, palette assignments, and authoritative geometry, while current Export models carry opaque RGB values without alpha. This shows the current downstream payload shape, but it does not define how transparent source pixels become physical artwork. The dormant zero-label convention likewise does not establish source-alpha semantics.

No authority answers whether transparent or partially transparent pixels are paintable, ignored, masked, composited, excluded from quantisation/regions, retained as evidence, or allowed to affect the final palette. No compositing background is approved.

**Exact missing decision:** complete transparent/partial-alpha paintability, quantisation, region, palette, physical-artwork, compositing, storage, and hidden-RGB semantics.

**Owner:** Artwork Product Semantics + Engine 3 Artwork Architecture

**Required decision:** answer all alpha questions in §7 and state whether final physical artwork must be fully opaque.

**E3.64 blocker:** alpha-bearing PNG continues to fail `unsupportedAlpha`; no white composite or implicit discard is allowed.

## B7. Decision 6 — colour precision

**Status: DEFERRED**

Current quantisation, palette, region, and package models use `UInt8` RGB, while intermediate Engine 1 values use `SIMD3<Float>`. `EXPORT_FORMAT.md` explicitly leaves colour encoding/storage details unspecified. These implementations therefore do not approve canonical physical precision.

Precision also depends on the unresolved canonical space, transfer representation, gamut behavior, and alpha model.

**Exact missing decision:** component model/type, precision, range, encoded/linear representation, source-conversion timing, rounding including ties, exact identity equality, analysis comparison semantics, and cross-platform serialization/projection.

**Owner:** Product Colour Authority + Engine 3 Architecture + Palette/Export Contract Owners

**Required decision:** approve the complete numeric contract after or together with colour-space and alpha approval.

**E3.64 blocker:** no canonical physical colour type or deterministic palette identity can be defined.

## B8. Decision 7 — resource limits

**Status: DEFERRED**

No production import cap or measured platform envelope exists for source bytes, width, height, total pixels, decoded bytes, peak memory, or generation runtime.

The following remain explicitly non-authoritative:

- Engine 1’s 25,000 K-means training-sample cap;
- thumbnail dimensions;
- thumbnail cache budgets;
- preview dimensions;
- fixture and benchmark-placeholder sizes;
- region and downstream algorithm limits.

E3.64 has architectural authority to enforce reviewed limits, but no authority to choose the numeric values.

**Exact missing decision:** tested numeric maxima and check order for encoded source bytes, width, height, total pixels, canonical decoded bytes, peak working memory, and acceptable generation runtime.

**Owner:** Product Platform + Performance + Security

**Required decision:** measure representative Jeska sources on minimum supported macOS hardware, recording source bytes, dimensions, pixels, canonical decoded bytes, peak process/working memory during admission and generation, and runtime; then approve the operating envelope and failure thresholds.

**E3.64 blocker:** production snapshot/decode allocation remains blocked because unbounded allocation is prohibited.

## B9. Cross-policy consistency

The seven classifications are coherent:

```text
canonical space (deferred)
    → profile conversion (deferred)
    → untagged interpretation (deferred)
    → wide-gamut behavior (deferred)
    → alpha semantics (deferred)
    → component representation (deferred)
    → measured resource envelope (deferred)
    → decoded source authority (blocked)
```

No positive policy contradicts another because none is approved. The active negative contract is internally consistent: no DeviceRGB, implicit sRGB, display conversion, silent wide-gamut conversion, white compositing, alpha discard, or unbounded allocation; ambiguity fails closed.

## B10. Engine 1 downstream determinism

**Classification: LEGACY DOWNSTREAM DETERMINISM ISSUE**

`KMeansClusterer` uses `SystemRandomNumberGenerator` and `Float.random` for K-means++ centroid seeding. The same pixel input is therefore not guaranteed to produce the same palette.

The 25,000-sample cap is deterministic stride-based training subsampling inside Engine 1. It is **not** an Engine 3 source-byte, dimension, pixel, decoded-memory, or import-admission limit.

No Engine 1 change belongs to E3.63B or E3.64 source policy. A future **Deterministic Physical Palette Authority** milestone, after decoded-source authority and before any deterministic physical palette claim, must replace or explicitly seed the random initializer and verify repeatable palette identity. This issue does not change the seven source-policy classifications.

## B11. Final decision table

| Decision | Status | Exact missing decision | Owner | Required decision | E3.64 blocker |
|----------|--------|------------------------|-------|-------------------|---------------|
| Canonical colour space | DEFERRED | Named physical space and complete characteristics | Product Colour Authority + Engine 3 Architecture | Approve space, primaries, white point, transfer, range, encoding, version | No canonical decoded colour |
| Tagged profiles | DEFERRED | Profile/component allowlist and exact conversion contract | Product Colour Authority + Engine 3 Architecture | Approve matrix, conversion intent/authority/version, gamut and failure rules | No tagged interpretation |
| Untagged input | DEFERRED | Default named interpretation, explicit-policy requirement, or permanent rejection | Product Colour Authority + Engine 3 Architecture | Approve exactly one rule and provenance/failure behavior | Untagged input fails closed |
| Wide gamut | DEFERRED | Display P3/other wide-gamut preservation, conversion, or rejection | Product Colour Authority + Engine 3 Architecture + Artwork Product | Approve profiles and deterministic gamut behavior | Wide-gamut input fails closed |
| Alpha semantics | DEFERRED | Transparent/partial-alpha physical artwork semantics | Artwork Product Semantics + Engine 3 Artwork Architecture | Approve paintability, quantisation, region, palette, compositing, storage, and opacity rules | Alpha-bearing input fails closed |
| Colour precision | DEFERRED | Canonical numeric/transfer/rounding/equality contract | Product Colour Authority + Engine 3 Architecture + Palette/Export Contract Owners | Approve complete representation after/together with colour and alpha | No physical colour type or palette identity |
| Resource limits | DEFERRED | Measured numeric source/decode/memory/runtime envelope | Product Platform + Performance + Security | Benchmark representative sources on minimum hardware and approve thresholds | No bounded production allocation |

## B12. Approved, deferred, and rejected decisions

### Approved

None of the seven positive policies.

Previously approved architectural constraints remain in force: immutable snapshot input, Import ownership, deterministic/versioned interpretation requirement, exactly-once conversion for future supported alternates, existing GE3 error authority, and fail-closed validation boundaries.

### Deferred

All seven decisions in §B11.

### Rejected

None of the seven decision topics is wholly rejected; each lacks a positive product choice.

The following candidate behaviors remain explicitly rejected by prior authority:

- DeviceRGB as physical authority;
- implicit sRGB for untagged input;
- display-dependent/profile-dependent physical conversion;
- silent wide-gamut clipping or conversion;
- legacy white alpha compositing;
- implicit alpha discard;
- treating Engine 1 `UInt8`/Float representations as canonical precision;
- treating the 25,000-sample K-means cap, thumbnails, caches, fixtures, previews, or region heuristics as import limits;
- unbounded production snapshot/decode allocation.

## B13. E3.64 implications and smallest remaining milestone

E3.64 remains blocked by all seven positive decisions. It cannot implement decoded-source authority without inventing colour, profile, untagged, gamut, alpha, precision, or resource semantics.

The smallest next decision milestone is:

**E3.63C — Owner-Signed Physical Interpretation and Resource Envelope Approval**

It is decision-only and must obtain:

1. one signed Product Colour Authority/Engine 3 Architecture contract covering canonical space, tagged profiles, untagged input, wide gamut, and precision;
2. one signed Artwork Product Semantics contract covering alpha and final-artwork opacity;
3. one measured and signed Product Platform/Performance/Security resource envelope.

Only after all three records are approved may E3.64 be reviewed as unblocked.

**E3.63B outcome:** **COMPLETE — OUTCOME B. All seven policies remain DEFERRED. E3.64 remains blocked.**

---

# E3.63B — FINAL APPROVED POLICY

**Authority date:** 2026-08-11
**Status:** Product policy approved; E3.64 may proceed after review
**Scope:** Final policy authority only; no source resolution, decoding, colour conversion, alpha compositing, raster, palette, geometry, labels, Publication, Export, `.jeska`, or R6 implementation

This section records product decisions supplied after the repository-only E3.63B review. It is the latest controlling authority for future Engine 3 Import work. The E3.63A audit and earlier E3.63B Outcome B review remain above as the historical record of what the repository could establish before product approval.

## C1. Approved decision table

| Decision | Status | Approved policy | Owner | E3.64 consequence |
|----------|--------|-----------------|-------|-------------------|
| Canonical colour space | APPROVED | Device-independent sRGB | Engine 3 Architecture | Implement one canonical sRGB raster authority |
| Tagged profiles | APPROVED | Deterministic conversion of supported profiles to sRGB | Import | Convert exactly once before analysis; reject unsupported/malformed profiles |
| Untagged input | APPROVED | Interpret as sRGB | Import | Assign explicit sRGB semantics; use no platform default |
| Wide gamut | APPROVED | Deterministic conversion to sRGB | Import | Produce one physical colour space; define deterministic gamut handling |
| Alpha | APPROVED | Composite source transparency onto white | Import / Artwork | Produce an opaque physical raster before analysis |
| Precision | APPROVED | Normalized Float32 sRGB components in `[0, 1]` | Engine 3 Architecture | Preserve Float32 through physical raster analysis |
| Resource limits | APPROVED PRINCIPLE | Measure before approving and enforcing numeric limits | Platform / Performance | E3.64 must measure, define, document, and enforce the production envelope |

## C2. Canonical sRGB

**Status: APPROVED**

Engine 3 physical colour authority uses one device-independent sRGB representation.

Canonical interpretation:

- colour space: standard sRGB as defined by IEC 61966-2-1;
- primaries: standard sRGB primaries;
- reference white: D65;
- transfer representation: standard nonlinear sRGB encoding for canonical stored components;
- component model and order: red, green, blue;
- component range: normalized closed range `[0, 1]`;
- component storage precision: Float32;
- alpha: absent from the resulting canonical physical raster because alpha is resolved under §C6;
- policy identity: the future raster-interpretation policy must carry a stable version identifying this canonical sRGB contract.

Linear-light intermediate arithmetic may be used only where the reviewed conversion/compositing specification requires it. Any such intermediate must be explicit and deterministically returned to canonical encoded sRGB Float32 components before the raster becomes Engine 3 authority.

Prohibited:

- `DeviceRGB`;
- display-dependent RGB;
- monitor or display colour spaces;
- user appearance;
- current-display conversion;
- arbitrary platform colour objects as physical authority;
- multiple competing canonical Engine 3 colour spaces.

Physical colour remains distinct from macOS/iPad display rendering.

## C3. Tagged profile conversion

**Status: APPROVED**

Every supported tagged source profile is interpreted from its validated source profile and converted into canonical sRGB.

Contract:

- conversion is deterministic and device-independent;
- conversion occurs exactly once;
- conversion completes before Engine 3 physical analysis;
- output is canonical normalized Float32 sRGB;
- the source profile and conversion-policy/version remain provenance;
- the source profile does not survive as a competing physical authority;
- malformed, contradictory, unreadable, or unsupported profiles fail closed;
- display profiles and UI colour conversion never participate.

E3.64 must freeze and document:

- the initial supported profile/component allowlist;
- the conversion implementation and version;
- rendering intent;
- chromatic adaptation behavior where applicable;
- deterministic out-of-gamut handling;
- validation and structured failure mapping.

These are implementation-contract parameters under the approved convert-to-sRGB product policy; they cannot change the canonical output space.

## C4. Untagged input equals sRGB

**Status: APPROVED**

Untagged PNG/JPEG input is explicitly interpreted as standard sRGB.

This is an Engine 3 product rule, not a Core Graphics or ImageIO fallback.

Contract:

- assign the canonical sRGB interpretation before physical analysis;
- record that the source was untagged and interpreted under the untagged-sRGB policy/version;
- produce the same canonical values for the same source snapshot and policy;
- do not infer `DeviceRGB`, current display space, decoder defaults, or platform-specific implicit semantics.

An untagged source that cannot satisfy the approved RGB/component and raster integrity contract fails closed.

## C5. Wide-gamut conversion to sRGB

**Status: APPROVED**

Supported wide-gamut sources, including supported Display P3 input, are deterministically converted into canonical sRGB before Engine 3 analysis.

Contract:

- canonical Engine 3 authority remains sRGB;
- Display P3 is not preserved as a second physical authority;
- source values are interpreted under their validated source profile;
- conversion is device-independent, exactly once, and versioned;
- out-of-sRGB-gamut handling must be explicit and deterministic;
- unsupported wide-gamut profiles fail closed;
- no display conversion or silent implementation-dependent clipping is permitted.

E3.64 must document and test the fixed gamut-handling rule before admitting wide-gamut production input.

## C6. Alpha compositing onto white

**Status: APPROVED**

Jeska Engine 3 physical artwork is opaque. Source transparency is deterministically composited against canonical sRGB white during raster interpretation.

Canonical background:

```text
sRGB white = red 1.0, green 1.0, blue 1.0
```

Contract:

- fully transparent source pixels become canonical white;
- partially transparent source pixels are resolved by deterministic source-over-white compositing;
- source colour is interpreted under its approved profile policy before final canonical authority is exposed;
- premultiplied source representations must be handled explicitly; accidental double premultiplication is prohibited;
- hidden RGB under zero alpha cannot affect output;
- resulting physical raster contains no downstream alpha dimension;
- alpha does not independently participate in quantisation, region creation, palette identity, paint numbers, or physical artwork;
- Engine 3 semantic analysis sees only the resulting opaque canonical sRGB raster;
- the interpretation policy records that white compositing was applied.

E3.64 must freeze the exact deterministic compositing arithmetic, including any linear-light intermediate and conversion order, as part of the raster-interpretation policy. It must not rely on CGContext defaults.

This product approval independently selects white compositing. It does not promote `PixelBuffer` or its legacy `DeviceRGB` implementation into Engine 3 authority.

## C7. Float32 normalized processing

**Status: APPROVED**

Canonical Engine 3 physical raster processing uses three normalized Float32 components:

```text
red:   Float32 in [0, 1]
green: Float32 in [0, 1]
blue:  Float32 in [0, 1]
```

Rules:

- canonical values carry the sRGB meaning defined in §C2;
- conversion into canonical raster storage clamps or rejects only according to the reviewed conversion contract, never through an implicit platform behavior;
- no premature UInt8 quantisation is permitted;
- Float32 precision is retained through Engine 3 physical raster analysis;
- exact canonical pixel equality compares the stored canonical Float32 component bit patterns produced by the same reviewed policy/version;
- analytical similarity is separate from identity equality and must use an explicitly defined deterministic metric;
- non-finite values and values outside the admitted canonical range are invalid;
- the physical raster is opaque and therefore stores no alpha component.

Conversion to a final palette/export representation occurs only at the future palette/materialisation boundary. That milestone must define deterministic rounding, tie behavior, equality, palette identity, and serialization. E3.63B does not materialise a palette.

## C8. Resource-limit measurement requirement

**Status: APPROVED PRINCIPLE**

Engine 3 production Import must enforce explicit, deterministic resource limits. Numeric values are not approved by E3.63B and must not be invented.

E3.64 must contain a measurement and limit-definition phase before production enforcement is considered complete.

Required measurements:

- encoded source-file bytes;
- decoded width;
- decoded height;
- total pixel count;
- canonical decoded raster bytes;
- peak working memory where practical;
- representative generation runtime where relevant to selecting the envelope.

Measurement basis:

- current Mac Studio performance;
- minimum supported Studio hardware assumptions;
- representative Jeska artwork;
- target iPad package consumption constraints;
- memory safety;
- deterministic fail-closed behavior.

The approved numeric envelope must eventually define:

- maximum encoded source bytes;
- maximum width;
- maximum height;
- maximum total pixels;
- maximum canonical decoded bytes;
- any required peak working-memory multiplier or budget;
- overflow-safe validation order;
- structured `resourceLimitExceeded` behavior.

Until measurement and approval:

- unbounded allocation remains prohibited;
- no arbitrary hard-coded numeric limit is permitted;
- no production decoder may allocate from unvalidated dimensions;
- overflow and impossible-dimension checks remain mandatory;
- exceeding a subsequently approved limit must fail before expensive allocation where possible and never yield partial authority.

Engine 1’s 25,000-sample K-means cap is a downstream algorithmic sampling limit. It is not an Engine 3 source-byte, dimension, pixel-count, decoded-memory, or Import resource limit.

## C9. Cross-policy raster pipeline

The approved physical interpretation pipeline is:

```text
source
    → immutable encoded source snapshot
    → validated PNG/JPEG format decode
    → orientation normalisation
    → source colour-profile interpretation
    → deterministic canonical sRGB conversion
    → deterministic alpha compositing onto canonical sRGB white
    → normalized opaque Float32 sRGB raster
    → Engine 3 physical analysis
```

Canonical raster properties:

- validated positive dimensions;
- approved resource envelope;
- top-left origin;
- positive X to the right;
- positive Y downward;
- row-major indexing;
- deterministic pixel access;
- canonical device-independent sRGB;
- normalized Float32 red/green/blue components in `[0, 1]`;
- opaque;
- bound to immutable source snapshot and interpretation-policy provenance.

The same immutable source snapshot and same policy/version must produce the same raster values independently of display, monitor, appearance, locale, timezone, current time, randomness, or unrecorded platform state.

## C10. Identity policy

The E3.63 identity decisions remain approved:

- Source Identity is reference-derived and configuration-independent;
- configuration remains separate from Source Identity;
- Run Identity distinguishes generation attempts;
- the complete encoded source snapshot is immutable and acquired before decoding;
- a source snapshot is bound once within a run;
- no `ImportedImage` UUID or import date becomes Engine 3 identity;
- no content hash or source-revision ID is introduced at this stage;
- interpretation-policy/version provenance is bound to the decoded authority without replacing Source Identity.

## C11. Provider ownership

Import retains ownership of:

- typed source reference and descriptor construction;
- Source Identity derivation/binding;
- immutable encoded source snapshot acquisition;
- source/raster validation;
- raster-provider construction;
- interpretation-policy binding;
- validated decoded-source authority construction when separately implemented.

Runtime Composer consumes already validated authority. It does not parse references, read files, decode images, choose colour/alpha policy, or construct Import providers from unrelated caller inputs.

## C12. Engine 1 boundary

Engine 1 remains legacy downstream infrastructure:

```text
CGImage
    → PixelBuffer
    → normalized legacy RGB
    → K-means
```

It is not Engine 3 source, raster, colour, alpha, identity, or provider authority.

The future boundary remains:

```text
Engine 3 decoded-source authority
    → separately reviewed legacy adapter
    → Engine 1 consumer
```

Engine 1’s K-means++ use of `SystemRandomNumberGenerator` and `Float.random` remains a separate downstream determinism issue. A later Deterministic Physical Palette Authority milestone must resolve it before deterministic physical palette output is claimed.

No Engine 1 change is authorised by E3.63B.

## C13. E3.64 implementation prerequisites

E3.64 may proceed only after review accepts this policy section. Its authorised work must remain within the separately approved E3.64 scope.

Before production decoded-source enforcement is complete, E3.64 must:

1. encode a stable raster-interpretation policy/version for canonical sRGB, untagged-sRGB, profile conversion, wide-gamut handling, white compositing, Float32 storage, and limits;
2. define the initial supported tagged-profile/component allowlist;
3. freeze deterministic conversion, rendering-intent, chromatic-adaptation, gamut, and compositing behavior without display dependence;
4. define normalized Float32 raster invariants, invalid-value handling, exact pixel equality, coordinate/layout, and overflow-safe byte calculations;
5. perform the required resource measurements and obtain Platform/Performance approval for numeric limits before hard-coding or enforcing production values;
6. map failures through existing `GenerationEngine3ContractError` authority and the approved Import structured reasons;
7. specify deterministic test fixtures only after the reviewed conversion/compositing rules and measured limits are available;
8. preserve Source Identity, configuration, Run Identity, immutable snapshot, Import ownership, and Runtime Composer boundaries;
9. avoid using `ImageImportService`, `PixelBuffer`, Engine 1, display colour, or legacy white compositing as the new authority;
10. remain outside palette, geometry, labels, Publication, Export, package-writer, `.jeska`, and R6 implementation.

E3.64 is unblocked for reviewed implementation planning by these product decisions. This E3.63B milestone itself implements none of them.

**Final E3.63B status:** **COMPLETE — APPROVED. All seven product policies now have controlling authority.**
