# Engine 3 Import Physical Raster Interpretation

**Milestone:** E3.64A — Final Physical Raster Interpretation Decisions
**Status:** Complete — implementation unblocked for E3.64 development and measurement; production resource limits remain pending approval
**Policy identity:** `ge3.physical-raster.v1`
**Date:** 2026-08-11
**Authority:** Implementation contract only; no decoder, raster provider, palette, geometry, labels, Publication, Export, package, or R6 implementation

---

## 1. Purpose

This document freezes the physical colour-profile, wide-gamut, alpha, numeric, coordinate, determinism, policy-version, resource-measurement, and failure contracts required by E3.64.

It does not implement a decoder. It does not make `ImageImportService`, `PixelBuffer`, `CGContext`, Core Graphics colour conversion, Engine 1, Runtime Composer, Publication, Export, or a display profile into Engine 3 physical authority.

The contract is intentionally narrow:

- containers remain PNG and JPEG;
- the physical component model is RGB with optional source alpha;
- the only tagged colour families are standard sRGB and Display P3;
- canonical physical colour is opaque, nonlinear encoded sRGB stored as normalized `Float32` red, green, and blue;
- unsupported or ambiguous input fails closed.

---

## 2. Relationship to E3.63B

The final approved E3.63B policy remains controlling:

- canonical physical colour is device-independent IEC 61966-2-1 sRGB;
- supported tagged profiles convert exactly once to canonical sRGB;
- untagged PNG/JPEG is interpreted as sRGB;
- supported wide-gamut input converts to sRGB;
- physical artwork is opaque;
- source alpha composites against canonical white;
- canonical storage is normalized `Float32` RGB;
- resource limits must be explicit and measurement-driven.

E3.64A does not reopen those product choices. It supplies the technical parameters E3.63B deliberately left to E3.64.

Historical E3.63A and E3.63B text remains unchanged in `ENGINE3_IMPORT_COLOUR_ALPHA_RESOURCE_POLICY.md`.

---

## 3. Profile allowlist

### 3.1 Accepted families

The initial allowlist contains exactly:

1. **standard sRGB**, IEC 61966-2-1, RGB, D65, standard sRGB transfer; and
2. **Display P3**, RGB, Display P3 primaries, D65, standard sRGB transfer.

The initial embedded-ICC payload registry is deliberately finite. Under policy v1, an embedded profile is accepted only when the SHA-256 digest of its complete embedded ICC payload is one of:

| Family | Payload evidence | Byte count | SHA-256 |
|--------|------------------|-----------:|---------|
| sRGB | macOS 26.5 `kCGColorSpaceSRGB` canonical payload | 3144 | `2b3aa1645779a9e634744faf9b01e9102b0c9b88fd6deced7934df86b949af7e` |
| Display P3 | macOS 26.5 `kCGColorSpaceDisplayP3` | 536 | `0ff6958f98684c61f6bbdce1368ddeaf3873baf84545baba482e920d92a914c0` |

This is the smallest practical initial registry supported by the current platform. The repository contains no embedded-ICC test asset: ImageIO materializes the untagged `test-gradient.jpg` in a named sRGB space, but the encoded JPEG contains no `ICC_PROFILE` payload. That inferred `CGColorSpace` must not be mistaken for embedded-profile evidence. A profile description, filename, localized name, `kCGImagePropertyProfileName`, or `CGColorSpaceGetName` result is not sufficient identification. A later profile payload may be semantically sRGB or Display P3 but remains unsupported until its exact payload is reviewed and added by a new interpretation-policy version.

The profile digest identifies profile metadata only. It is not a source-image hash, Source Identity, or source-revision hash.

### 3.2 Accepted non-ICC declarations

- A valid PNG `sRGB` chunk declares the standard sRGB family.
- A valid JPEG Exif sRGB declaration may corroborate sRGB.
- Absence of an ICC payload is handled by the untagged-sRGB rule in §6.
- PNG `gAMA`/`cHRM` or JPEG metadata that exactly corroborates the selected sRGB family is accepted as corroboration only; it does not define another conversion.

### 3.3 Rejected families and models

Policy v1 rejects:

- every ICC payload not in the finite registry;
- arbitrary or custom ICC profiles, including profiles whose names claim sRGB or Display P3 but whose payload is not registered;
- ICC LUT/device-link/proofing profiles;
- grayscale and grayscale-plus-alpha;
- CMYK, YCCK, Lab, XYZ, DeviceN, indexed colour as a physical component model, and every unsupported model;
- Adobe RGB, ProPhoto RGB, Rec. 2020, DCI-P3, HDR/PQ/HLG, extended-range spaces, and all other wide-gamut families;
- floating-point source components and decoded source components outside their declared finite range.

JPEG codec-internal YCbCr reconstruction is not a separate physical colour model: a supported JPEG must resolve to the validated three-component RGB family before physical interpretation. YCCK/CMYK JPEG is rejected.

### 3.4 Malformed and contradictory metadata

Fail closed when:

- an ICC payload is truncated, structurally invalid, unreadable, or has inconsistent declared size, signature, component count, or model;
- the encoded container and the decoder disagree about profile presence, component model, alpha, dimensions, or orientation;
- multiple colour declarations resolve to different families;
- registered-profile bytes are present with metadata declaring a different family;
- a nonstandard `gAMA`/`cHRM`, Exif colour declaration, or similar colour metadata contradicts the selected family.

Equivalent corroborating declarations do not cause a second conversion. Ambiguity never falls back to a display space, `DeviceRGB`, profile name, or decoder default.

---

## 4. Tagged profile interpretation

Profile identification is performed from the immutable encoded source snapshot before authoritative pixel conversion:

1. inspect the PNG/JPEG container and all relevant colour declarations;
2. extract the complete embedded ICC payload, if present;
3. validate ICC structure and require an RGB three-component profile;
4. compute SHA-256 over the exact embedded ICC payload and look it up in the policy-v1 registry;
5. corroborate the selected family against other container metadata and the decoded image model;
6. reject malformed, unsupported, or contradictory input;
7. interpret source samples by the normative family definition below, not by executing arbitrary profile tags.

`CGColorSpaceGetName` is documented to recognize ICC spaces equivalent to named system spaces, and `CGColorSpaceCopyICCData` can expose profile data from a `CGColorSpace`. They may be used as corroborating platform evidence. They do not replace raw embedded-payload validation because platform normalization or equivalence behavior is not the policy identity.

Tagged standard sRGB is interpreted directly as encoded sRGB. It is not converted through a colour-management module and must not receive a second transfer or primary conversion.

Tagged Display P3 is converted by §5.

---

## 5. Display P3 conversion

### 5.1 Normative spaces and transfer

Display P3 uses:

- red primary `(x: 0.680, y: 0.320)`;
- green primary `(x: 0.265, y: 0.690)`;
- blue primary `(x: 0.150, y: 0.060)`;
- D65 white `(x: 0.3127, y: 0.3290)`;
- the standard sRGB component transfer function.

Destination sRGB uses:

- red primary `(0.640, 0.330)`;
- green primary `(0.300, 0.600)`;
- blue primary `(0.150, 0.060)`;
- the same D65 white;
- the standard sRGB component transfer function.

For an encoded component `E` in `[0, 1]`, the exact transfer decode is:

```text
linear(E) =
    E / 12.92                              when E <= 0.04045
    ((E + 0.055) / 1.055) ^ 2.4           otherwise
```

For a linear component `L` in `[0, 1]`, the exact transfer encode is:

```text
encoded(L) =
    12.92 * L                              when L <= 0.0031308
    1.055 * (L ^ (1 / 2.4)) - 0.055       otherwise
```

Decimal constants above are exact decimal rationals for policy purposes.

### 5.2 Primary transformation

After transfer decoding, transform linear Display P3 RGB to linear sRGB with this policy-v1 binary64 matrix. Hexadecimal constants are normative:

```text
|  0x1.3995adecae757p+0   -0x1.ccad6f6573abcp-3    0                    |
| -0x1.5887d3a184d2ep-5    0x1.0ac43e9d0c269p+0    0                    |
| -0x1.41bddfaf4a27bp-6   -0x1.4217debed3e32p-4    0x1.1928756aaa66dp+0 |
```

Equivalent decimal values are:

```text
|  1.2249401762805598   -0.22494017628055996   0                  |
| -0.042056954709688163  1.0420569547096881    0                  |
| -0.019637554590334432 -0.078636045550631889  1.0982736001409663 |
```

For each row, evaluate products left-to-right and additions left-to-right in IEEE-754 binary64, round-to-nearest ties-to-even after every primitive operation, disable fused multiply-add and reassociation, and use no extended-precision register state.

### 5.3 Rendering intent, white point, and gamut

- **Intent:** relative colorimetric.
- **Black-point compensation:** off.
- **White-point adaptation:** none. Source and destination normative spaces are both D65. ICC profiles use a D50 profile-connection space internally, but policy v1 identifies an approved payload and executes the normative D65 encoding directly; it does not execute profile PCS transforms.
- **Out-of-gamut handling:** independently clamp each transformed linear sRGB component to the closed interval `[0, 1]`.
- **Gamut compression/perceptual mapping:** none.
- **Display/user state:** none.

The linear clamp occurs after the P3-to-sRGB matrix and before alpha compositing. This is the policy’s exact relative-colorimetric boundary rule; no CMM-specific gamut mapping is allowed.

### 5.4 Precision and deterministic implementation

The normative colour/compositing arithmetic is the **GE3 Physical Raster Math Kernel v1**, part of policy `ge3.physical-raster.v1`.

- Source integer samples are normalized to binary64 using round-to-nearest ties-to-even.
- Transfer powers must be correctly rounded to binary64. Platform `pow` is not authoritative unless conformance proves the required result for every admitted sample path.
- All intermediate arithmetic is strict binary64 with the explicit operation order in this document.
- FMA contraction, fast-math reassociation, implicit extended range, and GPU/display conversion are prohibited.
- The final encoded component is converted once to binary32 using round-to-nearest ties-to-even.
- Negative zero is canonicalized to positive zero.

An implementation may optimize only when it proves bit-for-bit identity with the normative kernel and versioned golden vectors.

### 5.5 Core Graphics and ColorSync limitation

The installed SDK exposes explicit rendering intents through `CGColorConversionInfoCreateFromList`, calibrated source/destination spaces, optional black-point compensation, transfer-curve size, and fixed/float buffer formats. It does not document:

- the exact CMM algorithm/version;
- chromatic-adaptation arithmetic;
- destination gamut-boundary arithmetic;
- transfer-function approximation;
- intermediate precision or rounding;
- cross-OS bit identity.

Apple documentation also describes converted colours as matching or “closely approximating” the source. Consequently, ColorSync, `CGColor.converted`, `CGColorConversionInfoConvertData`, and `CGContext` conversion may be useful for diagnostics but cannot define physical pixels for policy v1.

---

## 6. Untagged input

An otherwise valid RGB PNG or JPEG with no embedded ICC payload and no contradictory colour declaration is explicitly interpreted as standard sRGB.

This is a Jeska rule, not an ImageIO fallback:

- assign standard sRGB before analysis;
- record provenance `untaggedInterpretedAsSRGB`;
- apply no primary conversion;
- use the same transfer, alpha, precision, coordinate, and validity rules as tagged sRGB;
- reject non-RGB or contradictory metadata.

---

## 7. Alpha semantics

The canonical raster is opaque. Alpha is source coverage used only during interpretation and is not stored downstream.

### 7.1 Alpha value

- Integer alpha sample `A` at declared maximum `Amax` becomes `a = A / Amax` in strict binary64.
- `a` must be finite and in `[0, 1]`; otherwise fail `invalidAlpha`.
- Alpha is linear coverage. It never receives an sRGB transfer function.
- No alpha channel is equivalent to `a = 1`.

### 7.2 Straight and premultiplied input

Straight source RGB is used directly.

For premultiplied source RGB:

- if `a == 0`, do not read, validate, divide, convert, or otherwise use hidden RGB; emit linear white;
- if `a > 0`, recover each straight encoded source component as `premultipliedComponent / a` in strict binary64 before colour conversion;
- a premultiplied component that is non-finite, negative, greater than `a`, or produces a straight component outside `[0, 1]` is invalid raster data;
- double premultiplication and compositing premultiplied encoded values directly are prohibited.

### 7.3 Edge cases

- `a == 0`: output is exactly `(1, 1, 1)`; hidden RGB cannot affect the pixel or its success path.
- `a == 1`: output equals the canonicalized source RGB after the single final `Float32` rounding.
- `0 < a < 1`: use §8.
- non-finite/out-of-range alpha: fail closed; do not clamp.
- non-finite colour at nonzero alpha: fail closed.

---

## 8. Exact compositing order

The logical operation order is:

```text
immutable encoded bytes
→ validate PNG/JPEG container and metadata
→ decode source integer samples without display conversion
→ normalize orientation to upright top-left coordinates
→ validate/select sRGB or Display P3 interpretation
→ resolve straight source components
→ decode source transfer to linear RGB
→ transform Display P3 linear RGB to linear sRGB when required
→ clamp transformed linear sRGB to [0, 1]
→ source-over composite against linear sRGB white
→ encode the result with the standard sRGB transfer
→ independently clamp each encoded component to [0, 1]
→ round once to canonical Float32 RGB
```

For each linear sRGB component `Cs` and partial alpha `a`, evaluate:

```text
oneMinusA = round64(1 - a)
sourceTerm = round64(a * Cs)
whiteTerm = round64(oneMinusA * 1)
Co = round64(sourceTerm + whiteTerm)
```

Canonical white is linear and encoded `(1, 1, 1)`.

Encoded-sRGB compositing is rejected because it produces a different, physically darker result for partial transparency. `CGContext` default blending is not authority.

A fused implementation may avoid an intermediate encode/decode between P3 conversion and compositing only if its output is bit-identical to this specified logical order.

---

## 9. Canonical Float32 representation

Every authoritative pixel stores exactly:

```text
red:   finite Float32 encoded-sRGB component in [0, 1]
green: finite Float32 encoded-sRGB component in [0, 1]
blue:  finite Float32 encoded-sRGB component in [0, 1]
```

Rules:

- channel order is RGB;
- stored values use the nonlinear IEC sRGB transfer;
- alpha is absent;
- no premature `UInt8` quantization is permitted;
- non-finite or out-of-range authoritative components are invalid;
- exact identity is equality of the three canonical binary32 bit patterns;
- analytical colour similarity remains a later, separate policy;
- logical payload size is 12 bytes per pixel, while resource measurement must record actual allocated stride/padding rather than assume a packed `SIMD3<Float>` layout.

---

## 10. Coordinate system

The E3.62/E3.63 coordinate contract remains unchanged:

- orientation is physically normalized first;
- origin is top-left;
- positive X is right;
- positive Y is down;
- dimensions are post-orientation width and height;
- traversal is row-major;
- conceptual index is `y * width + x`;
- arithmetic is overflow-checked;
- out-of-bounds coordinates fail rather than clamp or wrap.

Temporary codec, `CGImage`, or `CGContext` layouts cannot change this semantic order.

---

## 11. Determinism

The contract is:

```text
same immutable encoded bytes
+ same ge3.physical-raster policy version
= same dimensions, coordinates, and canonical Float32 bit patterns
```

The result must not depend on display, monitor, display ICC profile, user appearance, locale, timezone, current time, random state, current working directory, mutable filesystem state after snapshot, GPU/display path, or undocumented platform defaults.

The policy-version record includes its conforming decoder/math implementation identity; that identity is not an additional unrecorded input. ImageIO may provide PNG/JPEG container parsing and sample decode only under that recorded implementation/runtime identity. Its headers expose caching, float, metadata, and decode controls, but do not promise cross-OS bit-identical PNG/JPEG sample output. E3.64 must therefore:

1. set every relevant ImageIO option explicitly;
2. prohibit implicit colour conversion and tone mapping;
3. record the decoder backend, OS build, and framework implementation version in diagnostic provenance;
4. pass versioned decoded-sample and final-raster golden vectors;
5. treat a backend/OS change that alters any authoritative bit as a policy-version change or reject that runtime.

If ImageIO cannot expose the admitted source samples without an undocumented colour conversion, that source fails `conversionFailure`; a `CGContext` redraw is not a fallback.

---

## 12. Policy version

The immutable initial identity is:

```text
ge3.physical-raster.v1
```

It covers:

- PNG/JPEG and RGB component admission assumptions used by raster interpretation;
- exact ICC payload registry;
- tagged/untagged family selection;
- sRGB and Display P3 definitions;
- rendering intent, white handling, gamut clipping, transfer functions, and strict numeric kernel;
- straight/premultiplied normalization and alpha arithmetic;
- canonical Float32 representation;
- orientation and coordinate semantics;
- decoder-conformance requirements;
- resource-policy identity, even while numeric values are marked pending.

The decoded raster must record this policy identity plus source profile family/digest or untagged-sRGB provenance and whether white compositing was applied.

Changing any covered rule requires a new policy version. Adding a profile payload also requires a new version. A decoder/framework update may retain v1 only if all normative golden outputs remain bit-identical; otherwise it requires a new version.

No source-image content hash or source-revision identity is introduced.

---

## 13. Resource measurement protocol

### 13.1 Fixture set

The authoritative representative set is the seven real-artwork registry in `Documentation/TEST_ARTWORK.md`:

- Cherry Blossom Garden;
- Lavender Fields;
- Forest Path;
- Mountain Lake;
- Lighthouse;
- Rose Garden;
- Woodland Animals.

Those files are documented as private/external and are not present at the documented local path on the inspected host. Before deriving limits, the measurement manifest must bind the exact immutable file used for every registry entry and include at least:

- PNG and JPEG;
- untagged and registered sRGB;
- registered Display P3;
- opaque and partial-alpha artwork;
- ordinary and rotated orientation;
- the largest genuine production candidate currently expected;
- varied gradients, flat areas, dark tones, fine detail, architecture, portrait/character, and natural texture.

The committed benchmark category files are all 1×1 untagged placeholders and are excluded from resource-limit derivation.

The temporary instrumentation corpus is:

- `TestAssets/test-gradient.png` — 400×300, untagged, opaque PNG;
- `TestAssets/test-gradient.jpg` — 400×300, untagged opaque JPEG; ImageIO's inferred named sRGB space is not an embedded profile;
- `TestAssets/test-transparent.png` — 400×300, untagged alpha PNG.

`test-quadrants.png` and the 1×1 placeholders may test correctness only. No temporary or synthetic fixture may determine a production limit.

### 13.2 Per-fixture source and decode record

Record:

- encoded bytes in bytes and MiB;
- detected container and variant;
- encoded and post-orientation width/height;
- orientation declaration;
- profile presence, family, exact profile digest, and contradictory metadata result;
- colour model, source depth, alpha presence, and alpha representation;
- decoded pixel count;
- logical canonical raster bytes (`pixels * 3 * 4`);
- actual raster allocation bytes, row stride, and padding;
- metadata, decode, orientation, conversion, compositing, and total duration separately.

### 13.3 Memory record

Use an otherwise idle, release-configured, non-debug process. Record:

- quiescent baseline physical footprint before snapshot acquisition;
- footprint after immutable snapshot acquisition;
- peak during metadata/decode;
- peak during orientation;
- peak during profile conversion/compositing;
- retained final-raster footprint;
- process high-water physical footprint and allocation high-water mark where tooling exposes them.

`peak working memory` is the maximum measured process physical footprint during the operation minus the quiescent baseline. Sample physical footprint at no slower than 10 ms and corroborate each fixture at least once with Instruments Allocations/VM Tracker. Report sampling interval and acknowledge that sampled peaks are lower bounds if instrumentation cannot provide an exact high-water counter.

Do not substitute logical raster bytes for measured process memory. Snapshot, decoder cache, temporary component buffers, profile parsing, orientation, and final raster must be separable in the stage record.

### 13.4 Repetition and warm/cold behavior

For every fixture/hardware/OS/build tuple:

1. perform five cold-process runs, each in a newly launched process; report the first run separately because filesystem page-cache state is not controllable;
2. perform two unrecorded warm-up iterations in one process;
3. perform twenty recorded warm iterations;
4. remove ImageIO decode caches explicitly between iterations when measuring cold decode behavior;
5. retain raw chronological samples.

Do not claim an OS-cache-cold run unless the cache state was actually established and documented.

### 13.5 Units and statistics

- bytes are exact integers;
- KiB/MiB/GiB use powers of 1024;
- duration is captured in monotonic nanoseconds and reported in milliseconds;
- report minimum, median, p95, maximum, and all raw samples;
- memory reports baseline, stage deltas, and peak in bytes/MiB.

No valid outlier is discarded. A sample affected by a documented external disturbance may be flagged and repeated, but remains in the raw record. Decode failure, memory pressure, or termination is a result, not an outlier.

### 13.6 Hardware

The inspected current development host is:

- MacBook Air `MacBookAir10,1`;
- Apple M1, 8 cores;
- 8 GB memory;
- macOS 26.5.2 build 25F84.

The repository does not document a minimum supported Studio Mac hardware tier or a target iPad model/memory budget. Measurement must add:

- the minimum approved Studio Mac;
- the current production Studio Mac if different from the inspected host;
- each target iPad class whose documented memory/package constraints can affect production artwork.

iPad display colour is never measurement or physical-colour authority. If iPad does not decode the Studio physical raster, its package/runtime measurements constrain downstream asset size only and must not be misreported as Studio import memory.

### 13.7 Generation runtime

When an Engine 3 path can lawfully consume the decoded authority, run each real fixture through the relevant fixed generation configuration and record total and stage runtime plus peak memory. Until then, legacy Engine 1 timing is context only and cannot set the Engine 3 import envelope.

### 13.8 Limit derivation

The required sequence is:

```text
MEASURE → ANALYSE → PROPOSE → REVIEW → ENFORCE
```

The proposal must:

1. cover every valid representative fixture;
2. use the maximum valid measured dimensions, pixels, bytes, peak working memory, and runtime distribution;
3. state explicit engineering headroom justified by observed variance and platform budget;
4. remain below the reviewed minimum-hardware memory budget;
5. define overflow-safe preflight order;
6. be reviewed by Platform, Performance, and Security.

No percentile, headroom factor, or rounded threshold becomes policy merely by appearing in measurement output.

---

## 14. Numeric resource-limit policy

All production numeric values are:

```text
maximum encoded bytes:          PENDING MEASUREMENT
maximum width:                  PENDING MEASUREMENT
maximum height:                 PENDING MEASUREMENT
maximum decoded pixels:         PENDING MEASUREMENT
maximum canonical raster bytes: PENDING MEASUREMENT
maximum peak working memory:    PENDING MEASUREMENT
generation runtime envelope:    PENDING MEASUREMENT
```

E3.64 is the implementation/measurement milestone. It may build measurement-only infrastructure and exercise the finite manifest, but production decode remains disabled until reviewed limits exist.

Unbounded allocation is prohibited. Before approved limits exist:

- metadata arithmetic and allocation sizes remain overflow-checked;
- impossible/zero dimensions fail;
- measurement tooling accepts only explicitly manifested fixtures;
- any technically necessary temporary guard is named `developmentSafetyGuard`, is unavailable in production, is not a product limit, and must be removed or replaced after review;
- no thumbnail, preview, cache size, 25,000-sample K-means cap, placeholder dimension, or synthetic fixture becomes an import limit.

---

## 15. Error mapping

All failures use the existing `GenerationEngine3ContractError` authority with:

- domain: Import;
- kind: `contractUnmet` unless an existing admission/ownership kind is the actual boundary;
- one Import-owned structured reason plus diagnostic detail;
- no parallel `Error` hierarchy.

| Condition | Structured reason | Existing-authority alignment |
|-----------|-------------------|------------------------------|
| Valid ICC/profile declaration is not allowlisted | `unsupportedProfile` | specialization of approved `unsupportedColourSpace` |
| ICC/profile declaration is malformed or contradictory | `malformedProfile` | specialization of approved `invalidColourProfile` |
| Grayscale, CMYK, Lab, indexed physical model, unsupported RGB model, or other model | `unsupportedColourModel` | specialization of approved `unsupportedColourSpace` |
| Profile/sample conversion or normative-kernel execution cannot complete | `conversionFailure` | Import interpretation failure; no fallback |
| Alpha is non-finite, out of range, or inconsistent with premultiplied samples | `invalidAlpha` | specialization of approved `invalidRaster` |
| A used source/intermediate/final colour component is non-finite | `nonFiniteColour` | specialization of approved `invalidRaster` |
| Any approved source/dimension/pixel/raster/working-memory limit is exceeded | `resourceLimitExceeded` | existing approved reason |

Container corruption remains `decodeFailure`; impossible dimensions remain `invalidDimensions`; inconsistent decoded layout remains `invalidRaster`.

The specialization names above must be represented inside the single approved Import structured-reason value. They do not become separate top-level error types.

---

## 16. Cross-platform requirements

**Physical canonical colour** is the versioned, opaque sRGB `Float32` raster produced on macOS and used as Engine 3 authority.

**Display rendering** is a presentation adapter that may convert canonical sRGB to the current macOS or iPad display. It must not mutate, reinterpret, renumber, or replace physical values.

Requirements:

- no Mac or iPad display profile participates in import;
- no iPad panel gamut becomes physical authority;
- Studio records the physical interpretation policy independently from UI appearance;
- downstream iPad rendering may adapt for display only;
- a display conversion cannot alter canonical physical identity;
- no package or Export format change is authorized here.

---

## 17. E3.64 implementation prerequisites

E3.64 may begin after review of this contract. It must:

1. implement or bind the immutable policy identity `ge3.physical-raster.v1`;
2. preserve exact v1 ICC registry payload identities and raw-snapshot validation;
3. qualify a PNG/JPEG sample decoder without display conversion or undocumented colour fallback;
4. implement the GE3 Physical Raster Math Kernel v1 and bit-exact golden vectors;
5. test sRGB, Display P3 in-gamut/out-of-gamut, alpha 0/1/partial, straight/premultiplied, malformed/unsupported profiles, invalid alpha, non-finite colour, orientation, and coordinates;
6. build measurement-only instrumentation and populate the real-artwork manifest;
7. measure the current host, approved minimum Studio Mac, and documented target-iPad constraints;
8. propose and obtain review for numeric resource limits before production decode is enabled;
9. map failures through the existing GE3 error authority;
10. leave `ImageImportService`, `PixelBuffer`, Engine 1, Runtime Composer, palette, geometry, labels, Publication, Export, package formats, and R6 unchanged unless a later milestone separately authorizes them.

### Decision table

| Area | Status | Final decision | Evidence / rationale | E3.64 consequence |
|------|--------|----------------|----------------------|-------------------|
| Profile allowlist | APPROVED | Exact finite ICC payload registry for standard sRGB and Display P3; RGB only; malformed, contradictory, custom, grayscale, CMYK, indexed physical models, and every other family fail closed | E3.63B approves supported-profile conversion but not breadth; the repository has no embedded-ICC fixture, and ImageIO capability/inference is not product authority | Implement raw profile validation, add policy fixtures, and allow no name/default fallback |
| Wide-gamut conversion | APPROVED | Display P3 transfer decode → fixed linear matrix → per-channel linear sRGB clip; relative colorimetric, no BPC, no white adaptation because both spaces are D65 | Apple/ICC define Display P3 as P3 primaries, D65, sRGB transfer; Apple APIs do not document bit-exact CMM/gamut arithmetic | Implement policy-owned strict math, not ColorSync/CGContext authority |
| Alpha arithmetic | APPROVED | Resolve straight RGB, convert to linear sRGB, source-over linear white, encode sRGB, round once to Float32; alpha 0 ignores hidden RGB; alpha 1 preserves canonical source | E3.63B requires opaque white composite; linear-light source-over gives explicit physical arithmetic and avoids encoded-space darkening | Implement explicit strict arithmetic and premultiplication validation |
| Resource measurement | APPROVED | Seven real-artwork registry plus required profile/alpha/orientation coverage; five cold-process and twenty warm samples; staged physical-footprint/allocation/runtime records; no valid outlier deletion | Repository placeholders are 1×1 and diagnostic images are only 400×300; neither is representative | Build measurement harness and acquire real private fixtures |
| Numeric limits | PENDING MEASUREMENT | No production numbers; use measure → analyse → propose → review → enforce | Repository has no approved source/decode envelope | Production decode remains disabled; only manifest-bounded measurement is allowed |
| Policy version | APPROVED | Immutable `ge3.physical-raster.v1`; raster records policy identity and profile/untagged/composite provenance; any semantic or non-bit-identical backend change creates a new version | E3.63B requires stable versioned interpretation and forbids source-revision hashing | Add policy provenance without hashing source bytes |

### E3.64A conclusion

All physical interpretation mechanics are sufficiently precise for implementation. Remaining work is implementation conformance and the explicitly measurement-driven resource envelope, not an unresolved colour or alpha policy.

**E3.64A = COMPLETE — IMPLEMENTATION UNBLOCKED.**

---

# E3.64 — IMPLEMENTATION

**Milestone:** E3.64 — Import Decoded Source Authority
**Status:** Implementation complete for Import physical decode/measurement; production numeric limits remain pending
**Policy identity:** `ge3.physical-raster.v1`
**Date:** 2026-08-11

This section records the concrete Import implementation that realises E3.64A. All E3.64A history above is preserved unchanged.

## Actual implementation types

| Type | Role |
|------|------|
| `GenerationEngine3SourceReference` | Validated absolute local-file URL (PNG/JPEG only) |
| `GenerationEngine3EncodedSourceSnapshot` | Complete immutable encoded bytes bound to Source Identity |
| `GenerationEngine3SourceSnapshotAcquirer` | Import-owned one-shot local-file acquisition |
| `GenerationEngine3RasterResourceEnvelope` | Explicit caller-supplied `developmentSafetyGuard` (no defaults) |
| `GenerationEngine3RasterProfilePolicy` | Raw PNG/JPEG ICC extraction + finite SHA-256 registry |
| `GenerationEngine3PhysicalRasterMath` | Strict binary64 transfer/matrix/alpha kernel |
| `GenerationEngine3RasterInterpreter` | ImageIO sample decode + policy math + orientation |
| `GenerationEngine3PhysicalRaster` / `GenerationEngine3PhysicalRGB` | Opaque Float32 nonlinear-sRGB authority |
| `GenerationEngine3DecodedSourceAuthority` | Immutable Import decode result + provenance/metrics |
| `GenerationEngine3DecodedSourceFactory` | Sole production construction boundary |
| `GenerationEngine3RasterMeasurementHarness` | Warm-iteration measurement infrastructure |

## Source-reference authority

Completed GE3 admission/validation/provider contracts still require
`GenerationEngine3SourceDescriptor.sourceReference: String` as identity material.

E3.64 resolution:

- retain the String as **compatibility identity material only**;
- make `GenerationEngine3SourceReference` the **sole authoritative Import decode path**;
- `GenerationEngine3DecodedSourceFactory` requires the typed reference and rejects any
  String that does not exactly equal `canonicalString`;
- therefore the opaque String cannot bypass typed validation.

Network, remote-file-host, relative (`baseURL != nil`), and non-PNG/JPEG references fail closed in `GenerationEngine3SourceReference`.

## Snapshot behaviour

`GenerationEngine3SourceSnapshotAcquirer` reads the complete regular file once, checks size against the caller envelope, verifies metadata before/after read, and stores value-semantic `Data`. Later filesystem mutation cannot alter an already-acquired snapshot or its decoded authority.

## Profile registration and ICC identification

Registry (unchanged from E3.64A):

- sRGB SHA-256 `2b3aa1645779a9e634744faf9b01e9102b0c9b88fd6deced7934df86b949af7e` (3144 bytes)
- Display P3 SHA-256 `0ff6958f98684c61f6bbdce1368ddeaf3873baf84545baba482e920d92a914c0` (536 bytes)

Identification uses the exact embedded ICC payload from the immutable snapshot
(PNG `iCCP` zlib payload or JPEG `APP2` `ICC_PROFILE` concatenation). Profile
names / `CGColorSpaceGetName` are never sufficient. Untagged RGB PNG/JPEG with no
embedded ICC becomes `.untaggedSRGB`.

PNG `iCCP` decompression uses libz (`inflateInit2` windowBits 15). Compression.framework
`InputFilter(.zlib)` was measured to reject valid ImageIO-emitted iCCP streams on the
supported host and is therefore not used for profile extraction.

## sRGB path

Tagged registered sRGB and untagged-as-sRGB:

1. normalize integer samples to binary64;
2. unpremultiply when required;
3. decode standard sRGB transfer;
4. skip primary matrix;
5. composite against linear white;
6. encode sRGB transfer;
7. round once to Float32.

## Display P3 path

Tagged registered Display P3:

1. transfer-decode source components;
2. apply the frozen policy-v1 binary64 matrix;
3. clamp linear sRGB to `[0, 1]`;
4. composite / encode / Float32 as above.

## Exact matrix

Normative hex matrix from E3.64A §5.2 is implemented literally in
`GenerationEngine3PhysicalRasterMath.convertDisplayP3ToLinearSRGB`.

## Gamut handling

Relative colorimetric per-channel clamp to `[0, 1]` after the P3 matrix and before alpha compositing. No BPC, no perceptual mapping, no display state.

## Alpha implementation

- alpha is linear coverage, never transfer-encoded;
- `a == 0` emits exact `(1,1,1)` and does not read/use hidden RGB;
- `a == 1` preserves canonicalized source RGB after final Float32 rounding;
- `0 < a < 1` uses linear source-over against white;
- invalid/out-of-range alpha and illegal premultiplied pairs fail `invalidAlpha`.

## Float32 representation

Canonical storage is opaque nonlinear sRGB `Float32` RGB in `[0, 1]`, top-left origin, +X right, +Y down, row-major `y * width + x`, policy identity `ge3.physical-raster.v1`.

## Policy version

`GenerationEngine3RasterInterpretationPolicy.physicalRasterV1` identifier:
`ge3.physical-raster.v1`.

Decoder provenance records:
`imageio+<operatingSystemVersionString>+ge3-physical-raster-math-v1`.

## ImageIO conformance findings

Validated by focused tests and decode guards:

- channel ordering derived from `CGImage.alphaInfo` / bitmap byte order (RGB + optional alpha; 8/16-bit integer only);
- float/indexed/non-RGB models rejected;
- alpha representation distinguished as straight vs premultiplied and unpremultiplied before math;
- orientation read from ImageIO properties and normalized in Import (no thumbnail-transform API);
- embedded ICC taken from container bytes, not ImageIO-inferred names;
- untagged detection is container absence of ICC;
- guard rejects silent ImageIO family conversion (e.g. tagged P3 exposed as named sRGB, or untagged exposed as Display P3).

ImageIO is used only for container/sample decode. Colour conversion authority remains the GE3 math kernel.

## Golden-vector results

Independent offline IEEE-754 binary64 vectors (CPython) were hardcoded as expected
bit patterns and compared to `GenerationEngine3PhysicalRasterMath` on the supported
macOS host. Covered:

- sRGB transfer decode/encode boundaries;
- opaque sRGB Float32 round-trip boundaries;
- Display P3 gray stability;
- Display P3 pure-red gamut clamp;
- representative P3 in/out-of-gamut triple;
- alpha 0 white;
- alpha 1 preserve;
- representative partial alpha values;
- hidden-RGB-under-alpha-0 bypass behaviour.

## Foundation.pow conformance result

`Foundation.pow` is used for the transfer powers. E3.64 does **not** claim portable
bit-identical results on every OS/CPU merely because source calls `pow`.

On the supported macOS/arm64 Studio host, Foundation.pow matched every independently
derived golden vector in this suite. That is accepted evidence for this environment.
A future OS/runtime that diverges from those vectors requires a deterministic
alternative or a new policy version.

## Resource measurement status

```
production corpus unavailable; numeric production limits remain pending.
```

`Documentation/TEST_ARTWORK.md` names seven real artworks. They are not present in
the repository and were not found at `~/Documents/Jeska/Test Artwork/`. No
production artworks were fabricated.

E3.73 re-inspected that corpus and recorded the same blocker in
`Documentation/ENGINE3_PHYSICAL_PRODUCTION_VALIDATION.md`. Engine 3 is
architecturally complete and end-to-end validated; it is not production-artwork
validated.

The measurement harness implements warm-iteration statistics (min/median/p95/max +
raw samples) and can exercise genuine non-production fixtures such as
`TestAssets/test-gradient.png`, clearly classified as engineering-only.

Required production protocol once the seven artworks exist:

- 5 cold-process runs;
- 2 unrecorded warmups;
- 20 measured warm runs;
- encoded bytes, width/height/pixels, decoded raster bytes, peak working memory,
  decode/conversion/compositing/relevant generation runtime.

## Numeric-limit status

All production numeric limits remain:

```
PENDING MEASUREMENT — no arbitrary values, no silent defaults.
```

`GenerationEngine3RasterResourceEnvelope` is an explicit caller-supplied
`developmentSafetyGuard` for development/measurement only. It is not a hidden
production policy and has no default values.

## Known limitations

1. Production decode remains disabled until reviewed numeric limits exist.
2. Real seven-artwork measurement has not been executed (corpus unavailable).
3. Foundation.pow determinism is evidenced on the supported macOS host only.
4. Runtime Composer is not yet wired to consume decoded authority (out of E3.64 scope).
5. Engine 1 / palette / geometry / annotation / Publication / Export / `.jeska` / R6 remain untouched.
