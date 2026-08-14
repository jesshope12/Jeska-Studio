# Publication → Export Contract

**Status:** E3.59 R4  
**Scope:** Boundary contract only — not Export implementation

---

## Relationship

```text
planningReady
    → Publication Assembly
    → publicationReady
    → Publication → Export contract (this document)
    → Export projection (later)
    → .jeska package
```

Publication remains authoritative. Export is a downstream projection. The `.jeska` package is never a second source of truth.

## Admission

Export eligibility requires:

`GenerationEngine3PublicationState.publicationReady`

Rejected: `incomplete`, `coherent`, `invalidated`, empty Publication representation (by default), identity/lineage mismatches.

## Types

| Type | Role |
|------|------|
| `GenerationEngine3PublicationExportSource` | Immutable Publication reference surface |
| `GenerationEngine3PublicationExportAdmissionPolicy` | Fail-closed admission |
| `GenerationEngine3PublicationExportContract` | Admitted Export-eligible contract |
| `GenerationEngine3PublicationExportProjectionSource` | Read-only projection boundary protocol |
| `GenerationEngine3PublicationExportProjectionComponent` | Declared `.jeska` component catalogue |

## Non-goals

These types must not:

- execute `ExportEngine`
- write package files / `.jeska`
- generate preview or lineart
- mutate Publication, CAM, or lifecycle
- mark lifecycle `.published`
- treat package bytes as authorship truth
- validate physical raster/palette/region/geometry/annotation authority (`Documentation/ENGINE3_PHYSICAL_QUALITY.md`)

Lifecycle `.published` remains the Export-projection completion marker (E3.59 R3), distinct from domain `publicationReady`.

## Legacy Export

Existing `ExportInput` / `PaletteAssignmentResult` remain outside this contract until a later Export implementation milestone bridges or replaces them. See the E3.59 R4 report for classification.
