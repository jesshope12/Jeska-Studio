# Engine 3 Import Source Resolution and Raster Interpretation Contract

**Milestone:** E3.62  
**Status:** E3.62 closed — Outcome B; implementation blocked by deferred E3.63 decisions  
**Date:** 2026-08-11  
**Authority:** Design / contract-first; no resolver, decoder, raster, colour conversion, alpha conversion, palette, geometry, labels, Export, `.jeska`, or R6 implementation

---

## 1. Scope

This document defines the contract boundary required before Generation Engine 3 may create an immutable decoded-source authority.

The intended future flow is:

```text
GenerationEngine3SourceDescriptor
    → Source admission and canonical GenerationEngine3SourceIdentity
    → GE3 source-reference resolution
    → immutable resolved-source snapshot
    → format and metadata decode
    → orientation normalisation
    → canonical colour interpretation
    → canonical alpha interpretation
    → immutable decoded-source authority
```

This milestone defines rules only. It does not implement any step after the existing declared source-provider surface.

The repository does not currently approve the canonical colour-space policy, untagged-source policy, or alpha semantics. Under the E3.62 hard architectural rule, decoded-source implementation is therefore blocked. The exact decisions are recorded in §19.

---

## 2. Current Import architecture

### 2.1 Generation Engine 3

The current GE3 path is declarative:

```text
GenerationEngine3SourceDescriptor
    sourceReference: String
    sourceKind: rasterImage | unsupported
        ↓ admission
GenerationEngine3SourceIdentity
        ↓
GenerationEngine3RasterSourceProvider
    metadata
    characteristics
    capabilities
    GenerationEngine3SourceContent token
```

Repository findings:

- `GenerationEngine3SourceDescriptor.sourceReference` is an opaque `String`. Its comment names path, URI, and fixture identifiers as examples, but no representation grammar or resolver exists.
- `derivedSourceIdentity` is deterministically formed from `sourceKind.rawValue + ":" + sourceReference`. It does not inspect source bytes.
- The admitted identity prefix (`rasterImage:`) and provider content-token prefix (`raster:`) are intentionally distinct admission-kind and provider-type families. Neither prefix establishes byte resolution.
- Admission and validation records retain configuration identity, but configuration is not included in `derivedSourceIdentity`.
- `GenerationEngine3SourceIdentity` is an opaque string value type. No content hash or legacy UUID participates.
- `GenerationEngine3RasterSourceProvider` preserves the admitted identity and reference. It creates only a declared `GenerationEngine3SourceContent` token.
- `GenerationEngine3SourceContent` explicitly contains no file bytes, decoded buffer, or pixels.
- GE3 validation checks declaration consistency, non-empty references, capability, suitability, and run/CAM identity binding. It does not establish that the reference is resolvable.
- `GenerationEngine3RuntimeComposer` receives the descriptor and provider separately and verifies matching identities; it does not construct a provider or resolve content.
- No production code constructs a GE3 descriptor from Studio’s imported-image/file workflow. Current GE3 fixtures construct descriptors directly in tests.

The current GE3 source provider is therefore not a source-byte authority.

### 2.2 Legacy Studio import

The production Studio path is separate:

```text
SwiftUI fileImporter (PNG/JPEG)
    → user-selected local file URL
    → FileArtworkRepository copies encoded source into .artwork/assets/original.*
    → package-local file URL
    → ImageImportService
    → ImageIO CGImage
    → PixelBuffer.normalizedImage
    → 8-bit BGRA / DeviceRGB / white compositing
    → ImportedImage
    → Engine 1
```

Repository findings:

- `ImageImportService` admits `.png` and `.jpeg` UTTypes and extension fallbacks `png`, `jpg`, and `jpeg`.
- It starts security-scoped access for the duration of ImageIO decode and stops it with `defer` when access was started.
- `FileArtworkRepository.create(_:copyingSourceImageFrom:)` separately starts security-scoped access while copying the selected file into the package.
- The package copy preserves encoded bytes through `FileManager.copyItem`; only the filename extension is normalised.
- The library repository copy API does not itself invoke `ImageImportService` or validate the encoded container; decode/format failure may therefore be deferred until generation.
- Later library generation resolves the package-owned `assets/original.*` URL and invokes `ImageImportService` again.
- `ImageImportService` calls `CGImageSourceCreateWithURL` and `CGImageSourceCreateImageAtIndex(source, 0, nil)`.
- `PixelBuffer.normalizedImage` draws into an 8-bit, four-channel, little-endian, premultiplied-first `DeviceRGB` context pre-filled white.
- `PixelBuffer.extractRGB` traverses rows then columns and emits `SIMD3<Float>` RGB values quantised from 8-bit BGRA.
- Engine 1 accepts an already-decoded `CGImage` through `ColourQuantisationInput`; it owns no URL resolution or encoded-format validation. Its K-means implementation calls `PixelBuffer.extractRGB`, which normalises the image again before quantisation.
- `ImportedImage` creates or accepts a UUID and records `Date.now`; equality is UUID-only. These are unsuitable as deterministic GE3 source identity semantics.
- There are no direct `ImageImportService`, `ImportedImage`, or `PixelBuffer` unit tests in `Jeska StudioTests`.

### 2.3 Other image loading

- `ThumbnailProvider` resolves package-local preview/original assets and uses ImageIO thumbnail decoding.
- Thumbnail decoding sets `kCGImageSourceCreateThumbnailWithTransform: true`, so it applies image orientation metadata for UI thumbnails.
- Full production import does not request an ImageIO transform and does not inspect orientation properties.
- Debug-only pipeline diagnostics resolve `test-quadrants.png`, `test-gradient.jpg`, and `test-transparent.png` from `TestAssets` using a path derived from `#filePath`.
- Those debug assets are local file fixtures; they are not GE3 fixture tokens and do not define a production GE3 reference namespace.

---

## 3. Source reference families

The words “path token, URI token, fixture id, etc.” in a source comment are examples of opacity, not an approved reference taxonomy. E3.62 must not convert those examples into support.

### 3.1 GE3 opaque string reference

- **Representation:** `GenerationEngine3SourceDescriptor.sourceReference: String`.
- **Current support:** supported only as admission identity material; unsupported for byte resolution.
- **Resolver:** none.
- **Security requirements:** undefined because the string has no defined family or parsing rules.
- **Failure behaviour:** any attempt to resolve it must fail as `unsupportedReference` until a typed/validated family contract is approved.
- **Determinism:** string-to-identity derivation is deterministic; string-to-content resolution is not defined.

### 3.2 User-selected local file URL

- **Representation:** Foundation `URL` returned by SwiftUI `fileImporter`.
- **Current support:** supported by legacy production import; not currently representable as an approved GE3 reference family.
- **Resolver:** legacy `FileArtworkRepository` for package copying and `ImageImportService` for direct decoding.
- **Security requirements:** scoped access is acquired and released around copying/decoding.
- **Failure behaviour:** persistence maps copy failures to `ArtworkPersistenceError`; legacy decode maps unsupported, unreadable, and access-denied concepts through `ImageImportError`, although `accessDenied` is not explicitly thrown by the current implementation.
- **Determinism:** the external file is mutable. The package copy provides the repository’s existing snapshot boundary.

### 3.3 Package-owned local file URL

- **Representation:** Foundation file `URL` resolved from `.artwork/assets/original.*`.
- **Current support:** supported by legacy production reopening/generation; not currently bound to GE3 `sourceReference`.
- **Resolver:** `ArtworkPackageAssetStore.sourceImageURL`, then legacy `ImageImportService`.
- **Security requirements:** the package location is application-owned; `ImageImportService` still performs its generic scoped-access attempt.
- **Failure behaviour:** missing package/source returns or throws through repository APIs; unreadable data fails legacy import.
- **Determinism:** stable only while package bytes remain unchanged. The package store currently permits replacement/removal and has no GE3 snapshot binding.

### 3.4 Debug test-asset file URL

- **Representation:** absolute local file URL derived from `#filePath` plus `TestAssets`.
- **Current support:** debug diagnostics only.
- **Resolver:** debug `PipelineDiagnostics`.
- **Security requirements:** local repository access only.
- **Failure behaviour:** missing files are skipped; a traced pipeline failure throws a debug test-asset error.
- **Determinism:** fixture bytes are deterministic in a fixed checkout, but `#filePath` is environment-dependent and is not an acceptable production GE3 reference representation.

### 3.5 GE3 fixture strings

- **Representation:** arbitrary strings such as `fixture-raster-1` and `runtime-composition-fixture` in tests.
- **Current support:** declaration/identity tests only; unsupported for content resolution.
- **Resolver:** none.
- **Security requirements:** none because no bytes are accessed.
- **Failure behaviour:** a future resolver must reject them as `unsupportedReference` unless a test-only namespace and resolver are separately approved.
- **Determinism:** current token and identity derivation are deterministic, but there is no deterministic content.

### 3.6 URI and network references

- **Representation:** no approved representation; “URI token” appears only in an opacity comment.
- **Current support:** unsupported.
- **Resolver:** none.
- **Security requirements:** not applicable.
- **Failure behaviour:** `unsupportedReference`.
- **Determinism:** network state, redirects, caching, authentication, and retries are unspecified.

Network loading is prohibited for GE3 under this contract. This milestone does not introduce `URLSession`, remote caching, download services, or retries.

### 3.7 Current valid GE3 resolution families

There are currently **no approved GE3 byte-resolution reference families**. A later decision milestone must either:

1. define how a GE3 reference identifies the existing package-owned encoded source snapshot; or
2. approve another typed local-reference representation and its snapshot boundary.

Until then, all GE3 resolution attempts fail closed.

---

## 4. Source snapshot contract

The following contract is approved independently of the unresolved reference representation.

### 4.1 Authority

Import owns future source resolution and snapshot construction. Export must never own or re-resolve source bytes.

The resolved snapshot is one immutable value bound to:

```text
GenerationEngine3SourceIdentity
+ admitted source reference
+ complete encoded source bytes
+ source-resolution policy/version
```

The snapshot does not create or replace Source Identity.

### 4.2 Encoded content

The authoritative decoding input is the complete encoded byte sequence. The future repository-standard in-memory representation may be Foundation `Data`, which has value semantics, but no Swift type is approved or created by E3.62.

Rules:

- Read the source once into a complete immutable snapshot before decode begins.
- Decode, metadata inspection, and all later raster work consume that snapshot, never the mutable external file.
- Do not retain a redundant second in-memory copy when the decoder can safely consume the same immutable storage.
- A package-owned encoded original may remain the durable on-disk source snapshot; an in-memory immutable view/read is the generation-run boundary.
- Empty or partial data is invalid.
- A source that disappears or becomes unreadable before snapshot completion fails `sourceUnavailable` or `accessDenied`.
- A source that changes during verified acquisition fails `sourceChanged`; partial bytes must not be accepted.

### 4.3 Mutability and repetition

- Snapshot bytes cannot change after successful resolution.
- A file may change before a later resolution. Re-resolution is therefore a new snapshot operation, not mutation of an existing snapshot.
- “Same source snapshot → same bytes” is guaranteed by immutability.
- “Same reference at different times → same bytes” is not guaranteed for mutable files.
- Within one Generation Run, exactly one snapshot may be bound to the admitted Source Identity.
- If a bound snapshot would be replaced, the operation fails closed; intentional replacement requires a new admission/run under existing GE3 rules.

### 4.4 Existing identity gap

Current `derivedSourceIdentity` is reference-derived, not content-derived or configuration-derived. Consequently, the same identity string can describe different bytes if the referenced file changes between runs, and the same source identity is reused across different generation configurations.

E3.62 does not introduce content hashing or a second identity system. Architectural review must decide whether:

- reference-derived identity is intentionally stable across source revisions; or
- admission must bind a repository snapshot identity/version before deriving Source Identity.

Architectural review must also confirm whether source identity intentionally remains independent of generation configuration. Configuration currently participates in run/admission records and reproducibility checks, but not in source identity derivation.

Regardless of that decision, a resolved snapshot must preserve the already-admitted `GenerationEngine3SourceIdentity`.

---

## 5. Security/access contract

Repository-standard macOS scoped access is:

```text
let didStart = url.startAccessingSecurityScopedResource()
defer {
    if didStart { url.stopAccessingSecurityScopedResource() }
}
```

Future GE3 local-file resolution must:

1. be performed by Import-owned resolver infrastructure;
2. request scoped access immediately before the minimum metadata/read operation that needs it;
3. keep access only through complete immutable snapshot acquisition;
4. stop access with `defer` when this operation started it;
5. never require continued file access after snapshot creation;
6. fail `accessDenied` when permission prevents a complete read;
7. fail `sourceUnavailable` when the resource does not exist;
8. fail `sourceChanged` when the resolver can establish that the resource mutated during acquisition.

The repository has no bookmark persistence. E3.62 does not invent one.

The current repository also shows that `startAccessingSecurityScopedResource()` returning `false` is not itself proof of denial: application-owned URLs may be readable without starting a scope. Resolution must judge success by the required read, while preserving balanced stop semantics.

URL validation must be fail-closed:

- accept only an approved typed family;
- require local file semantics for the local-file family;
- reject non-file schemes;
- reject relative/current-working-directory-dependent paths;
- resolve no implicit host, environment variable, home-directory shorthand, or network location;
- validate the decoded container from bytes rather than trusting extension alone.

---

## 6. Supported image formats

The production Studio input allowlist is exactly PNG and JPEG. This is sufficient repository evidence to define the initial GE3 **container allowlist** without expanding ImageIO support:

- **Supported container families:** PNG and JPEG, subject to all profile, orientation, dimensions, and alpha gates below.
- **Unsupported:** TIFF, GIF, HEIF/HEIC, WebP, PDF, SVG, RAW, layered formats, multi-page formats, and every other ImageIO-decodable type.
- **Fail-closed:** an extension or declared UTType does not override actual byte/container identification. A mismatch, unknown type, malformed container, or unsupported variant fails `unsupportedFormat` or `decodeFailure`.
- **Image index:** only the single primary image at index 0 is in scope. Multi-image/multi-page content is unsupported.

This allowlist does not make all PNGs and JPEGs interpretable. A nominally supported container still fails closed when its colour profile, orientation, dimensions, component model, or alpha cannot satisfy the approved interpretation policy.

### 6.1 Dimensions

The decoded primary image must provide:

- integer `width > 0`;
- integer `height > 0`;
- a pixel count and row storage representable without overflow;
- a consistent decoded buffer layout.

Reject as `invalidDimensions` or `invalidRaster`:

- zero, negative, unavailable, or impossible dimensions;
- `width * height` overflow;
- row-byte or total-byte overflow;
- a decoded buffer too short for its declared dimensions/stride;
- dimensions inferred only from a preview or thumbnail;
- dimensions that change inconsistently across metadata and final decode.

No maximum dimension/pixel budget is currently approved. That limit is an explicit unresolved operational decision.

---

## 7. Orientation contract

Repository evidence is inconsistent:

- full legacy import creates image index 0 with no transform option and does not inspect EXIF/TIFF orientation;
- UI thumbnail decoding explicitly applies `kCGImageSourceCreateThumbnailWithTransform`;
- product maintenance notes require generated preview orientation to match imported artwork.

The canonical GE3 contract is:

1. Read orientation metadata from the immutable encoded snapshot.
2. Normalise supported ImageIO/EXIF orientations to one physically upright raster before exposing canonical coordinates.
3. The normalised raster reports canonical orientation “up”; downstream consumers do not reapply metadata transforms.
4. Width and height are the post-normalisation physical dimensions; 90°/270° transforms exchange them.
5. Missing orientation metadata is interpreted as “up”.
6. Invalid, contradictory, or unrepresentable orientation metadata fails `unsupportedOrientation`.
7. Orientation must never be silently ignored.

This is a contract only. No transform is implemented here.

---

## 8. Coordinate contract

The canonical GE3 raster coordinate system is:

- origin: top-left;
- positive X: right;
- positive Y: down;
- dimensions: post-orientation-normalisation `width` and `height`;
- storage traversal: row-major;
- valid coordinate bounds: `0 <= x < width`, `0 <= y < height`;
- conceptual linear index: `y * width + x`.

The multiplication/addition must be overflow-checked before indexing. Coordinates outside bounds are invalid, not clamped or wrapped.

Pixel ordering is a semantic order, independent of any temporary ImageIO/Core Graphics byte format or CGContext coordinate system.

---

## 9. Colour-space contract

### 9.1 Audit result

The repository does not inspect or preserve source ICC/profile metadata in the current production import path.

Legacy `PixelBuffer` creates `CGColorSpaceCreateDeviceRGB()`, which is device-dependent and therefore cannot be the GE3 canonical colour contract. ImageIO/CGImage is the point at which source colour-space and component metadata can be inspected, but current code does not establish policies for:

- embedded sRGB;
- embedded Display P3 or other RGB ICC profiles;
- untagged RGB;
- grayscale;
- CMYK JPEG;
- invalid or unsupported ICC profiles;
- rendering intent or conversion engine/version behaviour.

### 9.2 Approved rules

- The canonical GE3 colour space must be explicitly named and device-independent.
- Tagged input must be converted by a fixed deterministic policy from its validated source profile.
- No UI colour conversion, current display profile, monitor calibration, appearance setting, locale, or user preference may participate.
- Invalid profiles and unsupported component/profile families fail closed.
- `DeviceRGB` is prohibited as source interpretation and canonical output policy.
- Profile metadata and the interpretation-policy identity/version must remain available as provenance of the decoded-source authority, without becoming artwork identity.

### 9.3 Blocked decision

The repository does not approve the canonical colour space. The decoded-source authority cannot be implemented until product/architecture chooses it and specifies supported source-profile families.

---

## 10. Colour representation

The repository’s legacy `SIMD3<Float>` values are derived from quantised 8-bit DeviceRGB BGRA. They do not establish a GE3 physical-colour representation.

The future canonical representation must define:

- component model and channel order;
- canonical colour space;
- encoded vs linear transfer characteristics;
- numeric type and precision;
- legal range and out-of-range handling;
- deterministic conversion and rounding/quantisation;
- equality/comparison semantics for exact provenance and later colour analysis;
- whether source bit depth above 8 bits is preserved or deterministically reduced.

No representation is approved by current product requirements. E3.62 creates no placeholder RGB value type and no tests that would falsely freeze an unapproved choice.

---

## 11. Wide-gamut policy

Display P3 and other wide-gamut behavior is unresolved.

The required decision is one of:

- convert supported tagged wide-gamut sources to one canonical device-independent sRGB representation;
- preserve one approved canonical wide-gamut space;
- support explicitly tagged multiple canonical spaces with downstream comparison rules.

The repository does not select among these choices. Until approved:

- wide-gamut input must not be silently interpreted as DeviceRGB or sRGB;
- implementation must fail `unsupportedColourSpace`;
- no gamut clipping/compression or rendering-intent behavior may be invented.

---

## 12. Untagged-source policy

Untagged RGB and grayscale interpretation is unresolved.

The required product decision must state whether untagged sources:

- are rejected;
- are assigned a named device-independent default such as sRGB;
- are accepted only under an explicit import configuration recorded in the interpretation policy.

`DeviceRGB` is not an acceptable fallback. Until this policy is approved, untagged input fails `unsupportedColourSpace`.

CMYK and untagged CMYK are unsupported unless a later reviewed contract explicitly adds them.

---

## 13. Alpha policy

### 13.1 Audit result

Legacy `PixelBuffer.normalizedImage` pre-fills white and draws into a premultiplied BGRA context. Transparent source pixels therefore become white, and alpha is discarded before Engine 1 RGB extraction.

The repository contains a transparent PNG debug asset but no product architecture deciding what transparency means for GE3 artwork.

### 13.2 Blocked decisions

Product/architecture must explicitly decide:

- whether alpha is preserved, rejected, composited, or interpreted as non-paintable coverage;
- whether fully transparent pixels may become paint regions;
- how partially transparent pixels affect physical colour/coverage;
- whether a compositing background exists and, if so, its canonical colour and space;
- whether alpha is retained for later source analysis;
- whether canonical storage is straight or premultiplied and where unpremultiplication occurs;
- deterministic behavior for RGB values hidden behind zero alpha.

No alpha-bearing canonical raster may be created until these are approved.

Pending approval:

- JPEG proceeds only through other policy gates because it has no alpha channel in the supported container contract;
- PNG with any alpha channel or transparency chunk fails `unsupportedAlpha`;
- legacy white compositing is not adopted by GE3.

---

## 14. Determinism

The future contract must guarantee:

- **Source:** the same immutable snapshot yields exactly the same encoded bytes.
- **Decode:** the same bytes, decoder policy/version, and supported platform contract yield the same dimensions, metadata interpretation, and raster.
- **Colour:** the same source components/profile and canonical colour policy yield the same canonical values and rounding.
- **Alpha:** the same source alpha and approved alpha policy yield the same coverage/colour interpretation.
- **Orientation:** the same metadata and policy yield the same physical upright raster.
- **Coordinates:** the same normalised raster yields the same top-left row-major `x/y` mapping.

No result may depend on:

- display or device profile;
- current working directory;
- network availability;
- locale or timezone;
- current time or import date;
- random UUID;
- UI appearance;
- unrecorded environment state.

Determinism is scoped to an explicit source snapshot and interpretation policy/version. A mutable external reference alone is not a deterministic input.

---

## 15. Identity/provenance

The relationship is:

```text
GenerationEngine3SourceIdentity (existing canonical identity)
    + admitted source reference
    + immutable resolved-source snapshot
    + source-resolution policy/version
    + raster-interpretation policy/version
        ↓
future decoded-source authority
```

Rules:

- Preserve the identity produced and bound by GE3 admission.
- Do not replace it with `ImportedImage.id`, artwork UUID, package UUID, file URL, or content hash.
- `ImportedImage.importedAt` and random/default UUID are prohibited from decoded-source determinism and identity.
- Snapshot and interpretation-policy provenance must be bound to the same run/source/configuration lineage.
- A mismatch among provider identity, run provenance, CAM identity, snapshot identity binding, or interpretation context fails closed.
- Downstream Strategy/Primary/Secondary passes must consume admitted decoded-source authority through their lawful boundary; they must not independently reopen source references.
- Export does not own, resolve, decode, reinterpret, or identify the import source.

The existing cross-run identity semantics remain a documented gap because identity is reference-derived rather than content-derived.

---

## 16. Fail-closed errors

Existing GE3 uses `GenerationEngine3ContractError` with coarse `GenerationEngine3FailureKind` values such as `contractUnmet`, `admissionRejected`, and `ownershipViolation`. E3.62 does not create a parallel implemented hierarchy.

A future Import-owned resolution/interpretation reason taxonomy must distinguish at least:

- `sourceUnavailable` — reference was valid but no complete source is present;
- `unsupportedReference` — reference family/representation is not approved;
- `accessDenied` — required local access/read permission was denied;
- `sourceChanged` — source mutation was detected during acquisition or conflicts with an already-bound snapshot;
- `unsupportedFormat` — container/type is outside the PNG/JPEG allowlist or mismatched;
- `decodeFailure` — supported container could not be decoded coherently;
- `invalidDimensions` — dimensions are absent, zero, impossible, or overflow;
- `unsupportedOrientation` — orientation metadata cannot be deterministically normalised;
- `unsupportedColourSpace` — source profile/component family or pending policy is unsupported;
- `invalidColourProfile` — declared profile is malformed or contradictory;
- `unsupportedAlpha` — alpha-bearing input cannot satisfy the approved alpha policy;
- `invalidRaster` — decoded layout/count/stride/components are inconsistent.

Until a reviewed reason type exists, these are contractual diagnostic reason names under an Import-domain `contractUnmet` failure, not new production enum cases.

Failure rules:

- no partial snapshot;
- no fallback to extension-only format acceptance;
- no fallback to DeviceRGB;
- no implicit sRGB for untagged data;
- no implicit white compositing;
- no ignored orientation;
- no partial decoded authority;
- no downstream progression presented as success.

---

## 17. Legacy boundary

`ImageImportService`, `ImportedImage`, and `PixelBuffer` remain transitional legacy infrastructure.

They are not adopted as GE3 authority because:

- `ImportedImage` identity/date semantics are unrelated and non-deterministic;
- `ImageImportService` decodes directly from a URL rather than an immutable GE3 snapshot;
- `PixelBuffer` uses DeviceRGB;
- `PixelBuffer` composites transparency onto white;
- orientation handling differs between full import and thumbnails;
- none are bound to canonical `GenerationEngine3SourceIdentity`.

The preferred future boundary is:

```text
GE3 Source Reference
    → GE3 Source Resolver
    → immutable Resolved Source Snapshot
    → GE3 Raster Interpreter
    → GE3 Decoded Source Authority
```

Legacy processing may later consume a safe projection of the same approved decoded authority. The prohibited direction is:

```text
Legacy ImportedImage
    → GE3 authority
```

The package-owned `assets/original.*` copy is useful evidence for a durable encoded-source snapshot boundary, but adopting it as GE3 source authority requires explicit identity/reference integration.

### 17.1 Engine 1 `CGImage` boundary classification

Engine 1 accepts an already-decoded `CGImage` through `ColourQuantisationInput`. That input shape is reusable as a legacy downstream consumer/adapter boundary, and a future approved GE3 decoded-source authority may provide a safe `CGImage` projection for Engine 1.

The existing `CGImage` boundary is **not** a GE3 source or decoded-source authority:

- `CGImage` alone does not bind encoded snapshot bytes to `GenerationEngine3SourceIdentity`;
- the current producer has already applied DeviceRGB conversion and white alpha compositing;
- source profile, alpha interpretation, orientation policy, and interpretation-policy identity are not explicit in `ColourQuantisationInput`;
- Engine 1 owns quantisation, not source resolution or canonical raster interpretation.

Conclusion: retain Engine 1’s `CGImage` input as reusable consumer infrastructure only. It is a possible future adapter target, but the current ImageImportService-produced `CGImage` is incompatible with GE3 authority requirements. E3.62 does not implement the bridge.

### 17.2 Runtime Composer descriptor/provider construction gap

`GenerationEngine3RuntimeComposer` currently accepts a descriptor and a caller-constructed provider as separate inputs. It admits the descriptor and fails closed when the resulting admitted Source Identity does not match `provider.sourceIdentity`, but it does not:

- construct the provider from the admission record;
- prove the provider content token was derived from the admitted reference/type;
- resolve source bytes;
- bind an immutable source snapshot.

This is a construction/ownership gap, not permission to make Runtime Composer a resolver. E3.63 must decide which Import-owned authority constructs and binds the provider after admission. No Runtime Composer change belongs to E3.62.

### 17.3 Package-format validation deferral

The legacy `.artwork` asset store copies a selected source into `assets/original.*` and resolves it later by basename. Its repository copy API does not itself validate the encoded container. The approved PNG/JPEG GE3 container allowlist does not silently change that production behavior.

E3.63 must decide validation ownership and timing relative to package snapshot binding. Enforcement remains a later implementation milestone after that decision.

This deferral concerns imported source-container validation only. E3.62 does not modify ExportEngine, package writers, `geometry.bin`, `palette.json`, `.jeska`, or `EXPORT_FORMAT.md`.

---

## 18. Future decoded-source authority

No decoded-source authority is implemented by E3.62.

Before implementation, review must approve:

1. one GE3 local reference representation and resolver authority;
2. its binding to package-owned or other immutable encoded source;
3. source revision vs Source Identity semantics;
4. canonical colour space and supported source profiles;
5. untagged-source interpretation;
6. wide-gamut behavior;
7. canonical numeric colour representation and comparison rules;
8. alpha semantics;
9. maximum dimensions/pixel budget;
10. concrete Import-owned error reason representation.

Only after those decisions may a later milestone define minimal immutable types such as a resolved-source snapshot and raster-interpretation policy. That milestone must still avoid palette, geometry, labels, Export, `.jeska`, and R6 work.

---

## 19. Explicit unresolved decisions

### Deferred decisions — E3.63

1. **GE3 reference family:** How does the opaque descriptor string lawfully identify the package-owned encoded original or another local source? A comment listing examples is not a grammar.
2. **Snapshot/identity ordering:** Is source resolution performed before admission identity derivation, or is a snapshot bound after reference-derived admission? How is replacement detected?
3. **Source revision identity:** Does changing bytes at the same reference preserve Source Identity across runs or require a new source identity/version?
4. **Configuration participation:** Should the same reference/snapshot under different generation configurations intentionally retain one Source Identity, as current derivation does?
5. **Provider construction:** Which Import-owned authority constructs the provider from admission so descriptor/provider alignment is not left to external callers?
6. **Canonical colour space:** device-independent sRGB, a wide-gamut space, or explicit multiple spaces?
7. **Tagged profile allowlist:** Which RGB ICC/profile families are accepted, and are grayscale/CMYK accepted?
8. **Untagged sources:** reject, assign a named default, or require explicit import configuration?
9. **Wide gamut:** convert, preserve, or support multiple canonical spaces; with what deterministic rendering intent and gamut behavior?
10. **Colour precision:** component model, transfer function, bit depth/float precision, range, rounding, and equality/comparison.
11. **Alpha semantics:** preserve, reject, composite against an approved background, or treat as non-paintable; including partial alpha and hidden RGB.
12. **Resource limits:** maximum width, height, pixel count, encoded bytes, and decoded bytes.
13. **Error representation:** extend existing GE3 errors with Import-specific reason data or define another aligned value without creating competing failure authority.

### Approved contract decisions

- Import owns resolution/snapshot/interpretation; Export does not.
- GE3 currently has no approved byte-resolvable reference family.
- Network references are unsupported.
- Arbitrary fixture strings are not content fixtures.
- The initial container allowlist is PNG and JPEG only.
- Orientation is normalised to physical upright coordinates or rejected.
- Canonical coordinates are top-left, +X right, +Y down, row-major.
- DeviceRGB is prohibited as the GE3 canonical policy.
- Legacy white compositing is not approved.
- Source bytes are snapshotted before decode and remain immutable for the run.
- Existing `GenerationEngine3SourceIdentity` is preserved; `ImportedImage.id` is never substituted.
- All ambiguity fails closed.

### E3.62 outcome

**OUTCOME B — E3.62 CONTRACT CLOSED; IMPLEMENTATION BLOCKED BY DEFERRED DECISIONS.**

The source snapshot, security, format allowlist, orientation, coordinate, identity-binding, determinism, legacy-boundary, and fail-closed requirements are defined. Canonical colour space, untagged interpretation, wide-gamut conversion, colour representation, alpha semantics, and the concrete GE3 reference family remain unapproved. No decoded raster may be implemented.

### Smallest next milestone

**E3.63 — Import Interpretation Decision Review** (design/decision only):

- approve the GE3 local reference representation and package snapshot binding;
- approve source revision/identity semantics;
- confirm configuration participation in Source Identity and the Import-owned provider-construction boundary;
- select the canonical colour space and tagged/untagged/wide-gamut policies;
- select colour precision/comparison rules;
- select alpha semantics;
- approve resource limits and error-reason representation.

E3.63 must remain contract review only. Implementation of source resolution or decoded raster follows only in a separately reviewed milestone.
