# Jeska Export Format

**Version:** 0.2.0  
**Status:** Draft Specification  
**Last updated:** 2026-08-14

---

## Table of Contents

1. [Purpose](#purpose)
2. [Studio Format vs Published Format](#studio-format-vs-published-format)
3. [`.artwork` — Studio Working Package](#artwork--studio-working-package)
4. [`.jeska` — Published Collection Package](#jeska--published-collection-package)
5. [Top-Level Package Structure](#top-level-package-structure)
6. [manifest.json](#manifestjson)
7. [collection.json](#collectionjson)
8. [Per-Artwork Runtime Files](#per-artwork-runtime-files)
9. [palette.json](#palettejson)
10. [geometry.bin](#geometrybin)
11. [preview.webp](#previewwebp)
12. [lineart.webp](#lineartwebp)
13. [Source of Truth](#source-of-truth)
14. [Read-Only Runtime Contract](#read-only-runtime-contract)
15. [Responsibilities](#responsibilities)
16. [Save Files](#save-files)
17. [Versioning](#versioning)
18. [Compatibility](#compatibility)
19. [Engine 3 physical export](#engine-3-physical-export)

---

## Purpose

This document defines the shared contract between **Jeska Studio** and the **Jeska iPad application** for published packages.

Both applications must follow this specification.

Neither application owns the format.

The format belongs to the **Jeska ecosystem**.

This specification describes package contents and responsibilities. It does not prescribe implementation details for reading, writing, or rendering packages in either application.

---

## Studio Format vs Published Format

Jeska uses two distinct package kinds. They must not be conflated.

| | **Studio working format** | **Published runtime format** |
|--|---------------------------|------------------------------|
| **Extension** | `.artwork` | `.jeska` |
| **Unit** | One Artwork | One Collection (multiple artworks) |
| **Audience** | Jeska Studio only | Jeska iPad app (and Studio as producer) |
| **Mutability** | Editable | Read-only at runtime |
| **Distributed** | No | Yes |
| **Purpose** | Reopen, edit, regenerate, assign | Play / paint a published collection |

**`.artwork`** is internal Studio persistence. It is never the package the iPad app loads for painting.

**`.jeska`** is the published Collection package. It is the only package format defined here as the shared Studio ↔ Jeska runtime contract.

---

## `.artwork` — Studio Working Package

An **`.artwork`** package is the internal Studio working package for a single Artwork.

### Characteristics

- **Editable** — Studio may rewrite it as the author works.
- **Not distributed** — It is not shipped to the Jeska iPad app and is not a player package.
- **Self-contained for editing** — It must contain (or reference within Studio’s storage model) all data required to reopen and continue editing that Artwork.

### Scope of this document

Exact on-disk layout of `.artwork` is owned by Studio persistence architecture and is **out of scope** for the published runtime contract below. This section exists only to define the role of `.artwork` relative to `.jeska`.

Studio Collection membership is stored separately (for example as `.collection` packages with `ArtworkReference` identities only). Collection packages must not duplicate Artwork bytes; they reference `.artwork` packages by identity.

---

## `.jeska` — Published Collection Package

Every **published** Jeska package uses the **`.jeska`** extension.

A `.jeska` package represents a **published Collection**, not a single Artwork.

It is produced by Studio’s publishing path (see [CollectionPublisher](#collectionpublisher)) and consumed by the Jeska iPad application as **read-only runtime data**.

A complete published Collection contains the Collection’s identity and presentation data plus one runtime payload folder per member Artwork.

---

## Top-Level Package Structure

```
Collection.jeska/
    manifest.json
    collection.json
    artwork/
        <artwork-id>/
            geometry.bin
            palette.json
            preview.webp
            lineart.webp
```

| Path | Role |
|------|------|
| `manifest.json` | Package entry point (format version, package identity, contents index) |
| `collection.json` | Published Collection metadata and ordered artwork membership |
| `artwork/<artwork-id>/` | Runtime payload for one member Artwork |
| `artwork/<artwork-id>/geometry.bin` | Authoritative painting data for that Artwork |
| `artwork/<artwork-id>/palette.json` | Colour palette for that Artwork |
| `artwork/<artwork-id>/preview.webp` | Preview imagery for that Artwork |
| `artwork/<artwork-id>/lineart.webp` | Lightweight line-art for that Artwork |

`<artwork-id>` is a stable Artwork identity string (typically the Artwork UUID) used consistently in `collection.json` membership and on disk.

All files listed above are required for a valid published package unless a future format version explicitly states otherwise. Every Artwork referenced by `collection.json` must have a corresponding `artwork/<artwork-id>/` directory with the four runtime files.

---

## manifest.json

`manifest.json` is the **package entry point**.

Consumers should begin package inspection here.

Conceptually, the manifest identifies:

- Format version
- Package identifier (the published Collection’s identity)
- Declared package kind / role (published Collection)
- File or directory inventory of package contents

Exact JSON field names and schemas are not defined in this document and may be specified in a future revision of this specification.

---

## collection.json

`collection.json` describes the published Collection for presentation and membership.

Conceptual information may include:

- Collection title (and optional subtitle / description)
- Author
- Theme / difficulty (if applicable)
- Ordered list of member Artwork identities and display names
- Cover Artwork identity
- Export / publish version metadata

`collection.json` must **not** embed Artwork painting data, palettes, or image bytes. Those live under `artwork/<artwork-id>/`.

Exact fields and encoding are not defined here.

---

## Per-Artwork Runtime Files

Each directory under `artwork/<artwork-id>/` is the **runtime unit** for one member Artwork inside the published Collection.

The per-artwork file set is the painting payload previously associated with a single-artwork package, now nested under the Collection package. Binary and image responsibilities are unchanged; only packaging topology changes.

---

## palette.json

`palette.json` (under `artwork/<artwork-id>/`) describes the colour palette for that Artwork.

Each colour contains conceptual information such as:

- Identifier
- Display number
- Display colour

Engine 3 physical packages additionally record IEEE-754 binary32 bit patterns of the authoritative physical colour (`redBits`, `greenBits`, `blueBits`). Those fields are additive; legacy packages omit them. Display numbers are authoritative paint numbers, not array indices. See `Documentation/ENGINE3_PHYSICAL_EXPORT.md`.

This section defines palette responsibilities only. Colour encoding, ordering rules, and storage details are not specified here beyond the Engine 3 additive fields above.

---

## geometry.bin

`geometry.bin` (under `artwork/<artwork-id>/`) is the **authoritative painting data** for that Artwork.

It contains the information required for:

- Region geometry
- Hit testing
- Number placement
- Rendering

Binary layout, encoding, and internal structures are intentionally not redefined in this revision except for the Studio-internal JSKG versions:

- **Version 2** — legacy Engine 1 / `PaintableRegion` layout.
- **Version 3** — Engine 3 physical layout: version 2 region fields plus explicit E3.67 contours/holes (including hole rings) and an E3.66 label map. Label coordinates are E3.68 annotations, not centroids.

Consumers must not reinterpret version 2 bytes as version 3. Unsupported versions must be rejected. Full physical layout is documented in `Documentation/ENGINE3_PHYSICAL_EXPORT.md`.

Nesting `geometry.bin` under `artwork/<artwork-id>/` does not change its binary format.

---

## preview.webp

`preview.webp` (under `artwork/<artwork-id>/`) is used for Home, Collection, and artwork previews.

It is a visual asset only. It is not used as a source of painting geometry or region data.

---

## lineart.webp

`lineart.webp` (under `artwork/<artwork-id>/`) is used as a lightweight rendered representation of the Artwork.

It is a visual asset only. It is **not** the source of truth for painting data.

---

## Source of Truth

For each member Artwork, **`geometry.bin` is the authoritative artwork representation.**

Images (`preview.webp`, `lineart.webp`) are visual assets only.

Applications must not derive painting regions, hit-test targets, number placement, or authoritative rendering data from image files when `geometry.bin` is present.

Collection identity and membership are authoritative in `collection.json` (with `manifest.json` as the package entry point). Painting data remains per-Artwork under `artwork/`.

---

## Read-Only Runtime Contract

A `.jeska` package is **read-only runtime data** for the Jeska iPad application.

- The iPad app must not treat `.jeska` as an editable Studio document.
- The iPad app must not write painting progress, edits, or authoring state back into the `.jeska` package.
- Republishing is a Studio concern: Studio reads editable Studio packages (`.artwork` / Collection persistence), then produces a new `.jeska` via publishing.

`.jeska` is a distribution and play format, not a working file.

---

## Responsibilities

### Artwork

- Studio domain entity and editable creative unit.
- Persisted as a Studio **`.artwork`** working package.
- Holds (or enables reload of) everything needed to reopen and edit.
- Referenced by Collections by identity only; Artwork bytes are not duplicated into Collection studio packages.
- Contributes one `artwork/<artwork-id>/` runtime folder when included in a published Collection.

### Collection

- Studio domain grouping of Artworks (ordered membership via references).
- A complete Collection contains the required number of member Artworks for publish.
- Studio Collection persistence stores metadata and references — not embedded Artwork assets.
- Becomes the **root published unit** in a `.jeska` package (`manifest.json` + `collection.json` + `artwork/`).

### CollectionPublisher

- Studio orchestration layer that publishes a Collection.
- Depends on Studio Collection and Artwork repositories (editable sources).
- Validates the Collection (for example completeness and resolvable members) before publish.
- Produces a **`.jeska`** package conforming to this specification.
- Does not redefine per-Artwork binary formats; it assembles Collection-level packaging around existing runtime payloads.
- Does not replace Studio `.artwork` persistence.

### Jeska App

- Consumes **`.jeska`** packages as read-only published Collections.
- Begins inspection at `manifest.json`, reads Collection presentation from `collection.json`, and loads per-Artwork runtime files from `artwork/<artwork-id>/`.
- Uses `geometry.bin` as authoritative painting data per Artwork.
- Stores user painting progress outside the `.jeska` package (see [Save Files](#save-files)).
- Does not open or edit Studio `.artwork` packages as the play format.

---

## Save Files

User progress is intentionally excluded from the `.jeska` package.

Painting progress belongs in a separate save file managed by the Jeska application.

This document does not define the save format.

---

## Versioning

The published package format is versioned.

The format version is expressed through the package (via the manifest and related metadata concepts described above).

**Version 0.2.0** redesigns `.jeska` as a Collection package (nested per-Artwork runtime files). Earlier draft **0.1.0** described a flat single-Artwork `.jeska` layout. Consumers must not assume 0.1.0 and 0.2.0 packages are interchangeable.

Future versions must remain backwards compatible where practical.

When a breaking change is unavoidable, a new format version must be introduced and documented in this specification.

---

## Compatibility

Both Jeska Studio and Jeska must follow this specification exactly.

This document is the shared contract between both applications for **published** packages.

- Jeska Studio produces `.jeska` packages that conform to this specification.
- Jeska consumes `.jeska` packages that conform to this specification.
- Neither application may unilaterally extend, rename, or reinterpret required package contents without updating this shared contract.
- Studio `.artwork` (and related Studio-only persistence) is not part of the iPad runtime contract and must not be required by Jeska to play a Collection.

Unknown or unsupported format versions should be rejected safely rather than partially interpreted.

---

## Engine 3 physical export

Engine 3 physical packages are a projection of admitted physical Publication into this file contract.

- Palette comes from E3.65. Geometry/topology comes from E3.67. Labels come from E3.68. Membership label maps come from E3.66.
- Export requires a physically admitted Publication payload whose E3.69 result is `valid` under `ge3.physical-quality.v1`.
- Missing physical Publication must fail closed. It must not fall back to Engine 1, legacy palette, `PaintableRegion`, `RegionLabelMap`, preview, or lineart.
- Preview and lineart remain visual assets only.
- Additive metadata lineage (`physicalLineage`) records Publication and physical policy identities without replacing existing identity fields.

Authoritative physical-export rules: `Documentation/ENGINE3_PHYSICAL_EXPORT.md`.

---

## Related Documents

- `Documentation/PUBLICATION_AND_EXPORT_ARCHITECTURE.md` — Authoritative Generation Engine 3 Publication & Export architecture (Milestone E3.18); owns the publication role and export mechanism that must produce packages conforming to this format contract.
- `Documentation/CANONICAL_ARTWORK_MODEL.md` — Authorship truth from which published packages are projected.
- `Documentation/QUALITY_VALIDATION_ARCHITECTURE.md` — Publication Readiness gate before finished package publication.
- `Documentation/GENERATION_ENGINE_3_ARCHITECTURE.md` — Master Generation Engine 3 architecture.
- `Documentation/ENGINE3_PHYSICAL_EXPORT.md` — Engine 3 physical Publication → `.jeska` serialisation.
