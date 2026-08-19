# Engine 3 Physical Palette

**Milestone:** Physical Palette Materialization  
**Status:** Implemented — physical palette authority derived from the E3.64 canonical physical raster  
**Policy identity:** `ge3.physical-palette.v1`  
**Date:** 2026-08-14  
**Authority:** Physical Palette Materialization owns the physical palette. Physical region pixel ownership is a separate authority (`Documentation/ENGINE3_PHYSICAL_REGIONS.md`). This document does not authorise geometry, labels, Publication, Export, `.jeska`, or R6.

---

## 1. Ownership

**Physical Palette Materialization owns the physical palette.**

| Concern | Owner |
|---------|--------|
| Canonical physical raster | Import / decoded source authority (`ge3.physical-raster.v1`) |
| Physical palette | Physical Palette Materialization (`ge3.physical-palette.v1`) |
| Physical pixel ownership | Physical Region Materialization (`ge3.physical-regions.v1`) |
| Plan-level palette strategy (semantic colour-economy posture) | Artwork Planning / Palette Design facet (strategy stage) |
| Realised region–colour assignments | Region Construction (semantic Region Design) |

The palette stage consumes the physical raster and must not mutate it.

This is not Palette Design facet content. Artwork Planning remains the semantic palette-strategy owner. Region Construction remains the later realisation writer of Palette Design. Physical palette authority must not be inferred from Publication, Export, previews, lineart, or Engine 1 output.

---

## 2. Input authority

The only colour input is the already-canonical E3.64 physical raster:

- nonlinear sRGB;
- Float32;
- RGB only;
- opaque;
- finite components in `[0, 1]`;
- top-left origin, +X right, +Y down;
- row-major index `y * width + x`;
- policy identity `ge3.physical-raster.v1`.

Physical palette materialization does not:

- reinterpret source ICC profiles;
- perform another source colour conversion;
- use CoreGraphics / ColorSync as colour authority;
- use display profiles;
- copy the raster into a second image representation.

Required lineage on the request:

- decoded source authority (raster + source snapshot binding + raster policy);
- run identity;
- configuration identity;
- physical palette pass identity;
- palette policy identity `ge3.physical-palette.v1`.

---

## 3. Materialisation rule

Policy `ge3.physical-palette.v1` enumerates the distinct physical colours present in the raster.

1. Scan pixels with `y` from `0..<height` and `x` from `0..<width`, using the raster’s checked `pixel(x:y:)` indexing.
2. Read each pixel as canonical nonlinear-sRGB Float32 RGB. Do not linearize.
3. Deduplicate by bit-exact equality after signed-zero canonicalisation (`-0` → `+0`).
4. Record `sampleCount` as the number of raster pixels with that exact colour.
5. Sort unique colours by `sampleCount` descending, then red / green / blue IEEE-754 binary32 bit patterns ascending.
6. Assign consecutive paint numbers starting at `1`.

This is unique physical-colour enumeration. It is not K-means, not random seeding, not a 25,000-sample cap, and not semantic colour-economy reduction.

Engine 3 already has a plan-level Palette Strategy *concept* (colour-economy / harmony / numbering posture). That planner is not implemented and does not declare a colour count, distance, or clustering rule. This milestone therefore does not invent a reduction algorithm. Later semantic planning may constrain Palette Design; it must not replace this physical authority.

---

## 4. Colour identity

A physical colour identity is:

- the palette policy identifier `ge3.physical-palette.v1`;
- plus the `UInt32` bit patterns of the canonicalized red, green, and blue Float32 components.

Identity does not depend on UUID generation, memory addresses, object identity, process order, hash-table order, current time, locale, or decimal serialisation. A formatted RGB string is not the identity.

Equality is the same rule: bit-exact canonical Float32 RGB. No ΔE, no unweighted Euclidean distance, and no platform colour compare.

---

## 5. Ordering and numbering

Given the same physical raster, configuration identity, and policy versions, palette order is identical.

Every tie is resolved:

| Key | Direction |
|-----|-----------|
| `sampleCount` | descending |
| red bits | ascending |
| green bits | ascending |
| blue bits | ascending |

Dictionary / set iteration is never used as an order source. Distinct colours cannot share a bit-pattern triple, so RGB-bit comparison is a total order after frequency.

Paint numbers are an explicit field. They are consecutive integers starting at `GenerationEngine3PhysicalPalettePolicy.firstPaintNumber` (`1`), with no gaps. Array position is not the numbering authority.

---

## 6. Lineage

The materialised palette records:

- physical palette policy identity;
- physical palette pass identity;
- run identity;
- configuration identity;
- source identity;
- physical raster policy identity `ge3.physical-raster.v1`;
- decoder implementation identity;
- source colour interpretation;
- raster width, height, and pixel count;
- encoded snapshot byte count.

It does not copy raster storage. Later physical region construction must consume both the physical raster and this palette and verify the binding (`Documentation/ENGINE3_PHYSICAL_REGIONS.md`, policy `ge3.physical-regions.v1`).

---

## 7. Fail-closed behaviour

Materialization fails closed when:

- decoded physical raster authority is missing;
- run, pass, configuration, or policy identity is missing;
- raster policy is not `ge3.physical-raster.v1`;
- palette policy is not `ge3.physical-palette.v1`;
- RGB components are non-finite or outside `[0, 1]`;
- sample-count or paint-number arithmetic overflows;
- unique identities or consecutive numbering cannot be satisfied.

It must not invent colours, use a preview, use lineart, use cached legacy palette data, fall back to Engine 1, or manufacture placeholders.

Contract diagnostics use `GenerationEngine3PhysicalPaletteFailureReason` on the existing `GenerationEngine3ContractError` surface. That does not make Import the owner of the physical palette.

---

## 8. Explicit non-authority of legacy palette implementations

The following remain non-authoritative for Engine 3 physical palette:

- `PaletteAssignmentResult`
- `KMeansColourQuantisationEngine` / `KMeansClusterer`
- `PaletteColour` / `FinalPaletteColour`
- legacy palette assignments, colour caches, previews, lineart, and exported palette JSON

Engine 1 K-means retains a 25,000-sample cap and random seeding. Those characteristics are not Engine 3 physical authority.

---

## 9. Scope boundary

This milestone ends at **physical raster → physical palette**.

Physical region pixel ownership is a later, separate authority (`Documentation/ENGINE3_PHYSICAL_REGIONS.md`). Physical correctness of the complete chain is owned later by Physical Quality Validation (`Documentation/ENGINE3_PHYSICAL_QUALITY.md`). This palette document does not authorise geometry, labels, Publication, Export, `.jeska` package changes, or R6.

The seven genuine production-artwork resource measurements remain pending from E3.64. E3.73 recorded that blocker in `Documentation/ENGINE3_PHYSICAL_PRODUCTION_VALIDATION.md`. This milestone invents no production performance limits.
