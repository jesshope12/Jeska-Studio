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
