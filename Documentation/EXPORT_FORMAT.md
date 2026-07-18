# Jeska Export Format

**Version:** 0.1.0  
**Status:** Draft Specification  
**Last updated:** 2026-07-16

---

## Table of Contents

1. [Purpose](#purpose)
2. [Package](#package)
3. [manifest.json](#manifestjson)
4. [metadata.json](#metadatajson)
5. [palette.json](#palettejson)
6. [geometry.bin](#geometrybin)
7. [preview.webp](#previewwebp)
8. [lineart.webp](#lineartwebp)
9. [Source of Truth](#source-of-truth)
10. [Save Files](#save-files)
11. [Versioning](#versioning)
12. [Compatibility](#compatibility)

---

## Purpose

This document defines the shared contract between **Jeska Studio** and the **Jeska iPad application**.

Both applications must follow this specification.

Neither application owns the format.

The format belongs to the **Jeska ecosystem**.

This specification describes the contents and responsibilities of a Jeska artwork package. It does not prescribe implementation details for reading, writing, or rendering packages.

---

## Package

Every exported artwork is a single package using the **`.jeska`** extension.

A `.jeska` package contains the following files:

| File | Role |
|------|------|
| `manifest.json` | Package entry point |
| `metadata.json` | Artwork information |
| `palette.json` | Colour palette |
| `geometry.bin` | Authoritative painting data |
| `preview.webp` | Preview imagery |
| `lineart.webp` | Lightweight line-art representation |

All of the files listed above are required unless a future format version explicitly states otherwise.

---

## manifest.json

`manifest.json` is the **package entry point**.

Consumers should begin package inspection here.

Conceptually, the manifest identifies:

- Format version
- Package identifier
- File list of package contents

Exact JSON field names and schemas are not defined in this document and may be specified in a future revision of this specification.

---

## metadata.json

`metadata.json` describes artwork information for presentation, organisation, and package identity.

Conceptual information may include:

- Title
- Collection
- Author
- Difficulty
- Estimated painting time
- Region count
- Colour count
- Export version

This list is illustrative of the kinds of information metadata may carry. Exact fields and encoding are not defined here.

---

## palette.json

`palette.json` describes the colour palette associated with the artwork.

Each colour contains conceptual information such as:

- Identifier
- Display number
- Display colour

This section defines palette responsibilities only. Colour encoding, ordering rules, and storage details are not specified here.

---

## geometry.bin

`geometry.bin` is the **authoritative painting data** for the artwork.

It contains the information required for:

- Region geometry
- Hit testing
- Number placement
- Rendering

Binary layout, encoding, and internal structures are intentionally not defined in this document.

Implementations must treat `geometry.bin` as opaque binary data except where a published format version defines a concrete binary contract.

---

## preview.webp

`preview.webp` is used for Home, Collection, and artwork previews.

It is a visual asset only. It is not used as a source of painting geometry or region data.

---

## lineart.webp

`lineart.webp` is used as a lightweight rendered representation of the artwork.

It is a visual asset only. It is **not** the source of truth for painting data.

---

## Source of Truth

**`geometry.bin` is the authoritative artwork representation.**

Images (`preview.webp`, `lineart.webp`) are visual assets only.

Applications must not derive painting regions, hit-test targets, number placement, or authoritative rendering data from image files when `geometry.bin` is present.

---

## Save Files

User progress is intentionally excluded from the `.jeska` package.

Painting progress belongs in a separate save file managed by the Jeska application.

This document does not define the save format.

---

## Versioning

The package format is versioned.

The format version is expressed through the package (via the manifest and related metadata concepts described above).

Future versions must remain backwards compatible where practical.

When a breaking change is unavoidable, a new format version must be introduced and documented in this specification.

---

## Compatibility

Both Jeska Studio and Jeska must follow this specification exactly.

This document is the shared contract between both applications.

- Jeska Studio produces packages that conform to this specification.
- Jeska consumes packages that conform to this specification.
- Neither application may unilaterally extend, rename, or reinterpret required package contents without updating this shared contract.

Unknown or unsupported format versions should be rejected safely rather than partially interpreted.
