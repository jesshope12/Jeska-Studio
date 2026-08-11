# Engine 3 Import Source / Raster Policy Decisions

**Milestone:** E3.63  
**Status:** Decision classification complete; E3.64 blocked by deferred product/resource decisions  
**Date:** 2026-08-11  
**Authority:** Architecture and policy only; no source resolver, decoder, raster, colour conversion, alpha conversion, provider, Runtime Composer, Engine 1, palette, geometry, labels, Publication, Export, `.jeska`, or R6 implementation

---

## 1. Purpose

This document resolves or explicitly defers every policy decision left by E3.62 before Generation Engine 3 may implement source resolution or decoded-source authority.

Every decision has exactly one status:

- **APPROVED** — authoritative for future implementation.
- **DEFERRED** — implementation is blocked until the named owner and milestone approve the missing product or operational policy.
- **REJECTED** — the proposed responsibility or behavior is prohibited.

E3.63 does not implement any decision.

---

## 2. Current state

E3.62 approved immutable source snapshots, Import ownership, local-only access, PNG/JPEG containers, orientation normalisation, top-left row-major coordinates, existing Source Identity preservation, deterministic behavior, and fail-closed errors.

The current GE3 source boundary remains declarative:

```text
GenerationEngine3SourceDescriptor
    sourceReference: String
    sourceKind: rasterImage
        ↓
GenerationEngine3SourceIdentity = "rasterImage:" + sourceReference
        ↓
GenerationEngine3RasterSourceProvider
        ↓
GenerationEngine3SourceContent.token = "raster:" + sourceReference
```

Neither `rasterImage:` nor `raster:` identifies bytes. `GenerationEngine3RuntimeComposer` receives descriptor and provider separately and checks identity equality, but does not construct or resolve either source authority.

The legacy path remains separate:

```text
local file URL
    → ImageImportService / ImageIO
    → CGImage
    → PixelBuffer
    → Engine 1
```

Its DeviceRGB, white-composited alpha, UUID/date identity, and URL-directed decode are not GE3 authority.

---

## 3. Decision table

| Decision | Status | Decision | Owner | Next milestone |
|----------|--------|----------|-------|----------------|
| 1. Source reference representation | APPROVED | Replace the authoritative opaque string with an immutable validated local-file reference value; production supports absolute local file URLs only | Import | E3.64, after blockers clear |
| 2. Source snapshot binding | APPROVED | Complete immutable encoded bytes are acquired once and bound to Source Identity before decode | Import | E3.64, after blockers clear |
| 3. Source revision identity | APPROVED | Keep reference-derived Source Identity; add no content hash or revision ID initially; run + immutable snapshot distinguish revisions | Import / Provenance | E3.64, after blockers clear |
| 4. Configuration and identity | APPROVED | Configuration remains outside Source Identity; configuration and run records distinguish generation attempts | Import / Run | Preserve in E3.64 |
| 5. Import provider ownership | APPROVED | One Import-owned factory constructs the admitted provider/snapshot boundary; Runtime Composer only consumes it | Import | E3.64, after blockers clear |
| 6. Canonical colour space | DEFERRED | No canonical device-independent colour space is approved | Product + Architecture | E3.63A |
| 7. Untagged sources | DEFERRED | No default profile or rejection policy is approved | Product + Architecture | E3.63A |
| 8. Wide gamut / profiles | DEFERRED | No conversion, preservation, gamut, or supported-profile policy is approved | Product + Architecture | E3.63A |
| 9. Alpha semantics | DEFERRED | No paintability/compositing/coverage semantics are approved | Product + Artwork Architecture | E3.63A |
| 10. Colour precision | DEFERRED | Numeric representation, transfer encoding, quantisation, and equality remain unapproved | Product + Architecture | E3.63A |
| 11. Validation timing | APPROVED | Reference/access/snapshot, raster, and GE3 identity/suitability validation are separate ordered boundaries | Import | E3.64, after blockers clear |
| 12. Resource limits | DEFERRED | No maximum source bytes, dimensions, pixels, or decoded bytes exist in the repository | Product + Performance/Security | E3.63A |
| 13. Error representation | APPROVED | Use existing `GenerationEngine3ContractError` authority with an Import-owned structured reason value; do not create a parallel Error hierarchy | Import / Diagnostics | E3.64, after blockers clear |
| 14. Engine 1 `CGImage` reuse | APPROVED | Reuse as a downstream adapter target only; reject `CGImage` as GE3 authority | Import / Engine 1 boundary | Adapter milestone after decoded authority |
| 15. Package validation ownership | REJECTED | Moving `.artwork` or `.jeska` package validation into GE3 Import is prohibited | Persistence / Export retain ownership | None |
| 16. Test fixture authority | APPROVED | Test-only typed references resolve deterministic fixture bytes through the same snapshot/interpreter contracts; never a production family | GE3 Testing / Import test support | E3.64 test support, after blockers clear |

`E3.63A` means **Raster Product and Resource Policy Approval**, a decision-only follow-up. It must complete before E3.64 implementation begins.

---

## 4. Source reference

**Status: APPROVED**

### Decision

The future authoritative `GenerationEngine3SourceReference` is an immutable typed/validated value, not an unconstrained string.

Production supports exactly one resolution family:

```text
localFile(absolute file URL)
```

Contract:

- URL must use the `file` scheme.
- URL must be absolute and explicitly supplied; no current-working-directory resolution.
- Canonical identity material uses a deterministic canonical serialization of the absolute standardized file URL.
- Standardization does not resolve symlinks or contact the filesystem; identity cannot depend on mutable filesystem lookup.
- Raw path strings, relative paths, home-directory shorthand, environment expansion, and arbitrary URI strings are rejected.
- HTTP, HTTPS, and every network scheme are unsupported. No network resolver, retries, downloads, or cache are permitted.
- The reference identifies where Import may acquire a snapshot. It is not the snapshot and carries no bytes.
- The current `sourceReference: String` remains existing implementation only; migration is deferred to E3.64 after all blockers clear.

User-selected and package-owned source locations are both local file URLs. Package structure is not encoded into the GE3 reference family.

Test fixture references are not production cases; §18 defines their separate boundary.

### Rationale

A typed local-file value is the smallest representation that enforces the actual production family and rejects path/URI ambiguity. Keeping an arbitrary string would preserve the E3.62 resolver gap.

### Consequence

`rasterImage:` identity and `raster:` content-token derivation must eventually consume the reference’s canonical serialization, but their distinct semantics remain unchanged.

---

## 5. Source snapshot

**Status: APPROVED**

### Decision

The resolved source snapshot is the complete immutable encoded byte sequence, conceptually Foundation `Data` or equivalent immutable value storage.

Rules:

- Import acquires all encoded bytes before decode begins.
- Decoders consume the immutable snapshot, never the mutable URL directly.
- Direct file-backed lazy decoding from the original file is rejected because later reads could observe different bytes.
- The resolver must not create unnecessary duplicate in-memory copies.
- The snapshot binds the canonical `GenerationEngine3SourceIdentity`, typed source reference, and source-resolution policy/version.
- Snapshot binding is one-time within a Generation Run.
- File mutation after acquisition cannot affect the run.
- Disappearance/access failure before acquisition fails closed.
- Detectable mutation during acquisition fails `sourceChanged`; no partial snapshot is accepted.

### Rationale

Complete bytes create an unambiguous mutation boundary and give format, metadata, and pixel decode one identical input.

### Consequence

Source-file access and security scope end after acquisition. E3.64 must not decode from the original URL.

---

## 6. Source revision

**Status: APPROVED**

### Decision

No content hash and no separate source revision identity are introduced initially.

- Source Identity remains source-kind + canonical reference identity.
- The same canonical reference remains the same source across runs even if its bytes later change.
- A changed file produces a different immutable snapshot in a new run, not mutation of an existing run.
- Run Identity plus the run-bound snapshot distinguishes two generations from different revisions.
- Rebinding different bytes inside the same run is prohibited.
- Identical bytes at different references are distinct sources.

### Rationale

The existing GE3 identity model is reference/provenance based and has no approved revision identity. Hashing would create a second identity system without a product requirement.

### Consequence

Future persistence/replay requirements may justify an explicit revision identifier later. That would be a reviewed identity migration, not an implicit E3.64 hash.

---

## 7. Configuration identity

**Status: APPROVED**

### Decision

Generation configuration remains excluded from Source Identity.

- Colour-count settings, difficulty, style, and later generation configuration do not change the source.
- Configuration Identity records the selected generation policy.
- Run Identity distinguishes separate generation attempts.
- Artwork Identity distinguishes authored artworks.
- The same source under different configurations retains one Source Identity but produces different runs/configuration lineage.
- Configuration changes do not create source revisions.

### Rationale

Source, generation policy, run, and artwork answer different identity questions. Combining them would make provenance unstable and duplicate existing run/configuration authority.

### Consequence

E3.64 must preserve the current separation and bind source, configuration, run, and artwork identities explicitly.

---

## 8. Provider ownership

**Status: APPROVED**

### Decision

One Import-owned factory/authority constructs the complete source boundary:

```text
typed Source Reference
    → declarative admission
    → immutable snapshot acquisition
    → provider construction bound to admission identity + snapshot
    → source/raster validation
    → validated source authority
    → Runtime Composer consumption
```

Runtime Composer must not:

- parse source references;
- access files;
- construct providers from unrelated caller inputs;
- decode images;
- choose colour or alpha policy.

### Rationale

Import already owns admission, Source Identity, metadata, and provider construction. Moving construction into Runtime Composer would combine orchestration with external-source authority.

### Consequence

The current separate descriptor/provider input is a known implementation gap. E3.63 does not modify Runtime Composer. E3.64 may address it only after deferred policy blockers clear.

---

## 9. Colour space

**Status: DEFERRED**

### Decision required

Product and Architecture must approve one canonical device-independent GE3 colour space.

The decision must establish:

- canonical named space;
- transfer characteristics;
- supported tagged source profiles;
- deterministic conversion/rendering intent;
- gamut behavior;
- cross-platform stability for macOS generation and iPad palette consumption.

### Current enforceable rule

`DeviceRGB`, current-display colour, and implicit UI conversion are rejected. No decoded-source implementation may begin without the positive canonical-space decision.

### Owner and next milestone

Product + Architecture, **E3.63A — Raster Product and Resource Policy Approval**.

---

## 10. Untagged colour

**Status: DEFERRED**

### Decision required

Product and Architecture must choose exactly one:

- reject untagged PNG/JPEG;
- assign a named device-independent default;
- require an explicit import policy recorded in provenance.

### Current enforceable rule

Untagged input cannot silently inherit DeviceRGB or implicit sRGB. Until E3.63A, it fails closed as `unsupportedColourSpace`.

### Owner and next milestone

Product + Architecture, E3.63A.

---

## 11. Wide gamut

**Status: DEFERRED**

### Decision required

E3.63A must define:

- whether tagged sRGB is supported;
- whether Display P3 is converted or preserved;
- which other ICC profiles, grayscale, or CMYK forms are supported;
- conversion intent and deterministic clipping/compression behavior;
- invalid-profile rejection.

### Current enforceable rule

No profile family is claimed supported beyond container recognition. Invalid or unapproved profiles fail closed. Display P3 must not be silently treated as sRGB or DeviceRGB.

### Owner and next milestone

Product + Architecture, E3.63A.

---

## 12. Alpha

**Status: DEFERRED**

### Decision required

Product + Artwork Architecture must define:

- whether alpha is preserved, rejected, composited, or treated as non-paintable coverage;
- whether fully transparent pixels can become regions;
- treatment of partial alpha and hidden RGB;
- any canonical compositing background and its colour space;
- whether alpha participates in quantisation and later region construction;
- straight versus premultiplied canonical storage.

### Current enforceable rule

Legacy white compositing is rejected as GE3 policy. Alpha-bearing PNG input fails `unsupportedAlpha` until E3.63A approves semantics.

### Owner and next milestone

Product + Artwork Architecture, E3.63A.

---

## 13. Colour precision

**Status: DEFERRED**

### Decision required

After canonical colour/alpha choices, E3.63A must approve:

- integer versus normalized floating representation;
- component bit depth/precision;
- encoded versus linear values;
- range and out-of-range behavior;
- deterministic rounding/quantisation;
- exact equality and later comparison semantics;
- cross-platform serialization/projection requirements.

### Rationale for deferral

Legacy 8-bit BGRA and Engine 1 `SIMD3<Float>` are implementation artifacts, not approved physical colour precision. Precision cannot be selected before the canonical space and alpha model.

### Owner and next milestone

Product + Architecture, E3.63A.

---

## 14. Validation timing

**Status: APPROVED**

Validation is ordered and non-duplicative.

### A. Declarative source admission

Existing Import admission validates:

- supported source kind;
- non-empty/valid typed reference;
- declared suitability;
- one-time Source Identity binding.

It does not decode.

### B. Source-resolution validation

The Import resolver validates:

- approved reference family and canonical form;
- local access and security scope;
- source availability;
- complete immutable snapshot acquisition;
- detectable source mutation;
- encoded source byte/file-size limit once approved.

### C. Raster-interpretation validation

The future raster interpreter validates:

- PNG/JPEG container and primary image;
- dimensions and resource limits;
- orientation metadata;
- source profile/colour policy;
- alpha policy;
- decoded layout, stride, component count, and raster integrity.

### D. GE3 source validation

Existing/future GE3 validation checks:

- provider/source/run/CAM identity equality;
- configuration and lineage binding;
- required capabilities;
- generation suitability;
- readiness for Scene Understanding.

### Consequence

Later domains consume validated authority and do not reopen files or repeat codec/profile validation.

---

## 15. Resource limits

**Status: DEFERRED**

### Audit result

The repository defines thumbnail sizes and downstream region/pixel heuristics, but no production source-image limits for:

- encoded file bytes;
- width;
- height;
- pixel count;
- decoded bytes.

No arbitrary numeric values are approved.

### Required decision

Product + Performance/Security must establish a tested resource envelope using representative Jeska source artwork and supported hardware. Limits must be overflow-safe, deterministic, documented, and checked before expensive allocation where possible.

Unbounded decode is prohibited. E3.64 is blocked until limits are approved.

### Owner and next milestone

Product + Performance/Security, E3.63A.

---

## 16. Error representation

**Status: APPROVED**

### Decision

Retain `GenerationEngine3ContractError` as the GE3 Error authority. Add, in a later implementation milestone, one immutable Import-owned structured reason value for source/raster failures.

The reason catalogue must distinguish:

- `sourceUnavailable`;
- `unsupportedReference`;
- `accessDenied`;
- `sourceChanged`;
- `unsupportedFormat`;
- `decodeFailure`;
- `invalidDimensions`;
- `unsupportedOrientation`;
- `unsupportedColourSpace`;
- `invalidColourProfile`;
- `unsupportedAlpha`;
- `resourceLimitExceeded`;
- `invalidRaster`.

The structured reason is diagnostic detail under the existing Import-domain fail-closed error, not a parallel `Error` hierarchy. UI localization may adapt it outside GE3 authority.

### Consequence

E3.64 must preserve existing failure kinds/diagnostics and avoid separate resolver and raster Error authorities with overlapping cases.

---

## 17. Engine 1 boundary

**Status: APPROVED**

Engine 1’s `ColourQuantisationInput(CGImage)` remains reusable downstream infrastructure and a future adapter target.

Explicitly rejected:

- `CGImage` as source snapshot;
- `CGImage` as Source Identity;
- current `ImageImportService` output as canonical GE3 raster;
- DeviceRGB/white compositing as GE3 policy;
- Engine 1 ownership of source resolution or raster interpretation.

The future direction is:

```text
GE3 Decoded Source Authority
    → explicit safe legacy CGImage projection/adapter
    → Engine 1
```

No adapter is implemented by E3.63. Adapter work occurs only after decoded authority exists.

---

## 18. Fixture boundary

**Status: APPROVED**

Deterministic raster fixtures use a test-only typed reference and resolver:

```text
GenerationEngine3TestSourceReference
    → deterministic test fixture resolver
    → immutable encoded-byte snapshot
    → same raster interpreter contract
    → decoded-source authority for tests
```

Rules:

- fixture namespace is available only to test support;
- production `GenerationEngine3SourceReference` has no fixture case;
- tokens resolve only through an explicit finite fixture catalog;
- missing/unknown tokens fail closed;
- fixture bytes are immutable and version-controlled;
- fixtures exercise the same snapshot, format, orientation, colour, alpha, coordinate, and error policies after those policies are approved;
- no fake pixels or placeholder colour/alpha behavior may imply approval.

E3.63 does not implement fixtures or raster tests.

---

## 19. Package validation boundary

**Status: REJECTED** for moving package validation into GE3 Import.

Ownership remains:

- `.artwork` package layout/storage integrity — Persistence;
- source image bytes after resolution — Import source/raster validation;
- `.jeska`, package writers, `geometry.bin`, `palette.json`, and `EXPORT_FORMAT.md` conformance — Export/ecosystem package authority.

GE3 Import may validate the resolved PNG/JPEG bytes it consumes. It must not validate or redesign package formats.

E3.63 makes no package or Export changes.

---

## 20. Deferred decisions

The following positive product/operational policies remain deferred to **E3.63A — Raster Product and Resource Policy Approval**:

1. canonical device-independent colour space;
2. supported tagged profile families and conversion behavior;
3. untagged-source interpretation;
4. Display P3/wide-gamut policy;
5. alpha and paintability semantics;
6. canonical colour precision/equality;
7. source and decoded resource limits.

These are implementation blockers. Negative safeguards remain authoritative:

- no DeviceRGB;
- no implicit sRGB;
- no silent wide-gamut conversion;
- no legacy white compositing;
- no alpha-bearing decoded authority;
- no unbounded source/decode implementation.

Source reference, snapshot, revision, configuration separation, provider ownership, validation boundaries, error alignment, Engine 1 adaptation, fixtures, and package ownership are approved and require no further product decision.

---

## 21. E3.64 implementation prerequisites

E3.64 must not begin until:

1. E3.63A approves every item in §20.
2. Canonical colour, alpha, precision, and limits are explicit enough to test deterministically.
3. The E3.63 decision document is reviewed and accepted.
4. E3.64 scope is limited to reviewed immutable source/snapshot/policy/error contract types and the smallest Import-owned construction boundary.
5. Any resolver/decoder implementation is separately authorized; E3.63 does not authorize it automatically.
6. Runtime Composer, Engine 1 adapters, physical artwork, palette, geometry, labels, Publication, Export, `.jeska`, and R6 remain outside E3.64 unless separately reviewed.

Until these prerequisites hold, the only safe state is fail-closed with no decoded-source implementation.
